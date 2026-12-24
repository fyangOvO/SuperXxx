extends SceneTree
## probe_talent_panel.gd — 天賦星盤「詳情／標籤 rect 清單」黃金探針（headless）
##
## 用途：`talent_chart.gd`（1948 行）與 `talent_panel.gd`（1327 行）拆分前後，
##       兩個星盤 × 三種選中狀態下的 rect 清單必須逐項相同（ADR-005 步 5／步 6 的守門，I-21）。
##       比較的是「rect 清單的摘要（digest）」，不是逐 floating point 相等（避免 ±0.001 的假紅）。
##
## 覆蓋：`tree_id` ∈ {crystal, hero} × 狀態 ∈ {none（清選中）, selected（選一個節點）, show_all（全圖）}
## 每個狀態記：visible_rects 的數量＋digest、label_rects 的數量＋digest。
##
## ⚠ headless 的 `_draw()` 是否被呼叫由 G-1（`S0-12` probe_draw）定論；本探針不假設它被呼叫：
##   若 `label_rects` 在 headless 下為空，如實記 `label_count: 0` 並在輸出印 `LABEL_EMPTY`，
##   比對仍然有效（拆檔前後同為 0 就是「沒有回歸」），但**不能拿它當「標籤畫對了」的證據**。
##
## 跑法：
##   godot --headless --path . -s tools/probes/probe_talent_panel.gd
##   godot --headless --path . -s tools/probes/probe_talent_panel.gd -- --write
## 退出碼：0 = 相符（或剛寫入）；1 = 不符。

const GOLDEN_PATH := "res://tools/probes/talent_panel_golden.json"
const PANEL_SCRIPT := "res://scripts/talent_panel.gd"
const TREES := ["crystal", "hero"]
const STATES := ["none", "selected", "show_all"]
const FORMAT_VERSION := 1

var _pass := 0
var _fail := 0
var _panel: Object


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var user_args := OS.get_cmdline_user_args()
	var force_write: bool = ("--write" in user_args)
	var golden := _load_golden() if not force_write and FileAccess.file_exists(GOLDEN_PATH) else {}
	var write_mode: bool = force_write or golden.is_empty()

	var scr: Script = load(PANEL_SCRIPT)
	if scr == null:
		print("[PANEL FAIL] 無法載入 %s" % PANEL_SCRIPT)
		quit(1)
		return
	_panel = scr.new()
	get_root().add_child(_panel)
	await process_frame
	await process_frame

	var chart: Object = _panel.debug_chart()
	_check("TalentPanel 建構後 _chart 非 null", chart != null)
	if chart == null:
		_finish()
		return
	_check("_chart 的 _by_id 非空（節點表已載入）", chart._by_id.size() > 0, "size=%d" % chart._by_id.size())

	var now := {}
	for tree_id in TREES:
		_panel.open(tree_id)
		await process_frame
		await process_frame
		_check("open(%s) 後 current_tree == %s" % [tree_id, tree_id], String(_panel.current_tree) == tree_id,
			String(_panel.current_tree))
		var ids: Array = chart._by_id.keys()
		ids.sort()
		var pick: String = ids[0] if ids.size() > 0 else ""

		for state in STATES:
			if state == "none":
				_panel.debug_clear_selection()
				_panel.debug_set_show_all(false)
			elif state == "selected":
				_panel.debug_set_show_all(false)
				if pick != "":
					_panel.debug_select(pick)
			elif state == "show_all":
				_panel.debug_set_show_all(true)
				if pick != "":
					_panel.debug_select(pick)
			await process_frame
			var vis: Array = _panel.debug_visible_rects()
			var lbl: Array = _panel.debug_label_rects()
			var rec := {
				"node_id": pick,
				"visible_count": vis.size(),
				"visible_digest": _digest(vis),
				"label_count": lbl.size(),
				"label_digest": _digest(lbl),
			}
			now["%s/%s" % [tree_id, state]] = rec
			print("[PANEL] %s/%s node=%s visible=%d label=%d" % [
				tree_id, state, pick, vis.size(), lbl.size()])

	_check("兩個星盤 × 三狀態共 %d 組全數產出" % (TREES.size() * STATES.size()),
		now.size() == TREES.size() * STATES.size(), "實際 %d" % now.size())

	var any_visible := 0
	var any_label := 0
	for k in now:
		if int(now[k]["visible_count"]) > 0:
			any_visible += 1
		if int(now[k]["label_count"]) > 0:
			any_label += 1
	_check("至少一組有可見節點 rect（visible_count > 0）", any_visible > 0,
		"全部為 0——星盤沒建起來")
	if any_label == 0:
		print("[PANEL] LABEL_EMPTY：headless 下 _label_rects 為空（_draw 未被呼叫，G-1 待 S0-12 定論）；digest 仍是有效的『未回歸』證據")

	if write_mode:
		var doc := {"format_version": FORMAT_VERSION, "trees": TREES, "states": STATES, "cases": now}
		var f := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		if f == null:
			print("[PANEL FAIL] 無法寫入 %s" % GOLDEN_PATH)
			quit(1)
			return
		f.store_string(JSON.stringify(doc, "  ", true) + "\n")
		f.close()
		print("[PANEL] 已寫入 %s" % GOLDEN_PATH)
	else:
		var old: Dictionary = golden.get("cases", {})
		_compare(old, now)

	_panel.queue_free()
	_finish()


func _compare(old: Dictionary, now: Dictionary) -> void:
	for k in now:
		if not old.has(k):
			_check("golden 有 %s" % k, false, "golden 缺這組")
			continue
		var a: Dictionary = old[k]
		var b: Dictionary = now[k]
		_check("%s 逐欄相等" % k,
			int(a.get("visible_count", -1)) == int(b["visible_count"]) \
			and String(a.get("visible_digest", "")) == String(b["visible_digest"]) \
			and int(a.get("label_count", -1)) == int(b["label_count"]) \
			and String(a.get("label_digest", "")) == String(b["label_digest"]),
			"golden=%s now=%s" % [str(a), str(b)])
	for k in old:
		if not now.has(k):
			_check("golden 的 %s 仍在現況中" % k, false, "現況缺這組")


func _digest(items: Array) -> String:
	## 把 rect 清單壓成穩定字串：按 id 排序，座標取到 3 位小數。
	var lines: Array = []
	for it in items:
		## visible_rects 的元素是 {id, rect}（Dictionary）；label_rects 的元素直接是 Rect2（無 id）。
		var id := "?"
		var r := Rect2()
		if typeof(it) == TYPE_DICTIONARY:
			id = String(it.get("id", "?"))
			r = it.get("rect", Rect2())
		elif typeof(it) == TYPE_RECT2:
			r = it
		else:
			continue
		lines.append("%s|%.3f,%.3f,%.3f,%.3f" % [id, r.position.x, r.position.y, r.size.x, r.size.y])
	lines.sort()
	var joined := "\n".join(lines)
	if joined == "":
		return "empty"
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(joined.to_utf8_buffer())
	return ctx.finish().hex_encode().substr(0, 16)


func _load_golden() -> Dictionary:
	var raw := FileAccess.get_file_as_string(GOLDEN_PATH)
	if raw == "":
		return {}
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[PANEL PASS] %s" % label)
	else:
		_fail += 1
		print("[PANEL FAIL] %s — %s" % [label, detail])


func _finish() -> void:
	print("[PANEL] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[PANEL] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)
