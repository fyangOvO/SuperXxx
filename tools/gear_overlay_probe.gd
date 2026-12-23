extends Node
## W1 裝扮覆蓋層引擎內驗證：
## 1) rig 8 槽 gear overlay sprite 存在、z 在 body(5) 之上 weapon(6) 之下
## 2) 裝備某槽 → 貼圖按 slot/action/facing 載入對應表；空皮帶 → 隱藏
## 3) 8 向 × 3 動作全部能載到表（192 張路徑有效）
## 4) frame 與 body 同步；hurt/dead 動作清空裝扮層
## 用法：godot --headless --path <proj> tools/gear_overlay_probe.tscn --quit-after 2

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const SLOTS := ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const ACTS := ["walk", "idle", "attack"]

var fails := 0
var total := 0

func check(cond: bool, label: String) -> void:
	total += 1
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
	var weapon := rig.part("weapon_overlay") as Sprite2D
	check(body != null, "body sprite exists")
	check(weapon != null, "weapon_overlay sprite exists")

	# 1) 8 槽 sprite 存在
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		check(spr != null, "gear overlay sprite exists: " + slot)
		if spr != null:
			check(spr.z_index == 5, "z=5 (above body, below weapon): " + slot)
			check(not spr.visible, "hidden initially: " + slot)

	# 2) 空 loadout → 全槽隱藏
	hero.set("loadout", {})
	hero.call("_refresh_weapon_overlay")
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		check(spr != null and not spr.visible, "empty loadout hides: " + slot)

	# 3) 裝滿 8 槽 → 每槽載到對應貼圖
	var loadout := {}
	for slot in SLOTS:
		loadout[slot] = {"slot": slot, "variant": "", "grade": 0}  ## grade 0 = v1 既有 hero_gear_*_0118 路徑
	hero.set("loadout", loadout)

	# 4) 8 向 × 3 動作路徑全有效
	var loaded := 0
	for d in DIRS:
		hero.set("_facing", d)
		for act in ACTS:
			hero.set("_action", act)
			hero.call("_refresh_weapon_overlay")
			var ok_dir := true
			for slot in SLOTS:
				var spr := rig.part("flat_" + slot) as Sprite2D
				var expect := "res://assets/sprites/hero_gear_%s_%s_%s_0118.png" % [slot, act, d]
				if spr == null or not spr.visible or spr.texture == null or spr.texture.resource_path != expect:
					ok_dir = false
					print("    mismatch %s %s %s -> %s" % [slot, act, d, spr.texture.resource_path if spr != null and spr.texture != null else "NULL"])
				else:
					loaded += 1
			check(ok_dir, "all 8 slots loaded %s %s" % [d, act])
	check(loaded == 8 * 3 * 8, "192 sheet loads total (got %d)" % loaded)

	# 5) frame 同步：設 body frame，gear 跟隨
	hero.set("_action", "walk")
	hero.set("_facing", "S")
	hero.call("_refresh_weapon_overlay")
	hero.call("_set_frame", 3)
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		check(spr.frame == 3, "frame sync: " + slot)

	# 6) hurt 動作 → 裝扮層載入（2026-12-22 補齊批已補素材，舊「hurt 清空」斷言已過期）
	hero.set("_action", "hurt")
	hero.set("_facing", "S")
	hero.call("_refresh_weapon_overlay")
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		var expect := "res://assets/sprites/hero_gear_%s_hurt_S_0118.png" % slot
		check(spr != null and spr.visible and spr.texture != null and spr.texture.resource_path == expect,
			"hurt loads gear: " + slot)

	print("=== GEAR PROBE: PASS=%d FAIL=%d TOTAL=%d ===" % [total - fails, fails, total])
