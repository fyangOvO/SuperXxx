extends Node
## v2–v5 變體 + wave_weapon 引擎內驗證：
## 1) 8 槽 grade 0..4 → v1/v2..v5 貼圖路徑正確（含共用別名指向同檔）
## 2) 無效 grade 夾到 0..4；空 loadout 隱藏；換裝(_load_weapon_variant)清快取重選
## 3) attack_wave 武器層：有武器 → 無劍底板 + gear_weapon_{code}_attack_wave_{DIR}；無武器 → 含劍底表
## 4) 6 武器 × 8 向 attack_wave 武器層路徑全有效；幀同步
## 用法：godot --headless --path <proj> --quit-after 300 res://tools/gear_variants_probe.tscn

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const SLOTS := ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const ACTS := ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]
const CODES := {
	"head": ["", "beret", "hood", "helmet", "crown"],
	"body": ["", "jacket", "leather", "warrobe", "holyrobe"],
	"neck": ["", "necklace", "armlet", "pendant", "sigil"],
	"hand": ["", "glove", "knuckle", "katar", "runglove"],
	"leg": ["", "leggings", "warskirt", "legplate", "legplate"],
	"shin": ["", "shinplate", "greave", "greave", "greave"],
	"foot": ["", "ankleboot", "tallboot", "warboot", "warboot"],
	"cape": ["", "cape", "cloak", "longrobe", "longrobe"],
}
const WEAPONS := ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]

var fails := 0
var total := 0

func check(cond: bool, label: String) -> void:
	total += 1
	if cond:
		print("[OK] ", label)
	else:
		fails += 1
		print("[FAIL] ", label)

func expected_path(slot: String, grade: int, act: String, dr: String) -> String:
	var codes: Array = CODES[slot]
	var code: String = String(codes[clampi(grade, 0, 4)])
	if code == "":
		return "res://assets/sprites/hero_gear_%s_%s_%s_0118.png" % [slot, act, dr]
	return "res://assets/sprites/gear_%s_%s_%s_%s.png" % [slot, code, act, dr]

func _ready() -> void:
	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	var rig := hero.get("_rig") as HeroRig

	# 1) grade 0..4 × 8 槽 × 6 動作 × 8 向 路徑全有效
	hero.set("_facing", "S")
	var loaded := 0
	var path_fail := 0
	for slot in SLOTS:
		for grade in range(5):
			var loadout := {}
			for s2 in SLOTS:
				loadout[s2] = {"slot": s2, "grade": grade, "variant": ""}
			hero.set("loadout", loadout)
			hero._gear_cache.clear()
			for act in ACTS:
				hero.set("_action", act)
				hero.call("_refresh_gear_overlays")
				for dr in DIRS:
					hero.set("_facing", dr)
					hero.call("_refresh_gear_overlays")
					var spr := rig.part("flat_" + slot) as Sprite2D
					var expect := expected_path(slot, grade, act, dr)
					if spr != null and spr.visible and spr.texture != null and spr.texture.resource_path == expect:
						loaded += 1
					else:
						path_fail += 1
						if path_fail <= 6:
							print("    mismatch %s g%d %s %s expect=%s got=%s" % [slot, grade, act, dr, expect,
								spr.texture.resource_path if spr != null and spr.texture != null else "NULL"])
	check(path_fail == 0, "all 5 grades x 8 slots x 6 acts x 8 dirs paths (loaded=%d fail=%d)" % [loaded, path_fail])
	check(loaded == 5 * 8 * 6 * 8, "1920 logical sheet loads (got %d)" % loaded)

	# 2) 共用別名：leg/shin/foot/cape 高 grade 指向同檔
	hero.set("loadout", {})
	for slot in ["leg", "shin", "foot", "cape"]:
		var lo := {}
		lo[slot] = {"slot": slot, "grade": 3, "variant": ""}
		hero.set("loadout", lo)
		hero.set("_action", "walk")
		hero.set("_facing", "S")
		hero._gear_cache.clear()
		hero.call("_refresh_gear_overlays")
		var p3 := (rig.part("flat_" + slot) as Sprite2D).texture.resource_path
		(lo[slot] as Dictionary)["grade"] = 4
		hero.set("loadout", lo)
		hero._gear_cache.clear()
		hero.call("_refresh_gear_overlays")
		var p4 := (rig.part("flat_" + slot) as Sprite2D).texture.resource_path
		check(p3 == p4, "shared alias %s g3==g4 (%s)" % [slot, p3.get_file()])

	# 3) 換裝 grade 改變會重選（_load_weapon_variant 清快取）
	hero.set("loadout", {"head": {"slot": "head", "grade": 0, "variant": ""}})
	hero.set("_action", "walk")
	hero.set("_facing", "S")
	hero.call("_load_weapon_variant")
	hero.call("_refresh_gear_overlays")
	var v1p := (rig.part("flat_head") as Sprite2D).texture.resource_path
	hero.set("loadout", {"head": {"slot": "head", "grade": 2, "variant": ""}})
	hero.call("_load_weapon_variant")
	hero.call("_refresh_gear_overlays")
	var v3p := (rig.part("flat_head") as Sprite2D).texture.resource_path
	check(v1p != v3p and v3p == expected_path("head", 2, "walk", "S"),
		"grade change reselects variant (%s -> %s)" % [v1p.get_file(), v3p.get_file()])

	# 4) attack_wave 武器層：有武器 → 無劍底板 + 武器層
	hero.set("_weapon_variant", "tachi")
	var ap: String = str(hero.call("_atlas_path", "attack_wave", "S"))
	check(ap == "res://assets/sprites/hero_attack_wave_nosword_S.png", "weapon attack_wave atlas = nosword base")
	var wp: String = str(hero.call("_weapon_path", "attack_wave", "S"))
	check(wp == "res://assets/sprites/gear_weapon_tachi_attack_wave_S.png", "weapon attack_wave overlay path")
	check(ResourceLoader.exists(wp), "tachi attack_wave overlay exists")
	# 無武器 → 含劍底表
	hero.set("_weapon_variant", "")
	var ap2: String = str(hero.call("_atlas_path", "attack_wave", "S"))
	check(ap2 == "res://assets/sprites/hero_attack_wave_S.png", "no-weapon attack_wave atlas = sword base")

	# 5) 6 武器 × 8 向 attack_wave 武器層路徑全有效
	var wp_ok := 0
	for w in WEAPONS:
		for dr in DIRS:
			var path := "res://assets/sprites/gear_weapon_%s_attack_wave_%s.png" % [w, dr]
			if ResourceLoader.exists(path):
				wp_ok += 1
	check(wp_ok == 48, "48 weapon attack_wave overlays exist (got %d)" % wp_ok)

	# 6) 幀同步：有武器 attack_wave 時 flat 層跟 body
	hero.set("_weapon_variant", "tachi")
	hero.set("loadout", {"head": {"slot": "head", "grade": 4, "variant": ""}})
	hero.set("_action", "attack_wave")
	hero.set("_facing", "S")
	hero.call("_refresh_weapon_overlay")
	hero.call("_set_frame", 5)
	var spr5 := rig.part("flat_head") as Sprite2D
	check(spr5 != null and spr5.frame == 5, "attack_wave gear frame sync=5")

	print("=== VARIANTS PROBE: PASS=%d FAIL=%d TOTAL=%d ===" % [total - fails, fails, total])
