extends SceneTree
## probe_hud_pointer.gd — U-1 指標守衛探針（S0-14）
##
## U-1：鼠標點在 HUD 控件（F1 操作說明鈕；S4-11 之後還有水晶技能鈕）上時，
## 不該同時打出戰場的左右鍵攻擊。驗四件事：
##   1. `hud.is_pointer_over_ui()` 存在且可查；headless 沒有真指標，用 `set_pointer_override()` 驅動。
##   2. 指針在 F1 鈕矩形中心 → true；移到畫面角落 → false；關掉 override → 回真指標（預設 false）。
##   3. 行為：指標壓在 HUD 上時按滑鼠左鍵，hero 不進近戰分支（`_attack_cd` 不變）。
##   4. 對照組：指標離開 HUD 後按左鍵，近戰真的打出去（`_attack_cd > 0`）——否則第 3 條是偽綠。
##
## 跑法：godot --headless --path . -s tools/probes/probe_hud_pointer.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。
##
## 注：本探針載入 main.tscn（需要真的 hero/hud 在場景樹裡）。headless 建 HeroRig 的 Skeleton2D
## 會有 16 行既有的 `Condition "det == 0" is true` ERROR（probe_modal_gate 同樣有），與本守衛無關。

const MAIN_SCENE := "res://scenes/main.tscn"

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load(MAIN_SCENE) as PackedScene
	if packed == null:
		_check("載入 %s" % MAIN_SCENE, false)
		_finish()
		return
	var main: Node = packed.instantiate()
	get_root().add_child(main)
	await process_frame
	await process_frame

	var hud: Variant = main.get("hud")
	var hero: Variant = main.get("hero")
	_check("main 有 hud 與 hero", hud != null and hero != null)
	if hud == null or hero == null:
		_finish()
		return

	_check("hud.is_pointer_over_ui() 有公開查詢", hud.has_method("is_pointer_over_ui"))
	_check("hud.set_pointer_override() 有 headless 驅動入口", hud.has_method("set_pointer_override"))
	_check("main 已把 hud 注入 hero（hero.hud != null）", hero.get("hud") != null)

	# ---- 1. 基線：真指標（headless 在畫面外）→ false ----
	hud.set_pointer_override(Vector2.ZERO, false)
	var real_pos: Vector2 = (hud as CanvasLayer).get_viewport().get_mouse_position()
	var btn: Variant = hud.get("_controls_btn")
	var is_control: bool = btn != null and btn is Control
	_check("HUD 有 _controls_btn（F1 操作說明鈕）", is_control)
	if not is_control:
		_finish()
		return
	var control := btn as Control
	var rect: Rect2 = control.get_global_rect()
	_check("F1 鈕矩形有面積（headless 排版有算）", rect.size.x > 1.0 and rect.size.y > 1.0, str(rect))
	_check("F1 鈕 mouse_filter == STOP（真的會吃滑鼠）",
		control.mouse_filter == Control.MOUSE_FILTER_STOP, str(control.mouse_filter))
	if not rect.has_point(real_pos):
		_check("基線：headless 真指標不在 HUD 上 → is_pointer_over_ui() == false",
			bool(hud.call("is_pointer_over_ui")) == false, "real_pos=%s" % str(real_pos))

	# ---- 2. 指針放到 F1 鈕中心 → true ----
	var center: Vector2 = rect.get_center()
	hud.set_pointer_override(center, true)
	_check("指針釘在 F1 鈕中心 → true", bool(hud.call("is_pointer_over_ui")) == true, "center=%s" % str(center))
	# 鈕邊界內側（左上角往內 2px）也要 true
	hud.set_pointer_override(rect.position + Vector2(2, 2), true)
	_check("指針在 F1 鈕左上內側 2px → true", bool(hud.call("is_pointer_over_ui")) == true)
	# ---- 3. 移出 → false ----
	hud.set_pointer_override(Vector2(2, 2), true)
	_check("指針移到畫面角落 (2,2) → false", bool(hud.call("is_pointer_over_ui")) == false)
	hud.set_pointer_override(Vector2.ZERO, false)
	if not rect.has_point(real_pos):
		_check("關掉 override → 回到真指標（headless 仍在畫面外 → false）",
			bool(hud.call("is_pointer_over_ui")) == false)

	# ---- 4. 行為：指標在 HUD 上按左鍵 → 不進近戰 ----
	hud.set_pointer_override(center, true)
	hero.set("input_locked", false)
	hero.set("_attack_cd", 0.0)
	_press_mouse(true)
	await process_frame
	await process_frame
	await process_frame
	_check("hero._pointer_over_ui() == true（守衛條件成立）", bool(hero.call("_pointer_over_ui")) == true)
	_check("指標在 HUD 上按左鍵 → 不進近戰分支（_attack_cd 仍 0）",
		is_zero_approx(float(hero.get("_attack_cd"))), str(hero.get("_attack_cd")))
	_press_mouse(false)
	await process_frame

	# ---- 5. 對照組：指標離開 HUD 後按左鍵 → 近戰真的打出去 ----
	hud.set_pointer_override(Vector2(2, 2), true)
	hero.set("input_locked", false)
	hero.set("_attack_cd", 0.0)
	_press_mouse(true)
	await process_frame
	await process_frame
	_check("對照組：指標離開 HUD 後按左鍵 → 近戰打出去（_attack_cd > 0）",
		float(hero.get("_attack_cd")) > 0.0, str(hero.get("_attack_cd")))
	_press_mouse(false)
	hud.set_pointer_override(Vector2.ZERO, false)
	await process_frame

	main.queue_free()
	await process_frame
	_finish()


func _press_mouse(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = Vector2(400, 300)
	Input.parse_input_event(ev)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[HUD-PTR PASS] %s" % label)
	else:
		_fail += 1
		print("[HUD-PTR FAIL] %s — %s" % [label, detail])


func _finish() -> void:
	print("[HUD-PTR] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[HUD-PTR] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)
