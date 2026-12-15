class_name EnemyShot
extends Node3D
## 敵方投射物：蜘蛛網、食人花種子。追著目標飛，命中造成傷害，可附帶減速。

const HOMING := 9.0

var target: Node3D
var speed := 15.0
var damage := 8.0
var slow_mult := 1.0
var slow_time := 0.0
var life := 2.6

var _material: StandardMaterial3D
var _velocity := Vector3.ZERO


func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	mesh.mesh = sphere
	_material = StandardMaterial3D.new()
	_material.emission_enabled = true
	_material.emission_energy_multiplier = 3.0
	mesh.material_override = _material
	add_child(mesh)


func launch(
	from: Vector3,
	aim: Node3D,
	shot_speed: float,
	dmg: float,
	slow: float,
	slow_duration: float,
	tint: Color
) -> void:
	global_position = from
	target = aim
	speed = shot_speed
	damage = dmg
	slow_mult = slow
	slow_time = slow_duration
	if _material != null:
		_material.albedo_color = tint
		_material.emission = tint
	var to := (aim.global_position + Vector3(0, 0.8, 0)) - from
	_velocity = to.normalized() * speed


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		queue_free()
		return
	var to := target.global_position + Vector3(0, 0.8, 0) - global_position
	if to.length() < 0.7:
		_hit()
		return
	_velocity = _velocity.lerp(to.normalized() * speed, clampf(HOMING * delta, 0.0, 1.0))
	global_position += _velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


func _hit() -> void:
	if target.has_method("take_damage"):
		target.take_damage(damage)
	if slow_mult < 1.0 and target.has_method("apply_slow"):
		target.apply_slow(slow_mult, slow_time)
	var tint := Color.WHITE
	if _material != null:
		tint = _material.emission
	Fx.impact(global_position, tint, 0.7)
	queue_free()
