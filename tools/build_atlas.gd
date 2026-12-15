extends SceneTree
## 把洋紅底的 4 幀片段去背並合成橫排 atlas。
## 用法：godot --headless --path . --script res://tools/build_atlas.gd
## 新增動作時，只要把原始圖放進 raw/ 並在 JOBS 加一筆即可；缺檔會自動略過。

const FRAME := 128
const FRAMES_PER_SHEET := 4
const RAW := "res://pixel_chars/hero_swordswoman/raw/"
const OUT := "res://assets/sprites/"

const JOBS := [
	{ "out": "hero_walk_S.png", "sources": ["hero_walk_S_h0.png", "hero_walk_S_h1.png"] },
	{ "out": "hero_walk_N.png", "sources": ["hero_walk_N_h0.png", "hero_walk_N_h1.png"] },
	{ "out": "hero_walk_E.png", "sources": ["hero_walk_E_h0.png", "hero_walk_E_h1.png"] },
	{ "out": "hero_idle_S.png", "sources": ["hero_idle_S_h0.png"] },
	{ "out": "hero_idle_N.png", "sources": ["hero_idle_N_h0.png"] },
	{ "out": "hero_idle_E.png", "sources": ["hero_idle_E_h0.png"] },
]


func _initialize() -> void:
	for job in JOBS:
		_build(job)
	quit()


func _build(job: Dictionary) -> void:
	var sources: Array = job["sources"]
	for name in sources:
		if not FileAccess.file_exists(RAW + name):
			print("SKIP %s（缺 %s）" % [job["out"], name])
			return

	var total := sources.size() * FRAMES_PER_SHEET
	var atlas := Image.create(FRAME * total, FRAME, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))

	var index := 0
	for name in sources:
		var image := Image.load_from_file(ProjectSettings.globalize_path(RAW + name))
		image.convert(Image.FORMAT_RGBA8)
		_key_magenta(image)
		for frame in FRAMES_PER_SHEET:
			var region := image.get_region(Rect2i(frame * FRAME, 0, FRAME, FRAME))
			atlas.blit_rect(region, Rect2i(0, 0, FRAME, FRAME), Vector2i(index * FRAME, 0))
			index += 1

	atlas.save_png(ProjectSettings.globalize_path(OUT + job["out"]))
	print("OK %s frames=%d" % [job["out"], index])


func _key_magenta(image: Image) -> void:
	## 洋紅判定：min(R,B) 明顯高於 G。全洋紅 → 透明，邊緣 → 半透明並去綠邊。
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			var magenta := minf(color.r, color.b) - color.g
			if magenta > 0.40:
				image.set_pixel(x, y, Color(0, 0, 0, 0))
			elif magenta > 0.22:
				var alpha := clampf((0.40 - magenta) / 0.18, 0.0, 1.0)
				image.set_pixel(x, y, Color(
					minf(color.r, color.g + 0.12),
					color.g,
					minf(color.b, color.g + 0.12),
					alpha
				))
