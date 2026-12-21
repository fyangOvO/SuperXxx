extends Node2D
## 路線 B 2D 等角畫面截圖：載入真實主場景，離屏渲染後存 overview/follow 兩張。
## 用 --position -3000,-3000 視窗移出螢幕；跑完即 quit，不殘留、不推預覽。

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
	## 隱藏開局配置面板與提示，讓英雄/地形清楚可見（只改截圖用實例，不動原始碼）
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	var hint = _main.get("hint")
	## 把英雄也移到畫面中心附近便於觀察
	var hero = _main.get("hero")
	if hero != null and hero.has_method("set_world_pos"):
		hero.call("set_world_pos", Vector2(0, 3))
	print("[ISO2D] main loaded, cam=", _cam)


func _process(delta: float) -> void:
	if _done or _cam == null:
		return
	## 持續隐藏開局面板（main._process 每幀會重設 visible）
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	_t += delta
	if _t < 0.8:
		return
	if _shot == 0:
		_cam.zoom = Vector2(0.5, 0.5)
		_cam.offset = Vector2.ZERO
		await get_tree().process_frame
		_capture("overview")
		_shot = 1
	elif _shot == 1 and _t > 1.4:
		_cam.zoom = Vector2(1.0, 1.0)
		await get_tree().process_frame
		_capture("follow")
		_shot = 2
	elif _shot == 2 and _t > 2.0:
		_done = true
		get_tree().quit()


func _capture(tag: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		print("[ISO2D] capture %s img=null" % tag)
		return
	var p := "user://iso2d_" + tag + ".png"
	var err := img.save_png(p)
	print("[ISO2D] capture %s err=%d path=%s size=%s" % [
		tag, err, ProjectSettings.globalize_path(p), str(img.get_size())])
