class_name CameraRig
extends Node2D
## 雙模式鏡頭：戰鬥時追隨英雄（zoom 1.0），建造/預備時拉遠看全圖（zoom 0.5）。
## 路線 B：Camera2D 直接跟隨 target 的 iso 螢幕座標；震屏用 offset。

const FOLLOW_ZOOM := 1.0
const OVERVIEW_ZOOM := 0.5

var camera: Camera2D
var target: Node2D
var is_overview := false

var _shake_left := 0.0
var _shake_power := 0.0


func _ready() -> void:
	add_to_group("camera_rig")
	camera = Camera2D.new()
	camera.zoom = Vector2(OVERVIEW_ZOOM, OVERVIEW_ZOOM)
	add_child(camera)
	camera.make_current()
	_snap()


func set_overview(value: bool, instant := false) -> void:
	is_overview = value
	if instant:
		_snap()


func _snap() -> void:
	global_position = _focus()
	camera.zoom = Vector2(OVERVIEW_ZOOM if is_overview else FOLLOW_ZOOM,
		OVERVIEW_ZOOM if is_overview else FOLLOW_ZOOM)


func _focus() -> Vector2:
	if is_overview or target == null:
		return Vector2.ZERO
	return target.global_position   # target.global_position 已是 iso 螢幕座標


func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	global_position = global_position.lerp(_focus(), 1.0 - exp(-6.0 * delta))
	var target_zoom := OVERVIEW_ZOOM if is_overview else FOLLOW_ZOOM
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
