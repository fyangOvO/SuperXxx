extends Node3D
## 遊戲總控：場景搭建、狀態機、附屬箭塔、波次串接與鏡頭模式。

const ARENA_HALF := 24.0
const TOWER_RING_RADIUS := 6.5

enum State { PREP, WAVE, END }

var state := State.PREP
var crystal: Crystal
var hero: Hero
var cam_rig: CameraRig
var hud: Hud
var waves: WaveManager
var towers: Array[ArrowTower] = []
var barracks: Array[Barracks] = []
var loadout: LoadoutPanel
var inventory: InventoryPanel
var cards: CardPanel
var event_panel: EventPanel
var tree_panel: CrystalPanel
var summary: RunSummaryPanel
var first_wave_started := false
var _paused := false
var _run_gain := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	Balance.reset_run()
	_build_environment()
	_build_arena()
	_build_actors()
	_wire()
	_refresh_hud()
	inventory = InventoryPanel.new()
	add_child(inventory)
	inventory.setup(hero)
	cards = CardPanel.new()
	add_child(cards)
	cards.picked.connect(_on_card_picked)
	event_panel = EventPanel.new()
	add_child(event_panel)
	event_panel.chosen.connect(_on_event_chosen)
	tree_panel = CrystalPanel.new()
	add_child(tree_panel)
	tree_panel.setup(hero)
	summary = RunSummaryPanel.new()
	add_child(summary)
	summary.continue_requested.connect(_on_summary_continue)
	inventory.reset_reforges()
	if Meta.has_feature("second_weapon"):
		hero.bag.append(Equipment.roll("weapon", Meta.grade_cap(), _rng, Meta.affix_scale()))
	hud.set_hint("第 1 局開局　·　空白鍵開波　·　I 背包　·　K 軍械庫　·　共 4 局 48 波")


func _process(delta: float) -> void:
	if state == State.PREP:
		_sync_barracks()
	_refresh_hud()
	if loadout != null:
		loadout.visible = state == State.PREP and not first_wave_started
	if crystal.is_broken and hero.alive:
		if hero.global_position.distance_to(crystal.global_position) < Crystal.REPAIR_RADIUS:
			crystal.repair_tick(delta)
			hud.show_alert(
				"水晶碎裂",
				"修復中 %d%%　·　剩餘 %.1f 秒" % [int(crystal.repair_progress * 100.0), crystal.collapse_left]
			)
		else:
			hud.show_alert("水晶碎裂", "站進金色圓圈修復　·　剩餘 %.1f 秒" % crystal.collapse_left)


func _refresh_hud() -> void:
	if crystal == null:
		return
	var down := 0
	for tower in towers:
		if tower.disabled:
			down += 1
	hud.set_crystal(crystal.hp, crystal.max_hp, crystal.is_broken)
	hud.set_wave("%s　%s" % [waves.run_name(), waves.act_name()], maxi(waves.current_wave + 1, 1), waves.total_waves(), towers.size(), down)
	hud.set_hero(hero.hp, hero.max_hp, hero.level, hero.xp / hero.xp_need, hero.alive, hero.respawn_left)
	var troop_count := 0
	var troop_capacity := 0
	for barrack in barracks:
		troop_count += barrack.alive_count()
		troop_capacity += barrack.troop_capacity
	hud.set_troops(troop_count, troop_capacity)


# --- 場景搭建 -------------------------------------------------------------

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0b1220")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#243449")
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.fog_enabled = true
	env.fog_light_color = Color("#1a2740")
	env.fog_density = 0.012
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_color = Color("#ffe6c4")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


