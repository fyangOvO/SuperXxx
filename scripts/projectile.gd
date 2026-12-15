class_name Projectile
extends Node3D
## 用距離判定命中的投射物；帶元素、可穿透、可擊退。

const HOMING := 7.0
const ELEMENT_COLORS := {
	"": Color("#ffe08a"),
	"火": Color("#ff7b3d"),
	"冰": Color("#6fd3ff"),
	"雷": Color("#ffe94d"),
	"毒": Color("#8ee06a"),
	"風": Color("#b8f2e6"),
	"光": Color("#fff6c9"),
	"暗": Color("#a06bff"),
}

var velocity := Vector3.ZERO
var damage := 10.0
var life := 1.6
var hits_enemies := true
var speed := 30.0
var target: Node3D = null
var element := ""
var pierce := 0
var knockback := false

var _mat: StandardMaterial3D
var _hit: Array[Node3D] = []


func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.2
	sphere.height = 0.4
	mesh.mesh = sphere
	_mat = StandardMaterial3D.new()
	_mat.emission_enabled = true
	_mat.emission_energy_multiplier = 4.0
	mesh.material_override = _mat
	add_child(mesh)
	_tint()


func launch(
	from: Vector3,
	dir: Vector3,
	launch_speed: float,
	dmg: float,
	on_enemies := true,
	homing_target: Node3D = null,
	element_name := "",
	pierce_count := 0,
	does_knockback := false
) -> void:
	global_position = from
	speed = launch_speed
	velocity = dir.normalized() * speed
	damage = dmg
	hits_enemies = on_enemies
	target = homing_target
	element = element_name
	pierce = pierce_count
	knockback = does_knockback
	_tint()


func _tint() -> void:
	if _mat == null:
		return
	var color: Color = ELEMENT_COLORS.get(element, ELEMENT_COLORS[""])
	if not hits_enemies:
		color = Color("#ff6b6b")
	_mat.albedo_color = color
	_mat.emission = color


func _physics_process(delta: float) -> void:
	if target != null and is_instance_valid(target):
		var to := target.global_position + Vector3(0, 0.7, 0) - global_position
		if to.length() > 0.05:
			velocity = velocity.lerp(to.normalized() * speed, clampf(HOMING * delta, 0.0, 1.0))
	global_position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not hits_enemies:
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if _hit.has(enemy):
			continue
		if global_position.distance_to(enemy.global_position + Vector3(0, 0.7, 0)) < 1.0:
			enemy.take_damage(damage)
			if element != "" and enemy.has_method("apply_element"):
				enemy.apply_element(element)
			if knockback and enemy.has_method("knockback"):
				enemy.knockback(0.8, global_position)
			if element == "暗":
				_heal_crystal(damage * 0.05)
			Sfx.play("hit", -7.0)
			Fx.impact(global_position, ELEMENT_COLORS.get(element, Color(1.0, 0.85, 0.5)))
			if pierce > 0:
				pierce -= 1
				_hit.append(enemy)
				continue
			queue_free()
			return


func _heal_crystal(amount: float) -> void:
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal != null and crystal.hp > 0.0:
		crystal.hp = minf(crystal.max_hp, crystal.hp + amount)
