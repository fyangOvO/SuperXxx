extends SceneTree
## probe_face_snapshot.gd — 公開面快照探針（headless）
##
## 用途：把 scripts/*.gd 的「對外可見面」（extends／class_name／signal／public const／
##       @export var／public var／public func 簽名）抽成一張純文字快照 `tools/probes/face_snapshot.txt`。
##       它是 ADR-005 I-22「拆分零行為變更、公開面只增不改」的 diff 基準：
##       `talent_chart.gd` 拆三檔、`hero.gd` 拆兩檔之後，這張快照的 **既有行必須一字不差**，
##       只允許「新增行」（新檔的 block）與「同檔內純私有實作搬移」。
##
## 跑法：
##   godot --headless --path . -s tools/probes/probe_face_snapshot.gd            # 有快照 → 比對
##   godot --headless --path . -s tools/probes/probe_face_snapshot.gd -- --write # 重錄快照
##   （快照不存在時自動進入 write 模式）
## 退出碼：0 = 相符（或剛寫入）；1 = 有差異。
##
## 為什麼用「文字掃描」而不是反射：探針要能在「拆檔之前」就釘住面，而反射只能看到已經 load 進來的
## 腳本（且 headless 下 `-s` 的 class 載入順序不保證）。文字掃描不執行任何被測檔，最不容易偽綠。
##
## 抽哪些（且只抽這些）：
##   - `extends <X>`（頂層第一行）
##   - `class_name <X>`
##   - `signal <name>(...)`
##   - `const <NAME>`（公開，即在常數名不以 `_` 開頭）
##   - `@export var <name>[: type]`（@export 一律視為公開，即使以 `_` 開頭）
##   - `var <name>[: type]`（公開，即不以 `_` 開頭；不抽初始值——初始值是可變實作）
##   - `func <name>(<args>) [-> <type>]`（公開，即不以 `_` 開頭）
## **不抽**：私有 func／私有 var（`_` 開頭）、函式體、型別推導的 `:=` 右側、檔案內註解。

const SCRIPTS_DIR := "res://scripts"
const SNAPSHOT_PATH := "res://tools/probes/face_snapshot.txt"
const FORMAT_VERSION := 1

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var user_args := OS.get_cmdline_user_args()
	var force_write: bool = ("--write" in user_args)
	var exists := FileAccess.file_exists(SNAPSHOT_PATH)
	var write_mode: bool = force_write or not exists
	if not exists:
		print("[FACE] 快照不存在 → 自動進入 write 模式（第一次錄值）")
	elif force_write:
		print("[FACE] --write 指定 → 重錄快照")

	var files := _script_files()
	_check("掃到 scripts/*.gd 檔案", files.size() > 0, "files=%d" % files.size())

	var blocks: Array = []
	for rel in files:
		blocks.append(_block_for(rel))
	var text := _render(blocks)

	if write_mode:
		var f := FileAccess.open(SNAPSHOT_PATH, FileAccess.WRITE)
		if f == null:
			print("[FACE FAIL] 無法寫入 %s" % SNAPSHOT_PATH)
			quit(1)
			return
		f.store_string(text)
		f.close()
		print("[FACE] 已寫入 %s（%d 檔 · %d 行）" % [SNAPSHOT_PATH, blocks.size(), text.count("\n")])
	else:
		var prev := FileAccess.get_file_as_string(SNAPSHOT_PATH)
		if prev == text:
			_check("快照與現況逐字相等（%d 檔）" % blocks.size(), true)
		else:
			_check("快照與現況逐字相等（%d 檔）" % blocks.size(), false,
				_diff_summary(prev, text))
			print("[FACE] 若差異是「預期的公開面變更」，請用 --write 重錄並在 Story 裡寫明原因。")

	print("[FACE] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[FACE] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[FACE PASS] %s" % label)
	else:
		_fail += 1
		print("[FACE FAIL] %s — %s" % [label, detail])


func _script_files() -> Array:
	var out: Array = []
	var d := DirAccess.open(SCRIPTS_DIR)
	if d == null:
		return out
	d.list_dir_begin()
	var name := d.get_next()
	while name != "":
		if not d.current_is_dir() and name.ends_with(".gd"):
			out.append("%s/%s" % [SCRIPTS_DIR, name])
		name = d.get_next()
	d.list_dir_end()
	out.sort()
	return out


