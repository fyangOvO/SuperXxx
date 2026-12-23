extends Node2D
## 遊戲總控：場景搭建、狀態機、附屬箭塔、波次串接與鏡頭模式。
## 路線 B：2D 等角 TileMapLayer 地形 + y-sort 單位層，戰鬥邏輯與數值完全不變。

const ARENA_HALF := 24.0
const TOWER_RING_RADIUS := 6.5

enum State { PREP, WAVE, END }

var state := State.PREP
var crystal: Crystal
var hero: Hero
var skill_runtime: SkillRuntime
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
var talent_panel: TalentPanel
var summary: RunSummaryPanel
var theme_select: ThemeSelectPanel
var cinematic: UiCinematic
var story: StoryDialogue
var first_wave_started := false
var _last_intro_act := -1
var _paused := false
var _run_gain := 0
var run_gold := 0
var _rng := RandomNumberGenerator.new()

var ground_layer: TileMapLayer
var actor_layer: Node2D
var fx_layer: Node2D
var scene_ambient: SceneAmbient

## 森林戰場（資料化地圖 + 程序生成）：非森林主題時退回舊平面場地。
var forest_map: ForestMap = null
var battlefield: ForestBattlefield = null
var forest_active := false


func _ready() -> void:
	Balance.reset_run()
	run_gold = _start_gold()
	_build_arena()
	_build_actors()
	_wire()
	skill_runtime = SkillRuntime.new()
	skill_runtime.name = "SkillRuntime"
	add_child(skill_runtime)
	hero.skill_runtime = skill_runtime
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
	talent_panel = TalentPanel.new()
	add_child(talent_panel)
	summary = RunSummaryPanel.new()
	add_child(summary)
	summary.continue_requested.connect(_on_summary_continue)
	theme_select = ThemeSelectPanel.new()
	add_child(theme_select)
	theme_select.theme_chosen.connect(_on_theme_chosen)
	cinematic = UiCinematic.new()
	add_child(cinematic)
	cinematic.continue_requested.connect(_return_to_cover)
	cinematic.restart_requested.connect(func() -> void: get_tree().reload_current_scene())
	story = StoryDialogue.new()
	add_child(story)
	story.action_selected.connect(_on_story_action)
	inventory.reset_reforges()
	if Meta.has_feature("second_weapon"):
		hero.bag.append(Equipment.roll("weapon", Meta.grade_cap(), _rng, Meta.affix_scale()))
	hud.set_hint("第 1 局開局　·　空白鍵開波　·　Q/E 技能　·　I 背包　·　K 水晶星盤　·　H 英雄星盤　·　F1 操作說明　·　共 4 局 48 波")
	if forest_active and forest_map != null and bool(forest_map.validation.get("fallback_used", false)):
		hud.flash_alert("安全地圖", "森林生成驗證未通過，已切換為安全樣板地圖", 4.0)
	# 多主題時先彈選擇面板；單主題（當前森林）直接進戰役
	theme_select.show_if_multiple()


func _process(delta: float) -> void:
	if skill_runtime != null and not _paused:
		skill_runtime.tick(delta)
	if state == State.PREP:
		_sync_barracks()
	_refresh_hud()
	if loadout != null:
		loadout.visible = state == State.PREP and not first_wave_started
	## 模態互斥：側邊面板、卡片、事件、劇情或章節演出開啟時鎖住英雄走位與攻擊
	if hero != null:
		hero.input_locked = _modal_lock_active()
	if crystal.is_broken and hero.alive:
		if hero.world_pos.distance_to(crystal.world_pos) < Crystal.REPAIR_RADIUS:
			crystal.repair_tick(delta)
			hud.show_alert(
				"水晶碎裂",
				"修復中 %d%%　·　剩餘 %.1f 秒" % [int(crystal.repair_progress * 100.0), crystal.collapse_left],
				true
			)
		else:
			hud.show_alert("水晶碎裂", "站進金色圓圈修復　·　剩餘 %.1f 秒" % crystal.collapse_left, true)


func _modal_lock_active() -> bool:
	if _paused:
		return true
	if inventory != null and inventory.is_open():
		return true
	if tree_panel != null and tree_panel.is_open():
		return true
	if talent_panel != null and talent_panel.visible:
		return true
	if cards != null and cards.visible:
		return true
	if event_panel != null and event_panel.visible:
		return true
	if summary != null and summary.is_showing():
		return true
	if story != null and story.is_showing():
		return true
	if cinematic != null and cinematic.is_victory_showing():
		return true
	if theme_select != null and theme_select.is_showing():
		return true
	return false