func _build_arena() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(ARENA_HALF * 2.0, ARENA_HALF * 2.0)
	plane.subdivide_width = 8
	plane.subdivide_depth = 8
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_texture = Art.GRASS
	ground_mat.albedo_color = Color(0.62, 0.72, 0.6)
	ground_mat.uv1_scale = Vector3(24, 24, 1)
	ground_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	ground_mat.roughness = 1.0
	ground.material_override = ground_mat
	add_child(ground)

	# 水晶基座
	var platform := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 4.6
	cyl.bottom_radius = 5.2
	cyl.height = 0.5
	cyl.radial_segments = 12
	platform.mesh = cyl
	platform.position.y = 0.25
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#5a6273")
	stone.roughness = 0.9
	platform.material_override = stone
	add_child(platform)

	# 邊界矮牆
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color("#2b3140")
	wall_mat.roughness = 1.0
	for i in 4:
		var wall := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(ARENA_HALF * 2.0 + 1.0, 1.4, 1.2) if i < 2 else Vector3(1.2, 1.4, ARENA_HALF * 2.0 + 1.0)
		wall.mesh = box
		wall.material_override = wall_mat
		var sign_x := 0.0 if i < 2 else (1.0 if i == 2 else -1.0)
		var sign_z := (1.0 if i == 0 else -1.0) if i < 2 else 0.0
		wall.position = Vector3(sign_x * (ARENA_HALF + 0.6), 0.7, sign_z * (ARENA_HALF + 0.6))
		add_child(wall)

	# 散落石柱，做出 HD-2D 的層次感
	var pillar_mat := StandardMaterial3D.new()
	pillar_mat.albedo_color = Color("#4a5261")
	pillar_mat.roughness = 0.95
	var spots := [
		Vector3(-13, 0, -11), Vector3(14, 0, -9), Vector3(-15, 0, 10),
		Vector3(11, 0, 13), Vector3(-8, 0, -16), Vector3(17, 0, 4),
	]
	for spot in spots:
		var pillar := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.6
		pm.bottom_radius = 0.8
		pm.height = 3.0
		pm.radial_segments = 6
		pillar.mesh = pm
		pillar.material_override = pillar_mat
		pillar.position = spot + Vector3(0, 1.5, 0)
		pillar.rotation_degrees.y = (spot.x + spot.z) * 7.0
		add_child(pillar)


func _build_actors() -> void:
	crystal = Crystal.new()
	add_child(crystal)

	hero = Hero.new()
	add_child(hero)
	hero.global_position = Vector3(0, 0, 6)
	hero.arena_half = ARENA_HALF

	cam_rig = CameraRig.new()
	add_child(cam_rig)
	cam_rig.target = hero
	cam_rig.set_overview(true, true)
	hero.camera = cam_rig.camera

	hud = Hud.new()
	add_child(hud)

	waves = WaveManager.new()
	waves.arena_half = ARENA_HALF
	waves.campaign_path = ThemeCatalog.selected_campaign_path()
	add_child(waves)

	_spawn_towers()


func _spawn_towers() -> void:
	## 附屬箭塔：依局外塔座上限自動環繞水晶生成，不佔任何放置格。
	var count := maxi(int(Balance.value("tower_limit")), 1)
	for i in count:
		var angle := TAU * float(i) / float(count)
		var tower := ArrowTower.new()
		add_child(tower)
		tower.global_position = Vector3(cos(angle), 0.0, sin(angle)) * TOWER_RING_RADIUS
		tower.destroyed.connect(_on_tower_destroyed)
		tower.revived.connect(_on_tower_revived)
		towers.append(tower)

	loadout = LoadoutPanel.new()
	add_child(loadout)
	loadout.setup(towers)


func _sync_barracks() -> void:
	## 兵營只在局外解鎖後出現；容量與補員時間由水晶樹升級即時更新。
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
	var respawn := 8.0
	if Meta.has_feature("barrack_respawn_1"):
		respawn = 5.0
	if Meta.has_feature("barrack_respawn_2"):
		respawn = 3.0
	for barrack in barracks:
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
	while barracks.size() < desired:
		var index := barracks.size()
		var angle := TAU * float(index) / float(maxi(desired, 1)) - PI * 0.5
		var barrack := Barracks.new()
		barrack.set_index(index)
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
		barrack.position = Vector3(cos(angle), 0.0, sin(angle)) * 9.5
		add_child(barrack)
		barracks.append(barrack)


func _wire() -> void:
	crystal.broken.connect(_on_crystal_broken)
	crystal.repaired.connect(_on_crystal_repaired)
	crystal.collapse_failed.connect(_on_collapse_failed)
	waves.spawn_requested.connect(_on_spawn_requested)
	waves.wave_started.connect(_on_wave_started)
	waves.wave_cleared.connect(_on_wave_cleared)
	waves.all_cleared.connect(_on_all_cleared)
	waves.ambush_requested.connect(_on_ambush_requested)


