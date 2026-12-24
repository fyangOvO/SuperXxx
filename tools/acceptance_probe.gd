extends Node
## 實機驗收探針：注入真實輸入事件 + 直接檢查執行期物件狀態。
## 由 tools/acceptance_probe.tscn 作為主場景啟動；跑完自動 quit，不殘留視窗。
## 只讀取/推進遊戲狀態，不改任何被追蹤原始碼。

const MAIN_SCENE := "res://scenes/main.tscn"

var _main: Node = null
var _fail := 0
var _pass := 0
var _skipped := 0
var _spawn_seen := 0
var _cards_seen := false
var _wave_started_seen := 0
var _wave_cleared_seen := 0
var _all_cleared_seen := 0
var _crystal_broken_seen := 0
var _crystal_repaired_seen := 0
var _collapse_failed_seen := 0
var _tower_down_seen := 0


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	print("[PROBE] === 載入主場景 ===")
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		_check("場景載入", false, "main.tscn 無法載入為 PackedScene")
		_finish()
		return
	_check("場景載入", true, "main.tscn 實例化成功")
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	await get_tree().process_frame
	await get_tree().process_frame

	var crystal = _main.get("crystal")
	var hero = _main.get("hero")
	var hud = _main.get("hud")
	var waves = _main.get("waves")
	var towers: Array = _main.get("towers")

	# --- 清單 1：開場可見、無解析錯誤 -------------------------------------
	_check("清單1-主場景节点掛載", _main.is_inside_tree(), "Main 在場景樹中")
	_check("清單1-水晶節點", crystal != null and crystal.is_inside_tree(), "Crystal 存在並掛載")
	_check("清單1-英雄節點", hero != null and hero.is_inside_tree(), "Hero 存在並掛載")
	_check("清單1-HUD節點", hud != null and hud.is_inside_tree(), "Hud 存在並掛載")
	_check("清單1-波次節點", waves != null and waves.is_inside_tree(), "WaveManager 存在並掛載")
	_check("清單1-箭塔數量", towers.size() >= 1, "自動生成箭塔 %d 座" % towers.size())
	_check("清單1-HUD可見", hud != null and hud.visible == true, "Hud.visible = %s" % str(hud.visible if hud else "n/a"))
	_check("清單1-HUD非客房", hud != null and hud.get_child_count() > 0, "HUD 子節點數 %d" % (hud.get_child_count() if hud else 0))

	# 訂閱關鍵信號，用於後續清單
	if crystal != null:
		crystal.broken.connect(func(): _crystal_broken_seen += 1)
		crystal.repaired.connect(func(): _crystal_repaired_seen += 1)
		crystal.collapse_failed.connect(func(): _collapse_failed_seen += 1)
	if waves != null:
		waves.wave_started.connect(func(_i, _a, _t): _wave_started_seen += 1)
		waves.wave_cleared.connect(func(_i, _a): _wave_cleared_seen += 1)
		waves.all_cleared.connect(func(): _all_cleared_seen += 1)
		waves.spawn_requested.connect(func(_k, _p, _h): _spawn_seen += 1)
	for tower in towers:
		tower.destroyed.connect(func(_t): _tower_down_seen += 1)

	# --- 清單 2：WASD/滑鼠（headless 無法注入物理按鍵，標記需桌面）--------
	_skip("清單2-WASD/滑鼠操作", "Input.is_physical_key_pressed/is_mouse_button_pressed 只認真實硬體狀態，headless 注入事件無效，須桌面實機")
	# 箭塔自動攻擊由清單3實際刷怪後觀察投射物驗證

	# --- 清單 3：空白鍵開波 / 擊殺選卡 / 波次推進 -------------------------
	var state_before: int = int(_main.get("state"))
	_check("清單3-初始狀態為PREP", state_before == 0, "state=%d (0=PREP)" % state_before)
	_press_key(KEY_SPACE)
	await get_tree().process_frame
	await get_tree().process_frame
	var state_after: int = int(_main.get("state"))
	_check("清單3-空白鍵開波", state_after == 1 and _wave_started_seen > 0, "state=%d, wave_started=%d" % [state_after, _wave_started_seen])
	_check("清單3-刷怪請求", _spawn_seen > 0, "spawn_requested=%d" % _spawn_seen)
	var enemy_count := get_tree().get_nodes_in_group("enemies").size()
	_check("清單3-敵人節點存在", enemy_count > 0, "場上敵人=%d" % enemy_count)

	# 等一隻敵人死亡，驗證 XP 增加（用加速 time_scale 縮短等待）
	var xp_before: float = float(hero.get("xp")) if hero != null else 0.0
	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.size() > 0 and hero != null:
		var victim = enemies[0]
		if victim.has_method("take_damage"):
			victim.call("take_damage", 99999.0)
			await get_tree().process_frame
			await get_tree().process_frame
	var xp_after: float = float(hero.get("xp")) if hero != null else 0.0
	_check("清單3-擊殺給經驗", xp_after > xp_before, "xp %.1f -> %.1f" % [xp_before, xp_after])

	# 推進一整波：把 alive 歸零並等待刷怪結束，觸發 wave_cleared
	if waves != null:
		var guard := 0
		while bool(waves.get("spawning")) and guard < 400:
			await get_tree().process_frame
			guard += 1
		_check("清單3-刷怪結束", not bool(waves.get("spawning")), "spawning=%s, frames=%d" % [str(waves.get("spawning")), guard])
		var alive_now: int = int(waves.get("alive"))
		for _i in alive_now:
			waves.call("on_enemy_died")
		await get_tree().process_frame
		await get_tree().process_frame
		_check("清單3-波次結算", _wave_cleared_seen > 0, "wave_cleared=%d" % _wave_cleared_seen)
		var cards = _main.get("cards")
		var has_next: bool = bool(waves.call("has_next"))
		var raw_visible: Variant = cards.get("visible") if cards != null else "n/a"
		var offers: Variant = cards.get("_offers") if cards != null else "n/a"
		print("[PROBE][DBG] cards raw visible=%s has_next=%s offers=%d panel=%s" % [str(raw_visible), str(has_next), (offers.size() if offers is Array else -1), str(_panel_visible(cards))])
		_check("清單3-選卡面板", raw_visible == true, "cards.visible=%s (has_next=%s)" % [str(raw_visible), str(has_next)])
		_check("清單3-回到PREP", int(_main.get("state")) == 0, "state=%d" % int(_main.get("state")))

	# --- 清單 4 前置：L4 白名單（R-UX-3）------------------------------------
	## S0-06 之後，卡片還開著時戰鬥鍵全封，只放行 1/2/3/4／空格／Esc（6 鍵白名單）。
	## 所以清單 4 的 I/K 必須先「按 1 選一張卡」把 cards 收起來，否則測到的是守衛而不是面板。
	var cards_now = _main.get("cards")
	var panels = _main.get("_panels")
	if cards_now != null and bool(cards_now.get("visible")):
		_press_key(KEY_I)
		await get_tree().process_frame
		var inv_blocked: bool = not _panel_visible(_main.get("inventory"))
		_press_key(KEY_K)
		await get_tree().process_frame
		var tp_locked = _main.get("talent_panel")
		var talent_blocked: bool = tp_locked != null and not bool(tp_locked.get("visible"))
		var layer: String = ""
		if panels != null and panels.has_method("modal_lock_layer"):
			layer = str(panels.call("modal_lock_layer"))
		_check("清單4-L4卡片開著I無效", inv_blocked, "inventory._panel.visible=false")
		_check("清單4-L4卡片開著K無效", talent_blocked, "talent_panel.visible=false layer=%s" % layer)
		_check("清單4-L4層名為cards", layer == "cards", "modal_lock_layer()=%s" % layer)

		# 按 1 選第一張卡（card_panel._input 吃 KEY_1）→ cards 收起
		_press_key(KEY_1)
		await get_tree().process_frame
		await get_tree().process_frame
		_check("清單4-按1選卡收起面板", not bool(cards_now.get("visible")),
			"cards.visible=%s" % str(cards_now.get("visible")))
		# 選卡後有機率彈事件面板（同在 L4 白名單內）→ 先關掉，否則後面的 I/K 會被再次擋下
		var ev_guard := 0
		while ev_guard < 8 and _main.get("event_panel") != null and bool(_main.get("event_panel").visible):
			if panels != null and panels.has_method("close_top_modal"):
				panels.call("close_top_modal")
			else:
				_main.get("event_panel").set("visible", false)
			await get_tree().process_frame
			ev_guard += 1

	# --- 清單 4：I/K 面板、Esc 暫停、死亡/修復/結算 -----------------------
	_press_key(KEY_I)
	await get_tree().process_frame
	var inv = _main.get("inventory")
	var inv_open := _panel_visible(inv)
	_check("清單4-I開背包", inv_open, "inventory._panel.visible=%s" % str(inv_open))
	_press_key(KEY_I)
	await get_tree().process_frame
	var inv_closed := not _panel_visible(inv)
	_check("清單4-I關背包", inv_closed, "inventory._panel.visible=%s" % str(_panel_visible(inv)))

	_press_key(KEY_K)
	await get_tree().process_frame
	## 現行 K 開的是雙天賦星盤的水晶樹（talent_panel），舊樹面板保留相容但無入口。
	var talent_panel = _main.get("talent_panel")
	_check("清單4-K開水晶星盤", talent_panel != null and talent_panel.visible and talent_panel.current_tree == "crystal",
		"talent_panel.visible=%s current_tree=%s" % [str(talent_panel != null and talent_panel.visible), str(talent_panel.current_tree if talent_panel != null else "n/a")])
	_press_key(KEY_K)
	await get_tree().process_frame
	_check("清單4-K關水晶星盤", talent_panel != null and not talent_panel.visible, "talent_panel.visible=%s" % str(talent_panel != null and talent_panel.visible))

	_press_key(KEY_ESCAPE)
	await get_tree().process_frame
	_check("清單4-Esc暫停", is_zero_approx(Engine.time_scale), "time_scale=%f" % Engine.time_scale)
	_press_key(KEY_ESCAPE)
	await get_tree().process_frame
	_check("清單4-Esc恢復", is_equal_approx(Engine.time_scale, 1.0), "time_scale=%f" % Engine.time_scale)

	# 水晶碎裂 -> 站圈修復 -> 修復完成
	if crystal != null and hero != null:
		crystal.call("take_damage", float(crystal.get("max_hp")) + 1.0)
		await get_tree().process_frame
		_check("清單4-水晶碎裂", bool(crystal.get("is_broken")) and _crystal_broken_seen > 0, "is_broken=%s" % str(crystal.get("is_broken")))
		## 路線 B：雙坐標約定，同時設 world_pos（修復判定讀它）與 global_position（渲染）
		if hero.has_method("set_world_pos") and crystal.get("world_pos") != null:
			hero.call("set_world_pos", crystal.get("world_pos"))
		else:
			hero.global_position = crystal.global_position
		var guard2 := 0
		while bool(crystal.get("is_broken")) and guard2 < 600:
			Main_probe_tick(_main)
			await get_tree().process_frame
			guard2 += 1
		_check("清單4-站圈修復完成", not bool(crystal.get("is_broken")) and _crystal_repaired_seen > 0, "repaired=%d, frames=%d" % [_crystal_repaired_seen, guard2])

	# 塔癱瘓/恢復：直接把塔打到 0（若HP介面存在）
	if towers.size() > 0:
		var tower = towers[0]
		if tower.has_method("take_damage"):
			tower.call("take_damage", float(tower.get("max_hp")) + 1.0)
			await get_tree().process_frame
			_check("清單4-箭塔癱瘓信號", _tower_down_seen > 0 or bool(tower.get("disabled")), "destroyed=%d, disabled=%s" % [_tower_down_seen, str(tower.get("disabled"))])

	# 結算面板：不趕 48 波，標記需額外長跑
	_skip("清單4-完整結算流程", "48 波長跑超出單次 smoke 範圍；已驗證 wave_cleared 與選卡路徑")

	# --- 清單 5：存檔持久化 ------------------------------------------------
	var meta = get_node_or_null("/root/Meta")
	if meta != null:
		var essence_before: int = int(meta.get("essence"))
		meta.call("save_now")
		var cfg := ConfigFile.new()
		var load_err = cfg.load("user://meta.cfg")
		_check("清單5-存檔寫入", load_err == OK, "user://meta.cfg load=%d" % load_err)
		var saved_essence: int = int(cfg.get_value("meta", "essence", -1))
		_check("清單5-精華數值一致", saved_essence == essence_before, "mem=%d disk=%d" % [essence_before, saved_essence])
		var unlocked_count: int = (cfg.get_value("meta", "unlocked", []) as Array).size()
		_check("清單5-解鎖列表非空", unlocked_count > 0, "unlocked=%d" % unlocked_count)
	else:
		_check("清單5-Meta autoload", false, "找不到 /root/Meta")

	_finish()