func _is_side_panel_open() -> bool:
	return (inventory != null and inventory.is_open()) \
		or (tree_panel != null and tree_panel.is_open()) \
		or (talent_panel != null and talent_panel.visible)


## Esc：先收起最上層可關閉面板，沒有面板才切換暫停。
func _close_top_modal() -> bool:
	if inventory != null and inventory.is_open():
		inventory.close()
		return true
	if tree_panel != null and tree_panel.is_open():
		tree_panel.close()
		return true
	if talent_panel != null and talent_panel.visible:
		talent_panel.close()
		return true
	return false


func _refresh_hud() -> void:
	if crystal == null:
		return
	var down := 0
	for tower in towers:
		if tower.disabled:
			down += 1
	hud.set_crystal(crystal.hp, crystal.max_hp, crystal.is_broken, crystal.shield)
	hud.set_wave("%s　%s" % [waves.run_name(), waves.act_name()], maxi(waves.current_wave + 1, 1), waves.total_waves(), towers.size(), down)
	hud.set_hero(hero.hp, hero.max_hp, hero.level, hero.xp / hero.xp_need, hero.alive, hero.respawn_left)
	hud.set_gold(run_gold)
	var troop_count := 0
	var troop_capacity := 0
	for barrack in barracks:
		troop_count += barrack.alive_count()
		troop_capacity += barrack.troop_capacity
	hud.set_troops(troop_count, troop_capacity)
	if skill_runtime != null:
		hud.set_skills(skill_runtime.hud_text(hero) + hero.actives_text())


# --- 場景搭建 -------------------------------------------------------------

func _build_arena() -> void:
	## 分層：地面（森林分區 TileMapLayer 或舊平面層）/ 單位層（y-sort）/ 特效層。
	var cfg := ForestMap.load_config()
	forest_active = ThemeCatalog.selected_theme_id == "modern_forest" and not cfg.is_empty()
	if forest_active:
		_build_forest_arena(cfg)
	else:
		_build_flat_arena()

	actor_layer = Node2D.new()
	actor_layer.name = "ActorLayer"
	actor_layer.y_sort_enabled = true
	add_child(actor_layer)

	fx_layer = Node2D.new()
	fx_layer.name = "FxLayer"
	fx_layer.y_sort_enabled = true
	fx_layer.z_index = 50
	add_child(fx_layer)

	if forest_active:
		battlefield = ForestBattlefield.new()
		battlefield.name = "ForestBattlefield"
		add_child(battlefield)
		battlefield.build(forest_map, actor_layer)
		battlefield.building_destroyed.connect(_on_building_destroyed)
	else:
		_build_flat_decor()


func _build_forest_arena(cfg: Dictionary) -> void:
	## 固定 seed 可重現；可用 `-- --forest-seed=123` 覆寫做多 seed 測試。
	var seed_override := _cmdline_seed()
	forest_map = ForestMap.new(seed_override, cfg)
	ForestTerrain.set_map(forest_map)
	print("[MAIN] forest map seed=%d radius=%d validation=%s" % [
		forest_map.seed_value, forest_map.radius, str(forest_map.validation)])


func _build_flat_arena() -> void:
	ForestTerrain.clear()
	forest_map = null
	battlefield = null
	ground_layer = TileMapLayer.new()
	ground_layer.name = "GroundLayer"
	ground_layer.tile_set = IsoTerrain.build_tile_set()
	ground_layer.z_index = -10
	add_child(ground_layer)
	IsoTerrain.fill_arena(ground_layer, int(ARENA_HALF))


func _build_flat_decor() -> void:
	## 舊平面場地的焦點層與氛圍層（僅非森林主題）
	var focus := Node2D.new()
	focus.name = "FocusLayer"
	focus.z_index = -5
	add_child(focus)
	IsoTerrain.build_focus(focus)
	var decor := IsoTerrain.scatter_decor(focus, int(ARENA_HALF))
	scene_ambient = SceneAmbient.new()
	scene_ambient.name = "SceneAmbient"
	add_child(scene_ambient)
	var amb_count := scene_ambient.build(ThemeCombat.current_theme_id)
	print("[MAIN] flat arena built: tiles=%d decor=%d ambient=%d" % [ground_layer.get_used_cells().size() if ground_layer != null else 0, decor, amb_count])


func _cmdline_seed() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--forest-seed="):
			return int(arg.get_slice("=", 1))
	return -1


