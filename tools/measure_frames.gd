extends SceneTree
## 量測每個 atlas 第一幀的不透明邊界，確認待機與走路的身高一致。

const FILES := [
	"hero_walk_S.png", "hero_idle_S.png",
	"hero_walk_N.png", "hero_idle_N.png",
	"hero_walk_E.png", "hero_idle_E.png",
]


func _initialize() -> void:
	for name in FILES:
		_measure(name)
	quit()


func _measure(name: String) -> void:
	var image := Image.load_from_file(ProjectSettings.globalize_path("res://assets/sprites/" + name))
	if image == null:
		print("MISS %s" % name)
		return
	image.convert(Image.FORMAT_RGBA8)
	var top := 999
	var bottom := -1
	var left := 999
	var right := -1
	for y in 128:
		for x in 128:
			if image.get_pixel(x, y).a > 0.5:
				top = mini(top, y)
				bottom = maxi(bottom, y)
				left = mini(left, x)
				right = maxi(right, x)
	print("%s top=%d bottom=%d height=%d left=%d right=%d width=%d" % [
		name, top, bottom, bottom - top + 1, left, right, right - left + 1
	])
