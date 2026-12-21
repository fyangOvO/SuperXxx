class_name Enemy
extends Node2D
## 森林戰役：8 種敵人 + 首領巨角鹿王。行為分四類：衝水晶、週期衝撞、定點遠程、定點抓人。
## 路線 B：world_pos 邏輯座標，global_position = iso(world_pos)，全部距離判定用 world_pos。

signal died(enemy: Enemy)
signal summon_requested(kind: int, position: Vector2, hp_mult: float)

const WOLF := 0
const BOAR := 1
const BISON := 2
const SWARM := 3
const SPIDER := 4
const CENTIPEDE := 5
const FLOWER := 6
const VINE := 7
const BOSS := 8

const WEB_SLOW := 0.55
const WEB_SLOW_TIME := 3.0
const CHARGE_SPEED := 2.6
const WOLF_IDLE_FPS := 5.0
const WOLF_WALK_FPS := 8.0
const WOLF_ATTACK_FPS := 12.0
const WOLF_HURT_FPS := 12.0
const WOLF_DEATH_FPS := 10.0
const WOLF_ATTACK_TIME := 0.45
const WOLF_HURT_TIME := 0.25
const WOLF_DEATH_BUFFER := 0.15
const WOLF_SCALE := 0.22          ## 768 幀 → 約 169px
const WOLF_OFFSET_Y := -55.0      ## 腳底對齊（幀高 768，基線 y=660 → 中心偏移 -276×scale）
const WOLF_ANIM_IDLE := 0
const WOLF_ANIM_WALK := 1
const WOLF_ANIM_ATTACK := 2
const WOLF_ANIM_HURT := 3
const WOLF_ANIM_DEATH := 4
const WOLF_ATTACK_PATH := "res://assets/sprites/wolf_attack.png"
const WOLF_HURT_PATH := "res://assets/sprites/wolf_hurt.png"
const WOLF_DEATH_PATH := "res://assets/sprites/wolf_death.png"

var kind := WOLF
var counted := true
var resistances := {}
var hp := 60.0
var max_hp := 60.0
var speed := 3.0
var damage := 10.0
var attack_range := 1.9
var attack_interval := 1.0
var xp_reward := 10.0
var world_pos := Vector2.ZERO

var _cd := 0.0
var _special_cd := 0.0
var _dash_left := 0.0
var _dash_dir := Vector2.ZERO
var _trampled := false
var _summoned := false
var _hp_mult := 1.0
var _sprite: Sprite2D
var _collide_radius := 0.35
var _stun_left := 0.0
var _slow_left := 0.0
var _slow_mult := 1.0
var _burn_left := 0.0
var _burn_dps := 0.0
var _poison_left := 0.0
var _poison_dps := 0.0
var _fx_cd := 0.0
var _wolf := false
var _wolf_anim := WOLF_ANIM_IDLE
var _wolf_frames := 8
var _anim_time := 0.0
var _wolf_attack_tex: Texture2D
var _wolf_hurt_tex: Texture2D
var _wolf_death_tex: Texture2D
var _attack_left := 0.0
var _hurt_left := 0.0
var _dying := false
var _velocity := Vector2.ZERO


func _ready() -> void:
	add_to_group("enemies")
	global_position = Iso.to_screen(world_pos)
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.to_screen(p)


func setup(enemy_kind: int, hp_mult: float) -> void:
	kind = enemy_kind
	_hp_mult = hp_mult
	match kind:
		WOLF:
			_stats(50.0, 4.4, 9.0, 2.0, 0.9, 10.0)
			_look_wolf(0.32)
			resistances = {"雷": "weak", "毒": "resist"}
		BOAR:
			_stats(120.0, 2.9, 14.0, 2.0, 1.1, 16.0)
			_look(Art.GRUNT, Color(1.0, 0.72, 0.55), 0.5)
			resistances = {"火": "weak", "風": "resist"}
		BISON:
			_stats(380.0, 1.9, 26.0, 2.2, 1.3, 40.0)
			_look(Art.SAPPER, Color(0.70, 0.72, 0.82), 0.75)
			resistances = {"毒": "weak", "冰": "resist"}
		SWARM:
			_stats(16.0, 5.6, 4.0, 1.6, 0.7, 4.0)
			_look(Art.GRUNT, Color(1.0, 0.92, 0.45), 0.3)
			resistances = {"火": "weak", "毒": "immune"}
		SPIDER:
			_stats(85.0, 3.0, 8.0, 7.5, 2.8, 14.0)
			_look(Art.GRUNT, Color(0.86, 0.62, 1.0), 0.48)
			resistances = {"光": "weak", "毒": "resist"}
		CENTIPEDE:
			_stats(140.0, 2.6, 11.0, 2.0, 1.0, 12.0)
			_look(Art.SAPPER, Color(0.65, 1.0, 0.66), 0.45)
			resistances = {"冰": "weak", "雷": "resist"}
		FLOWER:
			_stats(150.0, 0.0, 14.0, 11.0, 2.2, 12.0)
			_look(Art.SAPPER, Color(1.0, 0.58, 0.85), 0.6)
			resistances = {"火": "weak", "毒": "resist"}
		VINE:
			_stats(130.0, 0.0, 7.0, 4.5, 0.6, 10.0)
			_look(Art.SAPPER, Color(0.50, 0.90, 0.55), 0.52)
			resistances = {"火": "weak", "冰": "resist"}
		BOSS:
			_stats(1400.0, 2.1, 45.0, 2.6, 1.3, 150.0)
			_look(Art.ELITE, Color(1.0, 0.86, 0.55), 1.1)
			resistances = {"毒": "weak", "暗": "weak", "火": "resist", "冰": "resist"}
	max_hp *= hp_mult
	hp = max_hp


