extends SceneTree
## 一次性工具：產生 12 片部件的對位參考圖（preview/rig_guide_S.png）。
## 框 = 該片圖要畫的範圍，十字 = 該片要釘在骨頭上的關節點。美術照這張畫即可。

const SHEET := "res://assets/sprites/hero_idle_S.png"
const OUT := "res://preview/rig_guide_S.png"
const SIZE := 128
const SCALE := 4

## 部件名 → [框範圍, 關節像素, 顏色]
const GUIDE := [
	["head", Rect2i(50, 6, 37, 31), Vector2i(69, 34), Color8(255, 90, 90)],
	["torso", Rect2i(56, 32, 22, 46), Vector2i(67, 56), Color8(255, 160, 60)],
	["arm_l", Rect2i(43, 36, 15, 32), Vector2i(56, 40), Color8(255, 230, 80)],
	["forearm_l", Rect2i(41, 62, 16, 32), Vector2i(49, 62), Color8(120, 230, 90)],
	["arm_r", Rect2i(74, 36, 15, 32), Vector2i(76, 40), Color8(80, 230, 220)],
	["forearm_r", Rect2i(76, 62, 16, 32), Vector2i(83, 62), Color8(90, 150, 255)],
	["thigh_l", Rect2i(52, 74, 15, 30), Vector2i(60, 78), Color8(190, 120, 255)],
	["shin_l", Rect2i(53, 94, 14, 28), Vector2i(60, 98), Color8(255, 110, 220)],
	["foot_l", Rect2i(49, 106, 19, 18), Vector2i(61, 116), Color8(255, 255, 255)],
	["thigh_r", Rect2i(66, 74, 15, 30), Vector2i(74, 78), Color8(255, 180, 210)],
	["shin_r", Rect2i(66, 94, 14, 28), Vector2i(74, 98), Color8(150, 190, 230)],
	["foot_r", Rect2i(64, 106, 20, 18), Vector2i(76, 116), Color8(190, 255, 190)],
]


func _init() -> void:
	var frame: Image = load(SHEET).get_image().get_region(Rect2i(0, 0, SIZE, SIZE))
	frame.convert(Image.FORMAT_RGBA8)
	frame.resize(SIZE * SCALE, SIZE * SCALE, Image.INTERPOLATE_NEAREST)

	for entry in GUIDE:
		var rect: Rect2i = entry[1]
		var joint: Vector2i = entry[2]
		var color: Color = entry[3]
		_outline(frame, rect, color)
		_cross(frame, joint, color)

	# 腳底基準線（第 122 行）與中線（第 64 欄）
	_outline(frame, Rect2i(0, 121, SIZE, 2), Color8(0, 255, 120, 180))
	_outline(frame, Rect2i(63, 0, 2, SIZE), Color8(0, 255, 120, 180))

	print("%s -> %s" % [OUT, error_string(frame.save_png(ProjectSettings.globalize_path(OUT)))])
	quit()


func _outline(target: Image, rect: Rect2i, color: Color) -> void:
	var r := Rect2i(rect.position * SCALE, rect.size * SCALE)
	target.fill_rect(Rect2i(r.position.x, r.position.y, r.size.x, SCALE), color)
	target.fill_rect(Rect2i(r.position.x, r.end.y - SCALE, r.size.x, SCALE), color)
	target.fill_rect(Rect2i(r.position.x, r.position.y, SCALE, r.size.y), color)
	target.fill_rect(Rect2i(r.end.x - SCALE, r.position.y, SCALE, r.size.y), color)


func _cross(target: Image, point: Vector2i, color: Color) -> void:
	var center := point * SCALE
	target.fill_rect(Rect2i(center.x - 8, center.y - 1, 17, 3), color)
	target.fill_rect(Rect2i(center.x - 1, center.y - 8, 3, 17), color)
