extends Node2D
## P1 元素 VFX 实机截图：完全照搬 P0 成功模式（同步 capture、process_frame 驱动）。

var _main: Node2D
var _cam: Camera2D
var _t := 0.0
var _shot := 0
var _done := false

const ELS := ["wind", "fire", "ice", "lightning", "poison", "holy", "dark"]
const ZH := {"wind": "風", "fire": "火", "ice": "冰", "lightning": "雷",
             "poison": "毒", "holy": "光", "dark": "暗"}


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
	print("[P1SHOT] main loaded cam=", _cam)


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
		_cam.zoom = Vector2(0.85, 0.85)
		_cam.offset = Vector2.ZERO
		# 7 元素弹道
		for i in ELS.size():
			var el: String = ELS[i]
			var proj := Projectile.new()
			_main.get("actor_layer").add_child(proj)
			var wy := -3.0 + float(i) * 1.4
			proj.call("launch", Vector2(-2.0, wy), Vector2(1, -1).normalized(), 0.0, 10.0, true, null, str(ZH[el]))
			proj.set_physics_process(false)
		await get_tree().process_frame
		_capture("shots")
		_shot = 1
	elif _shot == 1 and _t > 1.4:
		var fx := get_node_or_null("/root/Fx")
		if fx != null:
			for i in ELS.size():
				var el: String = ELS[i]
				var wy := -3.0 + float(i) * 1.4
				var anchor := Vector2(0.5, 0.86) if el == "holy" else Vector2(0.5, 0.5)
				fx.call("play_sprite_effect", el + "_impact", Vector2(3.0, wy), 1.3, Color.WHITE, 0.0, anchor)
		await get_tree().process_frame
		await get_tree().process_frame
		_capture("impacts")
		_shot = 2
	elif _shot == 2 and _t > 2.2:
		_done = true
		get_tree().quit()


func _capture(tag: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("[P1SHOT] capture %s img=null" % tag)
		return
	var p := "user://p1_" + tag + ".png"
	var err := img.save_png(p)
	print("[P1SHOT] capture %s err=%d path=%s" % [tag, err, ProjectSettings.globalize_path(p)])
