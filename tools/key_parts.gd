extends SceneTree
## 一次性工具：把 assets/sprites 裡所有部件圖的洋紅底去掉（掃描資料夾，不寫死清單）。

const DIR := "res://assets/sprites/"


func _init() -> void:
	var names := DirAccess.get_files_at(DIR)
	var count := 0
	for file_name in names:
		if not file_name.ends_with(".png"):
			continue
		if not (file_name.begins_with("body_") or file_name.begins_with("weapon_")
				or file_name.begins_with("gear_") or file_name.begins_with("cape_")):
			continue
		var path := DIR + file_name
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		image.convert(Image.FORMAT_RGBA8)
		var keyed := 0
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				var magenta := minf(c.r, c.b) - c.g
				if magenta > 0.40:
					image.set_pixel(x, y, Color(0, 0, 0, 0))
					keyed += 1
				elif magenta > 0.22:
					keyed += 1
					image.set_pixel(x, y, Color(minf(c.r, c.g + 0.12), c.g, minf(c.b, c.g + 0.12), c.a * 0.55))
		if keyed > 0:
			image.save_png(ProjectSettings.globalize_path(path))
			count += 1
	print("keyed files: %d" % count)
	quit()
