extends SceneTree
## probe_boot.gd — 專案啟動自檢探針（headless）
##
## 用途：確認 project.godot 宣告的 11 個 autoload 在 headless 下全部就位、名稱與順序與宣告一致，
##       並順手釘住 ADR-001 的三個渲染基線設定（I-1／I-2／I-5 的可讀版本）。
## 跑法：godot --headless --path . -s tools/probes/probe_boot.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。
##
## 為什麼用 call_deferred：`-s`（--script）模式下本腳本的 `_init()` 先於引擎把 autoload 掛進 root，
## 在 `_init()` 裡查 `root.get_node_or_null("Meta")` 一定查不到。延到第一個 idle frame 才查。

const EXPECTED_AUTOLOADS := [
	"Sfx", "Music", "Meta", "ThemeCatalog", "Balance", "Fx",
	"SkillFx", "ThemeCombat", "UiTheme", "UiTrans", "WindowParker",
]

## 啟動後必須存在的公開方法（各選 1 個一級入口；只做「有這個 method」的存在性檢查，不呼叫）。
const REQUIRED_METHODS := {
	"Sfx": ["play"],
	"Music": ["set_battle"],
	"Meta": ["rank_of", "has_feature", "bonus_pct", "rank_up"],
	"ThemeCatalog": ["available_theme_ids", "theme_count", "select_theme"],
	"Balance": ["value", "total_pct"],
	"Fx": ["has_effect", "impact"],
	"SkillFx": ["play"],
	"ThemeCombat": ["current_fx", "grant_fx_id"],
	"UiTheme": ["make_button"],
	"UiTrans": ["is_busy"],
	"WindowParker": ["_ready"],
}

var _pass := 0
var _fail := 0
var _warn := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	print("[BOOT] engine=%s  renderer=%s  display=%s" % [
		str(Engine.get_version_info().get("string", "?")),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "?")),
		DisplayServer.get_name(),
	])

	var declared := _declared_autoloads()
	_check("project.godot 宣告 %d 個 autoload" % EXPECTED_AUTOLOADS.size(),
		declared.size() == EXPECTED_AUTOLOADS.size(),
		"實際 %d: %s" % [declared.size(), str(declared)])
	_check("autoload 名稱與順序與預期一致", declared == EXPECTED_AUTOLOADS,
		"declared=%s" % str(declared))

	## 逐一確認「真的被實例化並掛在 root 下」
	for name in EXPECTED_AUTOLOADS:
		var node := get_root().get_node_or_null(NodePath(name))
		_check("autoload 就位：%s" % name, node != null,
			"root 下找不到節點；root 子節點=%s" % str(_child_names()))

	## 公開方法存在性（缺 method 通常代表 script 載入失敗或改名）
	for name in REQUIRED_METHODS:
		var node := get_root().get_node_or_null(NodePath(name))
		if node == null:
			continue  # 上一段已 FAIL，不重複計分
		for method in REQUIRED_METHODS[name]:
			if method == "_ready":
				continue
			_check("%s.%s() 存在" % [name, method], node.has_method(method),
				"節點 class=%s" % node.get_class())

	## ADR-001 渲染基線（唯讀；不改設定）
	_check("renderer == gl_compatibility（ADR-001 I-1）",
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")) == "gl_compatibility",
		"值=%s" % str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")))
	_check("config/features 含 gl_compatibility（ADR-001 I-1）",
		"gl_compatibility" in str(ProjectSettings.get_setting("application/config/features", "")),
		"值=%s" % str(ProjectSettings.get_setting("application/config/features", "")))
	_check("default_texture_filter == 0（nearest，ADR-001 I-2）",
		int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter", -1)) == 0,
		"值=%s" % str(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter", -1)))
	_check("stretch/mode == canvas_items（ADR-001 I-5）",
		str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items",
		"值=%s" % str(ProjectSettings.get_setting("display/window/stretch/mode", "")))

	print("[BOOT] RESULT pass=%d fail=%d warn=%d" % [_pass, _fail, _warn])
	print("[BOOT] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[BOOT PASS] %s" % label)
	else:
		_fail += 1
		print("[BOOT FAIL] %s — %s" % [label, detail])


func _declared_autoloads() -> Array:
	## 直接讀 project.godot 的 [autoload] 段，保留宣告順序（引擎也是照這個順序掛載）。
	## 不用 ProjectSettings.get_property_list() 是因為它的回傳順序不保證與宣告順序一致。
	var out: Array = []
	var f := FileAccess.open("res://project.godot", FileAccess.READ)
	if f == null:
		return out
	var in_section := false
	while not f.eof_reached():
		var line := f.get_line().strip_edges()
		if line.begins_with("["):
			in_section = (line == "[autoload]")
			continue
		if not in_section or line.is_empty() or line.begins_with(";"):
			continue
		var eq := line.find("=")
		if eq <= 0:
			continue
		out.append(line.substr(0, eq).strip_edges())
	f.close()
	return out


func _child_names() -> Array:
	var names: Array = []
	for child in get_root().get_children():
		names.append(child.name)
	return names
