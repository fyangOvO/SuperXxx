class_name Enemy
extends CharacterBody3D
## 三種敵人：衝水晶的小兵、專拆塔的工兵、皮厚的精英。

signal died(enemy: Enemy)

const GRUNT := 0
const SAPPER := 1
const ELITE := 2

var kind := GRUNT
## 元素抗性：weak / normal / resist / immune，沒列到的都當 normal
var resistances := {}
var hp := 60.0
var max_hp := 60.0
var speed := 3.0
var damage := 10.0
var attack_range := 1.9
var attack_interval := 1.0
var xp_reward := 10.0

var _cd := 0.0
var _sprite: Sprite3D
var _stun_left := 0.0
var _slow_left := 0.0
var _slow_mult := 1.0
var _burn_left := 0.0
var _burn_dps := 0.0
var _poison_left := 0.0
var _poison_dps := 0.0
var _fx_cd := 0.0


func _ready() -> void:
	add_to_group("enemies")
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.1
	shape.shape = cap
	shape.position.y = 0.55
	add_child(shape)

	_sprite = Sprite3D.new()
	_sprite.pixel_size = 0.085
	_sprite.offset = Vector2(0, 8)
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_sprite)


func setup(enemy_kind: int, hp_mult: float) -> void:
	kind = enemy_kind
	match kind:
		GRUNT:
			max_hp = 60.0
			speed = 3.2
			damage = 10.0
			attack_range = 2.0
			attack_interval = 1.0
			xp_reward = 10.0
			_sprite.texture = Art.GRUNT
			resistances = {"火": "weak", "毒": "weak", "暗": "resist"}
		SAPPER:
			max_hp = 90.0
			speed = 2.7
			damage = 26.0
			attack_range = 2.0
			attack_interval = 1.2
			xp_reward = 16.0
			_sprite.texture = Art.SAPPER
			resistances = {"雷": "weak", "冰": "resist", "火": "resist"}
		ELITE:
			max_hp = 320.0
			speed = 2.2
			damage = 40.0
			attack_range = 2.2
			attack_interval = 1.4
			xp_reward = 60.0
			_sprite.texture = Art.ELITE
			resistances = {"光": "immune", "暗": "weak", "火": "resist", "冰": "weak"}
	max_hp *= hp_mult
	hp = max_hp
	_sprite.pixel_size = 0.12 if kind == ELITE else 0.085


func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		return
	_tick_status(delta)
	if hp <= 0.0:
		return
	if _stun_left > 0.0:
		velocity = Vector3.ZERO
		return
	_cd = maxf(0.0, _cd - delta)
	var target := _pick_target()
	if target != null:
		var to := target.global_position - global_position
		to.y = 0.0
		var dist := to.length()
		if dist > attack_range:
			velocity = to.normalized() * speed * _slow_mult
			move_and_slide()
			global_position.y = 0.0
			if absf(to.x) > 0.05:
				_sprite.flip_h = to.x < 0.0
		else:
			velocity = Vector3.ZERO
			if _cd <= 0.0:
				_cd = attack_interval
				if target.has_method("take_damage"):
					target.take_damage(damage)
	# 近身會攻擊英雄
	var hero := get_tree().get_first_node_in_group("hero")
	if hero != null and hero.alive and global_position.distance_to(hero.global_position) < 1.5:
		if _cd <= 0.0:
			_cd = attack_interval
			hero.take_damage(damage * 0.6)


func _pick_target() -> Node3D:
	var crystal := get_tree().get_first_node_in_group("crystal")
	if kind == GRUNT:
		return crystal
	var search_radius := 14.0 if kind == SAPPER else 9.0
	var towers := get_tree().get_nodes_in_group("towers")
	var best: Node3D = null
	var best_dist := search_radius
	for tower in towers:
		var d := global_position.distance_to(tower.global_position)
		if d < best_dist:
			best_dist = d
			best = tower
	return best if best != null else crystal


func apply_element(element_name: String) -> void:
	match element_name:
		"風":
			knockback(0.9, global_position + Vector3(0, 0, 1))
		"火":
			_burn_left = 3.0
			_burn_dps = 3.0
		"冰":
			_slow_left = 2.0
			_slow_mult = 0.75
		"雷":
			_stun_left = 0.5
		"毒":
			_poison_left = 4.0
			_poison_dps = 2.0


func knockback(distance: float, from: Vector3) -> void:
	var dir := global_position - from
	dir.y = 0.0
	if dir.length() < 0.01:
		return
	global_position += dir.normalized() * distance


func _tick_status(delta: float) -> void:
	_fx_cd = maxf(0.0, _fx_cd - delta)
	_stun_left = maxf(0.0, _stun_left - delta)
	_slow_left = maxf(0.0, _slow_left - delta)
	if _slow_left <= 0.0:
		_slow_mult = 1.0
	if _burn_left > 0.0:
		_burn_left = maxf(0.0, _burn_left - delta)
		take_damage(_burn_dps * delta)
	if _poison_left > 0.0:
		_poison_left = maxf(0.0, _poison_left - delta)
		take_damage(_poison_dps * delta)


func take_damage(amount: float, element_name := "") -> void:
	if hp <= 0.0:
		return
	var final_damage := amount
	if element_name != "" and element_name != Elements.NONE:
		final_damage *= Elements.multiplier(String(resistances.get(element_name, "normal")))
		if final_damage <= 0.01:
			_fx_cd = 0.12
			Fx.spark(global_position + Vector3(0, 0.8, 0), Elements.color(element_name), 3)
			return
	hp -= final_damage
	if _fx_cd <= 0.0:
		_fx_cd = 0.12
		Fx.flash(_sprite)
		Fx.spark(global_position + Vector3(0, 0.8, 0), Color(1.0, 0.85, 0.5), 6)
	if hp <= 0.0:
		Fx.impact(global_position + Vector3(0, 0.8, 0), Color(1.0, 0.45, 0.35), 1.3)
		Sfx.play("enemy_die", -7.0)
		died.emit(self)
		queue_free()