# --- 輸入 -----------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and state != State.END:
			_paused = not _paused
			Engine.time_scale = 0.0 if _paused else 1.0
			hud.set_paused(_paused)
			return
		if _paused:
			return
		match event.keycode:
			KEY_SPACE:
				if summary.is_showing():
					_on_summary_continue()
				else:
					_start_next_wave()
			KEY_R:
				if state == State.END:
					get_tree().reload_current_scene()
			KEY_I:
				inventory.toggle()
			KEY_K:
				tree_panel.toggle()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
				if cards.visible or event_panel.visible:
					return
				var index: int = event.keycode - KEY_1
				hero.element = Elements.LIST[index]
				hud.set_element(hero.element)
				hud.set_hint("元素切換：%s（%s）" % [hero.element, Elements.STATUS.get(hero.element, "")])


func _start_next_wave() -> void:
	if state != State.PREP:
		return
	if cards.visible or event_panel.visible or summary.is_showing():
		return
	if waves.start_next_wave():
		first_wave_started = true
		state = State.WAVE


# --- 事件 -----------------------------------------------------------------

func _on_spawn_requested(kind: int, position: Vector3, hp_mult: float) -> void:
	_spawn_enemy(kind, position, hp_mult, true)


func _spawn_enemy(kind: int, position: Vector3, hp_mult: float, counted: bool) -> Enemy:
	var enemy := Enemy.new()
	add_child(enemy)
	enemy.global_position = position
	enemy.counted = counted
	enemy.setup(kind, hp_mult)
	enemy.died.connect(_on_enemy_died)
	enemy.summon_requested.connect(_on_summon_requested)
	return enemy


func _on_summon_requested(kind: int, position: Vector3, hp_mult: float) -> void:
	_spawn_enemy(kind, position, hp_mult, false)


func _on_enemy_died(enemy: Enemy) -> void:
	hero.add_xp(enemy.xp_reward)
	if enemy.counted:
		waves.on_enemy_died()


func _on_tower_destroyed(tower: ArrowTower) -> void:
	Sfx.play("tower_down", -6.0)
	hud.set_hint("一座附屬箭塔癱瘓　·　%.0f 秒後自動修復" % tower.disable_left)


func _on_tower_revived(_tower: ArrowTower) -> void:
	Sfx.play("repair_done", -8.0)
	hud.set_hint("附屬箭塔已修復　·　繼續守")


func _on_wave_started(index: int, _act: int, _total: int) -> void:
	cam_rig.set_overview(false)
	Music.set_battle(true)
	Sfx.play("wave_start", -10.0)
	hud.set_hint("%s · 第 %d 波來襲　·　守住水晶" % [waves.run_name(), index + 1])


func _on_wave_cleared(_index: int, _act: int) -> void:
	Music.set_battle(false)
	hero.add_xp(15.0)
	state = State.PREP
	cam_rig.set_overview(true)
	if not waves.has_next():
		return
	inventory.reset_reforges()
	_drop_equipment()
	cards.show_cards(Cards.draw(3, _rng, waves.current_wave), waves.current_wave + 1)


func _on_card_picked(card: Dictionary) -> void:
	cards.visible = false
	for effect in card["effects"]:
		var key: String = effect["key"]
		Balance.run_bonus[key] = float(Balance.run_bonus.get(key, 0.0)) + float(effect["value"])
	hero.refresh_stats()
	if waves.current_wave > 0 and _rng.randf() < 0.55:
		event_panel.show_event(Events.draw(_rng))
		return
	hud.set_hint("獲得卡片：%s　·　空白鍵開始下一波" % card["name"])


func _on_event_chosen(option: Dictionary) -> void:
	event_panel.visible = false
	_apply_effects(option["effects"])
	hero.refresh_stats()
	hud.set_hint("事件：%s　·　空白鍵開始下一波" % option["label"])


func _apply_effects(effects: Array) -> void:
	for effect in effects:
		match String(effect["type"]):
			"bonus":
				var key: String = effect["key"]
				Balance.run_bonus[key] = float(Balance.run_bonus.get(key, 0.0)) + float(effect["value"])
			"crystal_pct":
				var delta: float = crystal.max_hp * float(effect["value"])
				if delta >= 0.0:
					crystal.hp = minf(crystal.max_hp, crystal.hp + delta)
				else:
					crystal.take_damage(-delta)
			"heal_full":
				hero.hp = hero.max_hp
			"gear":
				hero.pick_up(Equipment.roll(_random_slot(), mini(int(effect["grade"]), Meta.grade_cap()), _rng, Meta.affix_scale()))
			"gamble_gear":
				if _rng.randf() < 0.5:
					hero.pick_up(Equipment.roll(_random_slot(), Meta.grade_cap(), _rng, Meta.affix_scale()))
				else:
					crystal.take_damage(crystal.max_hp * 0.20)
	_refresh_hud()


