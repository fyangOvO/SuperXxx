class_name Crystal
extends StaticBody3D
## 中心水晶塔：會被打破，碎掉後英雄站進圈內讀條修復，超時則本局結束。

signal broken
signal repaired
signal collapse_failed

const REPAIR_RADIUS := 3.6

var max_hp := 1200.0
var hp := 1200.0
var is_broken := false
var collapse_left := 0.0
var repair_progress := 0.0

var _mesh: MeshInstance3D
var _light: OmniLight3D
var _ring: MeshInstance3D
var _t := 0.0


func _ready() -> void:
	add_to_group("crystal")
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.2
	cyl.height = 4.0
	shape.shape = cyl
	shape.position.y = 2.0
	add_child(shape)

	_mesh = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.35
	mesh.bottom_radius = 1.15
	mesh.height = 4.2
	mesh.radial_segments = 6
	mesh.rings = 1
	_mesh.mesh = mesh
	_mesh.position.y = 2.1
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#8ce9ff")
	mat.emission_enabled = true
	mat.emission = Color("#4fc7ff")
	mat.emission_energy_multiplier = 0.45
	mat.rim_enabled = true
	_mesh.material_override = mat
	add_child(_mesh)

	_light = OmniLight3D.new()
	_light.position.y = 2.6
	_light.omni_range = 11.0
	_light.light_color = Color("#7fe3ff")
	_light.light_energy = 1.3
	add_child(_light)

	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = REPAIR_RADIUS - 0.14
	torus.outer_radius = REPAIR_RADIUS
	_ring.mesh = torus
	_ring.visible = false
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color("#ffd166")
	rmat.emission_enabled = true
	rmat.emission = Color("#ffb703")
	_ring.material_override = rmat
	add_child(_ring)


func _process(delta: float) -> void:
	if is_broken:
		collapse_left = maxf(0.0, collapse_left - delta)
		if collapse_left <= 0.0:
			set_process(false)
			collapse_failed.emit()
		return
	_t += delta
	_mesh.position.y = 2.1 + sin(_t * 1.6) * 0.16


func take_damage(amount: float) -> void:
	if is_broken or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	if hp <= 0.0:
		_break_down()
	else:
		Sfx.play("crystal_hit", -12.0)


func reset() -> void:
	## 新的一局：滿血、未碎裂、停止崩解倒數。
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	is_broken = false
	collapse_left = 0.0
	repair_progress = 0.0
	_ring.visible = false
	_mesh.scale = Vector3.ONE
	_light.light_energy = 1.3
	set_process(true)


func repair_tick(delta: float) -> void:
	if not is_broken:
		return
	repair_progress = minf(1.0, repair_progress + Balance.value("crystal_repair_per_sec") * delta)
	if repair_progress >= 1.0:
		is_broken = false
		hp = max_hp * 0.35
		_ring.visible = false
		_mesh.scale = Vector3.ONE
		_light.light_energy = 1.3
		Sfx.play("repair_done", -4.0)
		repaired.emit()


func _break_down() -> void:
	is_broken = true
	collapse_left = Balance.value("crystal_collapse_time")
	repair_progress = 0.0
	_ring.visible = true
	_mesh.scale = Vector3(1.0, 0.3, 1.0)
	_light.light_energy = 0.4
	Sfx.play("crystal_break", -2.0)
	Fx.play_sprite_effect("shatter", global_position + Vector3(0.0, 2.0, 0.0), 1.5, Color.WHITE)
	broken.emit()
