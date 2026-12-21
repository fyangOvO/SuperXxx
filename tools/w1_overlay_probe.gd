extends Node
## W1 雙層合成引擎內驗證：
## 1) 無武器 → body 走含劍版、武器層隱藏（向後相容）
## 2) 裝備 6 種武器 → body 走無劍底板、武器層載入對應 variant 表
## 3) 5 動作 × 8 向切換 → 武器層路徑正確、frame 與 body 同步
## 用法：godot --headless --path <proj> tools/w1_overlay_probe.tscn --quit-after 2

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const VARIANTS := ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
const ACTS := ["walk", "idle", "attack", "hurt", "dead"]

var fails := 0

func check(cond: bool, label: String) -> void:
	if cond:
		print("[OK] ", label)
	else:
		fails += 1
		print("[FAIL] ", label)

func _ready() -> void:
	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	var rig := hero.get("_rig") as HeroRig
	var body := rig.part("body") as Sprite2D
	var over := rig.part("weapon_overlay") as Sprite2D
	check(body != null, "body sprite exists")
	check(over != null, "weapon_overlay sprite exists")

	# 1) 無武器：含劍版、武器層隱藏
	hero.call("_load_weapon_variant")
	check(body.texture != null and not body.texture.resource_path.contains("nosword"),
		"no weapon -> body uses sword-bearing sheet")
	check(not over.visible, "no weapon -> weapon_overlay hidden")

	# 2) 六種武器 × 5 動作 × 8 向
	for v in VARIANTS:
		hero.set("loadout", {"weapon": {"slot": "weapon", "variant": v}})
		hero.call("_load_weapon_variant")
		check(hero.get("_weapon_variant") == v, "%s variant loaded" % v)
		for d in DIRS:
			hero.set("_facing", d)
			hero.set("_action", "")
			hero.call("_refresh_parts")
			for a in ACTS:
				hero.set("_action", "")  ## 真實呼叫前 _action 為空；預設同動作會被短路
				hero.call("_play_action", a)
				hero.call("_advance_action")
				# body 必須無劍底板
				check(body.texture != null and body.texture.resource_path.ends_with("hero_%s_nosword_%s.png" % [a, d]),
					"%s/%s/%s body -> nosword" % [v, d, a])
				# 武器層必須對應 variant/action/dir 且可見
				check(over.visible and over.texture != null and over.texture.resource_path.ends_with("gear_weapon_%s_%s_%s.png" % [v, a, d]),
					"%s/%s/%s overlay -> gear_weapon_%s_%s_%s.png" % [v, d, a, v, a, d])
				check(over.frame == body.frame, "%s/%s/%s frame sync (%d)" % [v, d, a, body.frame])
				check(over.hframes == body.hframes, "%s/%s/%s hframes sync" % [v, d, a])
				# 對齊：scale/offset 與 body 完全一致
				check(over.scale.is_equal_approx(body.scale) and over.offset.is_equal_approx(body.offset),
					"%s/%s/%s align scale/offset" % [v, d, a])

	# 3) 換武器即換外觀（同一動作）
	hero.set("_facing", "S")
	hero.set("_action", "attack")
	hero.set("loadout", {"weapon": {"slot": "weapon", "variant": "waraxe"}})
	hero.call("_load_weapon_variant")
	check(over.texture != null and over.texture.resource_path.contains("waraxe"), "swap -> waraxe")
	hero.set("loadout", {"weapon": {"slot": "weapon", "variant": "scimitar"}})
	hero.call("_load_weapon_variant")
	check(over.texture != null and over.texture.resource_path.contains("scimitar"), "swap -> scimitar")

	# 4) 無效 variant 回落含劍版
	hero.set("loadout", {"weapon": {"slot": "weapon", "variant": "bogus"}})
	hero.call("_load_weapon_variant")
	check(hero.get("_weapon_variant") == "" and not over.visible, "invalid variant -> fallback sword")

	print("[W1] fails=%d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
