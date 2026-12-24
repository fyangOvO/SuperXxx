class_name Hud
extends CanvasLayer
## HUD：以錨點與容器排版，適配 720p / 1080p / 不同視窗比例。
## 資訊層級：左上水晶（核心）、右上波次與防線、左下英雄與技能、底部提示。
## 操作說明可收合（F1），警報短暫顯示（閃爍訊息 2.2 秒自動淡出，持續警報可 sticky）。

const ALERT_DEFAULT_TIME := 2.2

var _crystal_label: Label
var _crystal_bar: ProgressBar
var _crystal_sub: Label
var _wave_label: Label
var _quota_label: Label
var _troop_label: Label
var _gold_label: Label
var _hero_label: Label
var _hero_bar: ProgressBar
var _xp_bar: ProgressBar
var _hint: Label
var _controls_panel: PanelContainer
var _controls_btn: Button
var _controls_label: Label
var _element_label: Label
var _skill_label: Label
var _alert: PanelContainer
var _alert_title: Label
var _alert_body: Label
var _alert_left := 0.0
var _alert_sticky := false
var _alert_duration := ALERT_DEFAULT_TIME
var _end_panel: PanelContainer
var _end_title: Label
var _end_body: Label
var _pause_panel: PanelContainer
var _root: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = _make_theme()
	add_child(_root)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 18)
	_root.add_child(margin)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	# --- 頂列：左水晶、右波次與操作說明 -----------------------------------
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation", 12)
	column.add_child(top)

	var left := VBoxContainer.new()
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_theme_constant_override("separation", 2)
	top.add_child(left)
	_crystal_label = _label("水晶塔 1000 / 1000", 21, UiTheme.COLOR["ice"])
	left.add_child(_crystal_label)
	_crystal_bar = UiTheme.make_bar("crystal", 320.0, 20.0)
	left.add_child(_crystal_bar)
	_crystal_sub = _label("核心防線　·　守住水晶", 14, UiTheme.COLOR["muted"])
	left.add_child(_crystal_sub)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)

	var right := VBoxContainer.new()
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.alignment = BoxContainer.ALIGNMENT_BEGIN
	right.add_theme_constant_override("separation", 2)
	top.add_child(right)
	_wave_label = _label("第一幕 · 巡獵　第 1 / 12 波", 21, UiTheme.COLOR["gold_hi"])
	_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_wave_label)
	_quota_label = _label("附屬箭塔 3 座", 16, Color("#c9d6e4"))
	_quota_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_quota_label)
	_troop_label = _label("守軍 0 / 0", 15, Color("#9ec9ff"))
	_troop_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_troop_label)
	_gold_label = _label("金幣 0", 15, Color("#f0cf7a"))
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_gold_label)
	_controls_btn = UiTheme.make_button("操作說明 [F1]", Vector2(168, 34), UiTheme.COLOR["ice"], "ui")
	_controls_btn.add_theme_font_size_override("font_size", 14)
	_controls_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_controls_btn.focus_mode = Control.FOCUS_NONE
	_controls_btn.pressed.connect(toggle_controls)
	right.add_child(_controls_btn)
	_controls_panel = _build_controls_panel()
	_controls_panel.visible = false
	right.add_child(_controls_panel)

	var middle := Control.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(middle)

	# --- 底列：英雄狀態、技能、元素與提示 ---------------------------------
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override("separation", 16)
	column.add_child(bottom)

	var hero_col := VBoxContainer.new()
	hero_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_col.add_theme_constant_override("separation", 3)
	bottom.add_child(hero_col)
	_element_label = _label("元素：無　·　1-7 切換", 16, Color("#dbe6f2"))
	hero_col.add_child(_element_label)
	_skill_label = _label("Q 新月劍斬 就緒　E 元素彈 就緒　充能 3/3", 16, Color("#ffe9a8"))
	hero_col.add_child(_skill_label)
	_hero_label = _label("英雄 Lv.1　100 / 100", 19, Color("#9fe8ff"))
	hero_col.add_child(_hero_label)
	_hero_bar = UiTheme.make_bar("hp", 300.0, 20.0)
	_hero_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hero_col.add_child(_hero_bar)
	_xp_bar = UiTheme.make_bar("xp", 300.0, 12.0)
	_xp_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hero_col.add_child(_xp_bar)
	_hint = _label("", 18, Color("#dbe6f2"))
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size = Vector2(280, 0)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_col.add_child(_hint)

	# --- 短暫警報（畫面中央偏上） -----------------------------------------
	var alert_center := CenterContainer.new()
	alert_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	alert_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alert_center.offset_top = -120.0
	alert_center.offset_bottom = -120.0
	_root.add_child(alert_center)
	_alert = PanelContainer.new()
	_alert.visible = false
	_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alert.add_theme_stylebox_override("panel", UiTheme.panel())
	alert_center.add_child(_alert)
	var alert_box := VBoxContainer.new()
	alert_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alert_box.add_theme_constant_override("separation", 4)
	_alert.add_child(alert_box)
	_alert_title = _label("水晶碎裂", 28, Color("#ff8f6b"))
	_alert_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alert_box.add_child(_alert_title)
	_alert_body = _label("", 18, Color("#ffd9c9"))
	_alert_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alert_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_alert_body.custom_minimum_size = Vector2(420, 0)
	alert_box.add_child(_alert_body)

	# --- 結算 --------------------------------------------------------------
	var end_center := CenterContainer.new()
	end_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(end_center)
	_end_panel = PanelContainer.new()
	_end_panel.visible = false
	_end_panel.add_theme_stylebox_override("panel", UiTheme.panel())
	end_center.add_child(_end_panel)
	var end_box := VBoxContainer.new()
	end_box.add_theme_constant_override("separation", 10)
	_end_panel.add_child(end_box)
	_end_title = _label("", 32, Color("#ffe9a8"))
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_box.add_child(_end_title)
	_end_body = _label("", 17, Color("#dbe6f2"))
	_end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_body.custom_minimum_size = Vector2(520, 0)
	end_box.add_child(_end_body)

	# --- 暫停 --------------------------------------------------------------
	var pause_center := CenterContainer.new()
	pause_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(pause_center)
	_pause_panel = PanelContainer.new()
	_pause_panel.visible = false
	_pause_panel.add_theme_stylebox_override("panel", UiTheme.panel())
	pause_center.add_child(_pause_panel)
	var pause_box := VBoxContainer.new()
	pause_box.add_theme_constant_override("separation", 8)
	_pause_panel.add_child(pause_box)
	var pause_title := UiTheme.make_label("已暫停", 30, UiTheme.COLOR["gold_hi"], "hud")
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_box.add_child(pause_title)
	var pause_divider := TextureRect.new()
	pause_divider.texture = UiTheme.texture("divider.png")
	pause_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_box.add_child(pause_divider)
	var pause_text := _label("Esc 返回遊戲　·　F1 操作說明", 17, UiTheme.COLOR["text"])
	pause_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_box.add_child(pause_text)


