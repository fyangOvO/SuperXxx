extends Node2D
## 遊戲總控：場景搭建、狀態機、附屬箭塔、波次串接與鏡頭模式。
## 路線 B：2D 等角 TileMapLayer 地形 + y-sort 單位層，戰鬥邏輯與數值完全不變。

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
var theme_select: ThemeSelectPanel
var first_wave_started := false
var _paused := false
var _run_gain := 0
var _rng := RandomNumberGenerator.new()

var ground_layer: TileMapLayer
var actor_layer: Node2D
var fx_layer: Node2D


func _ready() -> void:
	Balance.reset_run()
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
	theme_select = ThemeSelectPanel.new()
	add_child(theme_select)
	theme_select.theme_chosen.connect(_on_theme_chosen)
	inventory.reset_reforges()
	if Meta.has_feature("second_weapon"):
		hero.bag.append(Equipment.roll("weapon", Meta.grade_cap(), _rng, Meta.affix_scale()))
	hud.set_hint("第 1 局開局　·　空白鍵開波　·　I 背包　·　K 軍械庫　·　共 4 局 48 波")
	# 多主題時先彈選擇面板；單主題（當前森林）直接進戰役
	theme_select.show_if_multiple()


func _process(delta: float) -> void:
	if state == State.PREP:
		_sync_barracks()
	_refresh_hud()
	if loadout != null:
		loadout.visible = state == State.PREP and not first_wave_started
	if crystal.is_broken and hero.alive:
		if hero.world_pos.distance_to(crystal.world_pos) < Crystal.REPAIR_RADIUS:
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

func _build_arena() -> void:
	## 分層：地面 TileMapLayer（不 y-sort）/ 單位層（y-sort）/ 特效層。
	ground_layer = TileMapLayer.new()
	ground_layer.name = "GroundLayer"
	ground_layer.tile_set = IsoTerrain.build_tile_set()
	ground_layer.z_index = -10
	add_child(ground_layer)
	IsoTerrain.fill_arena(ground_layer, int(ARENA_HALF))

	actor_layer = Node2D.new()
	actor_layer.name = "ActorLayer"
	actor_layer.y_sort_enabled = true
	add_child(actor_layer)

	fx_layer = Node2D.new()
	fx_layer.name = "FxLayer"
	fx_layer.y_sort_enabled = true
	fx_layer.z_index = 50
	add_child(fx_layer)

	## 焦點層（符文圈 / 出生口）進地面之上、單位之下
	var focus := Node2D.new()
	focus.name = "FocusLayer"
	focus.z_index = -5
	add_child(focus)
	IsoTerrain.build_focus(focus)
	var decor := IsoTerrain.scatter_decor(focus, int(ARENA_HALF))
	print("[MAIN] iso arena built: tiles=%d decor=%d" % [ground_layer.get_used_cells().size(), decor])


func _place_static_units() -> void:
	## 靜態單位（水晶/塔/兵營）進 y-sort 層，腳底原點對齊 world 投影。
	var crystal_node := Crystal.new()
	actor_layer.add_child(crystal_node)
	crystal_node.set_world_pos(Vector2.ZERO)
	crystal = crystal_node


func _build_actors() -> void:
	_place_static_units()

	hero = Hero.new()
	actor_layer.add_child(hero)
	hero.set_world_pos(Vector2(0, 6))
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
	var count := maxi(int(Balance.value("tower_limit")), 1)
	for i in count:
		var angle := TAU * float(i) / float(count)
		var tower := ArrowTower.new()
		actor_layer.add_child(tower)
		tower.set_world_pos(Vector2(cos(angle), sin(angle)) * TOWER_RING_RADIUS)
		tower.destroyed.connect(_on_tower_destroyed)
		tower.revived.connect(_on_tower_revived)
		towers.append(tower)

	loadout = LoadoutPanel.new()
	add_child(loadout)
	loadout.setup(towers)


func _sync_barracks() -> void:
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
		barrack.set_world_pos(Vector2(cos(angle), sin(angle)) * 9.5)
		actor_layer.add_child(barrack)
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
	if theme_select != null and theme_select.is_showing():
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

func _on_spawn_requested(kind: int, position: Vector2, hp_mult: float) -> void:
	_spawn_enemy(kind, position, hp_mult, true)


func _spawn_enemy(kind: int, position: Vector2, hp_mult: float, counted: bool) -> Enemy:
	var enemy := Enemy.new()
	actor_layer.add_child(enemy)
	enemy.set_world_pos(position)
	enemy.counted = counted
	enemy.setup(kind, hp_mult)
	enemy.died.connect(_on_enemy_died)
	enemy.summon_requested.connect(_on_summon_requested)
	return enemy


func _on_summon_requested(kind: int, position: Vector2, hp_mult: float) -> void:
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
	var grade := mini(waves.current_wave / 3, Meta.grade_cap())
	var item := Equipment.roll(_random_slot(), grade, _rng, Meta.affix_scale())
	var pickup := Pickup.new()
	actor_layer.add_child(pickup)
	var angle := _rng.randf_range(0.0, TAU)
	var spot := hero.world_pos + Vector2(cos(angle), sin(angle)) * 3.0
	var limit := ARENA_HALF - 1.5
	pickup.set_world_pos(Vector2(clampf(spot.x, -limit, limit), clampf(spot.y, -limit, limit)))
	pickup.setup(item)
	hud.set_hint("掉落：%s　·　靠近撿起　·　空白鍵開始下一波" % item["name"])


func _on_ambush_requested() -> void:
	_spawn_enemy(waves.boss_ambush_kind(), waves.edge_position(), waves.run_hp_multiplier(), false)
	Sfx.play("wave_start", -8.0)
	hud.set_hint("%s突襲！　·　擊倒牠再繼續" % waves.boss_ambush_label())


func _on_all_cleared() -> void:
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
	summary.close()
	_begin_run(_run_gain)


func _begin_run(gain: int) -> void:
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
	hero.set_world_pos(Vector2(0, 6))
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


func _on_theme_chosen(theme_id: String) -> void:
	## 主題選擇：切換 campaign 並重置戰役。波次未開始時才允許切換。
	if first_wave_started:
		return
	if not ThemeCatalog.select_theme(theme_id):
		return
	var path := ThemeCatalog.campaign_path_for(theme_id)
	if not waves.reload_campaign(path):
		hud.set_hint("主題載入失敗：%s" % ThemeCatalog.theme_display_name(theme_id))
		return
	Balance.reset_run()
	hud.set_hint("%s 開始（%s）　·　空白鍵開波　·　I 背包　·　K 軍械庫" % [
		ThemeCatalog.theme_display_name(theme_id), waves.campaign_display_name()])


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
