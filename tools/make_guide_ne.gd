extends SceneTree
## 一次性工具：產生 N / E 方向的 12 片對位模板。

const SCALE := 4
const SIZE := 128

const SHEETS := {
	"N": "res://assets/sprites/hero_idle_N.png",
	"E": "res://assets/sprites/hero_idle_E.png",
}

const RECTS := {
	"N": {
		"head": Rect2i(46, 6, 37, 31), "torso": Rect2i(52, 32, 22, 46),
		"arm_l": Rect2i(39, 36, 15, 32), "forearm_l": Rect2i(39, 62, 16, 32),
		"arm_r": Rect2i(71, 36, 15, 32), "forearm_r": Rect2i(71, 62, 16, 32),
		"thigh_l": Rect2i(48, 74, 15, 30), "shin_l": Rect2i(49, 94, 14, 28), "foot_l": Rect2i(45, 106, 19, 18),
		"thigh_r": Rect2i(63, 74, 15, 30), "shin_r": Rect2i(63, 94, 14, 28), "foot_r": Rect2i(61, 106, 20, 18),
	},
	"E": {
		"head": Rect2i(44, 6, 34, 31), "torso": Rect2i(52, 32, 24, 46),
		"arm_l": Rect2i(54, 36, 14, 32), "forearm_l": Rect2i(54, 62, 14, 32),
		"arm_r": Rect2i(58, 36, 14, 32), "forearm_r": Rect2i(58, 62, 14, 32),
		"thigh_l": Rect2i(52, 74, 16, 30), "shin_l": Rect2i(53, 94, 14, 28), "foot_l": Rect2i(49, 106, 19, 18),
		"thigh_r": Rect2i(58, 74, 16, 30), "shin_r": Rect2i(58, 94, 14, 28), "foot_r": Rect2i(56, 106, 20, 18),
	},
}

const COLORS := {
	"head": Color8(255, 90, 90), "torso": Color8(255, 160, 60),
	"arm_l": Color8(255, 230, 80), "forearm_l": Color8(120, 230, 90),
	"arm_r": Color8(80, 230, 220), "forearm_r": Color8(90, 150, 255),
	"thigh_l": Color8(190, 120, 255), "shin_l": Color8(255, 110, 220), "foot_l": Color8(255, 255, 255),
	"thigh_r": Color8(255, 180, 210), "shin_r": Color8(150, 190, 230), "foot_r": Color8(190, 255, 190),
}


func _init() -> void:
	for dir in SHEETS:
		var frame: Image = load(SHEETS[dir]).get_image().get_region(Rect2i(0, 0, SIZE, SIZE))
		frame.convert(Image.FORMAT_RGBA8)
		frame.resize(SIZE * SCALE, SIZE * SCALE, Image.INTERPOLATE_NEAREST)
		var rects: Dictionary = RECTS[dir]
		var anchors: Dictionary = HeroRig.ANCHORS[dir]
		for part_name in rects:
			_outline(frame, rects[part_name], COLORS[part_name])
			_cross(frame, anchors[part_name], COLORS[part_name])
		_outline(frame, Rect2i(0, 121, SIZE, 2), Color8(0, 255, 120, 180))
		var path := "res://preview/rig_guide_%s.png" % dir
		print("%s -> %s" % [path, error_string(frame.save_png(ProjectSettings.globalize_path(path)))])
	quit()


func _outline(target: Image, rect: Rect2i, color: Color) -> void:
	var r := Rect2i(rect.position * SCALE, rect.size * SCALE)
	target.fill_rect(Rect2i(r.position.x, r.position.y, r.size.x, SCALE), color)
	target.fill_rect(Rect2i(r.position.x, r.end.y - SCALE, r.size.x, SCALE), color)
	target.fill_rect(Rect2i(r.position.x, r.position.y, SCALE, r.size.y), color)
	target.fill_rect(Rect2i(r.end.x - SCALE, r.position.y, SCALE, r.size.y), color)


func _cross(target: Image, point: Vector2, color: Color) -> void:
	var center := Vector2i(point) * SCALE
	target.fill_rect(Rect2i(center.x - 8, center.y - 1, 17, 3), color)
	target.fill_rect(Rect2i(center.x - 1, center.y - 8, 3, 17), color)
