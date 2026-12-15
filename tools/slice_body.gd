extends SceneTree
## 一次性工具：把 S 方向 idle 第 0 幀切成 12 片基礎身體（128×128、原位、透明底）。
## 正式美術到位後直接同名覆蓋即可，程式不用改。

const SHEET := "res://assets/sprites/hero_idle_S.png"
const OUT := "res://assets/sprites/"
const SIZE := 128

## 部件名 → 裁切範圍（優先順序即陣列順序，後面的部件會挖掉前面的範圍）
const CUTS := [
	["head", Rect2i(50, 6, 37, 31)],
	["arm_l", Rect2i(43, 36, 15, 32)],
	["arm_r", Rect2i(74, 36, 15, 32)],
	["forearm_l", Rect2i(41, 62, 16, 32)],
	["forearm_r", Rect2i(76, 62, 16, 32)],
	["thigh_l", Rect2i(52, 74, 15, 30)],
	["thigh_r", Rect2i(66, 74, 15, 30)],
	["shin_l", Rect2i(53, 94, 14, 28)],
	["shin_r", Rect2i(66, 94, 14, 28)],
	["foot_l", Rect2i(49, 106, 19, 18)],
	["foot_r", Rect2i(64, 106, 20, 18)],
	["torso", Rect2i(56, 32, 22, 46)],
]


func _init() -> void:
	var frame: Image = load(SHEET).get_image().get_region(Rect2i(0, 0, SIZE, SIZE))
	frame.convert(Image.FORMAT_RGBA8)

	for i in CUTS.size():
		var part_name: String = CUTS[i][0]
		var rect: Rect2i = CUTS[i][1]
		var layer := frame.duplicate()

		# 挖掉優先順序在前面、已經被別的部件取走的像素，避免同一塊重複出現在兩片圖上
		for j in range(i):
			layer.fill_rect(CUTS[j][1], Color(0, 0, 0, 0))

		var out := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		out.fill(Color(0, 0, 0, 0))
		out.blend_rect(layer, rect, rect.position)

		var path := OUT + "body_%s_S.png" % part_name
		print("%s -> %s" % [path, error_string(out.save_png(ProjectSettings.globalize_path(path)))])
	quit()
