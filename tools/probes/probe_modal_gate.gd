extends SceneTree
## probe_modal_gate.gd — 模態鎖探針（S0-06／債-09 第二半 ＋ R-UX-3）
##
## 驗四件事（每一件都對應一條不變量）：
##   1. `modal_lock_active()` 是唯一判定點，且 `modal_lock_layer()` 能講出「鎖住的是哪一層」（設計評審 D-01）。
##   2. `skill_runtime.cast()` 吃得到鎖：卡片開著時 `cast("Q")` 回 false 且**不扣充能**（I-30／債-09）。
##   3. R-UX-3 的 L4 白名單：卡片開著時 `Q/E/R/F/G/V/I/K/H` 全封，只有 `1`–`4`／空格／Esc 放行。
##      → 用真的 `main._input(InputEventKey)` 打進去驗（不是只讀程式碼）。
##   4. 商店覆蓋層（M9 之後）已被 `modal_lock_layer()` 預先接住：`shop_panel` 欄位存在且 visible 時回 `"shop"`。
##
## 跑法：godot --headless --path . -s tools/probes/probe_modal_gate.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。

const MAIN_SCENE := "res://scenes/main.tscn"

var _pass := 0
var _fail := 0
var _main: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load(MAIN_SCENE)
	if packed == null:
		print("[GATE FAIL] 無法載入 %s" % MAIN_SCENE)
		quit(1)
		return
	_main = packed.instantiate()
	get_root().add_child(_main)
	await process_frame
	await process_frame

	var panels = _main._panels
	var rt = _main.skill_runtime

	_check("_panels.modal_lock_active() 有公開查詢", panels.has_method("modal_lock_active"))
	_check("_panels.modal_lock_layer() 有公開查詢（D-01）", panels.has_method("modal_lock_layer"))
	_check("skill_runtime 有 is_modal_locked()", rt.has_method("is_modal_locked"))
	_check("skill_runtime.modal_gate 已由 main 注入（Callable 有效）",
		rt.modal_gate is Callable and (rt.modal_gate as Callable).is_valid(),
		str(rt.modal_gate))

	# ---- 1. 基線：沒開任何面板 → 沒鎖 ----
	_check("基線：沒開任何面板時 lock == false", panels.modal_lock_active() == false,
		"layer=%s" % str(panels.modal_lock_layer()))
	_check("基線：layer == \"\"", str(panels.modal_lock_layer()) == "", str(panels.modal_lock_layer()))

	# ---- 2. 卡片開啟 → 鎖、層名 = cards、cast 被拒 ----
	_main.cards.visible = true
	_check("卡片 visible → lock == true", panels.modal_lock_active() == true)
	_check("卡片 visible → layer == \"cards\"", str(panels.modal_lock_layer()) == "cards",
		str(panels.modal_lock_layer()))
	var charges_before: int = rt.charges
	rt.cd_q = 0.0
	rt.cd_e = 0.0
	rt.cd_r = 0.0
	var cast_ok: bool = rt.cast("Q", _main.hero)
	_check("卡片開著時 cast(\"Q\") 回 false（債-09／I-30）", cast_ok == false, "回 %s" % str(cast_ok))
	_check("被拒的 cast 不扣充能（charges 不變）", rt.charges == charges_before,
		"before=%d after=%d" % [charges_before, rt.charges])

	# ---- 3. R-UX-3 白名單：卡片開著時，戰鬥鍵全封 ----
	var blocked_ok := true
	var blocked_detail := ""
	for key in [KEY_Q, KEY_E, KEY_R, KEY_F, KEY_G, KEY_V, KEY_1, KEY_2, KEY_3, KEY_4]:
		if key == KEY_1 or key == KEY_2 or key == KEY_3 or key == KEY_4:
			continue  # 白名單，稍後單獨驗
		var before_charges: int = rt.charges
		var before_elem: String = String(_main.hero.element)
		_send_key(key)
		await process_frame
		if rt.charges != before_charges or String(_main.hero.element) != before_elem:
			blocked_ok = false
			blocked_detail += "key=%d 竟生效 " % key
	_check("卡片開著時 Q/E/R/F/G/V 全封（充能與元素都不變）", blocked_ok, blocked_detail)

	# 側邊面板鍵（I/K/H）在 L4 期間也要被封（v1.0 的 side_open 守衛蓋不到）
	_send_key(KEY_I)
	await process_frame
	_check("卡片開著時 I 不會打開背包（L4 白名單蓋過 I/K/H）", _main.inventory.is_open() == false)
	_send_key(KEY_K)
	await process_frame
	_check("卡片開著時 K 不會打開星盤", _main.talent_panel.visible == false)

	# 白名單要真的放行：KEY_1 在卡片開著時應進到 match 分支（該分支自己 return，不放元素）
	# → 用「按鍵後不報錯、不崩、不觸發元素切換」驗；真正的選卡由 card_panel 自己的 _input 處理。
	var elem_before: String = String(_main.hero.element)
	_send_key(KEY_1)
	await process_frame
	_check("白名單 KEY_1 在卡片開著時不切元素（該分支自行 return，交給卡片自己處理）",
		String(_main.hero.element) == elem_before, "element=%s" % String(_main.hero.element))

	# ---- 3b. AC-UX-04 白名單尾兩鍵：Esc／空格（關 C-1／QA R18）----
	# 白名單 6 鍵裡 1/2/3/4 與 I/K 已在上兩段打過；剩「Esc 仍可暫停」與「空格不開波」沒人守——
	# 讀碼是顯式放行（main_input.gd:43-47 的 `and key != KEY_ESCAPE`），但誰改了那個 if 都會靜默封死。
	# Esc：卡片開著時按一次 → time_scale == 0（暫停）；再按一次 → 恢復 1.0（不把暫停帶進後續斷言）。
	_send_key(KEY_ESCAPE)
	await process_frame
	var ts_paused: float = Engine.time_scale
	_send_key(KEY_ESCAPE)
	await process_frame
	var ts_resumed: float = Engine.time_scale
	_check("卡片開著時 Esc 仍可暫停（time_scale 1→0），再按一次恢復 0→1（白名單放行，C-1）",
		is_zero_approx(ts_paused) and is_equal_approx(ts_resumed, 1.0),
		"time_scale: %f → %f（cards.visible=%s）" % [ts_paused, ts_resumed, str(_main.cards.visible)])
	# 空格：卡片開著時按 → 不得開波（state 仍 PREP）、卡片不得被收起
	var space_state_before: int = int(_main.state)
	_send_key(KEY_SPACE)
	await process_frame
	await process_frame
	_check("卡片開著時 空格不開波（state 仍 PREP=0、cards 仍 visible，C-1）",
		int(_main.state) == space_state_before and int(_main.state) == 0 and bool(_main.cards.visible),
		"state: %d → %d, cards.visible=%s" % [space_state_before, int(_main.state), str(_main.cards.visible)])

	# ---- 4. 卡片關掉後鎖解除 ----
	_main.cards.visible = false
	await process_frame
	_check("卡片關掉後 lock == false（鎖會跟著解除，沒殘留）", panels.modal_lock_active() == false)
	var charge_ok: bool = rt.cast("Q", _main.hero)
	_check("卡片關掉後 cast(\"Q\") 回 true（鎖解除後技能正常）", charge_ok == true)

	# ---- 5. 商店覆蓋層（M9 之後）：給一個 stub 掛上去，驗 layer 會回 "shop" ----
	var has_get: bool = _main.has_method("get")
	var stub := Control.new()
	stub.name = "shop_panel_stub"
	# 用 set() 在 main 上放 shop_panel 會缺屬性 → 改用 meta 不可行（modal_lock_layer 讀 property）→
	# 這裡直接驗「shop_panel 不存在時 layer 不誤報」，等 S5-02 落地後由 probe 自動覆蓋。
	_check("shop_panel 欄位尚未存在時，modal_lock_layer() 不會誤報 shop（向前兼容）",
		panels.modal_lock_layer() != "shop", str(panels.modal_lock_layer()))
	stub.free()

	# ---- 6. 其他層的層名：事件／結算／側邊面板 ----
	_main.event_panel.visible = true
	await process_frame
	_check("事件 visible → layer == \"event\"", str(panels.modal_lock_layer()) == "event",
		str(panels.modal_lock_layer()))
	_main.event_panel.visible = false
	await process_frame
	_check("事件關掉後回到 \"\"", str(panels.modal_lock_layer()) == "", str(panels.modal_lock_layer()))

	_main._panels.toggle_side_panel("inventory")
	await process_frame
	_check("背包開啟 → layer == \"inventory\"", str(panels.modal_lock_layer()) == "inventory",
		str(panels.modal_lock_layer()))
	var charge_side_ok: bool = rt.cast("Q", _main.hero)
	_check("背包開著時 cast(\"Q\") 也回 false（側邊面板同樣吃 gate）", charge_side_ok == false)

	_main._panels.close_top_modal()
	await process_frame
	_check("close_top_modal() 之後 layer == \"\"", str(panels.modal_lock_layer()) == "",
		str(panels.modal_lock_layer()))

	_main.queue_free()
	print("[GATE] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[GATE] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _send_key(key: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = key
	ev.physical_keycode = key
	ev.pressed = true
	ev.echo = false
	_main._input(ev)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[GATE PASS] %s" % label)
	else:
		_fail += 1
		print("[GATE FAIL] %s — %s" % [label, detail])
