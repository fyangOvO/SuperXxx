extends Node
## 完整戰局實機驗收：森林 4 局 × 12 波 = 48 波全流程長跑。
## 走真實波次／選卡／事件／局間結算／通關演出與 Meta 存檔路徑，以 time_scale 加速刷怪計時。
## 非 headless --position -3000,-3000 執行，跑完即 quit，不開除錯埠、不推預覽。

const MAIN := "res://scenes/main.tscn"
const OUT_DIR := "res://design/desktop-acceptance"
const SPEED := 16.0

var _main: Node
var _waves: Node
var _pass := 0
var _fail := 0
var _wave_started := 0
var _wave_cleared := 0
var _all_cleared := 0
var _summaries := 0
var _cards_picked := 0
var _events_chosen := 0
var _runs_seen: Array[int] = []
var _essence_before := 0


func _ready() -> void:
	call_deferred("run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[FCAM][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[FCAM][FAIL] %s | %s" % [name, detail])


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
	var meta := get_node_or_null("/root/Meta")
	_essence_before = int(meta.get("essence")) if meta != null else -1
	print("[FCAM] DisplayServer=%s speed=%.1f essence_before=%d" % [DisplayServer.get_name(), SPEED, _essence_before])

	var packed := load(MAIN) as PackedScene
	if packed == null:
		_check("主場景載入", false, "main.tscn 無法載入")
		_finish()
		return
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	await _frames(10)
	_waves = _main.get("waves")
	_main.set("first_wave_started", true)

	_waves.wave_started.connect(func(_i, _a, _t): _wave_started += 1)
	_waves.wave_cleared.connect(func(_i, _a):
		_wave_cleared += 1
		if not _runs_seen.has(int(_waves.get("run"))):
			_runs_seen.append(int(_waves.get("run")))
	)
	_waves.all_cleared.connect(func(): _all_cleared += 1)

	Engine.time_scale = SPEED
	var cards = _main.get("cards")
	var event_panel = _main.get("event_panel")
	var summary = _main.get("summary")
	var cinematic = _main.get("cinematic")
	var crystal = _main.get("crystal")
	var hero = _main.get("hero")

	var guard := 0
	var last_log := 0
	while guard < 40000:
		await get_tree().process_frame
		guard += 1
		# 保持水晶/英雄存活，讓長跑驗證「流程閉環」而非平衡結果
		if crystal != null and float(crystal.get("hp")) < float(crystal.get("max_hp")) * 0.5:
			crystal.set("hp", float(crystal.get("max_hp")))
		if hero != null and bool(hero.get("alive")) and float(hero.get("hp")) < float(hero.get("max_hp")) * 0.5:
			hero.set("hp", float(hero.get("max_hp")))

		if guard - last_log >= 600:
			last_log = guard
			print("[FCAM][TICK] frame=%d run=%d wave=%d started=%d cleared=%d cards=%d events=%d summary=%d state=%d" % [
				guard, int(_waves.get("run")), int(_waves.get("current_wave")), _wave_started, _wave_cleared,
				_cards_picked, _events_chosen, _summaries, int(_main.get("state"))])

		if int(_main.get("state")) == int(_main.State.END):
			break
		if bool(cinematic.call("is_busy")) or UiTrans.is_busy():
			continue
		if bool(summary.call("is_showing")):
			_summaries += 1
			_press_key(KEY_SPACE)
			continue
		if bool(cards.visible):
			_cards_picked += 1
			_press_key(KEY_1)
			continue
		if bool(event_panel.visible):
			_events_chosen += 1
			var box = event_panel.get("_options_box")
			if box != null and box.get_child_count() > 0:
				box.get_child(0).pressed.emit()
			else:
				event_panel.visible = false
			continue
		if int(_main.get("state")) == int(_main.State.PREP):
			_press_key(KEY_SPACE)
			continue
		if int(_main.get("state")) == int(_main.State.WAVE) and not bool(_waves.get("spawning")):
			var killed := 0
			for e in get_tree().get_nodes_in_group("enemies"):
				if bool(e.get("counted")) and e.has_method("take_damage"):
					e.call("take_damage", 999999.0)
					killed += 1
			if killed == 0 and int(_waves.get("alive")) > 0:
				for _i in int(_waves.get("alive")):
					_waves.call("on_enemy_died")
			await _frames(2)

	Engine.time_scale = 1.0
	await _frames(10)

	_check("48 波開始", _wave_started == 48, "wave_started=%d" % _wave_started)
	_check("48 波清空", _wave_cleared == 48, "wave_cleared=%d" % _wave_cleared)
	_check("4 局完整走過", _runs_seen == [0, 1, 2, 3], "runs=%s" % str(_runs_seen))
	_check("3 次局間結算", _summaries == 3, "summaries=%d" % _summaries)
	_check("選卡路徑", _cards_picked == 44, "cards_picked=%d (48波 - 3局末波 - 終局末波)" % _cards_picked)
	_check("事件路徑", _events_chosen > 0, "events_chosen=%d" % _events_chosen)
	_check("all_cleared 信號（每局末 1 次）", _all_cleared == 4, "all_cleared=%d" % _all_cleared)
	_check("最終狀態 END", int(_main.get("state")) == int(_main.State.END), "state=%d frames=%d" % [int(_main.get("state")), guard])
	_check("通關演出呈現", bool(cinematic.call("is_victory_showing")), "is_victory_showing=%s" % str(cinematic.call("is_victory_showing")))

	if meta != null:
		meta.call("save_now")
		var cfg := ConfigFile.new()
		var err := cfg.load("user://meta.cfg")
		var essence_after := int(cfg.get_value("meta", "essence", -1))
		_check("Meta 存檔持久化", err == OK and essence_after >= _essence_before,
			"load=%d essence %d -> %d" % [err, _essence_before, essence_after])

	# 真實 48 波通關證據圖（headless 無渲染後緩衝，由 12_victory.png 覆蓋視覺）
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
		var tex := get_viewport().get_texture()
		var img := tex.get_image() if tex != null else null
		if img != null and not img.is_empty():
			var err := img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/13_full_campaign_victory.png"))
			_check("真實通關截圖", err == OK, "err=%d size=%dx%d" % [err, img.get_width(), img.get_height()])
	else:
		print("[FCAM][SKIP] 真實通關截圖 | headless 無渲染後緩衝")

	_finish()


func _finish() -> void:
	print("[FCAM] === PASS=%d FAIL=%d ===" % [_pass, _fail])
	await get_tree().process_frame
	get_tree().quit(1 if _fail > 0 else 0)