func _block_for(rel: String) -> Dictionary:
	var src := FileAccess.get_file_as_string(rel)
	var lines := src.split("\n")
	var ext := ""
	var cls := ""
	var signals: Array = []
	var consts: Array = []
	var exports: Array = []
	var vars: Array = []
	var funcs: Array = []
	var pending_export := false

	for raw in lines:
		## 只看「檔頂層」的成員（縮排為 0）——函式內的區域 `var`／`const` 不是公開面，
		## 把它們收進快照會讓「改個區域變數名」也觸發快照不符，拆檔時會變成假警報。
		var line: String = raw.strip_edges()
		## 只看縮排為 0 的行（檔案 CRLF／LF 混雜，所以不能拿 raw != strip(raw) 來判——尾端的 \r 會被剝掉）
		if raw.lstrip(" \t").length() != raw.length():
			continue
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("@export"):
			pending_export = true
			continue
		if line.begins_with("class_name "):
			cls = _norm("class_name " + line.substr("class_name ".length()).strip_edges())
			continue
		if line.begins_with("extends ") and ext == "":
			ext = _norm(line)
			continue
		if line.begins_with("signal "):
			signals.append(_norm(line))
			continue
		if line.begins_with("const "):
			var cname := _ident_after(line, "const ")
			if cname != "" and not cname.begins_with("_"):
				consts.append("const %s" % cname)
			continue
		if line.begins_with("var "):
			var v := _var_line(line)
			if v != "":
				if pending_export:
					exports.append("@export " + v)
				elif not v.begins_with("var _"):
					vars.append(v)
			pending_export = false
			continue
		if line.begins_with("func ") or line.begins_with("static func "):
			var fn_line := _func_line(line)
			if fn_line != "":
				var fname := _ident_after(fn_line, "func ")
				if fname != "" and not fname.begins_with("_"):
					funcs.append(fn_line)
			continue
		if not line.begins_with("@") and not line.begins_with(")"):
			pending_export = false

	signals.sort()
	consts.sort()
	vars.sort()
	funcs.sort()
	return {
		"rel": rel,
		"extends": ext,
		"class_name": cls,
		"signals": signals,
		"consts": consts,
		"exports": exports,
		"vars": vars,
		"funcs": funcs,
	}


func _render(blocks: Array) -> String:
	var out: PackedStringArray = []
	out.append("# face_snapshot · scripts/*.gd 的公開面快照 · 由 tools/probes/probe_face_snapshot.gd 自動生成")
	out.append("# format_version: %d" % FORMAT_VERSION)
	out.append("# 為 ADR-005 I-22「公開面只增不改」的 diff 基準；手改這張檔等於改驗收口徑。")
	for b in blocks:
		out.append("")
		out.append("## %s" % b["rel"])
		if b["extends"] != "":
			out.append("  %s" % b["extends"])
		if b["class_name"] != "":
			out.append("  %s" % b["class_name"])
		for s in b["signals"]:
			out.append("  %s" % s)
		for c in b["consts"]:
			out.append("  %s" % c)
		for e in b["exports"]:
			out.append("  %s" % e)
		for v in b["vars"]:
			out.append("  %s" % v)
		for fn in b["funcs"]:
			out.append("  %s" % fn)
		if b["signals"].is_empty() and b["consts"].is_empty() and b["exports"].is_empty() \
				and b["vars"].is_empty() and b["funcs"].is_empty():
			out.append("  （無公開成員）")
	return "\n".join(out) + "\n"


func _norm(s: String) -> String:
	## 壓縮空白但保留字串內容：只用於簽名級文字，夠用且穩定。
	return s.replace("\t", " ").strip_edges()


func _ident_after(line: String, kw: String) -> String:
	var rest := line.substr(kw.length()).strip_edges()
	var i := 0
	while i < rest.length():
		var ch := rest[i]
		if ch == " " or ch == ":" or ch == "(" or ch == "=" or ch == "[":
			break
		i += 1
	return rest.substr(0, i)


func _var_line(line: String) -> String:
	## `var name: Type = 1` → `var name: Type`（丟初始值：初始值是可變實作，會讓快照對拆檔過度敏感）
	var rest := line.substr(4).strip_edges()
	var stop := rest.find("=")
	if stop >= 0:
		rest = rest.substr(0, stop).strip_edges()
	# 去掉 `:=` 留下的尾巴（`var x := 1` → `var x`）
	rest = rest.strip_edges()
	# `var x := 1` 在截掉 `=` 之後會剩 `x :` → 去掉尾端的冒號（否則快照會出現 `var x :`）
	if rest.ends_with(":"):
		rest = rest.substr(0, rest.length() - 1).strip_edges()
	return _norm("var " + rest)


func _func_line(line: String) -> String:
	## `func foo(a: int, b := 2) -> bool:` → `func foo(a: int, b := 2) -> bool`
	var l := line
	if l.begins_with("static func "):
		l = "func " + l.substr("static func ".length())
	var rest := l.substr(5).strip_edges()
	# 去掉結尾冒號
	if rest.ends_with(":"):
		rest = rest.substr(0, rest.length() - 1).strip_edges()
	# 截到第一個 `(` 配對的 `)`（函式預設值不會含括號，但保險起見配對）
	var depth := 0
	var close_idx := -1
	var i := rest.find("(")
	if i < 0:
		return ""
	while i < rest.length():
		var ch := rest[i]
		if ch == "(":
			depth += 1
		elif ch == ")":
			depth -= 1
			if depth == 0:
				close_idx = i
				break
		i += 1
	if close_idx < 0:
		return ""
	var sig := rest.substr(0, close_idx + 1)
	var tail := rest.substr(close_idx + 1).strip_edges()
	if tail.begins_with("->"):
		sig += " " + _norm(tail)
	return _norm("func " + sig)


func _diff_summary(prev: String, now: String) -> String:
	var a := prev.split("\n")
	var b := now.split("\n")
	var removed: Array = []
	var added: Array = []
	for l in a:
		if l != "" and not (l in b):
			removed.append(l)
	for l in b:
		if l != "" and not (l in a):
			added.append(l)
	var msg := "多出 %d 行 / 少了 %d 行" % [added.size(), removed.size()]
	for l in removed.slice(0, 8):
		msg += "\n      − %s" % l
	for l in added.slice(0, 8):
		msg += "\n      + %s" % l
	return msg