func _overview_focus() -> Vector2:
	## 建造總覽聚焦水晶與防線中段，不縮到看完整座森林。
	var center := Iso.view_pos(crystal.world_pos if crystal != null else Vector2.ZERO)
	if forest_active and forest_map != null:
		var mid := Vector2.ZERO.lerp(forest_map.start_pos, 0.45)
		return center.lerp(Iso.view_pos(mid), 0.6)
	return center


func _forest_screen_bounds() -> Rect2:
	var r := float(forest_map.radius)
	var max_h := 0
	for h in forest_map.height:
		if int(h) > max_h:
			max_h = int(h)
	var x_max := r * 2.0 * Iso.HALF_W + 160.0
	var y_top := -(r * 2.0 * Iso.HALF_H) - float(max_h) * forest_map.elevation_px - 260.0
	var y_bottom := (r * 2.0 * Iso.HALF_H) + 120.0
	return Rect2(Vector2(-x_max, y_top), Vector2(x_max * 2.0, y_bottom - y_top))


func _place_static_units() -> void:
	## 靜態單位（水晶/塔/兵營）進 y-sort 層，腳底原點對齊 world 投影。
	var crystal_node := Crystal.new()
	actor_layer.add_child(crystal_node)
	var crystal_pos := Vector2.ZERO
	if forest_active and forest_map != null:
		crystal_pos = forest_map.world_of(forest_map.crystal_cell.x, forest_map.crystal_cell.y)
	crystal_node.set_world_pos(crystal_pos)
	crystal = crystal_node


func _build_actors() -> void:
	_place_static_units()

	hero = Hero.new()
	actor_layer.add_child(hero)
	hero.set_world_pos(_hero_start_pos())
	hero.arena_half = ARENA_HALF

	cam_rig = CameraRig.new()
	add_child(cam_rig)
	cam_rig.target = hero
	if forest_active and forest_map != null:
		cam_rig.configure(forest_map.config.get("camera", {}), _overview_focus())
		var bounds := _forest_screen_bounds()
		cam_rig.set_world_bounds(bounds.position, bounds.end)
	cam_rig.set_overview(true, true)
	hero.camera = cam_rig.camera

	hud = Hud.new()
	add_child(hud)

	ThemeCombat.set_current(ThemeCatalog.selected_theme_id)
	waves = WaveManager.new()
	if forest_active and forest_map != null:
		waves.arena_half = float(forest_map.radius)
		for p in forest_map.spawn_points:
			waves.spawn_points.append(p)
	else:
		waves.arena_half = ARENA_HALF
	waves.campaign_path = ThemeCatalog.selected_campaign_path()
	add_child(waves)

	_spawn_towers()


func _hero_start_pos() -> Vector2:
	if forest_active and forest_map != null:
		return forest_map.start_pos
	return Vector2(0, 6)


func _tower_slot_positions(count: int) -> Array[Vector2]:
	var slots: Array[Vector2] = []
	if forest_active and forest_map != null and not forest_map.tower_slots.is_empty():
		var ring: Array = forest_map.tower_slots
		for i in count:
			slots.append(ring[i % ring.size()])
		return slots
	for i in count:
		var angle := TAU * float(i) / float(count)
		slots.append(Vector2(cos(angle), sin(angle)) * TOWER_RING_RADIUS)
	return slots


