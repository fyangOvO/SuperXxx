class_name CardPanel
extends CanvasLayer
## 波間三選一：三張卡片橫排，點一張套用後關閉。

signal picked(card: Dictionary)

var _root: Control
var _box: HBoxContainer
var _title: Label
var _offers: Array = []


func _ready() -> void:
	layer = 19
	visible = false
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = _theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 26)
	center.add_child(column)

	_title = Label.new()
	_title.text = "選一張"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 30)
	_title.add_theme_color_override("font_color", Color("#ffe9a8"))
	column.add_child(_title)

	_box = HBoxContainer.new()
	_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_theme_constant_override("separation", 22)
	column.add_child(_box)


func show_cards(offers: Array, wave_no: int) -> void:
	_offers = offers
	for child in _box.get_children():
		child.queue_free()
	_title.text = "第 %d 波清空　·　選一張（1 / 2 / 3）" % wave_no
	for card in offers:
		_box.add_child(_card(card))
	visible = true


func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var index: int = event.keycode - KEY_1
	if index >= 0 and index < _offers.size():
		_pick(_offers[index])


func _card(card: Dictionary) -> Control:
	var tier: int = card["tier"]
	var color: Color = Cards.TIER_COLORS[tier]
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(250, 190)
	panel.add_theme_stylebox_override("panel", _style(color))

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var title := Label.new()
	title.text = String(card["name"])
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", color)
	column.add_child(title)

	var body := Label.new()
	body.text = String(card["desc"])
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 19)
	body.add_theme_color_override("font_color", Color("#dbe6f2"))
	column.add_child(body)

	panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_pick(card)
	)
	return panel


func _pick(card: Dictionary) -> void:
	visible = false
	picked.emit(card)


func _theme() -> Theme:
	var theme := Theme.new()
	var font: Font = load("res://assets/fonts/NotoSansTC-Variable.ttf")
	if font != null:
		theme.default_font = font
	theme.default_font_size = 19
	return theme


func _style(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.07, 0.10, 0.96)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(4)
	box.border_color = color
	box.set_border_width_all(2)
	return box
