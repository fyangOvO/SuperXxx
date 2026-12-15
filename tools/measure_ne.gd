extends SceneTree
## 一次性工具：量 N / E 方向 idle 幀的輪廓，用來定部件切圖範圍與關節座標。

const SHEETS := {
	"N": "res://assets/sprites/hero_idle_N.png",
	"E": "res://assets/sprites/hero_idle_E.png",
}


func _init() -> void:
	for dir in SHEETS:
		var frame: Image = load(SHEETS[dir]).get_image().get_region(Rect2i(0, 0, 128, 128))
		frame.convert(Image.FORMAT_RGBA8)
		print("=== %s ===" % dir)
		for y in range(0, 128, 4):
			var left := 999
			var right := -1
			for x in 128:
				if frame.get_pixel(x, y).a > 0.15:
					left = mini(left, x)
					right = maxi(right, x)
			if right >= 0:
				print("y %3d  x %d ~ %d" % [y, left, right])
	quit()
