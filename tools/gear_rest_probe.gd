extends Node
## 裝扮覆蓋層補齊批引擎內驗證（hurt / dead / attack_wave）：
## 1) 6 動作 × 8 方向 × 8 槽 = 384 張路徑全有效、貼圖可見
## 2) 幀與 body 同步（含 dead F6/F7、attack_wave F7）
## 3) _wave() 分叉：無武器變體播 attack_wave（覆蓋層生效）；有武器變體沿用 attack（保武器外觀）
## 4) manifest 新動作不影響：hurt/dead/attack_wave 裝扮層 z=5 在 body 上 weapon 下
## 用法：godot --headless --path <proj> --quit-after 240 res://tools/gear_rest_probe.tscn

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const SLOTS := ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const ALL_ACTS := ["walk", "idle", "attack", "hurt", "dead", "attack_wave"]
const NEW_ACTS := ["hurt", "dead", "attack_wave"]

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
	var loadout := {}
	for slot in SLOTS:
		loadout[slot] = {"slot": slot, "variant": "", "grade": 0}  ## grade 0 = v1 既有 hero_gear_*_0118 路徑
	hero.set("loadout", loadout)

	# 1) 6 動作 × 8 方向，全部 8 槽載到對應表
	var loaded := 0
	for d in DIRS:
		hero.set("_facing", d)
		for act in ALL_ACTS:
			hero.set("_action", act)
			hero.call("_refresh_weapon_overlay")
			var ok := true
			for slot in SLOTS:
				var spr := rig.part("flat_" + slot) as Sprite2D
				var expect := "res://assets/sprites/hero_gear_%s_%s_%s_0118.png" % [slot, act, d]
				if spr == null or not spr.visible or spr.texture == null or spr.texture.resource_path != expect:
					ok = false
					print("    mismatch %s %s %s -> %s" % [slot, act, d, spr.texture.resource_path if spr != null and spr.texture != null else "NULL"])
				else:
					loaded += 1
			check(ok, "all 8 slots loaded %s %s" % [d, act])
	check(loaded == 6 * 8 * 8, "384 sheet loads total (got %d)" % loaded)

	# 2) 幀同步：6 動作各測 F3；dead 另測 F6/F7 相同
	hero.set("_facing", "S")
	for act in ALL_ACTS:
		hero.set("_action", act)
		hero.call("_refresh_weapon_overlay")
		hero.call("_set_frame", 3)
		var ok_sync := true
		for slot in SLOTS:
			var spr := rig.part("flat_" + slot) as Sprite2D
			if spr == null or spr.frame != 3:
				ok_sync = false
		check(ok_sync, "frame sync F3: " + act)

	hero.set("_action", "dead")
	hero.call("_refresh_weapon_overlay")
	hero.call("_set_frame", 6)
	var dead_f6 := []
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		dead_f6.append(spr.frame if spr != null else -1)
	hero.call("_set_frame", 7)
	var dead_f7 := []
	for slot in SLOTS:
		var spr := rig.part("flat_" + slot) as Sprite2D
		dead_f7.append(spr.frame if spr != null else -1)
	## 索引須分別為 6/7（貼圖內容 F6=F7 已由 verify_gear_batch_rest.py 逐像素核過）
	check(dead_f6 == [6, 6, 6, 6, 6, 6, 6, 6] and dead_f7 == [7, 7, 7, 7, 7, 7, 7, 7],
		"dead F6/F7 frame index sync")

	# 3) 3 新動作 z 階層
	for act in NEW_ACTS:
		hero.set("_action", act)
		hero.call("_refresh_weapon_overlay")
		var ok_z := true
		for slot in SLOTS:
			var spr := rig.part("flat_" + slot) as Sprite2D
			if spr == null or spr.z_index != 5:
				ok_z = false
		check(ok_z, "z=5 for new action: " + act)

	# 4) _wave() 分叉
	hero.set("_action", "")
	hero.set("_facing", "S")
	hero.set("_aim", Vector2(1, 0))
	hero.set("_weapon_variant", "")
	hero.call("_wave")
	check(str(hero.get("_action")) == "attack_wave", "no weapon: _wave plays attack_wave")
	var wave_spr := rig.part("flat_head") as Sprite2D
	check(wave_spr != null and wave_spr.visible and wave_spr.texture != null and
		wave_spr.texture.resource_path == "res://assets/sprites/hero_gear_head_attack_wave_S_0118.png",
		"no weapon: attack_wave gear overlay visible")

	hero.set("_action", "")
	hero.set("_weapon_variant", "shortsword")
	hero.set("_aim", Vector2(1, 0))
	hero.call("_wave")
	## 2026-12-22 wave_weapon 到位後：有武器也播 attack_wave，_atlas_path 自動切無劍底板
	check(str(hero.get("_action")) == "attack_wave", "with weapon: _wave plays attack_wave")
	var atlas_path: String = str(hero.call("_atlas_path", "attack_wave", "S"))
	check(atlas_path == "res://assets/sprites/hero_attack_wave_nosword_S.png",
		"with weapon: attack_wave uses nosword base (got %s)" % atlas_path)

	# 5) attack_wave 底表已入庫，_has_atlas 為真
	check(bool(hero.call("_has_atlas", "attack_wave")), "attack_wave base atlas available in engine")

	print("=== GEAR REST PROBE: PASS=%d FAIL=%d TOTAL=%d ===" % [total - fails, fails, total])
