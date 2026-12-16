class_name GuardSoldier
extends CharacterBody3D
## 兵營守軍：用玩家共用的 HeroRig 骨架，守在水晶周圍攔截敵人。

signal died(soldier: GuardSoldier)

const MAX_HP := 90.0
const DAMAGE := 12.0
const ATTACK_RANGE := 1.65
const GUARD_RADIUS := 12.0
const MOVE_SPEED := 5.2

var hp := MAX_HP
var max_hp := MAX_HP
var damage := DAMAGE
var taunt_radius := 5.5
var alive := true
var home_position := Vector3.ZERO
var skin_tint := Color("#9ec9ff")
var spawn_slot := -1

var _rig: HeroRig
var _attack_cd := 0.0
var _attack_anim_left := 0.0
var _anim_name := ""
var _facing := "S"


func setup(
	home: Vector3,
	tint := Color("#9ec9ff"),
	sword_training := false,
	sword_mastery := false,
	hp_training_1 := false,
	hp_training_2 := false
) -> void:
	home_position = home
	skin_tint = tint
	apply_upgrade(sword_training, sword_mastery, hp_training_1, hp_training_2)


func apply_upgrade(sword_training: bool, sword_mastery: bool, hp_training_1: bool, hp_training_2: bool) -> void:
	var hp_ratio := hp / maxf(max_hp, 1.0)
	var hp_bonus := 1.0 + (0.2 if hp_training_1 else 0.0) + (0.35 if hp_training_2 else 0.0)
	max_hp = MAX_HP * hp_bonus * (1.3 if sword_training else 1.0) * (1.2 if sword_mastery else 1.0)
	damage = DAMAGE * (1.25 if sword_training else 1.0) * (1.2 if sword_mastery else 1.0)
	taunt_radius = 8.0 if sword_mastery else 5.5
	hp = clampf(max_hp * hp_ratio, 1.0, max_hp)


func _ready() -> void:
	add_to_group("allied_troops")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.1
	shape.shape = capsule
	shape.position.y = 0.55
	add_child(shape)
	_rig = load("res://scenes/hero_rig.tscn").instantiate() as HeroRig
	add_child(_rig)
	if _rig.apply_character_skin(_facing, skin_tint):
		_rig.play("idle")
	else:
		_rig.set_part("body", Art.HERO_WALK, 1)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_attack_anim_left = maxf(0.0, _attack_anim_left - delta)
	var target := _pick_guard_target()
	var move_dir := Vector3.ZERO
	if target != null:
		var to := target.global_position - global_position
		to.y = 0.0
		if to.length() <= ATTACK_RANGE:
			if _attack_cd <= 0.0:
				_attack_cd = 0.9
				_attack_anim_left = 0.28
				target.take_damage(damage, Elements.NONE)
				Fx.impact(target.global_position + Vector3(0, 0.75, 0), Color("#9ec9ff"), 0.55)
		else:
			move_dir = to.normalized()
	else:
		var home_delta := home_position - global_position
		home_delta.y = 0.0
		if home_delta.length() > 1.3:
			move_dir = home_delta.normalized()

	velocity = move_dir * MOVE_SPEED
	move_and_slide()
	global_position.y = 0.0
	if move_dir.length_squared() > 0.01:
		_face(move_dir)
	_set_animation("attack_melee" if _attack_anim_left > 0.0 else ("walk" if move_dir.length_squared() > 0.01 else "idle"))


func take_damage(amount: float, _element := "") -> void:
	if not alive:
		return
	hp = maxf(0.0, hp - amount)
	if hp <= 0.0:
		_die()
	elif _rig != null:
		_rig.flash(Color(1.7, 2.0, 2.4), 0.1)


func _pick_guard_target() -> Enemy:
	var crystal := get_tree().get_first_node_in_group("crystal") as Node3D
	var best: Enemy
	var best_distance := GUARD_RADIUS
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.hp <= 0.0:
			continue
		if crystal != null and enemy.global_position.distance_to(crystal.global_position) > GUARD_RADIUS:
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func _face(dir: Vector3) -> void:
	var next := _facing
	if absf(dir.x) > absf(dir.z):
		next = "E" if dir.x >= 0.0 else "W"
	else:
		next = "S" if dir.z >= 0.0 else "N"
	if next == _facing:
		return
	_facing = next
	_rig.apply_character_skin("E" if next == "W" else next, skin_tint)
	_rig.set_flip(next == "W")


func _set_animation(action: String) -> void:
	if action == _anim_name:
		return
	_anim_name = action
	_rig.play(action)


func _die() -> void:
	alive = false
	remove_from_group("allied_troops")
	set_physics_process(false)
	died.emit(self)
	if _rig != null:
		_rig.play("dead")
	await get_tree().create_timer(0.45).timeout
	queue_free()
