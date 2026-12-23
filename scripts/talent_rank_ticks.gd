class_name TalentRankTicks
extends Control
## 像素等級刻度：以 12×20 的晶片槽顯示 max_rank 格（已點亮 / 下一級 / 空槽）。

var max_rank := 1
var rank := 0
var color := Color("#8FD8F2")
var is_increment := false

const PIP_W := 12.0
const PIP_H := 20.0
const PIP_GAP := 4.0


func setup(p_max_rank: int, p_rank: int, p_color: Color, p_increment: bool = false) -> void:
	max_rank = maxi(p_max_rank, 1)
	rank = clampi(p_rank, 0, max_rank)
	color = p_color
	is_increment = p_increment
	custom_minimum_size = Vector2(max_rank * (PIP_W + PIP_GAP) - PIP_GAP, PIP_H)
	queue_redraw()


func _draw() -> void:
	var empty := TalentStyle.tex("pip_empty.png")
	var full := TalentStyle.tex("pip_full.png")
	var gold := TalentStyle.tex("pip_gold.png")
	var next := TalentStyle.tex("pip_next.png")
	var maxed := rank >= max_rank
	for i in max_rank:
		var dst := Rect2(i * (PIP_W + PIP_GAP), 0, PIP_W, PIP_H)
		if i < rank:
			var t := gold if maxed else full
			if t != null:
				draw_texture_rect(t, dst, false, Color(1, 1, 1, 1) if maxed else color.lightened(0.25))
		elif i == rank and not maxed:
			if next != null:
				draw_texture_rect(next, dst, false, Color(1, 1, 1, 1))
		else:
			if empty != null:
				draw_texture_rect(empty, dst, false, Color(1, 1, 1, 1))
