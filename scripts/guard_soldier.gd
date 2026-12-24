class_name GuardSoldier
extends Node2D
## 兵營守軍：用玩家共用的 HeroRig 骨架，守在水晶周圍攔截敵人。
## 路線 B：world_pos 邏輯座標，home_position 也用 world 座標。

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
var home_position := Vector2.ZERO
var world_pos := Vector2.ZERO
var skin_tint := Color("#9ec9ff")
var spawn_slot := -1

var _rig: HeroRig
var _attack_cd := 0.0
var _taken_mult := 1.0
var _attack_anim_left := 0.0
var _anim_name := ""
var _facing := "S"
var _elite_cd := 8.0
var _is_elite := false


func setup(
	home: Vector2,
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
	## 增量：兵員生命 / 兵員攻擊 / 攔截廣度 / 兵營耐久
	var talent_hp: float = maxf(0.1, 1.0 + Meta.bonus_pct("barrack_hp"))
	var talent_dmg: float = maxf(0.1, 1.0 + Meta.bonus_pct("barrack_damage"))
	max_hp = MAX_HP * hp_bonus * (1.3 if sword_training else 1.0) * (1.2 if sword_mastery else 1.0) * talent_hp
	damage = DAMAGE * (1.25 if sword_training else 1.0) * (1.2 if sword_mastery else 1.0) * talent_dmg
	taunt_radius = (8.0 if sword_mastery else 5.5) + maxf(0.0, Meta.bonus_flat("barrack_block"))
	_taken_mult = maxf(0.1, 1.0 + Meta.bonus_pct("barrack_damage_taken"))
	_is_elite = sword_mastery
	hp = clampf(max_hp * hp_ratio, 1.0, max_hp)


func _ready() -> void:
	add_to_group("allied_troops")
	global_position = Iso.view_pos(world_pos)
	_rig = load("res://scenes/hero_rig.tscn").instantiate() as HeroRig
	add_child(_rig)
	if _rig.apply_character_skin(_facing, skin_tint):
		_rig.play("idle")
	else:
		_rig.set_part("body", Art.HERO_WALK, 1)


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.view_pos(p)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_attack_anim_left = maxf(0.0, _attack_anim_left - delta)
	_elite_cd = maxf(0.0, _elite_cd - delta)
	var target := _pick_guard_target()
	var move_dir := Vector2.ZERO
	if target != null:
		var to: Vector2 = target.world_pos - world_pos
		if to.length() <= ATTACK_RANGE:
			if _attack_cd <= 0.0:
				## 專注光環（aura_focus）：兵攻速提升（需專注·精通）
				_attack_cd = 0.9 / maxf(0.2, Aura.focus_mult(world_pos, true))
				_attack_anim_left = 0.28
				target.take_damage(damage, Elements.NONE)
				Fx.impact(target.world_pos, Color("#9ec9ff"), 0.55)
				## 主題士兵攻擊特效（視覺）；精英（sword_mastery）週期性放技能特效。
				var attack_id := ThemeCombat.current_fx("soldier_attack")
				if ThemeCombat.current_registered("soldier_attack"):
					SkillFx.play(attack_id, target.world_pos, 0.6)
				if _is_elite and _elite_cd <= 0.0:
					_elite_cd = 8.0
					var elite_id := ThemeCombat.current_fx("soldier_elite")
					if ThemeCombat.current_registered("soldier_elite"):
						SkillFx.play(elite_id, target.world_pos, 0.75)
		else:
			move_dir = to.normalized()
	else:
		var home_delta := home_position - world_pos
		if home_delta.length() > 1.3:
			move_dir = home_delta.normalized()
	world_pos = ForestTerrain.move(world_pos, move_dir * MOVE_SPEED * delta, 0.3)
	global_position = Iso.view_pos(world_pos)
	if move_dir.length_squared() > 0.01:
		_face(move_dir)
	_set_animation("attack_melee" if _attack_anim_left > 0.0 else ("walk" if move_dir.length_squared() > 0.01 else "idle"))


func take_damage(amount: float, _element := "") -> void:
	if not alive:
		return
	## 兵營耐久增量 + 堅壁光環（aura_guard）
	hp = maxf(0.0, hp - amount * _taken_mult * Aura.guard_taken_mult(world_pos))
	if hp <= 0.0:
		_die()
	elif _rig != null:
		## E-10：閃光唯一入口。守軍只有 _rig 一個子節點，modulate 由 self 往下傳染。
		Fx.flash_node(self, 0.1)


func _pick_guard_target() -> Enemy:
	var crystal := get_tree().get_first_node_in_group("crystal")
	var best: Enemy
	var best_distance := GUARD_RADIUS
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.hp <= 0.0:
			continue
		if crystal != null and enemy.world_pos.distance_to(crystal.world_pos) > GUARD_RADIUS:
			continue
		var distance := world_pos.distance_to(enemy.world_pos)
		if distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func _face(dir: Vector2) -> void:
	var next := _facing
	if absf(dir.x) > absf(dir.y):
		next = "E" if dir.x >= 0.0 else "W"
	else:
		next = "S" if dir.y >= 0.0 else "N"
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
