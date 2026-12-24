class_name CameraRig
extends Node2D
## 雙模式鏡頭：進遊戲即追隨英雄居中放大；overview 供截圖/全景覆核時拉遠聚焦水晶與防線。
## 路線 B：Camera2D 直接跟隨 target 的 iso 螢幕座標；震屏用 offset。

const FOLLOW_ZOOM := 2.15
const OVERVIEW_ZOOM := 1.45

var camera: Camera2D
var target: Node2D
var is_overview := false

var overview_zoom := OVERVIEW_ZOOM
var follow_zoom := FOLLOW_ZOOM
var overview_focus := Vector2.ZERO
var bounds_enabled := false
var world_bounds := Rect2()

var _shake_left := 0.0
var _shake_power := 0.0


func _ready() -> void:
	add_to_group("camera_rig")
	camera = Camera2D.new()
	camera.zoom = Vector2(overview_zoom, overview_zoom)
	add_child(camera)
	camera.make_current()
	_snap()


func configure(cam_cfg: Dictionary, focus_screen: Vector2) -> void:
	overview_zoom = clampf(float(cam_cfg.get("overview_zoom", OVERVIEW_ZOOM)), 0.25, 2.5)
	follow_zoom = clampf(float(cam_cfg.get("follow_zoom", FOLLOW_ZOOM)), 0.5, 2.5)
	overview_focus = focus_screen


func set_world_bounds(min_corner: Vector2, max_corner: Vector2) -> void:
	world_bounds = Rect2(min_corner, max_corner - min_corner)
	bounds_enabled = world_bounds.size.x > 0.0 and world_bounds.size.y > 0.0


func set_overview(value: bool, instant := false) -> void:
	is_overview = value
	if instant:
		_snap()


func _snap() -> void:
	global_position = _focus()
	var z := overview_zoom if is_overview else follow_zoom
	camera.zoom = Vector2(z, z)


func _focus() -> Vector2:
	var p := overview_focus
	if not is_overview and target != null:
		p = target.global_position
	if bounds_enabled and is_inside_tree():
		var zoom := overview_zoom if is_overview else follow_zoom
		var view := get_viewport_rect().size / zoom
		var half := view * 0.5
		if world_bounds.size.x > view.x:
			p.x = clampf(p.x, world_bounds.position.x + half.x, world_bounds.end.x - half.x)
		if world_bounds.size.y > view.y:
			p.y = clampf(p.y, world_bounds.position.y + half.y, world_bounds.end.y - half.y)
	return p


func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	global_position = global_position.lerp(_focus(), 1.0 - exp(-6.0 * delta))
	var target_zoom := overview_zoom if is_overview else follow_zoom
	camera.zoom = camera.zoom.lerp(Vector2(target_zoom, target_zoom), 1.0 - exp(-6.0 * delta))
	_apply_shake(delta)


func shake(power: float, duration := 0.22) -> void:
	_shake_power = maxf(_shake_power, power)
	_shake_left = maxf(_shake_left, duration)


func _apply_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		camera.offset = Vector2.ZERO
		_shake_power = 0.0
		return
	_shake_left = maxf(0.0, _shake_left - delta)
	var falloff := _shake_left / 0.22
	camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_power * falloff
