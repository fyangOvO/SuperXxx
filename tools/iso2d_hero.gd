extends Node2D
## 英雄特寫：載入主場景，鏡頭對準英雄並放大，驗證 2D 角色渲染正確。

var _main: Node2D
var _cam: Camera2D
var _hero: Node2D
var _t := 0.0
var _done := false


func _ready() -> void:
	call_deferred("setup")


func setup() -> void:
	_main = load("res://scenes/main.tscn").instantiate() as Node2D
	add_child(_main)
	await get_tree().process_frame
	await get_tree().process_frame
	_cam = _main.get("cam_rig").get("camera") as Camera2D
	_hero = _main.get("hero") as Node2D
	## 停用 camera_rig 的自動跟隨，完全手動控制
	var rig = _main.get("cam_rig")
	rig.set_physics_process(false)
	rig.set_process(false)
	## 隱藏 HUD/面板
	for key in ["hud", "loadout", "inventory", "cards", "tree_panel", "summary"]:
		var node = _main.get(key)
		if node == null:
			continue
		## CanvasLayer 與 CanvasItem 都有 visible 屬性
		node.set("visible", false)
		var panel = node.get("_panel")
		if panel != null:
			panel.set("visible", false)
	_hero.call("set_world_pos", Vector2(0, 4))


func _process(delta: float) -> void:
	if _done or _cam == null:
		return
	_t += delta
	for key in ["loadout", "hud"]:
		var node = _main.get(key)
		if node != null:
			node.set("visible", false)
	_cam.zoom = Vector2(2.5, 2.5)
	_cam.position = _hero.global_position
	_cam.offset = Vector2.ZERO
	if _t > 0.8 and not _done:
		_done = true
		var img := get_viewport().get_texture().get_image()
		var p := "user://iso2d_hero.png"
		var err := img.save_png(p)
		print("[HERO] capture err=%d path=%s" % [err, ProjectSettings.globalize_path(p)])
		get_tree().quit()
