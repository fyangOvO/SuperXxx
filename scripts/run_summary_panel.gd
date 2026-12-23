class_name RunSummaryPanel
extends CanvasLayer
## 局間結算：一局打完顯示本局精華明細，按「開始下一局」或空白鍵繼續。

signal continue_requested

var _panel: PanelContainer
var _box: VBoxContainer
var _button: Button


func _ready() -> void:
	layer = 18
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _theme()
	add_child(root)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.add_theme_stylebox_override("panel", _style())
	center.add_child(_panel)

	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	_panel.add_child(_box)


func show_summary(finished_name: String, parts: Dictionary, gain: int) -> void:
	for child in _box.get_children():
		child.queue_free()

	_box.add_child(_label(finished_name + " 完成", 30, Color("#ffe9a8")))
	_box.add_child(_label("清波　%d 波　+%d" % [int(parts.get("waves", 0)), int(parts.get("clear", 0))], 20, Color("#9fe8ff")))
	_box.add_child(_label("通關　+%d" % int(parts.get("win", 0)), 20, Color("#9fe8ff")))
	if int(parts.get("flawless", 0)) > 0:
		_box.add_child(_label("全程未破水晶　+%d" % int(parts.get("flawless", 0)), 20, Color("#9fe8ff")))
	_box.add_child(_label("本局獲得　+%d 精華" % gain, 24, Color("#ffd166")))
	_box.add_child(_label("現有精華　%d" % Meta.essence, 18, Color("#9fb3c8")))

	_button = UiTheme.make_button("開始下一局（空白鍵）", Vector2(320, 52))
	_button.pressed.connect(_on_continue)
	_box.add_child(_button)

	_panel.visible = true


func is_showing() -> bool:
	return _panel.visible


func close() -> void:
	_panel.visible = false


func _on_continue() -> void:
	continue_requested.emit()


func _theme() -> Theme:
	return UiTheme.theme()


func _style() -> StyleBoxTexture:
	return UiTheme.panel()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
