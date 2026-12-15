class_name InventoryPanel
extends CanvasLayer
## 背包與換裝：左邊 9 個裝備槽、右邊背包清單，滑鼠移到任何一件顯示完整詞條。
## 按 I 開關。

const SLOT_ORDER := ["weapon", "head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const SLOT_NAMES := {
	"weapon": "武器", "head": "頭", "body": "身", "neck": "首飾",
	"hand": "手", "leg": "腿", "shin": "護腿", "foot": "鞋", "cape": "披風",
}

var hero: Hero
var _root: Control
var _panel: PanelContainer
var _slots_box: VBoxContainer
var _bag_box: VBoxContainer
var _tip: PanelContainer
var _tip_label: Label


func _ready() -> void:
	layer = 20
	add_to_group("inventory")
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = _theme()
	add_child(_root)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.visible = false
	_panel.add_theme_stylebox_override("panel", _style(Color(0.04, 0.06, 0.09, 0.94)))
	center.add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	_panel.add_child(column)
	column.add_child(_label("裝備　·　I 關閉", 26, Color("#ffe9a8")))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 26)
	column.add_child(row)

	_slots_box = VBoxContainer.new()
	_slots_box.custom_minimum_size.x = 330
	_slots_box.add_theme_constant_override("separation", 4)
	row.add_child(_slots_box)

	_bag_box = VBoxContainer.new()
	_bag_box.custom_minimum_size.x = 380
	_bag_box.add_theme_constant_override("separation", 4)
	row.add_child(_bag_box)

	_tip = PanelContainer.new()
	_tip.visible = false
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.add_theme_stylebox_override("panel", _style(Color(0.02, 0.03, 0.05, 0.97)))
	_tip_label = _label("", 17, Color("#e6eefb"))
	_tip.add_child(_tip_label)
	_root.add_child(_tip)


func setup(target: Hero) -> void:
	hero = target
	if not hero.loadout_changed.is_connected(refresh):
		hero.loadout_changed.connect(refresh)
	refresh()


func toggle() -> void:
	_panel.visible = not _panel.visible
	if _panel.visible:
		refresh()
	else:
		hide_tip()


func show_tip(item: Dictionary) -> void:
	_tip_label.text = describe(item)
	_tip_label.add_theme_color_override("font_color", item["color"])
	_tip.visible = true
	_tip.reset_size()
	var view := _root.get_viewport_rect().size
	_tip.global_position = Vector2(view.x - _tip.size.x - 40.0, view.y - _tip.size.y - 40.0)


func hide_tip() -> void:
	_tip.visible = false


func refresh() -> void:
	if hero == null:
		return
	for child in _slots_box.get_children():
		child.queue_free()
	for slot_name in SLOT_ORDER:
		var item: Dictionary = hero.loadout.get(slot_name, {})
		_slots_box.add_child(_row(SLOT_NAMES[slot_name], item, false))

	for child in _bag_box.get_children():
		child.queue_free()
	_bag_box.add_child(_label("背包（%d / 24）　點一下穿上" % hero.bag.size(), 18, Color("#9fb3c8")))
	if hero.bag.is_empty():
		_bag_box.add_child(_label("空的　·　清空一波後會掉落裝備", 17, Color("#6f8194")))
		return
	for item in hero.bag:
		_bag_box.add_child(_row("", item, true))


func describe(item: Dictionary) -> String:
	## 完整詞條說明：品級、部位、武器傷害、每條詞條、神話效果。
	var lines: Array[String] = []
	lines.append("%s　%s" % [item["grade_name"], item["name"]])
	lines.append("部位：%s" % SLOT_NAMES.get(item["slot"], "?"))
	if item.has("damage"):
		lines.append("武器傷害 +%d（基礎）" % int(item["damage"]))
	for affix in item["affixes"]:
		var table: Dictionary = Equipment.AFFIXES[affix]
		var amount := int(item["affixes"][affix])
		var suffix := "" if affix in Balance.AFFIX_FLAT else "%"
		lines.append("%s +%d%s" % [table["name"], amount, suffix])
	if String(item["mythic"]) != "":
		lines.append("神話：%s" % Equipment.MYTHIC_AFFIXES[item["mythic"]]["desc"])
	return "\n".join(lines)


func _row(slot_title: String, item: Dictionary, clickable: bool) -> Control:
	var text := "（空）"
	var color := Color("#5d6f82")
	if not item.is_empty():
		text = String(item["name"])
		color = item["color"]
	var button := Button.new()
	button.flat = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = "%s  %s" % [slot_title, text] if slot_title != "" else "  " + text
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	if item.is_empty():
		button.disabled = true
		return button
	button.mouse_entered.connect(func() -> void: show_tip(item))
	button.mouse_exited.connect(hide_tip)
	if clickable:
		button.pressed.connect(func() -> void:
			hero.equip(item)
			refresh()
		)
	return button


func _theme() -> Theme:
	var theme := Theme.new()
	var font: Font = load("res://assets/fonts/NotoSansTC-Variable.ttf")
	if font != null:
		theme.default_font = font
	theme.default_font_size = 19
	return theme


func _style(color: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(10)
	box.set_content_margin_all(18)
	box.border_color = Color(0.32, 0.45, 0.6, 0.7)
	box.set_border_width_all(1)
	return box


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
