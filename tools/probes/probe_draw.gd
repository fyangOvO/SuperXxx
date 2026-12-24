extends SceneTree
## probe_draw.gd — G-1 先驗探針：headless 下 `Control._draw()` 到底有沒有被呼叫？helper 能不能在 `_draw()` 裡呼叫 `host.draw_*`？
##
## 為什麼需要它（G-1）：`talent_chart.gd`（1948 行）的拆分有兩個方案——
##   方案 A：把 `_draw_*` 私有方法抽成 helper（`RefCounted`），helper 在 `_chart._draw()` 期間呼叫 `host.draw_*`；
##   方案 B：`_chart` 改成三個 `Control` 子節點各自 `_draw()`（拆成節點，不是拆成 helper）。
##   兩者工作量差約 50%，且**方案 A 只有在「helper 能在別人的 `_draw()` 裡畫」時才成立**。
##   這個問題不能靠讀文件回答（`draw_*` 的合法性與 renderer／headless 有關），只能跑。
##
## 本探針**自報判定**，不許偽綠：
##   - `DRAW_CALLED`：`_draw()` 真的被呼叫（calls > 0）→ 方案 A 的「呼叫時機」成立，再看 HELPER 那一項；
##   - `SKIP`：`_draw()` 完全沒被呼叫 → headless 量不到繪製，方案 A 的驗收必須改走真機截圖，或改方案 B；
##   - `HELPER_OK`：helper 在 `_draw()` 內成功呼叫 `host.draw_rect()` 並把最後一條指令寫進 `draw_calls`；
##   - `HELPER_ERR`：helper 呼叫 `host.draw_*` 報錯（"Drawing is only allowed inside NOTIFICATION_DRAW…"）。
##
## 跑法：godot --headless --path . -s tools/probes/probe_draw.gd
## 退出碼：0 = 探針本身跑通（不管判定是 DRAW_CALLED 還是 SKIP）；1 = 探針崩或前置不成立。

class DrawHost extends Control:
	var draw_calls := 0
	var helper_ok := false
	var helper_err := ""
	var helper_calls := 0
	var helper: Object = null

	func _draw() -> void:
		draw_calls += 1
		draw_rect(Rect2(0, 0, 8, 8), Color.WHITE)
		if helper != null:
			helper_calls += 1
			helper_ok = bool(helper.call("paint", self))

class PaintHelper extends RefCounted:
	## 模擬 ADR-005 的方案 A：把 `_draw_rings` 之類抽成 helper，由 host 的 `_draw()` 呼叫它。
	func paint(host: Control) -> bool:
		host.draw_rect(Rect2(2, 2, 4, 4), Color.RED)
		host.draw_line(Vector2(0, 0), Vector2(4, 4), Color.GREEN, 1.0)
		return true

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var host := DrawHost.new()
	host.size = Vector2(64, 64)
	host.modulate = Color.WHITE
	host.helper = PaintHelper.new()
	## 放進真實的 root（Window）→ 走與遊戲同樣的 Canvas 路徑（不額外建 SubViewport）。
	get_root().add_child(host)
	await process_frame
	host.queue_redraw()
	await process_frame
	await process_frame
	await process_frame

	var verdict := "SKIP" if host.draw_calls == 0 else "DRAW_CALLED"
	var helper_verdict := "HELPER_ERR"
	if host.helper_calls > 0 and host.helper_ok:
		helper_verdict = "HELPER_OK"

	_check("DrawHost 已掛進 root 且 size 生效", host.is_inside_tree() and host.size.x >= 32.0,
		"in_tree=%s size=%s" % [str(host.is_inside_tree()), str(host.size)])
	_check("_draw() 被呼叫次數 > 0（G-1 前半）", host.draw_calls > 0,
		"calls=0 → headless 不進 CanvasItem 的繪製回呼")
	_check("helper 在 host._draw() 內成功呼叫 host.draw_*（G-1 後半）",
		host.helper_calls > 0 and host.helper_ok,
		"helper_calls=%d helper_ok=%s err=%s" % [host.helper_calls, str(host.helper_ok), host.helper_err])

	print("[DRAW] VERDICT %s · %s · _draw calls=%d · helper calls=%d" % [
		verdict, helper_verdict, host.draw_calls, host.helper_calls])
	## 給 ADR-005 D-2 的一句話（寫進回傳，不改 ADR 本體）
	if verdict == "DRAW_CALLED" and helper_verdict == "HELPER_OK":
		print("[DRAW] ⇒ 方案 A 在 headless 可驗證（helper 可以在 host._draw() 內畫）；可直接拿 probe_talent_panel 的 rect digest 當守門")
	elif verdict == "DRAW_CALLED":
		print("[DRAW] ⇒ _draw() 有被呼叫但 helper 不能跨物件畫 → ADR-005 D-2 的 helper 呼叫改成「host 傳出 draw 指令陣列」或改方案 B（三個 Control 子節點）")
	else:
		print("[DRAW] ⇒ headless 不進 _draw() → 方案 A 的『畫對了』在 headless 驗不到；真機截圖為準，並且 probe_talent_panel 的 label digest 只能當『未回歸』證據")

	host.queue_free()
	print("[DRAW] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[DRAW] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[DRAW PASS] %s" % label)
	else:
		_fail += 1
		print("[DRAW FAIL] %s — %s" % [label, detail])
