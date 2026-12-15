class_name LoadoutPanel
extends CanvasLayer
## 開局配置：每座附屬箭塔選 1 元素 + 1 強化。開波後鎖定。

const ELEMENTS := ["無", "火", "冰", "雷", "毒", "風", "光", "暗"]
const ENHANCES := ["無", "破刃", "擊退", "穿透", "數量"]

var _towers: Array[ArrowTower] = []
var _box: VBoxContainer
var _element_buttons: Array[Button] = []
var _enhance_buttons: Array[Button] = []


func setup(towers: Array[ArrowTower]) -> void:
	_towers = towers
	_rebuild()


func _ready() -> void:
	layer = 12
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	var holder := MarginContainer.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_theme_constant_override("margin_bottom", 150)
	root.add_child(holder)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.alignment = BoxContainer.ALIGNMENT_END
	holder.add_child(column)

	var centered := HBoxContainer.new()
	centered.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centered.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(centered)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.08, 0.13, 0.9)
	style.border_color = Color(0.31, 0.55, 0.75, 0.8)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	centered.add_child(panel)

	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	panel.add_child(_box)


func _make_theme() -> Theme:
	var theme := Theme.new()
	var font := load("res://assets/fonts/NotoSansTC-Variable.ttf")
	if font != null:
		theme.default_font = font
	theme.default_font_size = 18
	return theme


func _rebuild() -> void:
	_element_buttons.clear()
	_enhance_buttons.clear()
	for child in _box.get_children():
		child.queue_free()

	var title := Label.new()
	title.text = "開局配置　·　開波後鎖定"
	title.add_theme_color_override("font_color", Color("#ffd166"))
	_box.add_child(title)

	for i in _towers.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_box.add_child(row)

		var tag := Label.new()
		tag.text = "塔 %d" % (i + 1)
		tag.custom_minimum_size = Vector2(58, 0)
		row.add_child(tag)

		var element_button := _make_cycle_button(i, true)
		row.add_child(element_button)
		_element_buttons.append(element_button)

		var enhance_button := _make_cycle_button(i, false)
		row.add_child(enhance_button)
		_enhance_buttons.append(enhance_button)

	_refresh_labels()


func _make_cycle_button(index: int, is_element: bool) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(150, 34)
	button.pressed.connect(_on_cycle.bind(index, is_element))
	return button


func _on_cycle(index: int, is_element: bool) -> void:
	if index >= _towers.size():
		return
	var tower := _towers[index]
	if is_element:
		var current_element := maxi(ELEMENTS.find(tower.element), 0)
		var next_element: String = ELEMENTS[(current_element + 1) % ELEMENTS.size()]
		tower.setup("" if next_element == "無" else next_element, tower.enhance)
	else:
		var current_enhance := maxi(ENHANCES.find(tower.enhance), 0)
		var next_enhance: String = ENHANCES[(current_enhance + 1) % ENHANCES.size()]
		tower.setup(tower.element, "" if next_enhance == "無" else next_enhance)
	_refresh_labels()
	Sfx.play("ui_click", -14.0)


func _refresh_labels() -> void:
	for i in _towers.size():
		var tower := _towers[i]
		if i < _element_buttons.size():
			var element_name := "無" if tower.element == "" else tower.element
			_element_buttons[i].text = "元素：" + element_name
			_element_buttons[i].add_theme_color_override("font_color", Elements.color(element_name))
		if i < _enhance_buttons.size():
			_enhance_buttons[i].text = "強化：" + ("無" if tower.enhance == "" else tower.enhance)
