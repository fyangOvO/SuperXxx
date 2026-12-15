class_name CameraRig
extends Node3D
## 雙模式鏡頭：戰鬥時追隨英雄，建造模式拉遠看全圖。

const FOLLOW_OFFSET := Vector3(0.0, 15.0, 14.0)
const OVERVIEW_OFFSET := Vector3(0.0, 40.0, 23.0)

var camera: Camera3D
var target: Node3D
var is_overview := false

var _look := Vector3.ZERO
var _shake_left := 0.0
var _shake_power := 0.0


func _ready() -> void:
	add_to_group("camera_rig")
	camera = Camera3D.new()
	camera.fov = 42.0
	camera.current = true
	var attrs := CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = true
	attrs.dof_blur_far_distance = 30.0
	attrs.dof_blur_far_transition = 24.0
	attrs.dof_blur_amount = 0.08
	camera.attributes = attrs
	add_child(camera)
	_look = Vector3(0, 1, 0)
	global_position = OVERVIEW_OFFSET
	camera.look_at(_look, Vector3.UP)


func set_overview(value: bool, instant := false) -> void:
	is_overview = value
	# 拉遠看全圖時關掉景深，否則整張地圖都會糊掉
	var attrs := camera.attributes as CameraAttributesPractical
	if attrs != null:
		attrs.dof_blur_far_enabled = not value
	if instant:
		_snap()


func _snap() -> void:
	var focus := _focus()
	var offset := OVERVIEW_OFFSET if is_overview else FOLLOW_OFFSET
	global_position = focus + offset
	_look = focus + Vector3(0, 1.0, 0)
	camera.look_at(_look, Vector3.UP)


func _focus() -> Vector3:
	if is_overview or target == null:
		return Vector3.ZERO
	return target.global_position


func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	var focus := _focus()
	var offset := OVERVIEW_OFFSET if is_overview else FOLLOW_OFFSET
	var k := 1.0 - exp(-6.0 * delta)
	global_position = global_position.lerp(focus + offset, k)
	_look = _look.lerp(focus + Vector3(0, 1.0, 0), k)
	if global_position.distance_to(_look) > 0.05:
		camera.look_at(_look, Vector3.UP)
	_apply_shake(delta)


func shake(power: float, duration := 0.22) -> void:
	## 打擊震屏：命中時呼叫，強的蓋過弱的。
	_shake_power = maxf(_shake_power, power)
	_shake_left = maxf(_shake_left, duration)


func _apply_shake(delta: float) -> void:
	if _shake_left <= 0.0:
		camera.h_offset = 0.0
		camera.v_offset = 0.0
		_shake_power = 0.0
		return
	_shake_left = maxf(0.0, _shake_left - delta)
	var falloff := _shake_left / 0.22
	camera.h_offset = randf_range(-1.0, 1.0) * _shake_power * falloff
	camera.v_offset = randf_range(-1.0, 1.0) * _shake_power * falloff