func _random_slot() -> String:
	var slots: Array = Meta.gear_slots()
	return slots[_rng.randi_range(0, slots.size() - 1)]


func _drop_equipment() -> void:
	## 每波結束掉一件裝備：品級隨波次提升，並且不能超過軍械庫上限。
	var grade := mini(waves.current_wave / 3, Meta.grade_cap())
	var item := Equipment.roll(_random_slot(), grade, _rng, Meta.affix_scale())
	var pickup := Pickup.new()
	add_child(pickup)
	var angle := _rng.randf_range(0.0, TAU)
	var spot := hero.global_position + Vector3(cos(angle), 0, sin(angle)) * 3.0
	var limit := ARENA_HALF - 1.5
	pickup.global_position = Vector3(clampf(spot.x, -limit, limit), 0, clampf(spot.z, -limit, limit))
	pickup.setup(item)
	hud.set_hint("掉落：%s　·　靠近撿起　·　空白鍵開始下一波" % item["name"])


func _on_ambush_requested() -> void:
	## 主題資料指定的首領突襲，不計入波次進度。
	_spawn_enemy(waves.boss_ambush_kind(), waves.edge_position(), waves.run_hp_multiplier(), false)
	Sfx.play("wave_start", -8.0)
	hud.set_hint("%s突襲！　·　擊倒牠再繼續" % waves.boss_ambush_label())


func _on_all_cleared() -> void:
	## 一局打完：先結算這一局的精華，再決定開下一局或收尾。
	var finished_name := waves.run_name()
	var flawless := crystal.hp >= crystal.max_hp - 0.5
	var parts := Meta.run_gain(waves.total_waves(), true, flawless)
	var gain := Meta.finish_run(waves.total_waves(), true, flawless)
	if not waves.next_run():
		_end_game("%s戰役 · 全數通關" % waves.campaign_display_name(), true, gain)
		return
	_run_gain = gain
	Music.set_battle(false)
	cam_rig.set_overview(true)
	summary.show_summary(finished_name, parts, gain)


func _on_summary_continue() -> void:
	## 玩家看完結算，才真正重置並進入下一局。
	summary.close()
	_begin_run(_run_gain)


func _begin_run(gain: int) -> void:
	## 局與局之間完全不繼承：塔、卡片、等級、水晶狀態全部重置。
	state = State.PREP
	_paused = false
	Engine.time_scale = 1.0
	hud.set_paused(false)
	first_wave_started = false
	Balance.reset_run()
	Balance.apply_equipment(hero.loadout)
	hero.level = 1
	hero.xp = 0.0
	hero.xp_need = 100.0
	hero.alive = true
	hero.global_position = Vector3(0, 0, 6)
	hero.refresh_stats()
	hero.hp = hero.max_hp
	crystal.reset()
	for tower in towers:
		tower.reset()
	for barrack in barracks:
		barrack.reset()
	loadout.setup(towers)
	cards.visible = false
	event_panel.visible = false
	inventory.reset_reforges()
	hud.hide_alert()
	cam_rig.set_overview(true)
	hud.set_hint("%s 開始（精華 +%d）　·　重新配置箭塔後按空白鍵開波" % [waves.run_name(), gain])


func _on_crystal_broken() -> void:
	hud.set_hint("水晶碎裂！快站進金色圓圈修復")


func _on_crystal_repaired() -> void:
	hud.hide_alert()
	hud.set_hint("水晶已修復　·　繼續守")


func _on_collapse_failed() -> void:
	_end_game("水晶崩解 · 失敗", false)


func _end_game(title: String, won: bool, gain: int = -1) -> void:
	state = State.END
	_paused = false
	Engine.time_scale = 1.0
	hud.set_paused(false)
	Music.set_battle(false)
	Sfx.play("victory" if won else "defeat", -3.0)
	hud.hide_alert()
	if gain < 0:
		gain = Meta.finish_run(maxi(waves.current_wave, 0), won, false)
	hud.show_end(title, "%s　·　水晶精華 +%d　·　按 R 重新開始" % [waves.run_name(), gain])
	get_tree().call_group("enemies", "set_physics_process", false)
	hero.set_physics_process(false)