func _barracks_slot_positions(count: int) -> Array[Vector2]:
	var slots: Array[Vector2] = []
	if forest_active and forest_map != null and not forest_map.barracks_slots.is_empty():
		var ring: Array = forest_map.barracks_slots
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
		actor_layer.add_child(tower)
		tower.set_world_pos(slots[i])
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
	## 增量：兵力擴編 +1/級、補員加速 -0.4s/級
	capacity += int(roundf(Meta.bonus_flat("barrack_troops")))
	var respawn := 8.0
	if Meta.has_feature("barrack_respawn_1"):
		respawn = 5.0
	if Meta.has_feature("barrack_respawn_2"):
		respawn = 3.0
	respawn = maxf(1.0, respawn + Meta.bonus_flat("barrack_respawn"))
	for barrack in barracks:
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
	var barracks_slots := _barracks_slot_positions(maxi(desired, 1))
	while barracks.size() < desired:
		var index := barracks.size()
		var barrack := Barracks.new()
		barrack.set_index(index)
		barrack.configure(
			capacity, respawn,
			Meta.has_feature("unit_sword"), Meta.has_feature("unit_sword_mastery"),
			Meta.has_feature("barrack_hp_1"), Meta.has_feature("barrack_hp_2")
		)
		barrack.set_world_pos(barracks_slots[index % barracks_slots.size()])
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
	if story != null and story.is_showing():
		return
	if cinematic != null and cinematic.is_victory_showing():
		return
	if UiTrans.is_busy():
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key_event := event as InputEventKey
	var key: int = key_event.keycode
	## F1：任何時候都能收合／展開操作說明（非模態）
	if key == KEY_F1:
		hud.toggle_controls()
		return
	## Esc：先關最上層可關閉面板；沒有面板才切換暫停
	if key == KEY_ESCAPE and state != State.END:
		if _close_top_modal():
			return
		_paused = not _paused
		Engine.time_scale = 0.0 if _paused else 1.0
		hud.set_paused(_paused)
		return
	if state == State.END:
		if key == KEY_R:
			get_tree().reload_current_scene()
		return
	if _paused:
		return
	if theme_select != null and theme_select.is_showing():
		return
	## 模態面板開啟時，只允許切換／關閉面板的按鍵
	var side_open := _is_side_panel_open()
	if side_open and key != KEY_I and key != KEY_K and key != KEY_H:
		return
	match key:
		KEY_SPACE:
			if summary != null and summary.is_showing():
				_on_summary_continue()
			elif not side_open:
				_start_next_wave()
		KEY_R:
			if skill_runtime != null and not side_open:
				skill_runtime.cast("R", hero)
		KEY_I:
			_close_other_side_panels("inventory")
			inventory.toggle()
		KEY_K:
			_close_other_side_panels("crystal")
			if talent_panel.visible and talent_panel.current_tree == "crystal":
				talent_panel.close()
			else:
				talent_panel.open("crystal")
		KEY_H:
			_close_other_side_panels("hero")
			if talent_panel.visible and talent_panel.current_tree == "hero":
				talent_panel.close()
			else:
				talent_panel.open("hero")
		KEY_Q, KEY_E:
			if skill_runtime != null:
				skill_runtime.cast("Q" if key == KEY_Q else "E", hero)
		KEY_F:
			_hero_active("charge")
		KEY_G:
			_hero_active("warcry")
		KEY_V:
			_hero_active("whirl")
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
			if cards.visible or event_panel.visible:
				return
			var index: int = key - KEY_1
			hero.element = Elements.LIST[index]
			hud.set_element(hero.element)
			hud.set_hint("元素切換：%s（%s）" % [hero.element, Elements.STATUS.get(hero.element, "")])


## 側邊面板互斥：開啟背包或星盤其一時先收起其餘（避免疊圖與焦點爭奪）；
## 星盤內的「水晶／英雄」兩棵樹由 K/H 直接切換（見 _input）。
func _close_other_side_panels(_keep: String) -> void:
	if inventory != null:
		inventory.close()
	if tree_panel != null:
		tree_panel.close()


## 英雄星盤主動技能（F 衝鋒 / G 戰吼 / V 旋風斬）：未解鎖或冷卻中給提示
func _hero_active(which: String) -> void:
	var ok := false
	match which:
		"charge":
			ok = hero.cast_charge()
			if not Meta.has_feature("hero_act_charge"):
				hud.set_hint("衝鋒尚未解鎖　·　於英雄星盤（H）點亮「衝鋒」")
				return
		"warcry":
			ok = hero.cast_warcry()
			if not Meta.has_feature("hero_act_warcry"):
				hud.set_hint("戰吼尚未解鎖　·　於英雄星盤（H）點亮「戰吼」")
				return
		"whirl":
			ok = hero.cast_whirl()
			if not Meta.has_feature("hero_act_whirl"):
				hud.set_hint("旋風斬尚未解鎖　·　於英雄星盤（H）點亮「旋風斬」")
				return
	if ok:
		Sfx.play("shoot", -5.0, 0.9)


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
	if forest_active and forest_map != null and not forest_map.is_circle_free(position, 0.4):
		position = forest_map.find_free_near(position, 2.0, _rng)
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
	## 局內金幣：擊殺掉落，吃金幣掉落增量與金幣掉落 grants
	run_gold += int(roundf(enemy.xp_reward * 0.5 * _gold_multiplier()))
	## 嗜血（英雄星盤 lifesteal_pct）：擊殺回復最大生命百分比
	var steal: float = Balance.total_pct("lifesteal")
	if steal > 0.0 and hero.alive and hero.hp < hero.max_hp:
		hero.hp = minf(hero.max_hp, hero.hp + hero.max_hp * steal)
	if enemy.counted:
		waves.on_enemy_died()


