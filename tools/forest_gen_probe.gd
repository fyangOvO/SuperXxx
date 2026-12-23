extends SceneTree
## 森林地圖純生成檢查：不開視窗，逐一驗證多個 seed。
## 用法：godot --headless --path . --script tools/forest_gen_probe.gd

func _init() -> void:
	var seeds := [20261223, 1, 7, 42, 999, 123456]
	var failed := 0
	for s in seeds:
		var t0 := Time.get_ticks_msec()
		var m := ForestMap.new(s)
		var ms := Time.get_ticks_msec() - t0
		var v: Dictionary = m.validation
		var ok := bool(v.get("ok", false))
		print("[MAP] seed=%d ok=%s fallback=%s ms=%d cells=%s walk=%s water=%s road=%s ramps=%s bridges=%s high=%s buildings=%s spawns=%s issues=%s" % [
			s, str(ok), str(v.get("fallback_used", false)), ms,
			str(v.get("cells", 0)), str(v.get("walkable", 0)), str(v.get("water", 0)), str(v.get("road", 0)),
			str(v.get("ramps", 0)), str(v.get("bridges", 0)), str(v.get("high_ground", 0)),
			str(v.get("building_count", 0)), str(m.spawn_points.size()), str(v.get("issues", v.get("attempt_issues", [])))])
		if not ok or bool(v.get("fallback_used", false)):
			failed += 1
		var bad_spawn := 0
		for p in m.spawn_points:
			if not m.is_reachable(p):
				bad_spawn += 1
		print("       spawn_reachable=%d/%d tower_ok=%s barracks_ok=%s start=%s crystal_dist=%d" % [
			m.spawn_points.size() - bad_spawn, m.spawn_points.size(), str(v.get("tower_slots_ok", true)),
			str(v.get("barracks_slots_ok", true)), str(m.start_pos), m.cell_dist_at(Vector2.ZERO)])
		if s == seeds[0]:
			# 列出被拒絕的建築配置
			var types: Dictionary = m._buildings_config.get("types", {})
			var placed_ids := {}
			for b in m.buildings:
				placed_ids[String(b["id"])] = true
			for entry in m._buildings_config.get("placements", []):
				if not placed_ids.has(String(entry.get("id", ""))):
					print("       [REJECTED] %s %s @ %s" % [String(entry.get("id", "")), String(entry.get("type", "")), str(entry.get("pos", []))])
	quit(1 if failed > 0 else 0)
