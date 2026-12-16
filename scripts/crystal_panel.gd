class_name CrystalPanel
extends CanvasLayer
## 水晶樹（九大主幹）：花水晶精華解鎖節點，K 開關。
## 節點按 id 前綴分到各主幹，用 ScrollContainer 承載全部節點。

const TRUNKS := [
	{"title": "主幹一 · 本體強化", "prefixes": ["core_"]},
	{"title": "主幹二 · 附屬箭塔", "prefixes": ["tower_"]},
	{"title": "主幹三 · 兵營", "prefixes": ["barrack_"]},
	{"title": "主幹四 · 光環", "prefixes": ["aura_"]},
	{"title": "主幹五 · 主動技能", "prefixes": ["skill_"]},
	{"title": "主幹六 · 元素系統", "prefixes": ["element_", "reaction_"]},
	{"title": "主幹七 · 經濟與塔位", "prefixes": ["econ_"]},
	{"title": "主幹八 · 局內事件", "prefixes": ["event_"]},
	{"title": "主幹九 · 軍械庫", "prefixes": ["armory_"]},
]

var hero: Hero
var _root: Control
var _panel: PanelContainer
var _box: VBoxContainer
var _status_label: Label


func _ready() -> void:
	layer = 21
	add_to_group("crystal_panel")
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

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(820, 600)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)

	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 5)
	scroll.add_child(_box)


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

	_box.add_child(_label("水晶樹　·　精華 %d　·　已解鎖 %d / %d　·　K 關閉" % [
		Meta.essence, _unlocked_count(), CrystalTree.NODES.size(),
	], 24, Color("#ffe9a8")))
	_status_label = _label(_status_text(), 16, Color("#9fb3c8"))
	_box.add_child(_status_label)

	for trunk in TRUNKS:
		_box.add_child(_label(String(trunk["title"]), 19, Color("#7fc4ff")))
		for node in CrystalTree.NODES:
			var id := String(node["id"])
			if id != "root" and _match_prefix(id, trunk["prefixes"] as Array):
				_box.add_child(_node_button(id))


func _status_text() -> String:
	return "已解鎖槽位 %d / 9　·　品級上限 %s　·　詞條強度 %+d%%" % [
		Meta.gear_slots().size(),
		Equipment.GRADE_NAMES[Meta.grade_cap()],
		int(round((Meta.affix_scale() - 1.0) * 100.0)),
	]


func _unlocked_count() -> int:
	var count := 0
	for node in CrystalTree.NODES:
		if Meta.is_unlocked(String(node["id"])):
			count += 1
	return count


func _match_prefix(id: String, prefixes: Array) -> bool:
	for prefix in prefixes:
		if id.begins_with(String(prefix)):
			return true
	return false


func _node_button(id: String) -> Control:
	var node := CrystalTree.node_data(id)
	var cost := int(node.get("cost", 0))
	var unlocked := Meta.is_unlocked(id)
	var available := Meta.can_unlock(id)
	var implemented := bool(node.get("implemented", true))
	var color := Color("#7ee08a")
	if not unlocked:
		color = Color("#ffd166") if available else Color("#6f8194")

	var button := Button.new()
	button.flat = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(780, 0)
	var status := "已解鎖" if unlocked else ("尚未推出" if not implemented else "%d 精華" % cost)
	button.text = "　%s　·　%s　·　%s" % [
		String(node.get("name", id)),
		String(node.get("desc", "")),
		status,
	]
	button.add_theme_font_size_override("font_size", 16)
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
	theme.default_font_size = 16
	return theme


func _style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.04, 0.06, 0.09, 0.96)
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
