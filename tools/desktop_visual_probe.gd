extends Node
## 桌面視覺驗收：非 headless 離屏視窗（--position -3000,-3000）逐狀態真實渲染截圖。
## 覆蓋封面、開局、戰鬥、選卡、背包、雙星盤、操作說明、事件、結算與通關演出；
## 每張 PNG 均檢查非空、非純色（採樣色數 ≥ 4），並由外層比對是否出現 SCRIPT ERROR。
## 跑完即 quit，不開除錯埠、不推預覽、不殘留視窗。

const OUT_DIR := "res://design/desktop-acceptance"
const COVER := "res://scenes/cover.tscn"
const MAIN := "res://scenes/main.tscn"

var _pass := 0
var _fail := 0
var _shots: Array[String] = []


func _ready() -> void:
	call_deferred("run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[DVIS][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[DVIS][FAIL] %s | %s" % [name, detail])


func _grab(name: String) -> bool:
	await _frames(4)
	var tex := get_viewport().get_texture()
	var img := tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		_check("截圖 " + name, false, "viewport image null/empty")
		return false
	var colors := {}
	var w := img.get_width()
	var h := img.get_height()
	for i in 160:
		var x := (i * 97 + 13) % w
		var y := (i * 61 + 29) % h
		colors[img.get_pixel(x, y).to_html(false)] = true
	var path := ProjectSettings.globalize_path(OUT_DIR + "/" + name)
	var err := img.save_png(path)
	var ok := err == OK and colors.size() >= 4
	_check("截圖 " + name, ok, "err=%d size=%dx%d 採樣色數=%d" % [err, w, h, colors.size()])
	if ok:
		_shots.append(name)
	return ok


func _press_key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	var rel := InputEventKey.new()
	rel.keycode = code
	rel.pressed = false
	Input.parse_input_event(rel)


