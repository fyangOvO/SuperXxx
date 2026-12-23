class_name ThemeSelectPanel
extends CanvasLayer
## 主題選擇：開局列出所有啟用主題，點選後切換 campaign 並開始。
## 只有一個主題時不顯示（向後相容，直接進森林）。

signal theme_chosen(theme_id: String)

var _panel: PanelContainer
var _box: VBoxContainer
var _buttons: Dictionary = {}


func _ready() -> void:
	layer = 30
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
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)


func show_if_multiple() -> bool:
	var ids: Array[String] = ThemeCatalog.available_theme_ids()
	if ids.size() <= 1:
		return false
	_show(ids)
	return true


func _show(ids: Array[String]) -> void:
	for child in _box.get_children():
		child.queue_free()
	_buttons.clear()
	_box.add_child(_label("選擇主題", 28, Color("#ffe9a8")))
	_box.add_child(_label("共 %d 個可玩主題" % ids.size(), 16, Color("#9fb3c8")))

	for theme_id in ids:
		var button := UiTheme.make_button(ThemeCatalog.theme_display_name(theme_id), Vector2(360, 52))
		button.pressed.connect(_on_theme_pressed.bind(theme_id))
		_box.add_child(button)
		_buttons[theme_id] = button

	_panel.visible = true


func is_showing() -> bool:
	return _panel.visible


func close() -> void:
	_panel.visible = false


func _on_theme_pressed(theme_id: String) -> void:
	close()
	theme_chosen.emit(theme_id)


func _theme() -> Theme:
	return UiTheme.theme()


func _style() -> StyleBoxTexture:
	return UiTheme.panel()


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