func _stats(hp_value: float, move_speed: float, hit_damage: float, reach: float, interval: float, xp: float) -> void:
	max_hp = hp_value
	speed = move_speed
	damage = hit_damage
	attack_range = reach
	attack_interval = interval
	xp_reward = xp


func _look(texture: Texture2D, tint: Color, scale: float) -> void:
	_sprite.texture = texture
	_sprite.modulate = tint
	_sprite.scale = Vector2(scale, scale)
	_sprite.offset = Vector2(0, -8)


func _look_wolf(radius: float) -> void:
	_wolf = true
	_anim_time = 0.0
	_wolf_attack_tex = _optional_texture(WOLF_ATTACK_PATH)
	_wolf_hurt_tex = _optional_texture(WOLF_HURT_PATH)
	_wolf_death_tex = _optional_texture(WOLF_DEATH_PATH)
	_play_wolf_anim(WOLF_ANIM_IDLE)
	_sprite.modulate = Color.WHITE
	_sprite.scale = Vector2(WOLF_SCALE, WOLF_SCALE)
	_sprite.offset = Vector2(0, WOLF_OFFSET_Y)
	_collide_radius = radius


func _optional_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _play_wolf_anim(anim: int) -> void:
	if anim == _wolf_anim and _sprite.texture != null:
		return
	var tex: Texture2D = Art.WOLF_IDLE
	match anim:
		WOLF_ANIM_WALK:
			tex = Art.WOLF_WALK
		WOLF_ANIM_ATTACK:
			tex = _wolf_attack_tex
		WOLF_ANIM_HURT:
			tex = _wolf_hurt_tex
		WOLF_ANIM_DEATH:
			tex = _wolf_death_tex
	if tex == null:
		tex = Art.WOLF_IDLE
		anim = WOLF_ANIM_IDLE
	_wolf_anim = anim
	_sprite.texture = tex
	_wolf_frames = maxi(1, int(tex.get_width() / maxi(1, tex.get_height())))
	_sprite.hframes = _wolf_frames
	_sprite.vframes = 1
	_sprite.frame = 0
	_anim_time = 0.0


func _wolf_trigger_attack() -> void:
	if _wolf and not _dying and _wolf_attack_tex != null:
		_attack_left = WOLF_ATTACK_TIME


func _begin_wolf_death() -> void:
	_dying = true
	_attack_left = 0.0
	_hurt_left = 0.0
	_velocity = Vector2.ZERO
	remove_from_group("enemies")
	_play_wolf_anim(WOLF_ANIM_DEATH)
	_sprite.modulate = Color.WHITE
	Sfx.play("enemy_die", -7.0)
	died.emit(self)
	var hold := float(_wolf_frames) / WOLF_DEATH_FPS + WOLF_DEATH_BUFFER
	get_tree().create_timer(hold).timeout.connect(queue_free)


func _animate_wolf(delta: float) -> void:
	if not _wolf:
		return
	if _dying or _wolf_anim == WOLF_ANIM_DEATH:
		_play_wolf_anim(WOLF_ANIM_DEATH)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_DEATH_FPS), _wolf_frames - 1)
		return
	if _hurt_left > 0.0 and _wolf_hurt_tex != null:
		_hurt_left = maxf(0.0, _hurt_left - delta)
		_play_wolf_anim(WOLF_ANIM_HURT)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_HURT_FPS), _wolf_frames - 1)
		return
	if _attack_left > 0.0 and _wolf_attack_tex != null:
		_attack_left = maxf(0.0, _attack_left - delta)
		_play_wolf_anim(WOLF_ANIM_ATTACK)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_ATTACK_FPS), _wolf_frames - 1)
		return
	var walking := _velocity.length() > 0.1
	if walking:
		_play_wolf_anim(WOLF_ANIM_WALK)
		_anim_time += delta
		_sprite.frame = int(_anim_time * WOLF_WALK_FPS) % _wolf_frames
	else:
		_play_wolf_anim(WOLF_ANIM_IDLE)
		_anim_time += delta
		_sprite.frame = int(_anim_time * WOLF_IDLE_FPS) % _wolf_frames


