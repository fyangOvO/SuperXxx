class_name EventPanel
extends CanvasLayer
## 波間隨機事件：一則情境描述 + 2~3 個選項。

signal chosen(option: Dictionary)

var _root: Control
var _title: Label
var _desc: Label
var _options_box: VBoxContainer


func _ready() -> void:
	layer = 19
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = _theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style())
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 520
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 30)
	_title.add_theme_color_override("font_color", Color("#ffe9a8"))
	column.add_child(_title)

	_desc = Label.new()
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.add_theme_font_size_override("font_size", 19)
	_desc.add_theme_color_override("font_color", Color("#b9c9da"))
	column.add_child(_desc)

	_options_box = VBoxContainer.new()
	_options_box.add_theme_constant_override("separation", 10)
	column.add_child(_options_box)


func show_event(event: Dictionary) -> void:
	_title.text = String(event["title"])
	_desc.text = String(event["desc"])
	for child in _options_box.get_children():
		child.queue_free()
	for option in event["options"]:
		_options_box.add_child(_option_button(option))
	visible = true


func _option_button(option: Dictionary) -> Control:
	var button := Button.new()
	button.text = "%s\n%s" % [option["label"], option["text"]]
	button.add_theme_font_size_override("font_size", 19)
	button.custom_minimum_size = Vector2(0, 72)
	UiTheme.style_button(button)
	button.pressed.connect(func() -> void:
		visible = false
		chosen.emit(option)
	)
	return button


func _theme() -> Theme:
	return UiTheme.theme()


func _style() -> StyleBoxTexture:
	return UiTheme.panel()
