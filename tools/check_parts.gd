extends SceneTree
## 一次性工具：檢查部件圖去掉洋紅後，實際有多少不透明像素、範圍多大。
## 正常一片應該只有幾百像素；如果接近整個人物，代表那張畫了全身。

const PARTS := [
	"body_head_S", "body_torso_S", "body_arm_l_S", "body_arm_r_S",
	"body_forearm_l_S", "body_forearm_r_S", "body_thigh_l_S", "body_thigh_r_S",
	"body_shin_l_S", "body_shin_r_S", "body_foot_l_S", "body_foot_r_S", "weapon_r_S",
]


func _init() -> void:
	for part_name in PARTS:
		var image := Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/%s.png" % part_name))
		image.convert(Image.FORMAT_RGBA8)
		var opaque := 0
		var left := 999
		var right := -1
		var top := 999
		var bottom := -1
		for y in image.get_height():
			for x in image.get_width():
				if image.get_pixel(x, y).a > 0.2:
					opaque += 1
					left = mini(left, x)
					right = maxi(right, x)
					top = mini(top, y)
					bottom = maxi(bottom, y)
		print("%s  px=%d  bbox=(%d,%d)-(%d,%d)" % [part_name, opaque, left, top, right, bottom])
	quit()
