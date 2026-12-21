extends Node
## 8 向改动回归截图：正向走分件骨架 + 斜向(SE)走整图，离屏截图确认无渲染报错。
## 临时需要 assets/sprites/hero_walk_SE.png（验证后删除）。

const MAIN_SCENE := "res://scenes/main.tscn"
const OUT := "C:/Users/11265/AppData/Local/Temp/dir8_regression.png"


func _ready() -> void:
	await run()


func run() -> void:
	await get_tree().process_frame
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		print("[DIR8SHOT] FAIL scene load")
		get_tree().quit(1)
		return
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	for _i in 20:
		await RenderingServer.frame_post_draw

	# 找英雄，强制斜向 SE 看整图路径是否渲染
	var hero = get_tree().get_first_node_in_group("hero")
	if hero != null:
		hero.call("_apply_facing", Vector3(1, 0, 1))
		print("[DIR8SHOT] hero facing set to SE, layered=%s" % str(hero.get("_layered")))
		# 关掉开局配置面板（CanvasLayer），并让相机跟随英雄拉近，看清整图角色
		for node in get_tree().root.find_children("*", "CanvasLayer", true, false):
			node.visible = false
		var rig := get_tree().get_first_node_in_group("camera_rig")
		if rig != null and rig.has_method("set_overview"):
			rig.call("set_overview", false, true)
	else:
		print("[DIR8SHOT] WARN hero not found")
	for _i in 15:
		await RenderingServer.frame_post_draw

	var tex := get_viewport().get_texture()
	if tex != null:
		var img := tex.get_image()
		if img != null and not img.is_empty():
			var err := img.save_png(OUT)
			print("[DIR8SHOT] saved=%s err=%d size=%dx%d" % [OUT, err, img.get_width(), img.get_height()])
		else:
			print("[DIR8SHOT] FAIL empty image")
	else:
		print("[DIR8SHOT] FAIL null viewport texture")
	get_tree().quit(0)
