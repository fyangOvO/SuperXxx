class_name Projectile
extends Node2D
## 用距離判定命中的投射物；帶元素、可穿透、可擊退。
## 路線 B：world_pos 存邏輯座標 (x,z)，global_position = iso(world_pos) 只用於渲染。

const HOMING := 7.0

var velocity := Vector2.ZERO
var damage := 10.0
var life := 1.6
var hits_enemies := true
var speed := 30.0
var target: Node2D = null
var world_pos := Vector2.ZERO
var element := ""
var pierce := 0
var knockback := false

var _sprite: Polygon2D
var _hit: Array[Node2D] = []


func _ready() -> void:
	## 菱形彈丸：16×10 像素 diamond，無需外部貼圖。
	_sprite = Polygon2D.new()
	_sprite.polygon = PackedVector2Array([
		Vector2(0, -5), Vector2(8, 0), Vector2(0, 5), Vector2(-8, 0),
	])
	_sprite.z_index = 30
	add_child(_sprite)
	_tint()


func launch(
	from: Vector2,
	dir: Vector2,
	launch_speed: float,
	dmg: float,
	on_enemies := true,
	homing_target: Node2D = null,
	element_name := "",
	pierce_count := 0,
	does_knockback := false
) -> void:
	world_pos = from
	global_position = Iso.to_screen(world_pos)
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
	if _sprite == null:
		return
	var color: Color = Elements.color(element)
	if not hits_enemies:
		color = Color("#ff6b6b")
	_sprite.color = color


func _physics_process(delta: float) -> void:
	if target != null and is_instance_valid(target):
		var to: Vector2 = target.world_pos - world_pos
		if to.length() > 0.05:
			velocity = velocity.lerp(to.normalized() * speed, clampf(HOMING * delta, 0.0, 1.0))
	world_pos += velocity * delta
	global_position = Iso.to_screen(world_pos)
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not hits_enemies:
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if _hit.has(enemy):
			continue
		if world_pos.distance_to(enemy.world_pos) < 1.0:
			enemy.take_damage(damage, element)
			if element != "" and enemy.has_method("apply_element"):
				enemy.apply_element(element)
			if knockback and enemy.has_method("knockback"):
				enemy.knockback(0.8, world_pos)
			if element == "暗":
				_heal_crystal(damage * 0.05)
			Sfx.play("hit", -7.0)
			Fx.impact(world_pos, Elements.color(element))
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
