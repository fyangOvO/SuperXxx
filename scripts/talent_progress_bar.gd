class_name TalentProgressBar
extends Control
## 像素分段進度條：固定格數、硬邊方塊與階梯高光。

var value := 0
var total := 0
var color := Color("#8FD8F2")
var cells := 18
var cell_w := 9.0
var cell_h := 14.0
var gap := 3.0


func set_values(v: int, t: int, redraw: bool = true) -> void:
	value = maxi(v, 0)
	total = maxi(t, 0)
	if redraw:
		queue_redraw()


func _ready() -> void:
	custom_minimum_size = Vector2(cells * (cell_w + gap) - gap, cell_h)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var ratio := 0.0 if total <= 0 else clampf(float(value) / float(total), 0.0, 1.0)
	var lit := ratio * float(cells)
	for i in cells:
		var x := i * (cell_w + gap)
		# 槽底
		draw_rect(Rect2(x, 0, cell_w, cell_h), Color("#0A1219"))
		draw_rect(Rect2(x, 0, cell_w, 1), Color("#05090D"))
		draw_rect(Rect2(x, cell_h - 1, cell_w, 1), Color("#1C2B36"))
		var fill := clampf(lit - float(i), 0.0, 1.0)
		if fill <= 0.0:
			continue
		if fill < 0.99:
			# 半格：只亮下段，清楚表現未滿一格
			var h := maxf(3.0, round(cell_h * fill))
			draw_rect(Rect2(x, cell_h - h, cell_w, h), Color(color.r, color.g, color.b, 0.42))
			draw_rect(Rect2(x, cell_h - h, cell_w, 1), Color(color.r, color.g, color.b, 0.75))
			continue
		draw_rect(Rect2(x, 0, cell_w, cell_h), Color(color.r * 0.82, color.g * 0.82, color.b * 0.82, 1.0))
		draw_rect(Rect2(x, 0, cell_w, 2), color.lightened(0.35))
		draw_rect(Rect2(x, 0, 2, cell_h), color.lightened(0.2))
		draw_rect(Rect2(x, cell_h - 2, cell_w, 2), Color(color.r * 0.5, color.g * 0.5, color.b * 0.5, 1.0))
		draw_rect(Rect2(x + cell_w - 2, 0, 2, cell_h), Color(color.r * 0.55, color.g * 0.55, color.b * 0.55, 1.0))
