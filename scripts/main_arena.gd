extends RefCounted
## 場景搭建：地形、y-sort 圖層、靜態單位、英雄／鏡頭／HUD／波次、箭塔與兵營配置。
## 由 main.gd 持有並呼叫；節點仍掛在 main 底下，欄位仍宣告在 main（探針直接以 main.get(...) 讀取）。

const ARENA_HALF := 24.0
const TOWER_RING_RADIUS := 6.5

var host


func build_arena(p_host) -> void:
	host = p_host
	## 分層：地面（森林分區 TileMapLayer 或舊平面層）/ 單位層（y-sort）/ 特效層。
	var cfg := ForestMap.load_config()
	host.forest_active = ThemeCatalog.selected_theme_id == "modern_forest" and not cfg.is_empty()
	if host.forest_active:
		_build_forest_arena(cfg)
	else:
		_build_flat_arena()

	host.actor_layer = Node2D.new()
	host.actor_layer.name = "ActorLayer"
	host.actor_layer.y_sort_enabled = true
	host.add_child(host.actor_layer)

	host.fx_layer = Node2D.new()
	host.fx_layer.name = "FxLayer"
	host.fx_layer.y_sort_enabled = true
	host.fx_layer.z_index = 50
	host.add_child(host.fx_layer)

	if host.forest_active:
		host.battlefield = ForestBattlefield.new()
		host.battlefield.name = "ForestBattlefield"
		host.add_child(host.battlefield)
		host.battlefield.build(host.forest_map, host.actor_layer)
		host.battlefield.building_destroyed.connect(host._on_building_destroyed)
	else:
		_build_flat_decor()


func _build_forest_arena(cfg: Dictionary) -> void:
	## 固定 seed 可重現；可用 `-- --forest-seed=123` 覆寫做多 seed 測試。
	var seed_override := _cmdline_seed()
	host.forest_map = ForestMap.new(seed_override, cfg)
	ForestTerrain.set_map(host.forest_map)
	print("[MAIN] forest map seed=%d radius=%d validation=%s" % [
		host.forest_map.seed_value, host.forest_map.radius, str(host.forest_map.validation)])


func _build_flat_arena() -> void:
	ForestTerrain.clear()
	host.forest_map = null
	host.battlefield = null
	host.ground_layer = TileMapLayer.new()
	host.ground_layer.name = "GroundLayer"
	host.ground_layer.tile_set = IsoTerrain.build_tile_set()
	host.ground_layer.z_index = -10
	host.add_child(host.ground_layer)
	IsoTerrain.fill_arena(host.ground_layer, int(ARENA_HALF))


func _build_flat_decor() -> void:
	## 舊平面場地的焦點層與氛圍層（僅非森林主題）
	var focus := Node2D.new()
	focus.name = "FocusLayer"
	focus.z_index = -5
	host.add_child(focus)
	IsoTerrain.build_focus(focus)
	var decor := IsoTerrain.scatter_decor(focus, int(ARENA_HALF))
	host.scene_ambient = SceneAmbient.new()
	host.scene_ambient.name = "SceneAmbient"
	host.add_child(host.scene_ambient)
	var amb_count: int = host.scene_ambient.build(ThemeCombat.current_theme_id)
	print("[MAIN] flat arena built: tiles=%d decor=%d ambient=%d" % [host.ground_layer.get_used_cells().size() if host.ground_layer != null else 0, decor, amb_count])


func _cmdline_seed() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--forest-seed="):
			return int(arg.get_slice("=", 1))
	return -1


func overview_focus() -> Vector2:
	## 建造總覽聚焦水晶與防線中段，不縮到看完整座森林。
	var center := Iso.view_pos(host.crystal.world_pos if host.crystal != null else Vector2.ZERO)
	if host.forest_active and host.forest_map != null:
		var mid := Vector2.ZERO.lerp(host.forest_map.start_pos, 0.45)
		return center.lerp(Iso.view_pos(mid), 0.6)
	return center


func _forest_screen_bounds() -> Rect2:
	var r := float(host.forest_map.radius)
	var max_h := 0
	for h in host.forest_map.height:
		if int(h) > max_h:
			max_h = int(h)
	var x_max := r * 2.0 * Iso.HALF_W + 160.0
	var y_top: float = -(r * 2.0 * Iso.HALF_H) - float(max_h) * float(host.forest_map.elevation_px) - 260.0
	var y_bottom := (r * 2.0 * Iso.HALF_H) + 120.0
	return Rect2(Vector2(-x_max, y_top), Vector2(x_max * 2.0, y_bottom - y_top))


