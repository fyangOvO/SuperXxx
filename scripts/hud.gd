class_name Hud
extends CanvasLayer
## 全部用程式建立的 HUD：水晶、波次、附屬箭塔、英雄狀態、警報與結算。

var _crystal_label: Label
var _crystal_bar: ProgressBar
var _wave_label: Label
var _quota_label: Label
var _troop_label: Label
var _hero_label: Label
var _hero_bar: ProgressBar
var _xp_bar: ProgressBar
var _hint: Label
var _controls: Label
var _element_label: Label
var _alert: VBoxContainer
var _alert_title: Label
var _alert_body: Label
var _end_panel: PanelContainer
var _end_title: Label
var _end_body: Label
var _pause_panel: PanelContainer


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 34)
	root.add_child(margin)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)

	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)

	var left := VBoxContainer.new()
	top.add_child(left)
	_crystal_label = _label("水晶塔 1000 / 1000", 22, Color("#9fe8ff"))
	left.add_child(_crystal_label)
	_crystal_bar = _bar(Color("#4fc7ff"), 300.0)
	left.add_child(_crystal_bar)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)

	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_END
	top.add_child(right)
	_wave_label = _label("第一幕 · 巡獵　第 1 / 12 波", 22, Color("#ffd166"))
	_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_wave_label)
	_quota_label = _label("附屬箭塔 3", 20, Color("#c9d6e4"))
	_quota_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_quota_label)
	_troop_label = _label("守軍 0 / 0", 18, Color("#9ec9ff"))
	_troop_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_troop_label)
	_controls = _label("WASD 移動\n左鍵近戰　右鍵元素技\n1–7 切元素　空白 開波\nI 背包　K 水晶樹　Esc 暫停", 16, Color("#dbe6f2"))
	_controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_controls)

	var middle := Control.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(middle)

	var bottom := VBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(bottom)
	_element_label = _label("元素：無　·　1-7 切換", 17, Color("#dbe6f2"))
	bottom.add_child(_element_label)
	_hero_label = _label("英雄 Lv.1　100 / 100", 20, Color("#9fe8ff"))
	bottom.add_child(_hero_label)
	_hero_bar = _bar(Color("#4f8ff7"), 260.0)
	bottom.add_child(_hero_bar)
	_xp_bar = _bar(Color("#f7d24f"), 260.0, 8.0)
	bottom.add_child(_xp_bar)
	_hint = _label("", 18, Color("#dbe6f2"))
	bottom.add_child(_hint)
	# 水晶碎裂警報
	var alert_center := CenterContainer.new()
	alert_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	alert_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(alert_center)
	_alert = VBoxContainer.new()
	_alert.visible = false
	alert_center.add_child(_alert)
	_alert_title = _label("水晶碎裂", 34, Color("#ff8f6b"))
	_alert_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alert.add_child(_alert_title)
	_alert_body = _label("", 20, Color("#ffd9c9"))
	_alert_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alert.add_child(_alert_body)

	# 結算
	var end_center := CenterContainer.new()
	end_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(end_center)
	_end_panel = PanelContainer.new()
	_end_panel.visible = false
	end_center.add_child(_end_panel)
	var end_box := VBoxContainer.new()
	end_box.add_theme_constant_override("separation", 10)
	_end_panel.add_child(end_box)
	_end_title = _label("", 36, Color("#ffe9a8"))
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_box.add_child(_end_title)
	_end_body = _label("", 18, Color("#dbe6f2"))
	_end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_box.add_child(_end_body)

	var pause_center := CenterContainer.new()
	pause_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pause_center)
	_pause_panel = PanelContainer.new()
	_pause_panel.visible = false
	_pause_panel.add_theme_stylebox_override("panel", _pause_style())
	pause_center.add_child(_pause_panel)
	var pause_text := _label("已暫停\n\n按 Esc 返回遊戲", 30, Color("#ffe9a8"))
	pause_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pause_panel.add_child(pause_text)


func set_crystal(hp: float, max_hp: float, broken: bool) -> void:
	_crystal_label.text = "水晶塔 %d / %d" % [int(hp), int(max_hp)]
	_crystal_bar.max_value = max_hp
	_crystal_bar.value = hp
	if broken:
		_crystal_label.text = "水晶塔 已碎裂"


func set_wave(act_name: String, wave_no: int, total: int, tower_count: int, down_count := 0) -> void:
	_wave_label.text = "%s　第 %d / %d 波" % [act_name, wave_no, total]
	if down_count > 0:
		_quota_label.text = "附屬箭塔 %d 座（癱瘓 %d）" % [tower_count, down_count]
	else:
		_quota_label.text = "附屬箭塔 %d 座" % tower_count


func set_troops(alive_count: int, capacity: int) -> void:
	_troop_label.visible = capacity > 0
	_troop_label.text = "守軍 %d / %d" % [alive_count, capacity]


func set_element(element_name: String) -> void:
	_element_label.text = "元素：%s（%s）　·　1-7 切換" % [element_name, Elements.STATUS.get(element_name, "")]
	_element_label.add_theme_color_override("font_color", Elements.color(element_name))


func set_hero(hp: float, max_hp: float, level: int, xp_ratio: float, alive: bool, respawn_left: float) -> void:
	_hero_bar.max_value = max_hp
	_hero_bar.value = hp
	_xp_bar.value = xp_ratio * 100.0
	if alive:
		_hero_label.text = "英雄 Lv.%d　%d / %d" % [level, int(hp), int(max_hp)]
	else:
		_hero_label.text = "英雄倒下　%.1f 秒後重生" % respawn_left


func set_hint(text: String) -> void:
	_hint.text = text


func show_alert(title: String, body: String) -> void:
	_alert.visible = true
	_alert_title.text = title
	_alert_body.text = body


func hide_alert() -> void:
	_alert.visible = false


func show_end(title: String, body: String) -> void:
	_end_panel.visible = true
	_end_title.text = title
	_end_body.text = body


func hide_end() -> void:
	_end_panel.visible = false


func set_paused(paused: bool) -> void:
	_pause_panel.visible = paused


func _make_theme() -> Theme:
	var theme := Theme.new()
	var font: Font = load("res://assets/fonts/NotoSansTC-Variable.ttf")
	if font != null:
		theme.default_font = font
	theme.default_font_size = 20
	return theme


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _bar(color: Color, width: float, height := 16.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, height)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(3)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.55)
	back.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	return bar


func _pause_style() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.035, 0.055, 0.085, 0.96)
	box.set_corner_radius_all(12)
	box.set_content_margin_all(36)
	box.border_color = Color("#7aa6c9")
	box.set_border_width_all(2)
	return box