func _start_gold() -> int:
	var total := int(roundf(Balance.value("start_gold")))
	if Meta.has_feature("start_gold_1"):
		total += 30
	if Meta.has_feature("start_gold_2"):
		total += 60
	return total


func _gold_multiplier() -> float:
	var bonus: float = Meta.bonus_pct("gold_drop")
	if Meta.has_feature("gold_drop_1"):
		bonus += 0.20
	if Meta.has_feature("gold_drop_2"):
		bonus += 0.35
	return maxf(0.0, 1.0 + bonus)


func _event_reward_multiplier() -> float:
	var bonus: float = Meta.bonus_pct("event_reward")
	if Meta.has_feature("event_reward"):
		bonus += 0.25
	return maxf(0.0, 1.0 + bonus)


func _on_tower_destroyed(tower: ArrowTower) -> void:
	Sfx.play("tower_down", -6.0)
	hud.flash_alert("箭塔癱瘓", "%.0f 秒後自動修復" % tower.disable_left, 2.0)
	hud.set_hint("一座附屬箭塔癱瘓　·　%.0f 秒後自動修復" % tower.disable_left)


func _on_tower_revived(_tower: ArrowTower) -> void:
	Sfx.play("repair_done", -8.0)
	hud.set_hint("附屬箭塔已修復　·　繼續守")


func _on_building_destroyed(building: ForestBuilding) -> void:
	Sfx.play("crystal_break", -13.0)
	hud.flash_alert(
		"建築破壞 · %s" % building.label,
		"碎片四散　·　碰撞與導航已同步更新%s" % ("，通道打通" if building.passable_after_destroy else ""),
		2.4
	)
	hud.set_hint("%s 已摧毀　·　原本阻擋的格位已開放通行" % building.label)


func _on_wave_started(index: int, act: int, _total: int) -> void:
	cam_rig.set_overview(false)
	Music.set_battle(true)
	Sfx.play("wave_start", -10.0)
	hud.set_hint("%s · 第 %d 波來襲　·　守住水晶" % [waves.run_name(), index + 1])
	if index == 0 or act != _last_intro_act:
		_last_intro_act = act
		cinematic.play_chapter_intro(waves.act_name(), waves.run_name(), cam_rig)


func _on_wave_cleared(_index: int, _act: int) -> void:
	Music.set_battle(false)
	hero.add_xp(15.0)
	state = State.PREP
	cam_rig.set_overview(true)
	if not waves.has_next():
		return
	inventory.reset_reforges()
	_drop_equipment()
	## 尋寶（英雄星盤 equipment_drop_pct）：機率追加一件掉落
	if _rng.randf() < clampf(Balance.total_pct("equipment_drop"), 0.0, 1.0):
		_drop_equipment()
	cards.show_cards(Cards.draw(3, _rng, waves.current_wave, skill_runtime), waves.current_wave + 1)


func _on_card_picked(card: Dictionary) -> void:
	cards.visible = false
	if card.has("upgrade"):
		var line := str(card["upgrade"])
		skill_runtime.upgrade(line)
		SkillFx.play("ui_level_up", hero.world_pos, 0.8)
		hud.set_hint("技能覺醒：%s　·　空白鍵開始下一波" % skill_runtime.display(line))
		return
	for effect in card["effects"]:
		var key: String = effect["key"]
		Balance.run_bonus[key] = float(Balance.run_bonus.get(key, 0.0)) + float(effect["value"])
	hero.refresh_stats()
	SkillFx.play("ui_level_up", hero.world_pos, 0.8)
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
	## 事件收益增量 + grant：放大事件的正向獎勵
	var reward_mult := _event_reward_multiplier()
	for effect in effects:
		match String(effect["type"]):
			"bonus":
				var key: String = effect["key"]
				var bonus_value: float = float(effect["value"])
				if bonus_value > 0.0:
					bonus_value *= reward_mult
				Balance.run_bonus[key] = float(Balance.run_bonus.get(key, 0.0)) + bonus_value
			"crystal_pct":
				var pct_value: float = float(effect["value"])
				if pct_value > 0.0:
					pct_value *= reward_mult
				var delta: float = crystal.max_hp * pct_value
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
	## 掉落品級增量：提高稀有權重（整數必升 + 小數機率再升一級，不超過品級上限）
	var grade_weight: float = Meta.bonus_pct("drop_grade")
	if grade_weight > 0.0:
		var whole := int(floor(grade_weight))
		grade += whole
		if _rng.randf() < grade_weight - float(whole):
			grade += 1
	grade = mini(grade, Meta.grade_cap())
	var item := Equipment.roll(_random_slot(), grade, _rng, Meta.affix_scale())
	var pickup := Pickup.new()
	actor_layer.add_child(pickup)
	var angle := _rng.randf_range(0.0, TAU)
	var spot := hero.world_pos + Vector2(cos(angle), sin(angle)) * 3.0
	if forest_active and forest_map != null:
		spot = ForestTerrain.find_free_near(spot, 2.0, _rng)
	else:
		var limit := ARENA_HALF - 1.5
		spot = Vector2(clampf(spot.x, -limit, limit), clampf(spot.y, -limit, limit))
	pickup.set_world_pos(spot)
	pickup.setup(item)
	hud.set_hint("掉落：%s　·　靠近撿起　·　空白鍵開始下一波" % item["name"])


