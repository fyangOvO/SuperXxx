class_name TalentBranchItem
extends Control
## 左側分支導航項目：像素徽章 + 名稱 + 標語 + 完成度刻格；支援滑鼠與鍵盤焦點。

signal pressed(branch_id: String)

var branch_id := ""
var display_name := ""
var tagline := ""
var color := Color("#8FD8F2")
var bright := Color("#E6FAFF")
var icon_name := "badge_core.png"
var unlocked := 0
var total := 0
var active := false
var accent_only := false

var _hover := false


func _init() -> void:
	custom_minimum_size = Vector2(208, 76)
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func configure(def: Dictionary) -> void:
	branch_id = String(def.get("id", ""))
	display_name = String(def.get("name", branch_id))
	tagline = String(def.get("tagline", ""))
	color = Color(String(def.get("color", "#8FD8F2")))
	bright = Color(String(def.get("bright", "#E6FAFF")))
	icon_name = String(def.get("icon", "badge_core.png"))
	tooltip_text = "%s · %s" % [display_name, tagline]
	queue_redraw()


func set_progress(p_unlocked: int, p_total: int) -> void:
	if unlocked == p_unlocked and total == p_total:
		return
	unlocked = p_unlocked
	total = p_total
	queue_redraw()


func set_active(v: bool) -> void:
	if active == v:
		return
	active = v
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			grab_focus()
			pressed.emit(branch_id)
			accept_event()
	elif event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER or key.keycode == KEY_SPACE):
			pressed.emit(branch_id)
			accept_event()


func _draw() -> void:
	var w := size.x
	var h := size.y
	# 底板
	draw_style_box(TalentStyle.panel_inset(), Rect2(0, 0, w, h))
	var focused := has_focus()
	if active or _hover or focused:
		draw_rect(Rect2(1, 1, w - 2, h - 2), Color(color.r, color.g, color.b, 0.10 if active else 0.05), true)
	# 左側色條（像素階梯）
	var bar_h := h - 16
	draw_rect(Rect2(5, 8, 3, bar_h), color if active else Color(color.r, color.g, color.b, 0.45), true)
	if active:
		draw_rect(Rect2(5, 8, 3, 10), bright, true)
		draw_rect(Rect2(4, 6, 1, 4), bright, true)
		draw_rect(Rect2(4, h - 10, 1, 4), bright, true)
	# 外框
	var border := bright if active else (color if _hover else TalentStyle.C["line_hi"])
	draw_rect(Rect2(0.5, 0.5, w - 1, h - 1), border, false, 1.0)
	if active:
		# 四角括號
		for corner in [Vector2(1, 1), Vector2(w - 9, 1), Vector2(1, h - 9), Vector2(w - 9, h - 9)]:
			pass
		draw_rect(Rect2(1, 1, 8, 2), bright, true)
		draw_rect(Rect2(1, 1, 2, 8), bright, true)
		draw_rect(Rect2(w - 9, 1, 8, 2), bright, true)
		draw_rect(Rect2(w - 3, 1, 2, 8), bright, true)
		draw_rect(Rect2(1, h - 3, 8, 2), color, true)
		draw_rect(Rect2(1, h - 9, 2, 8), color, true)
		draw_rect(Rect2(w - 9, h - 3, 8, 2), color, true)
		draw_rect(Rect2(w - 3, h - 9, 2, 8), color, true)
	elif _hover or focused:
		draw_rect(Rect2(0.5, 0.5, w - 1, h - 1), Color(bright.r, bright.g, bright.b, 0.85), false, 1.0)

	# 徽章
	var badge := TalentStyle.tex(icon_name)
	if badge != null:
		draw_texture_rect(badge, Rect2(14, 14, 44, 44), false, Color(1, 1, 1, 1.0 if active or _hover else 0.88))
	else:
		draw_rect(Rect2(14, 14, 44, 44), color.darkened(0.5), true)
		draw_rect(Rect2(14, 14, 44, 44), color, false, 1.0)

	var font := UiTheme.font("ui")
	custom_minimum_size.x = 208.0
	var title_col := bright if (active or _hover) else TalentStyle.C["text"]
	draw_string(font, Vector2(66, 29), display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, title_col)
	# 標語（12px）
	draw_string(font, Vector2(66, 47), tagline, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TalentStyle.C["muted"])
	# 完成度刻格
	var cells := 10
	var cw := 10.0
	var ch := 6.0
	var gap := 2.0
	var x0 := 66.0
	var y0 := 60.0
	var ratio := 0.0 if total <= 0 else clampf(float(unlocked) / float(total), 0.0, 1.0)
	var lit := ratio * float(cells)
	for i in cells:
		var cx := x0 + i * (cw + gap)
		draw_rect(Rect2(cx, y0, cw, ch), Color("#070D13"))
		var fill := clampf(lit - float(i), 0.0, 1.0)
		if fill > 0.0:
			var fh := maxf(2.0, round(ch * fill))
			draw_rect(Rect2(cx, y0 + ch - fh, cw, fh), color if active else Color(color.r, color.g, color.b, 0.75))
			if fill >= 0.99:
				draw_rect(Rect2(cx, y0, cw, 1), bright)
	# 完成度文字
	var txt := "%d/%d" % [unlocked, total]
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	draw_string(font, Vector2(w - 12 - tw, 68), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
		bright if active else TalentStyle.C["muted_hi"])
