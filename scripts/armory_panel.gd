class_name ArmoryPanel
extends CanvasLayer
## 軍械庫（第九主幹）：花水晶精華解鎖裝備槽、品級上限、詞條強度、重鑄、套裝、第二武器。
## 按 K 開關。局外成長，解鎖後立即套用到本局。

const BRANCHES := [
	{"title": "裝備槽", "ids": ["armory_slot_1", "armory_slot_2", "armory_slot_3"]},
	{"title": "品級上限", "ids": ["armory_grade_1", "armory_grade_2", "armory_grade_3", "armory_grade_4"]},
	{"title": "詞條強度", "ids": ["armory_affix_1", "armory_affix_2"]},
	{"title": "重鑄", "ids": ["armory_reforge_1", "armory_reforge_2"]},
	{"title": "套裝", "ids": ["armory_set_1"]},
	{"title": "第二武器", "ids": ["armory_second_weapon"]},
]

var hero: Hero
var _root: Control
var _panel: PanelContainer
var _box: VBoxContainer
var _essence_label: Label
var _status_label: Label


func _ready() -> void:
	layer = 21
	add_to_group("armory")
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
	_panel.add_theme_stylebox_override("panel", _style())
	center.add_child(_panel)

	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	_panel.add_child(_box)


func setup(target: Hero) -> void:
	hero = target
	refresh()


func toggle() -> void:
	_panel.visible = not _panel.visible
	if _panel.visible:
		refresh()


func refresh() -> void:
	if _box == null:
		return
	for child in _box.get_children():
		child.queue_free()

	_box.add_child(_label("軍械庫　·　水晶精華 %d　·　K 關閉" % Meta.essence, 25, Color("#ffe9a8")))
	_status_label = _label(_status_text(), 17, Color("#9fb3c8"))
	_box.add_child(_status_label)

	for branch in BRANCHES:
		_box.add_child(_label(String(branch["title"]), 20, Color("#7fc4ff")))
		for id in branch["ids"]:
			_box.add_child(_node_button(String(id)))


func _status_text() -> String:
	return "已解鎖槽位 %d / 9　·　品級上限 %s　·　詞條強度 %+d%%" % [
		Meta.gear_slots().size(),
		Equipment.GRADE_NAMES[Meta.grade_cap()],
		int(round((Meta.affix_scale() - 1.0) * 100.0)),
	]


func _node_button(id: String) -> Control:
	var node := CrystalTree.node_data(id)
	var cost := int(node.get("cost", 0))
	var unlocked := Meta.is_unlocked(id)
	var available := Meta.can_unlock(id)
	var color := Color("#7ee08a")
	if not unlocked:
		color = Color("#ffd166") if available else Color("#6f8194")

	var button := Button.new()
	button.flat = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(720, 0)
	button.text = "　%s　·　%s　·　%s" % [
		String(node.get("name", id)),
		String(node.get("desc", "")),
		"已解鎖" if unlocked else "%d 精華" % cost,
	]
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", color)
	button.disabled = unlocked or not available
	button.pressed.connect(_on_unlock.bind(id))
	return button


func _on_unlock(id: String) -> void:
	if not Meta.unlock(id):
		return
	Sfx.play("ui_click", -6.0)
	if hero != null:
		Balance.apply_equipment(hero.loadout)
		hero.refresh_stats()
	refresh()


func _theme() -> Theme:
	var theme := Theme.new()
	var font: Font = load("res://assets/fonts/NotoSansTC-Variable.ttf")
	if font != null:
		theme.default_font = font
	theme.default_font_size = 18
	return theme


func _style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.04, 0.06, 0.09, 0.95)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(22)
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