func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	print("[DVIS] DisplayServer=%s out=%s" % [DisplayServer.get_name(), OUT_DIR])

	# --- 1. 封面 ----------------------------------------------------------
	var cover_pack := load(COVER) as PackedScene
	_check("封面場景載入", cover_pack != null, "cover.tscn")
	if cover_pack != null:
		var cover := cover_pack.instantiate()
		get_tree().root.add_child(cover)
		await _frames(16)
		await _grab("01_cover.png")
		cover.queue_free()
		await _frames(4)

	# --- 2. 主場景 --------------------------------------------------------
	var main_pack := load(MAIN) as PackedScene
	_check("主場景載入", main_pack != null, "main.tscn")
	if main_pack == null:
		_finish()
		return
	var main := main_pack.instantiate()
	get_tree().root.add_child(main)
	await _frames(16)
	await _grab("02_prep_overview.png")

	var hero = main.get("hero")
	var waves = main.get("waves")
	var towers: Array = main.get("towers")
	_check("場景關鍵節點", hero != null and waves != null and towers.size() >= 1,
		"hero=%s waves=%s towers=%d" % [str(hero != null), str(waves != null), towers.size()])

	# --- 3. 開波戰鬥（等章節開場演出完全收起，避免溶解轉場遮蓋畫面） ------
	main.set("first_wave_started", true)
	main.call("_start_next_wave")
	var cinematic = main.get("cinematic")
	var guard_intro := 0
	while bool(cinematic.call("is_busy")) and guard_intro < 600:
		await get_tree().process_frame
		guard_intro += 1
	_check("章節開場演出結束", not bool(cinematic.call("is_busy")), "frames=%d" % guard_intro)
	await _frames(20)
	var enemy_count := get_tree().get_nodes_in_group("enemies").size()
	_check("戰鬥畫面有敵人", enemy_count > 0, "enemies=%d state=%d" % [enemy_count, int(main.get("state"))])
	await _grab("03_wave_combat.png")

	# --- 4. 選卡（清掉本波 counted 敵人） ---------------------------------
	if waves != null:
		var guard := 0
		while bool(waves.get("spawning")) and guard < 400:
			await get_tree().process_frame
			guard += 1
		for e in get_tree().get_nodes_in_group("enemies"):
			if bool(e.get("counted")) and e.has_method("take_damage"):
				e.call("take_damage", 99999.0)
		await _frames(8)
		var cards = main.get("cards")
		_check("選卡面板出現", bool(cards.visible) and (cards.get("_offers") as Array).size() == 3,
			"cards.visible=%s offers=%d" % [str(cards.visible), (cards.get("_offers") as Array).size()])
		await _grab("04_cards.png")
		var offers: Array = cards.get("_offers")
		if offers.size() > 0:
			main.call("_on_card_picked", offers[0])
		await _frames(4)
		var ev_panel = main.get("event_panel")
		if ev_panel.visible:
			await _grab("09_event.png")
			var box = ev_panel.get("_options_box")
			if box != null and box.get_child_count() > 0:
				box.get_child(0).pressed.emit()
			await _frames(3)

	# --- 5. I 背包 --------------------------------------------------------
	_press_key(KEY_I)
	await _frames(5)
	var inv = main.get("inventory")
	_check("I 開背包", bool(inv.call("is_open")), "is_open=%s" % str(inv.call("is_open")))
	await _grab("05_inventory.png")
	_press_key(KEY_I)
	await _frames(4)

	# --- 6. K 水晶星盤 ----------------------------------------------------
	_press_key(KEY_K)
	await _frames(5)
	var tp = main.get("talent_panel")
	_check("K 開水晶星盤", bool(tp.visible) and String(tp.current_tree) == "crystal",
		"visible=%s tree=%s" % [str(tp.visible), str(tp.current_tree)])
	await _grab("06_crystal_talent.png")
	_press_key(KEY_K)
	await _frames(4)

	# --- 7. H 英雄星盤 ----------------------------------------------------
	_press_key(KEY_H)
	await _frames(5)
	_check("H 開英雄星盤", bool(tp.visible) and String(tp.current_tree) == "hero",
		"visible=%s tree=%s" % [str(tp.visible), str(tp.current_tree)])
	await _grab("07_hero_talent.png")
	_press_key(KEY_H)
	await _frames(4)

	# --- 8. F1 操作說明 ---------------------------------------------------
	_press_key(KEY_F1)
	await _frames(5)
	var hud = main.get("hud")
	_check("F1 操作說明", bool(hud.call("is_controls_open")), "controls_open=%s" % str(hud.call("is_controls_open")))
	await _grab("08_controls.png")
	_press_key(KEY_F1)
	await _frames(4)

	# --- 9. 波間事件（若上面未隨機觸發則主動呈現真實 UI） -------------------
	if not _shots.has("09_event.png"):
		main.get("event_panel").call("show_event", Events.draw(main.get("_rng")))
		await _frames(5)
		_check("事件面板呈現", bool(main.get("event_panel").visible), "event_panel.visible=%s" % str(main.get("event_panel").visible))
		await _grab("09_event.png")
		var box = main.get("event_panel").get("_options_box")
		if box != null and box.get_child_count() > 0:
			box.get_child(0).pressed.emit()
		await _frames(3)

	# --- 10. 局間結算 -----------------------------------------------------
	var summary = main.get("summary")
	summary.call("show_summary", "第 1 局 · 迷霧", {"waves": 12, "clear": 36, "win": 20, "flawless": 15}, 71)
	await _frames(5)
	_check("局間結算面板", bool(summary.call("is_showing")), "is_showing=%s" % str(summary.call("is_showing")))
	await _grab("10_summary.png")
	summary.call("close")
	await _frames(3)

	# --- 11. 失敗結算 -----------------------------------------------------
	hud.call("show_end", "水晶崩解 · 失敗", "森林戰役 · 水晶精華 +0 · 按 R 重新開始")
	await _frames(5)
	await _grab("11_defeat.png")
	hud.call("hide_end")
	await _frames(3)

	# --- 12. 全數通關演出 -------------------------------------------------
	cinematic.call("play_victory", "森林戰役 · 全數通關",
		["第 4 局 · 第 12 / 12 波", "水晶殘存 1200 / 1200 · 未破水晶", "英雄 Lv.18 · 附屬箭塔 4 座", "水晶精華 +71"],
		["冰晶徽記\n全數通關", "精華 +71\n局外成長", "新章節\n待解鎖"])
	await _frames(10)
	await _grab("12_victory.png")

	_finish()


func _finish() -> void:
	print("[DVIS] === PASS=%d FAIL=%d SHOTS=%d ===" % [_pass, _fail, _shots.size()])
	await get_tree().process_frame
	get_tree().quit(1 if _fail > 0 else 0)
