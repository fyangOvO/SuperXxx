class_name InventoryPanel
extends CanvasLayer
## 背包與換裝：左邊 9 個裝備槽、右邊背包清單，滑鼠移到任何一件顯示完整詞條。
## 按 I 開關。

const SLOT_ORDER := ["weapon", "head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const SLOT_NAMES := {
	"weapon": "武器", "head": "頭", "body": "身", "neck": "首飾",
	"hand": "手", "leg": "腿", "shin": "護腿", "foot": "鞋", "cape": "披風",
}

const COMPARE_KEYS := [
	"hero_damage", "hero_hp", "hero_fire_rate", "hero_speed",
	"crit_chance", "crit_damage", "hero_armor",
]
const COMPARE_NAMES := {
	"hero_damage": "傷害", "hero_hp": "生命", "hero_fire_rate": "攻速",
	"hero_speed": "移速", "crit_chance": "暴擊率", "crit_damage": "暴擊傷害",
	"hero_armor": "護甲",
}

var hero: Hero
var _root: Control
var _panel: PanelContainer
var _slots_box: VBoxContainer
var _bag_box: VBoxContainer
var _tip: PanelContainer
var _tip_label: RichTextLabel
var _reforge_button: Button
var _reforges := 0
var _last_item := {}
var _rng := RandomNumberGenerator.new()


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

	_reforge_button = Button.new()
	_reforge_button.pressed.connect(_reforge)
	column.add_child(_reforge_button)

	_tip = PanelContainer.new()
	_tip.visible = false
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.add_theme_stylebox_override("panel", _style(Color(0.02, 0.03, 0.05, 0.97)))
	_tip_label = RichTextLabel.new()
	_tip_label.bbcode_enabled = true
	_tip_label.fit_content = true
	_tip_label.scroll_active = false
	_tip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_label.custom_minimum_size.x = 300
	_tip_label.add_theme_font_size_override("normal_font_size", 17)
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


func show_tip(item: Dictionary, compare := false) -> void:
	_tip_label.text = describe(item, compare)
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
		if not Meta.has_gear_slot(slot_name):
			_slots_box.add_child(_locked_row(SLOT_NAMES[slot_name]))
			continue
		var item: Dictionary = hero.loadout.get(slot_name, {})
		_slots_box.add_child(_row(SLOT_NAMES[slot_name], item, false))

	for child in _bag_box.get_children():
		child.queue_free()
	_bag_box.add_child(_label("背包（%d / 24）　點一下穿上" % hero.bag.size(), 18, Color("#9fb3c8")))
	if hero.bag.is_empty():
		_bag_box.add_child(_label("空的　·　清空一波後會掉落裝備", 17, Color("#6f8194")))
	else:
		for item in hero.bag:
			_bag_box.add_child(_row("", item, true))
	_refresh_reforge()


func reset_reforges() -> void:
	_reforges = Meta.reforge_count()
	_refresh_reforge()


func _refresh_reforge() -> void:
	if _reforge_button == null:
		return
	_reforge_button.disabled = _reforges <= 0 or _last_item.is_empty()
	_reforge_button.text = "重鑄（本波剩 %d 次）　·　先滑到要重鑄的裝備" % _reforges


func _reforge() -> void:
	## 重鑄只換詞條不換基底；軍械庫重鑄 II 會保留原本最高的那條。
	if _reforges <= 0 or _last_item.is_empty():
		return
	var item := _last_item
	var next := Equipment.reroll(item, _rng, Meta.affix_scale(), Meta.can_lock_affix())
	_reforges -= 1
	hero.replace_item(item, next)
	_last_item = next
	Sfx.play("ui_click", -10.0)
	refresh()


func _locked_row(title: String) -> Control:
	var button := Button.new()
	button.flat = true
	button.disabled = true
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text = "%s  （未解鎖 · 軍械庫）" % title
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color("#4a5a6b"))
	return button


func describe(item: Dictionary, compare := false) -> String:
	## 完整詞條說明；compare = true 時多一段「換上後」的數值差。
	var lines: Array[String] = []
	var head_color: String = (item["color"] as Color).to_html(false)
	lines.append("[b][color=#%s]%s　%s[/color][/b]" % [head_color, item["grade_name"], item["name"]])
	lines.append("部位：%s" % SLOT_NAMES.get(item["slot"], "?"))
	if item.has("element"):
		lines.append("元素：%s" % item["element"])
	if item.has("damage"):
		lines.append("武器傷害 +%d（基礎）" % int(item["damage"]))
	for affix in item["affixes"]:
		var table: Dictionary = Equipment.AFFIXES[affix]
		var amount := int(item["affixes"][affix])
		var suffix := "" if affix in Balance.AFFIX_FLAT else "%"
		lines.append("%s +%d%s" % [table["name"], amount, suffix])
	if String(item["mythic"]) != "":
		lines.append("[color=#ffd166]神話：%s[/color]" % Equipment.MYTHIC_AFFIXES[item["mythic"]]["desc"])
	if compare:
		var diff := _compare_lines(item)
		lines.append("")
		lines.append("[color=#9fb3c8]── 換上後 ──[/color]")
		if diff.is_empty():
			lines.append("[color=#6f8194]數值沒有變化[/color]")
		else:
			lines.append_array(diff)
	return "\n".join(lines)


func _compare_lines(item: Dictionary) -> Array[String]:
	## 用 Balance.preview 試算「現在的裝備」與「換上這件」的差，算完自動還原。
	var before: Dictionary = Balance.preview(hero.loadout, COMPARE_KEYS)
	var next_loadout: Dictionary = hero.loadout.duplicate()
	next_loadout[item["slot"]] = item
	var after: Dictionary = Balance.preview(next_loadout, COMPARE_KEYS)
	var lines: Array[String] = []
	for key in COMPARE_KEYS:
		var old_value := float(before[key])
		var new_value := float(after[key])
		var delta := new_value - old_value
		if absf(delta) < 0.5:
			continue
		var color := "#7ee08a" if delta > 0.0 else "#ff8f6b"
		var mark := "▲" if delta > 0.0 else "▼"
		lines.append("[color=%s]%s %d → %d　%s%d[/color]" % [
			color, COMPARE_NAMES[key], int(old_value), int(new_value), mark, int(absf(delta)),
		])
	return lines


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
	button.mouse_entered.connect(func() -> void:
		_last_item = item
		show_tip(item, clickable)
		_refresh_reforge()
	)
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