func Main_probe_tick(main_node: Node) -> void:
	## 直接推進 main._process 的修復判定（headless 下 time_scale 可能被暫停影響）。
	if main_node != null and main_node.has_method("_process"):
		main_node.call("_process", 0.25)


func _press_key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	var rel := InputEventKey.new()
	rel.keycode = code
	rel.pressed = false
	Input.parse_input_event(rel)


func _panel_visible(node: Node) -> bool:
	## 面板都是 CanvasLayer，開關態在內部 _panel，不是節點自身 visible。
	if node == null:
		return false
	var panel = node.get("_panel")
	if panel is CanvasItem:
		return (panel as CanvasItem).visible
	# CardPanel 直接切換節點自身 visible，沒有 _panel。
	if node is CanvasItem:
		return (node as CanvasItem).visible
	return false


func _count_nodes(class_name_filter: String) -> int:
	var count := 0
	_count_recursive(get_tree().root, class_name_filter, count)
	return count


func _count_recursive(node: Node, filter: String, count: int) -> void:
	for child in node.get_children():
		if child.get_class() == filter or child.is_class(filter):
			count += 1
		_count_recursive(child, filter, count)


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[PROBE][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[PROBE][FAIL] %s | %s" % [name, detail])


func _skip(name: String, reason: String) -> void:
	_skipped += 1
	print("[PROBE][SKIP] %s | %s" % [name, reason])


func _finish() -> void:
	print("[PROBE] === 結果: PASS=%d FAIL=%d SKIP=%d ===" % [_pass, _fail, _skipped])
	await get_tree().process_frame
	get_tree().quit(1 if _fail > 0 else 0)