func _place_static_units() -> void:
	## 靜態單位（水晶/塔/兵營）進 y-sort 層，腳底原點對齊 world 投影。
	var crystal_node := Crystal.new()
	host.actor_layer.add_child(crystal_node)
	var crystal_pos := Vector2.ZERO
	if host.forest_active and host.forest_map != null:
		crystal_pos = host.forest_map.world_of(host.forest_map.crystal_cell.x, host.forest_map.crystal_cell.y)
	crystal_node.set_world_pos(crystal_pos)
	host.crystal = crystal_node


func build_actors(p_host = null) -> void:
	if p_host != null:
		host = p_host
	_place_static_units()

	host.hero = Hero.new()
	host.actor_layer.add_child(host.hero)
	host.hero.set_world_pos(hero_start_pos())
	host.hero.arena_half = ARENA_HALF

	host.cam_rig = CameraRig.new()
	host.add_child(host.cam_rig)
	host.cam_rig.target = host.hero
	if host.forest_active and host.forest_map != null:
		host.cam_rig.configure(host.forest_map.config.get("camera", {}), overview_focus())
		var bounds := _forest_screen_bounds()
		host.cam_rig.set_world_bounds(bounds.position, bounds.end)
	host.cam_rig.set_overview(false, true)
	host.hero.camera = host.cam_rig.camera

	host.hud = Hud.new()
	host.add_child(host.hud)

	ThemeCombat.set_current(ThemeCatalog.selected_theme_id)
	host.waves = WaveManager.new()
	if host.forest_active and host.forest_map != null:
		host.waves.arena_half = float(host.forest_map.radius)
		for p in host.forest_map.spawn_points:
			host.waves.spawn_points.append(p)
	else:
		host.waves.arena_half = ARENA_HALF
	host.waves.campaign_path = ThemeCatalog.selected_campaign_path()
	host.add_child(host.waves)

	_spawn_towers()


func hero_start_pos() -> Vector2:
	if host.forest_active and host.forest_map != null:
		return host.forest_map.start_pos
	return Vector2(0, 6)


func _tower_slot_positions(count: int) -> Array[Vector2]:
	var slots: Array[Vector2] = []
	if host.forest_active and host.forest_map != null and not host.forest_map.tower_slots.is_empty():
		var ring: Array = host.forest_map.tower_slots
		for i in count:
			slots.append(ring[i % ring.size()])
		return slots
	for i in count:
		var angle := TAU * float(i) / float(count)
		slots.append(Vector2(cos(angle), sin(angle)) * TOWER_RING_RADIUS)
	return slots


func _barracks_slot_positions(count: int) -> Array[Vector2]:
	var slots: Array[Vector2] = []
	if host.forest_active and host.forest_map != null and not host.forest_map.barracks_slots.is_empty():
		var ring: Array = host.forest_map.barracks_slots
		for i in count:
			slots.append(ring[i % ring.size()])
		return slots
	for i in count:
		var angle := TAU * float(i) / float(maxi(count, 1)) - PI * 0.5
		slots.append(Vector2(cos(angle), sin(angle)) * 9.5)
	return slots


func _spawn_towers() -> void:
	var count := maxi(int(Balance.value("tower_limit")), 1)
	var slots := _tower_slot_positions(count)
	for i in count:
		var tower := ArrowTower.new()
		host.actor_layer.add_child(tower)
		tower.set_world_pos(slots[i])
		tower.destroyed.connect(host._on_tower_destroyed)
		tower.revived.connect(host._on_tower_revived)
		host.towers.append(tower)

	host.loadout = LoadoutPanel.new()
	host.add_child(host.loadout)
	host.loadout.setup(host.towers)


func sync_barracks() -> void:
	var desired := 0
	if Meta.has_feature("barrack_1"):
		desired = 1
	if Meta.has_feature("barrack_2"):
		desired = 2
	var capacity := 1
	if Meta.has_feature("barrack_troops_1"):
		capacity = 2
	if Meta.has_feature("barrack_troops_2"):
		capacity = 3
	## 增量：兵力擴編 +1/級、補員加速 -0.4s/級
	capacity += int(roundf(Meta.bonus_flat("barrack_troops")))
	var respawn := 8.0
	if Meta.has_feature("barrack_respawn_1"):
		respawn = 5.0
	if Meta.has_feature("barrack_respawn_2"):
		respawn = 3.0
	respawn = maxf(1.0, respawn + Meta.bonus_flat("barrack_respawn"))
	for barrack in host.barracks:
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
	var barracks_slots := _barracks_slot_positions(maxi(desired, 1))
	while host.barracks.size() < desired:
		var index: int = host.barracks.size()
		var barrack := Barracks.new()
		barrack.set_index(index)
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
		barrack.set_world_pos(barracks_slots[index % barracks_slots.size()])
		host.actor_layer.add_child(barrack)
		host.barracks.append(barrack)