func _on_ambush_requested() -> void:
	_spawn_enemy(waves.boss_ambush_kind(), waves.edge_position(), waves.run_hp_multiplier(), false)
	Sfx.play("wave_start", -8.0)
	hud.set_hint("%s突襲！　·　擊倒牠再繼續" % waves.boss_ambush_label())
	cinematic.play_boss_intro(waves.boss_ambush_label(), "水晶防線告急 · 擊倒首領", cam_rig)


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
	run_gold = _start_gold()
	Balance.reset_run()
	Balance.apply_equipment(hero.loadout)
	hero.level = 1
	hero.xp = 0.0
	hero.xp_need = 100.0
	hero.alive = true
	hero.set_world_pos(_hero_start_pos())
	hero.refresh_stats()
	hero.reset_actives()
	hero.hp = hero.max_hp
	crystal.reset()
	if battlefield != null:
		battlefield.reset_destructibles()
	for tower in towers:
		tower.reset()
	for barrack in barracks:
		barrack.reset()
	loadout.setup(towers)
	cards.visible = false
	event_panel.visible = false
	inventory.close()
	tree_panel.close()
	talent_panel.close()
	inventory.reset_reforges()
	hud.hide_alert()
	if forest_active:
		cam_rig.configure(forest_map.config.get("camera", {}), _overview_focus())
	cam_rig.set_overview(true, true)
	hud.set_hint("%s 開始（精華 +%d）　·　重新配置箭塔後按空白鍵開波" % [waves.run_name(), gain])


func _on_theme_chosen(theme_id: String) -> void:
	## 主題選擇：切換 campaign 並重置戰役。波次未開始時才允許切換。
	if first_wave_started:
		return
	if not ThemeCatalog.select_theme(theme_id):
		return
	ThemeCombat.set_current(theme_id)
	if scene_ambient != null:
		scene_ambient.build(theme_id)
	var path := ThemeCatalog.campaign_path_for(theme_id)
	if not waves.reload_campaign(path):
		hud.set_hint("主題載入失敗：%s" % ThemeCatalog.theme_display_name(theme_id))
		return
	Balance.reset_run()
	hud.set_hint("%s 開始（%s）　·　空白鍵開波　·　Q/E 技能　·　I 背包　·　K 水晶星盤　·　H 英雄星盤" % [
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
	if won:
		var stats := [
			"%s　·　第 %d / %d 波" % [waves.run_name(), waves.total_waves(), waves.total_waves()],
			"水晶殘存 %d / %d　·　%s" % [int(crystal.hp), int(crystal.max_hp), "未破水晶" if crystal.hp >= crystal.max_hp - 0.5 else "歷經修復"],
			"英雄 Lv.%d　·　附屬箭塔 %d 座" % [hero.level, towers.size()],
			"水晶精華 +%d　·　現有 %d" % [gain, Meta.essence],
		]
		var rewards := [
			"冰晶徽記\n全數通關",
			"精華 +%d\n局外成長" % gain,
			"新章節\n待解鎖",
		]
		cinematic.play_victory(title, stats, rewards)
	else:
		hud.show_end(title, "%s　·　水晶精華 +%d　·　按 R 重新開始" % [waves.run_name(), gain])
	get_tree().call_group("enemies", "set_physics_process", false)
	hero.set_physics_process(false)


func _on_story_action(action: String) -> void:
	if action == "tutorial":
		hud.set_hint("操作：WASD 移動　左鍵近戰　右鍵元素技　Q/E/R 技能　空白鍵開波")


func _return_to_cover() -> void:
	UiTrans.transition_to("res://scenes/cover.tscn", "dissolve")
