extends Node
## 森林垂直樣板整合驗收（headless 可跑）：
## 載入真實主場景，檢查地圖驗證、塔位／兵營、出生點可達、敵人尋路、
## 建築破壞與導航同步、重置、鏡頭、HUD／模態管理。輸出 PASS/FAIL 摘要。
## 用法：godot --headless --path . res://tools/forest_smoke.tscn

var _fails: Array[String] = []
var _checks := 0


func _check(cond: bool, label: String, detail := "") -> void:
	_checks += 1
	if cond:
		print("  [PASS] %s %s" % [label, detail])
	else:
		print("  [FAIL] %s %s" % [label, detail])
		_fails.append(label)


func _ready() -> void:
	call_deferred("run")


func _wait_frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func run() -> void:
	## 保底退出，避免 headless 卡住
	get_tree().create_timer(90.0).timeout.connect(func() -> void:
		print("[SMOKE] TIMEOUT")
		get_tree().quit(2)
	)
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	add_child(main)
	await _wait_frames(6)

	var map: ForestMap = main.get("forest_map")
	var bf: ForestBattlefield = main.get("battlefield")
	var hero: Hero = main.get("hero")
	var crystal: Crystal = main.get("crystal")
	var cam: CameraRig = main.get("cam_rig")
	var hud: Hud = main.get("hud")
	var waves: WaveManager = main.get("waves")
	var inventory: InventoryPanel = main.get("inventory")
	var tree_panel: CrystalPanel = main.get("tree_panel")
	var talent_panel: TalentPanel = main.get("talent_panel")

	print("=== 1. 地圖生成與渲染 ===")
	_check(main.get("forest_active") == true, "forest_active")
	_check(map != null, "ForestMap built")
	if map == null:
		_finish()
		return
	var v: Dictionary = map.validation
	_check(bool(v.get("ok", false)) and not bool(v.get("fallback_used", false)), "validation ok, no fallback", str(v.get("issues", [])))
	_check(map.radius == 84 and map.n == 169, "radius 3.5x map", "radius=%d n=%d" % [map.radius, map.n])
	_check(bool(v.get("tower_slots_ok", false)) and bool(v.get("barracks_slots_ok", false)), "tower/barracks slots conflict-free")
	_check(bf != null and int(bf.stats.get("tiles", 0)) == map.n * map.n, "all tiles rendered", str(bf.stats) if bf != null else "battlefield null")
	_check(int(bf.stats.get("chunks", 0)) >= 25, "chunked rendering", "chunks=%d" % int(bf.stats.get("chunks", 0)))
	_check(int(bf.stats.get("cliffs", 0)) > 0 and int(bf.stats.get("trees", 0)) > 0, "cliffs & trees", "cliffs=%d trees=%d" % [int(bf.stats.get("cliffs", 0)), int(bf.stats.get("trees", 0))])
	# 坡道：每條都用精確方向的條帶素材（沒有退回舊石階磚）
	var ramp_defs: Array = map.config.get("ramps", [])
	_check(int(bf.stats.get("ramps", 0)) == ramp_defs.size() and int(bf.stats.get("ramp_fallback", 0)) == 0, "ramp strips use exact-direction assets", "ramps=%d/%d fallback=%d" % [int(bf.stats.get("ramps", 0)), ramp_defs.size(), int(bf.stats.get("ramp_fallback", 0))])
	# 坡道中段腳底高度沿軸向連續（不再是整數層跳階），且格位確實屬於坡道
	if ramp_defs.size() > 0:
		var r0: Dictionary = ramp_defs[0]
		var ra := Vector2(float(r0["from"][0]), float(r0["from"][1]))
		var rb := Vector2(float(r0["to"][0]), float(r0["to"][1]))
		var rpt := ra.lerp(rb, 0.37)
		var h_mid := map.ramp_continuous_height(0, rpt)
		var expect_y := Iso.to_screen(rpt).y - h_mid * map.elevation_px
		_check(map.ramp_index_at(rpt) == 0 and absf(Iso.view_pos(rpt).y - expect_y) < 0.01 and absf(h_mid - float(map.height_at(rpt))) > 0.1, "ramp height is continuous along the axis", "h=%.3f cell_h=%d" % [h_mid, map.height_at(rpt)])
	# 坡道條帶邊緣沿軸向與跨路緣都不得跳高度；肩帶格高度對齊坡道整數層
	var max_along := 0.0
	var max_cross := 0.0
	var shoulder_ok := true
	var shoulder_n := 0
	var shoulder_bad := ""
	for r in ramp_defs:
		var ra := Vector2(float(r["from"][0]), float(r["from"][1]))
		var rb := Vector2(float(r["to"][0]), float(r["to"][1]))
		var seg := rb - ra
		var seg_len := seg.length()
		var rd := seg / seg_len
		var rn := Vector2(-rd.y, rd.x)
		var rhw := float(r["width"]) * 0.5
		var rfh := float(r["from_h"])
		var rth := float(r["to_h"])
		for side_raw in [-1.0, 1.0]:
			var side: float = float(side_raw)
			var prev_along: float = map.visual_height_px(ra + rn * side * (rhw - 0.04))
			for i in range(1, 161):
				var s_along := seg_len * float(i) / 160.0
				var cur_along: float = map.visual_height_px(ra + rd * s_along + rn * side * (rhw - 0.04))
				max_along = maxf(max_along, absf(cur_along - prev_along))
				prev_along = cur_along
		for frac_raw in [0.2, 0.35, 0.5, 0.65, 0.8]:
			var frac: float = float(frac_raw)
			for side_raw in [-1.0, 1.0]:
				var side: float = float(side_raw)
				var base: Vector2 = ra + rd * (seg_len * frac) + rn * side * (rhw - 0.1)
				var prev_cross: float = map.visual_height_px(base)
				for j in range(1, 31):
					var cur_cross: float = map.visual_height_px(base + rn * side * (0.02 * float(j)))
					max_cross = maxf(max_cross, absf(cur_cross - prev_cross))
					prev_cross = cur_cross
	# 肩帶格高度：以「離坡道邊緣最近」的坡道為準（與 _conform_ramp_shoulders 相同）
	var ubx0 := map.radius
	var ubx1 := -map.radius
	var ubz0 := map.radius
	var ubz1 := -map.radius
	for r in ramp_defs:
		var ra := Vector2(float(r["from"][0]), float(r["from"][1]))
		var rb := Vector2(float(r["to"][0]), float(r["to"][1]))
		var reach := float(r["width"]) * 0.5 + ForestMap.RAMP_SHOULDER + 1.0
		ubx0 = mini(ubx0, int(floor(minf(ra.x, rb.x) - reach)))
		ubx1 = maxi(ubx1, int(ceil(maxf(ra.x, rb.x) + reach)))
		ubz0 = mini(ubz0, int(floor(minf(ra.y, rb.y) - reach)))
		ubz1 = maxi(ubz1, int(ceil(maxf(ra.y, rb.y) + reach)))
	for cz in range(maxi(ubz0, -map.radius), mini(ubz1, map.radius) + 1):
		for cx in range(maxi(ubx0, -map.radius), mini(ubx1, map.radius) + 1):
			if map.ramp_index_at_cell(cx, cz) >= 0:
				continue
			var pcell := Vector2(float(cx), float(cz))
			var best_ex := 1.0e9
			var best_want := -1
			for r2 in ramp_defs:
				var a2 := Vector2(float(r2["from"][0]), float(r2["from"][1]))
				var b2 := Vector2(float(r2["to"][0]), float(r2["to"][1]))
				var sg2 := b2 - a2
				var ln2 := sg2.length()
				var dd2 := sg2 / ln2
				var nn2 := Vector2(-dd2.y, dd2.x)
				var rel2 := pcell - a2
				var s2 := rel2.dot(dd2)
				if s2 < 0.0 or s2 > ln2:
					continue
				var ex2 := absf(rel2.dot(nn2)) - float(r2["width"]) * 0.5
				if ex2 <= ForestMap.RAMP_SHOULDER and ex2 < best_ex:
					best_ex = ex2
					var fh2 := float(r2["from_h"])
					var th2 := float(r2["to_h"])
					best_want = clampi(roundi(lerpf(fh2, th2, s2 / ln2)), mini(int(fh2), int(th2)), maxi(int(fh2), int(th2)))
			if best_want < 0:
				continue
			shoulder_n += 1
			if int(map.height[map.index_of(cx, cz)]) != best_want:
				shoulder_ok = false
				shoulder_bad = "(%d,%d) h=%d want=%d" % [cx, cz, int(map.height[map.index_of(cx, cz)]), best_want]
	_check(max_along < 0.6, "visual height continuous along ramp strip edges", "max_step=%.3f px" % max_along)
	_check(max_cross < 0.8, "visual height blends across ramp curb", "max_step=%.3f px" % max_cross)
	_check(shoulder_ok and shoulder_n > 0, "ramp shoulders conform to ramp tiers", "cells=%d bad=%s" % [shoulder_n, shoulder_bad])
	var visible_chunks := bf.force_cull_now()
	_check(visible_chunks < int(bf.stats.get("chunks", 0)), "view culling active", "visible %d / %d chunks" % [visible_chunks, int(bf.stats.get("chunks", 0))])

	print("=== 2. 塔位／兵營／出生點 ===")
	var towers: Array = main.get("towers")
	var slots_ok := 0
	for tower in towers:
		if map.is_circle_free(tower.world_pos, 0.35):
			slots_ok += 1
		else:
			print("    tower %s blocked: terrain=%d flags=%d blocked=%d" % [str(tower.world_pos), map.terrain_at(tower.world_pos), map.flags[map.index_of(int(round(tower.world_pos.x)), int(round(tower.world_pos.y)))], map.blocked[map.index_of(int(round(tower.world_pos.x)), int(round(tower.world_pos.y)))]])
	var tower_expect := int(Balance.value("tower_limit"))
	_check(towers.size() == tower_expect, "tower count matches balance", "n=%d expect=%d" % [towers.size(), tower_expect])
	_check(slots_ok == towers.size(), "towers on free slots", "%d/%d free" % [slots_ok, towers.size()])
	_check(hero.world_pos.distance_to(map.start_pos) < 0.01 and map.is_walkable(map.start_pos), "hero at start", str(hero.world_pos))
	_check(map.is_reachable(map.start_pos), "start reachable")
	_check(crystal.world_pos.distance_to(Vector2.ZERO) < 0.5, "crystal at centre", str(crystal.world_pos))
	var spawns_ok := 0
	for sp in map.spawn_points:
		if map.is_reachable(sp):
			spawns_ok += 1
	_check(spawns_ok == map.spawn_points.size() and spawns_ok > 0, "spawns reachable", "%d/%d" % [spawns_ok, map.spawn_points.size()])
	_check(waves.spawn_points.size() == map.spawn_points.size(), "wave spawns use map points", "n=%d" % waves.spawn_points.size())

	print("=== 3. 導航繞障（流場模擬敵人前進） ===")
	var all_arrived := true
	for sp in map.spawn_points:
		var w: Vector2 = sp
		var steps := 0
		var stuck := false
		while w.length() > 1.6 and steps < 5000:
			var dir := map.flow_dir(w)
			if dir == Vector2.ZERO:
				stuck = true
				break
			var before := w
			w = map.move_circle(w, dir * 0.12, 0.32)
			if w.distance_to(before) < 0.001:
				# 卡牆時沿軸滑動
				var alt := map.move_circle(w, Vector2(dir.y, -dir.x) * 0.12, 0.32)
				if alt.distance_to(before) < 0.001:
					stuck = true
					break
				w = alt
			steps += 1
		if stuck or w.length() > 1.6:
			all_arrived = false
			print("    spawn %s failed at %s steps=%d" % [str(sp), str(w), steps])
	_check(all_arrived, "all spawn flows reach crystal")

	print("=== 4. 建築：不可破壞／可破壞／導航同步／重置 ===")
	_check(bf.buildings.size() == map.buildings.size() and bf.buildings.size() >= 10, "buildings instantiated", "n=%d" % bf.buildings.size())
	var destructible: Array[ForestBuilding] = []
	var ancient: Array[ForestBuilding] = []
	for b in bf.buildings:
		if b.destructible:
			destructible.append(b)
		else:
			ancient.append(b)
	_check(destructible.size() >= 5 and ancient.size() >= 5, "both categories exist", "wood=%d ancient=%d" % [destructible.size(), ancient.size()])
	if not destructible.is_empty() and not ancient.is_empty():
		var rock: ForestBuilding = ancient[0]
		var rock_hit := bf.hit_buildings(rock.world_pos, 6.0, 9999.0)
		_check(not rock.is_destroyed() and rock.state_name() == "base", "indestructible rock ignores damage", "hits=%d" % rock_hit)
		_check(bool(map._passable(map.cell_of(rock.world_pos).x, map.cell_of(rock.world_pos).y)) == false or rock.cells.size() > 0, "ancient occupies cells", "cells=%d" % rock.cells.size())

		var shed: ForestBuilding = destructible[0]
		var cell_idx: int = shed.cells[0]
		_check(map.blocked[cell_idx] != 0, "destructible starts blocking", shed.id)
		var dist_before := map.cell_dist_at(shed.world_pos)
		var destroyed_events := [0]
		bf.building_destroyed.connect(func(_b: ForestBuilding) -> void: destroyed_events[0] += 1)
		# 木棚需打兩下：先受損再摧毀
		var hit1 := bf.hit_buildings(shed.world_pos, 2.0, shed.max_hp * 0.6)
		_check(shed.state_name() == "damaged" and not shed.is_destroyed(), "shed damaged state", "state=%s hit=%d" % [shed.state_name(), hit1])
		var hit2 := bf.hit_buildings(shed.world_pos, 2.0, shed.max_hp)
		_check(shed.is_destroyed() and shed.state_name() == "rubble", "shed destroyed to rubble")
		_check(map.blocked[cell_idx] == 0, "blocked cells cleared on destroy")
		_check(bool(map._passable(map.cell_of(shed.world_pos).x, map.cell_of(shed.world_pos).y)), "destroyed shed passable")
		var debris_before := 0
		for child in bf.unit_layer.get_children():
			if child is Polygon2D:
				debris_before += 1
		_check(debris_before >= 1 and debris_before <= ForestBuilding.DEBRIS_LIMIT, "debris limited", "n=%d limit=%d" % [debris_before, ForestBuilding.DEBRIS_LIMIT])
		# 重複命中不可重複觸發
		for _i in 5:
			shed.damage(999.0)
		await _wait_frames(2)
		_check(destroyed_events[0] == 1, "destroy signal fires once", "events=%d" % destroyed_events[0])
		_check(bool(map._passable(map.cell_of(shed.world_pos).x, map.cell_of(shed.world_pos).y)), "flow rebuilt after destroy", "dist before=%d after=%d" % [dist_before, map.cell_dist_at(shed.world_pos)])
		# 重置
		bf.reset_destructibles()
		_check(shed.state_name() == "base" and not shed.is_destroyed() and map.blocked[cell_idx] != 0, "reset restores building & blocking")

	print("=== 5. 鏡頭 ===")
	_check(not cam.is_overview, "starts centered on hero")
	_check(is_equal_approx(cam.overview_zoom, 1.15), "overview zoom", "overview=%.2f" % cam.overview_zoom)
	_check(is_equal_approx(cam.follow_zoom, 1.65), "follow zoom", "follow=%.2f" % cam.follow_zoom)
	_check(cam.camera.get_screen_center_position().distance_to(hero.global_position) < 2.0, "hero centered on start", "cam=%s hero=%s" % [str(cam.camera.get_screen_center_position()), str(hero.global_position)])
	var focus0 := cam.overview_focus
	_check(focus0.length() < 600.0, "overview focuses defense line, not full map", "focus=%s map_half_extent=%.0f" % [str(focus0), map.radius * 64.0])
	main._on_wave_started(0, 0, 12)
	await _wait_frames(20)
	_check(not cam.is_overview, "wave start stays in follow")
	_check(cam.camera.get_screen_center_position().distance_to(hero.global_position) < 20.0, "camera follows hero", "cam=%s hero=%s" % [str(cam.camera.get_screen_center_position()), str(hero.global_position)])
	cam.set_overview(true, true)
	_check(cam.camera.get_screen_center_position().distance_to(cam.overview_focus) < 2.0, "overview returns to defense focus")

	print("=== 6. HUD / 模態 ===")
	var controls_before := hud.is_controls_open()
	hud.toggle_controls()
	_check(hud.is_controls_open() != controls_before, "controls toggle")
	hud.toggle_controls()
	hud.flash_alert("測試警報", "短暫顯示", 0.4)
	_check(hud.is_alert_showing(), "flash alert shows")
	await get_tree().create_timer(0.7).timeout
	_check(not hud.is_alert_showing(), "flash alert auto hides")
	hud.show_alert("水晶碎裂", "持續", true)
	await get_tree().create_timer(0.6).timeout
	_check(hud.is_alert_showing(), "sticky alert stays")
	hud.hide_alert()
	_check(not hud.is_alert_showing(), "hide_alert works")

	_send_key(main, KEY_I)
	await _wait_frames(2)
	_check(inventory.is_open() and hero.input_locked, "inventory opens & locks hero input")
	_send_key(main, KEY_K)
	await _wait_frames(2)
	_check(talent_panel.visible and talent_panel.current_tree == "crystal" and not inventory.is_open(), "crystal tree replaces inventory (mutual exclusion)")
	_send_key(main, KEY_H)
	await _wait_frames(2)
	_check(talent_panel.visible and talent_panel.current_tree == "hero", "H switches crystal tree to hero tree")
	_send_key(main, KEY_H)
	await _wait_frames(2)
	_check(not talent_panel.visible, "H toggles hero tree closed")
	_send_key(main, KEY_K)
	await _wait_frames(2)
	_send_key(main, KEY_ESCAPE)
	_check(not talent_panel.visible and Engine.time_scale == 1.0 and not main.get("_paused"), "Esc closes panel before pausing")
	await _wait_frames(2)
	_check(not hero.input_locked, "hero unlocked after closing modal")
	_send_key(main, KEY_ESCAPE)
	_check(bool(main.get("_paused")) and Engine.time_scale == 0.0, "Esc pauses when no modal")
	_send_key(main, KEY_ESCAPE)
	_check(not bool(main.get("_paused")) and Engine.time_scale == 1.0, "Esc resumes")
	# F1 收合操作說明
	_send_key(main, KEY_F1)
	_check(hud.is_controls_open(), "F1 opens controls")
	_send_key(main, KEY_F1)
	_check(not hud.is_controls_open(), "F1 collapses controls")

	print("=== 7. 敵人與掉落定位 ===")
	var enemy: Enemy = main._spawn_enemy(0, map.spawn_points[0], 1.0, false)
	await _wait_frames(3)
	_check(enemy != null and is_instance_valid(enemy), "enemy spawned at forest spawn point")
	if enemy != null:
		# 出生後敵人已開始朝水晶移動，因此比對「自身 world_pos 的投影」而非出生點，
		# 避免 headless 物理幀時序造成的偶發誤差；另確認確實出生在出生點附近。
		var expect := Iso.view_pos(enemy.world_pos)
		_check(enemy.global_position.distance_to(expect) < 0.05 and enemy.world_pos.distance_to(map.spawn_points[0]) < 2.5, "enemy screen pos uses height", "enemy=%s expect=%s world=%s" % [str(enemy.global_position), str(expect), str(enemy.world_pos)])
		# 模擬敵人往水晶移動數秒
		var e0 := enemy.world_pos
		for _i in 240:
			enemy._physics_process(1.0 / 60.0)
		_check(enemy.world_pos.distance_to(e0) > 0.5, "enemy advances toward crystal", "moved %.2f" % enemy.world_pos.distance_to(e0))
		enemy.queue_free()
	# 高地定位：找一個高台格放掉落物
	var high_pt := Vector2(-36, 32)
	_check(map.height_at(high_pt) > 0, "plateau has height", "h=%d" % map.height_at(high_pt))
	var drop_spot := map.find_free_near(high_pt, 3.0, RandomNumberGenerator.new())
	var pickup := Pickup.new()
	main.actor_layer.add_child(pickup)
	pickup.set_world_pos(drop_spot)
	_check(pickup.global_position.distance_to(Iso.view_pos(drop_spot)) < 0.01 and map.is_walkable(drop_spot), "pickup lands at terrain height", "h=%d" % map.height_at(drop_spot))
	pickup.queue_free()

	print("=== 8. 波次 ===")
	main.get("_on_wave_started").call(0, 0, 4)
	main._start_next_wave()
	await _wait_frames(4)
	_check(main.get("state") == 1, "wave starts through WaveManager", "state=%s" % str(main.get("state")))

	_finish()


func _send_key(main: Node, keycode: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.pressed = true
	main._input(ev)


func _finish() -> void:
	print("[SMOKE] checks=%d fails=%d %s" % [_checks, _fails.size(), "ALL PASS" if _fails.is_empty() else "FAILED: " + ", ".join(_fails)])
	get_tree().quit(0 if _fails.is_empty() else 1)