func _build_controls_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.panel_inset())
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(370, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_controls_label = _label(
		"WASD 移動　·　左鍵近戰（可破壞木棚／柵欄）\n右鍵 元素彈　·　Q / E / R 技能\nF 衝鋒　·　G 戰吼　·　V 旋風斬（英雄星盤解鎖）\n1–7 切換元素　·　空白鍵 開始下一波\nI 背包　·　K 水晶星盤　·　H 英雄星盤\nEsc 暫停／關閉面板　·　F1 收合本說明\n\n建造總覽聚焦水晶與防線；戰鬥鏡頭追隨英雄。\n高地只能走石階坡道；溪水與岩壁會阻擋通行。",
		16, UiTheme.COLOR["text"])
	_controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_label.custom_minimum_size = Vector2(330, 0)
	panel.add_child(_controls_label)
	return panel


func toggle_controls() -> void:
	if _controls_panel == null:
		return
	_controls_panel.visible = not _controls_panel.visible
	_controls_btn.text = "收合操作 [F1]" if _controls_panel.visible else "操作說明 [F1]"
	Sfx.play("ui_click", -10.0)


func is_controls_open() -> bool:
	return _controls_panel != null and _controls_panel.visible


## ---- U-1（S0-14）：指標守衛 ------------------------------------------------
## 鼠標點在 HUD 的「會吃滑鼠」控件上時（F1 操作說明鈕、S4-11 水晶技能鈕），
## 不該同時打出戰場近戰。判定放這裡（HUD 自己知道自己的控件擺在哪），
## 由 hero.gd 的近戰／波刃分支消費；不要在別處再複製一份矩形判斷。
## `set_pointer_override()` 只給探針用——headless 沒有真指標；正式跑走 Viewport.get_mouse_position()。
var _pointer_override_enabled := false
var _pointer_override_pos := Vector2.ZERO


## 探針用：把「指標位置」釘在指定座標；enabled=false 還原成真實指標。
func set_pointer_override(pos: Vector2, enabled := true) -> void:
	_pointer_override_enabled = enabled
	_pointer_override_pos = pos


func _pointer_position() -> Vector2:
	if _pointer_override_enabled:
		return _pointer_override_pos
	var viewport := get_viewport()
	return viewport.get_mouse_position() if viewport != null else Vector2.ZERO


## 指針是否壓在 HUD 的可見控件上：只算 `mouse_filter != IGNORE` 的 Control
## （`_root` 本身是 IGNORE —— 它是全屏的，算進去的話整個畫面都會被當成 UI）。
func is_pointer_over_ui() -> bool:
	if _root == null:
		return false
	return _hits_ui(_root, _pointer_position())


func _hits_ui(node: Node, pos: Vector2) -> bool:
	for child in node.get_children():
		var control := child as Control
		if control == null:
			continue
		if control.mouse_filter != Control.MOUSE_FILTER_IGNORE and control.is_visible_in_tree() \
				and control.get_global_rect().has_point(pos):
			return true
		if _hits_ui(control, pos):
			return true
	return false


func set_crystal(hp: float, max_hp: float, broken: bool, shield := 0.0) -> void:
	_crystal_label.text = "水晶塔 %d / %d" % [int(hp), int(max_hp)]
	if shield > 0.5:
		_crystal_label.text += "　·　護盾 %d" % int(roundf(shield))
	_crystal_bar.max_value = max_hp
	_crystal_bar.value = hp
	if broken:
		_crystal_label.text = "水晶塔 已碎裂"
		_crystal_sub.text = "站進金色圓圈修復"
	else:
		_crystal_sub.text = "核心防線　·　守住水晶"


func set_wave(act_name: String, wave_no: int, total: int, tower_count: int, down_count := 0) -> void:
	_wave_label.text = "%s　第 %d / %d 波" % [act_name, wave_no, total]
	if down_count > 0:
		_quota_label.text = "附屬箭塔 %d 座（癱瘓 %d）" % [tower_count, down_count]
	else:
		_quota_label.text = "附屬箭塔 %d 座" % tower_count


func set_troops(alive_count: int, capacity: int) -> void:
	_troop_label.visible = capacity > 0
	_troop_label.text = "守軍 %d / %d" % [alive_count, capacity]


func set_gold(amount: int) -> void:
	if _gold_label != null:
		_gold_label.text = "金幣 %d" % amount


func set_element(element_name: String) -> void:
	_element_label.text = "元素：%s（%s）　·　1-7 切換" % [element_name, Elements.STATUS.get(element_name, "")]
	_element_label.add_theme_color_override("font_color", Elements.color(element_name))


func set_skills(text: String) -> void:
	if _skill_label != null:
		_skill_label.text = text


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


## 短暫警報：顯示數秒後自動淡出（適用波次來襲、首領突襲、建築破壞、塔癱瘓）。
func flash_alert(title: String, body: String, duration: float = ALERT_DEFAULT_TIME) -> void:
	show_alert(title, body, false, duration)


## 持續警報（sticky=true，例如水晶碎裂修復倒數）需由呼叫端 hide_alert() 收起。
func show_alert(title: String, body: String, sticky: bool = false, duration: float = ALERT_DEFAULT_TIME) -> void:
	_alert.visible = true
	_alert.modulate = Color(1, 1, 1, 1)
	_alert_title.text = title
	_alert_body.text = body
	_alert_sticky = sticky
	_alert_duration = maxf(duration, 0.4)
	_alert_left = _alert_duration


func hide_alert() -> void:
	_alert.visible = false
	_alert_sticky = false
	_alert_left = 0.0


func is_alert_showing() -> bool:
	return _alert != null and _alert.visible


func _process(delta: float) -> void:
	if _alert == null or not _alert.visible or _alert_sticky:
		return
	_alert_left -= delta
	if _alert_left <= 0.0:
		hide_alert()
	elif _alert_left < 0.35:
		_alert.modulate.a = clampf(_alert_left / 0.35, 0.0, 1.0)


func show_end(title: String, body: String) -> void:
	_end_panel.visible = true
	_end_title.text = title
	_end_body.text = body


func hide_end() -> void:
	_end_panel.visible = false


func set_paused(paused: bool) -> void:
	_pause_panel.visible = paused


func _make_theme() -> Theme:
	return UiTheme.theme()


func _label(text: String, size: int, color: Color, kind: String = "hud") -> Label:
	return UiTheme.make_label(text, size, color, kind)
