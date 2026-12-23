class_name StoryDialogue
extends CanvasLayer
## 資料驅動劇情對話（替代 Dialogue Manager 的最小自寫實作，無外部授權依賴）。
## 讀 data/ui/dialogue.json：逐字打字、立繪徽記、選項分支與動作信號。

signal finished(script_id: String)
signal action_selected(action: String)

const DIALOGUE_PATH := "res://data/ui/dialogue.json"
const HERO_ART_PATH := "res://assets/ui/hero_portrait_cutout_pixel.png"  ## A 方向半身立繪（UiTheme.hero_art 提供回退鏈）
const CHAR_PER_SEC := 44.0

var _scripts: Dictionary = {}
var _lines: Array = []
var _index := 0
var _full_text := ""
var _shown := 0
var _typing := false
var _current_id := ""
var _visible := false

var _root: Control
var _panel: PanelContainer
var _speaker: Label
var _body: Label
var _portrait: TextureRect
var _illustration: TextureRect
var _choices: VBoxContainer
var _hint: Label


func _ready() -> void:
	layer = 45
	_load_data()
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	# 英雄台詞顯示 A 方向半身立繪（硬邊限色、最近鄰貼圖，與像素對話框同層）
	var half_art := UiTheme.hero_art(true)
	if half_art != null:
		_illustration = TextureRect.new()
		_illustration.texture = half_art
		_illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_illustration.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_illustration.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_illustration.position = Vector2(1118, 27)
		_illustration.size = Vector2(450, 675)
		_root.add_child(_illustration)
		_illustration.visible = false

	var holder := MarginContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_theme_constant_override("margin_left", 70)
	holder.add_theme_constant_override("margin_right", 70)
	holder.add_theme_constant_override("margin_bottom", 52)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(holder)

	var align := VBoxContainer.new()
	align.alignment = BoxContainer.ALIGNMENT_END
	align.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(align)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiTheme.dialogue())
	align.add_child(_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_panel.add_child(row)

	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(96, 96)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_portrait)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	row.add_child(column)

	_speaker = UiTheme.make_label("", 22, UiTheme.COLOR["gold_hi"], "ui")
	column.add_child(_speaker)

	var div := TextureRect.new()
	div.texture = UiTheme.texture("divider.png")
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(div)

	_body = UiTheme.make_label("", 20, UiTheme.COLOR["text"], "body")
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(620, 62)
	column.add_child(_body)

	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 8)
	column.add_child(_choices)

	_hint = UiTheme.make_label("空白 / Enter 繼續　·　1–4 選選項", 14, UiTheme.COLOR["muted"], "ui")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_hint)

	_root.visible = false


func _load_data() -> void:
	var file := FileAccess.open(DIALOGUE_PATH, FileAccess.READ)
	if file == null:
		push_warning("[StoryDialogue] 找不到 %s" % DIALOGUE_PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_scripts = parsed.get("scripts", {})


func has_script(script_id: String) -> bool:
	return _scripts.has(script_id)


func is_showing() -> bool:
	return _visible


func play(script_id: String) -> bool:
	if not _scripts.has(script_id):
		push_warning("[StoryDialogue] 未註冊劇本：%s" % script_id)
		return false
	_lines = _scripts[script_id]
	if not (_lines is Array) or _lines.is_empty():
		return false
	_current_id = script_id
	_index = 0
	_visible = true
	_root.visible = true
	_show_line()
	return true


func close() -> void:
	_visible = false
	_root.visible = false
	_typing = false
	finished.emit(_current_id)


func _show_line() -> void:
	for child in _choices.get_children():
		child.queue_free()
	if _index >= _lines.size():
		close()
		return
	var line: Dictionary = _lines[_index]
	_speaker.text = String(line.get("speaker", ""))
	_full_text = String(line.get("text", ""))
	_shown = 0
	_typing = true
	_body.text = ""
	var portrait_key := String(line.get("portrait", "crystal"))
	var use_art := _illustration != null and portrait_key == "hero"
	_portrait.visible = not use_art
	if _illustration != null:
		_illustration.visible = use_art
	if not use_art:
		_portrait.texture = UiTheme.texture("icon_%s.png" % portrait_key)
		if _portrait.texture == null:
			_portrait.texture = UiTheme.texture("emblem_crystal.png")
	var options: Array = line.get("choices", [])
	_hint.text = "空白 / Enter 繼續" if options.is_empty() else "1–%d 選擇回覆" % options.size()


func _process(delta: float) -> void:
	if not _visible or not _typing:
		return
	_shown = mini(_full_text.length(), _shown + int(CHAR_PER_SEC * delta) + 1)
	_body.text = _full_text.substr(0, _shown)
	if _shown >= _full_text.length():
		_typing = false
		_build_choices()


func _build_choices() -> void:
	var line: Dictionary = _lines[_index]
	var options: Array = line.get("choices", [])
	for i in options.size():
		var opt: Dictionary = options[i]
		var button := UiTheme.make_button("%d. %s" % [i + 1, String(opt.get("text", ""))],
			Vector2(520, 48), UiTheme.COLOR["text"])
		button.add_theme_font_size_override("font_size", 18)
		var action := String(opt.get("action", ""))
		button.pressed.connect(func() -> void:
			Sfx.play("ui_click", -8.0)
			action_selected.emit(action)
			close()
		)
		_choices.add_child(button)


func _input(event: InputEvent) -> void:
	if not _visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var code: int = event.keycode
		if code == KEY_SPACE or code == KEY_ENTER or code == KEY_KP_ENTER:
			get_viewport().set_input_as_handled()
			_advance()
			return
		if code >= KEY_1 and code <= KEY_4 and not _typing:
			var line: Dictionary = _lines[_index]
			var options: Array = line.get("choices", [])
			var idx: int = code - KEY_1
			if idx < options.size():
				get_viewport().set_input_as_handled()
				var opt: Dictionary = options[idx]
				Sfx.play("ui_click", -8.0)
				action_selected.emit(String(opt.get("action", "")))
				close()


func _advance() -> void:
	if _typing:
		_shown = _full_text.length()
		_body.text = _full_text
		_typing = false
		_build_choices()
		return
	var line: Dictionary = _lines[_index]
	if not line.get("choices", []).is_empty():
		return
	var next_idx := int(line.get("next", _index + 1))
	if next_idx < 0:
		close()
	else:
		_index = next_idx
		_show_line()
