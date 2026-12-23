extends Node
## 8 向改动回归截图（路線 B 2D）：主場景實例化後強制斜向 SE，
## 離屏截圖確認 _apply_facing(Vector2) 與整圖路徑渲染無報錯。

const MAIN_SCENE := "res://scenes/main.tscn"
const OUT := "C:/Users/11265/AppData/Local/Temp/dir8_regression.png"


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		print("[DIR8SHOT] FAIL scene load")
		get_tree().quit(1)
		return
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	for _i in 12:
		await get_tree().process_frame
	## 收起開局配置面板（只改截圖用實例，不動原始碼）
	main.set("first_wave_started", true)
	var loadout = main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	await get_tree().process_frame
	print("[DIR8SHOT] main scene instantiated")

	# 找英雄，强制斜向 SE 看整图路径是否渲染
	var hero = get_tree().get_first_node_in_group("hero")
	if hero != null:
		hero.call("_apply_facing", Vector2(1, 1))
		print("[DIR8SHOT] hero facing set to SE, layered=%s" % str(hero.get("_layered")))
		# 让相机跟随英雄拉近，看清整图角色
		var rig = get_tree().get_first_node_in_group("camera_rig")
		if rig == null:
			rig = main.get("cam_rig")
		if rig != null and rig.has_method("set_overview"):
			rig.call("set_overview", false, true)
	else:
		print("[DIR8SHOT] WARN hero not found")
	for _i in 10:
		await get_tree().process_frame

	var tex := get_viewport().get_texture()
	var img := tex.get_image() if tex != null else null
	if img != null and not img.is_empty():
		var err := img.save_png(OUT)
		print("[DIR8SHOT] saved=%s err=%d size=%dx%d" % [OUT, err, img.get_width(), img.get_height()])
		get_tree().quit(0 if err == OK else 1)
	else:
		## headless 無渲染後緩衝，截圖須以 --position -3000,-3000（非 --headless）執行
		var headless := DisplayServer.get_name() == "headless"
		print("[DIR8SHOT] %s viewport image (headless=%s)" % ["SKIP" if headless else "FAIL", str(headless)])
		get_tree().quit(0 if headless else 1)