func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		if _dying:
			_animate_wolf(delta)
		return
	_tick_status(delta)
	if hp <= 0.0:
		return
	_cd = maxf(0.0, _cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	if _stun_left > 0.0:
		_velocity = Vector2.ZERO
		_animate_wolf(delta)
		return
	match kind:
		FLOWER, VINE:
			_tick_siege(delta)
		BOAR, BOSS:
			_tick_charger(delta)
		SPIDER:
			_tick_spider(delta)
		_:
			_tick_walker(delta)
	_tick_hero_contact()
	_animate_wolf(delta)


func _tick_walker(delta: float) -> void:
	var target := _pick_target()
	if target == null:
		return
	var to: Vector2 = target.world_pos - world_pos
	if to.length() > attack_range:
		_velocity = to.normalized() * speed * _slow_mult * _rage_mult()
		world_pos += _velocity * delta
		global_position = Iso.to_screen(world_pos)
		_face(to)
	else:
		_velocity = Vector2.ZERO
		_hit_target(target)


func _tick_charger(delta: float) -> void:
	var target := _pick_target()
	if target == null:
		return
	var to: Vector2 = target.world_pos - world_pos
	var dist := to.length()
	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		_velocity = _dash_dir * speed * CHARGE_SPEED
		world_pos += _velocity * delta
		global_position = Iso.to_screen(world_pos)
		_trample()
		return
	if dist > attack_range and dist < 9.0 and _special_cd <= 0.0:
		_dash_dir = to.normalized()
		_dash_left = 0.55
		_trampled = false
		_special_cd = 4.0 if kind == BOAR else 5.0
		return
	_tick_walker(delta)


func _tick_spider(delta: float) -> void:
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal == null:
		return
	var to: Vector2 = crystal.world_pos - world_pos
	if to.length() > 7.0:
		_velocity = to.normalized() * speed * _slow_mult
		world_pos += _velocity * delta
		global_position = Iso.to_screen(world_pos)
		_face(to)
	else:
		_velocity = Vector2.ZERO
	var hero := _find_hero()
	if hero == null or not hero.alive or _special_cd > 0.0:
		return
	if world_pos.distance_to(hero.world_pos) > 10.0:
		return
	_special_cd = attack_interval
	_spit(hero, WEB_SLOW, WEB_SLOW_TIME, Color("#c9a6ff"), 16.0, damage * 0.5, "mob_web")


func _tick_siege(delta: float) -> void:
	_velocity = Vector2.ZERO
	if kind == VINE:
		_tick_vine(delta)
		return
	if _special_cd > 0.0:
		return
	var target := _pick_ranged_target()
	if target == null:
		return
	_special_cd = attack_interval
	_spit(target, 1.0, 0.0, Color("#ffb3d9"), 13.0, damage)


func _tick_vine(delta: float) -> void:
	var hero := _find_hero()
	if hero == null or not hero.alive:
		return
	var to: Vector2 = hero.world_pos - world_pos
	if to.length() > attack_range or to.length() < 0.8:
		return
	hero.world_pos -= to.normalized() * 1.5 * delta
	hero.global_position = Iso.to_screen(hero.world_pos)
	if _cd <= 0.0:
		_cd = attack_interval
		hero.take_damage(damage)
		_fx("mob_root", hero.world_pos, Color.WHITE, 1.0)


func _tick_hero_contact() -> void:
	var hero := _find_hero()
	if hero == null or not hero.alive or _cd > 0.0:
		return
	if world_pos.distance_to(hero.world_pos) > 1.5:
		return
	_cd = attack_interval
	hero.take_damage(damage * 0.6)
	_wolf_trigger_attack()


func _fx(effect: String, world: Vector2, tint := Color.WHITE, scale := 1.0) -> bool:
	## 貼圖特效優先；未註冊時由上層 fallback 程序特效。
	return Fx.play_sprite_effect(effect, world, scale, tint) != null


func _trample() -> void:
	if _trampled:
		return
	var hero := _find_hero()
	if hero == null or not hero.alive:
		return
	if world_pos.distance_to(hero.world_pos) > 1.8:
		return
	_trampled = true
	hero.take_damage(damage * 1.3)
	hero.push(_dash_dir, 1.8)
	_shake(0.45)
	if not _fx("mob_charge", world_pos + _dash_dir, Color.WHITE, 1.0):
		Fx.impact(hero.world_pos, Color("#ffb56b"), 0.9)


func _hit_target(target: Node2D) -> void:
	if _cd > 0.0:
		return
	_cd = attack_interval
	if target.has_method("take_damage"):
		target.take_damage(damage)
	if kind == SWARM or kind == SPIDER or kind == CENTIPEDE:
		_fx("mob_claw", world_pos, Color.WHITE, 1.0)
	_wolf_trigger_attack()


func _spit(target: Node2D, slow_mult: float, slow_time: float, tint: Color, shot_speed: float, dmg: float, effect := "mob_spit") -> void:
	var shot := EnemyShot.new()
	get_parent().add_child(shot)
	shot.launch(world_pos, target, shot_speed, dmg, slow_mult, slow_time, tint)
	_fx(effect, world_pos, Color.WHITE, 0.9)
	Sfx.play("shoot", -16.0, 0.62)


func _rage_mult() -> float:
	if kind != CENTIPEDE:
		return 1.0
	return 1.0 + (1.0 - hp / maxf(max_hp, 1.0)) * 0.9


func _pick_target() -> Node2D:
	if kind == BISON:
		var tower := _nearest_tower(9.0)
		if tower != null:
			return tower
	var guard := _nearest_guard(8.0)
	if guard != null:
		return guard
	return get_tree().get_first_node_in_group("crystal") as Node2D


func _nearest_guard(max_distance: float) -> Node2D:
	var best: Node2D
	var best_distance := max_distance
	for node in get_tree().get_nodes_in_group("allied_troops"):
		if not is_instance_valid(node) or not node.get("alive"):
			continue
		var distance := world_pos.distance_to(node.world_pos)
		var guard_radius := minf(max_distance, float(node.get("taunt_radius")))
		if distance < best_distance and distance <= guard_radius:
			best = node as Node2D
			best_distance = distance
	return best


func _pick_ranged_target() -> Node2D:
	var best := _nearest_tower(attack_range)
	if best != null:
		return best
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal != null and world_pos.distance_to(crystal.world_pos) < attack_range:
		return crystal
	return null


func _nearest_tower(radius: float) -> Node2D:
	var best: Node2D = null
	var best_dist := radius
	for tower in get_tree().get_nodes_in_group("towers"):
		var d := world_pos.distance_to(tower.world_pos)
		if d < best_dist:
			best_dist = d
			best = tower
	return best


func _find_hero() -> Hero:
	return get_tree().get_first_node_in_group("hero") as Hero


func _face(to: Vector2) -> void:
	if absf(to.x) > 0.05:
		_sprite.flip_h = to.x < 0.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


func apply_element(element_name: String) -> void:
	match element_name:
		"風":
			knockback(0.9, world_pos + Vector2(0, -1))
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


func knockback(distance: float, from: Vector2) -> void:
	var dir := world_pos - from
	if dir.length() < 0.01:
		return
	world_pos += dir.normalized() * distance
	global_position = Iso.to_screen(world_pos)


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
			Fx.spark(world_pos, Elements.color(element_name), 3)
			return
	hp -= final_damage
	if _wolf and hp > 0.0 and final_damage >= 1.0 and _hurt_left <= 0.0 and _wolf_hurt_tex != null:
		_hurt_left = WOLF_HURT_TIME
		_attack_left = 0.0
	if _fx_cd <= 0.0:
		_fx_cd = 0.12
		Fx.flash(_sprite)
		Fx.spark(world_pos, Color(1.0, 0.85, 0.5), 6)
	if kind == BOSS and not _summoned and hp > 0.0 and hp <= max_hp * 0.3:
		_summoned = true
		_summon_pack()
	if hp <= 0.0:
		if _wolf and _wolf_death_tex != null:
			_begin_wolf_death()
			return
		var death_fx := "big_explosion" if kind == BOSS else "explosion"
		var death_scale := 1.6 if kind == BOSS else 1.15
		if Fx.play_sprite_effect(death_fx, world_pos, death_scale, Color(1.0, 0.75, 0.65)) == null:
			Fx.impact(world_pos, Color(1.0, 0.45, 0.35), 1.3)
		Sfx.play("enemy_die", -7.0)
		died.emit(self)
		queue_free()


func _summon_pack() -> void:
	for i in 4:
		var angle := TAU * float(i) / 4.0
		var offset := Vector2(cos(angle), sin(angle)) * 2.6
		summon_requested.emit(WOLF, world_pos + offset, _hp_mult)
	if not _fx("mob_stomp", world_pos, Color.WHITE, 1.3):
		Fx.impact(world_pos, Color("#ffcf6b"), 1.8)
	Sfx.play("wave_start", -12.0)
