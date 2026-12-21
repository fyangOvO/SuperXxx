extends Node2D
## P0 素材实机截图：加载主场景，展示水晶/箭塔新贴图，播放 VFX，离屏渲染跑完即退。

var _main: Node2D
var _cam: Camera2D
var _t := 0.0
var _shot := 0
var _done := false


func _ready() -> void:
	call_deferred("setup")


func setup() -> void:
	_main = load("res://scenes/main.tscn").instantiate() as Node2D
	add_child(_main)
	await get_tree().process_frame
	await get_tree().process_frame
	_cam = _main.get("cam_rig").get("camera") as Camera2D
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	var hero = _main.get("hero")
	if hero != null and hero.has_method("set_world_pos"):
		hero.call("set_world_pos", Vector2(0, 4))
	print("[P0SHOT] main loaded cam=", _cam)


func _process(delta: float) -> void:
	if _done or _cam == null:
		return
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	_t += delta
	if _t < 0.8:
		return
	if _shot == 0:
		_cam.zoom = Vector2(0.7, 0.7)
		_cam.offset = Vector2.ZERO
		await get_tree().process_frame
		_capture("scene")
		_shot = 1
	elif _shot == 1 and _t > 1.3:
		## 播放一组特效在场地中央，展示 vfx/小怪贴图
		var fx := get_node_or_null("/root/Fx")
		if fx != null:
			fx.call("play_sprite_effect", "slash", Vector2(-2, 3), 1.4)
			fx.call("play_sprite_effect", "hit", Vector2(2, 4), 1.6)
			fx.call("play_sprite_effect", "explosion", Vector2(4, 1), 1.3)
			fx.call("play_sprite_effect", "mob_charge", Vector2(-3, 6), 1.4)
			fx.call("play_sprite_effect", "mob_web", Vector2(3, 5), 1.4)
		await get_tree().process_frame
		await get_tree().process_frame
		_capture("vfx")
		_shot = 2
	elif _shot == 2 and _t > 1.8:
		## 水晶破碎态
		var crystal = _main.get("crystal")
		if crystal != null and crystal.has_method("take_damage"):
			crystal.call("take_damage", 99999)
		await get_tree().process_frame
		await get_tree().process_frame
		_capture("broken")
		_shot = 3
	elif _shot == 3 and _t > 2.4:
		_done = true
		get_tree().quit()


func _capture(tag: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("[P0SHOT] capture %s img=null" % tag)
		return
	var p := "user://p0_" + tag + ".png"
	var err := img.save_png(p)
	print("[P0SHOT] capture %s err=%d path=%s" % [tag, err, ProjectSettings.globalize_path(p)])
