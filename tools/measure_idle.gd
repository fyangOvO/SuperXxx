extends SceneTree
## 一次性工具：印出英雄 S 方向某一幀每 4 行的不透明左右邊界，用來定部件切圖範圍。

const SHEET := "res://assets/sprites/hero_idle_S.png"


func _init() -> void:
	var image: Image = load(SHEET).get_image()
	var frame := image.get_region(Rect2i(0, 0, 128, 128))
	for y in range(0, 128, 4):
		var left := 999
		var right := -1
		for x in 128:
			if frame.get_pixel(x, y).a > 0.15:
				left = mini(left, x)
				right = maxi(right, x)
		if right >= 0:
			print("y %3d  x %d ~ %d" % [y, left, right])
		else:
			print("y %3d  -" % y)
	quit()
