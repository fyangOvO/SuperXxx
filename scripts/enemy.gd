class_name Enemy
extends CharacterBody3D
## 森林戰役：8 種敵人 + 首領巨角鹿王。
## 佔位美術沿用 3 張免費圖，靠色調與大小區分；正式圖出來後換掉 Art 裡的同名檔案即可。
## 行為分四類：衝水晶、週期衝撞、定點遠程、定點抓人。

signal died(enemy: Enemy)
## 首領召喚增援，由 main 負責生成（不計入波次進度）。
signal summon_requested(kind: int, position: Vector3, hp_mult: float)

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

var kind := WOLF
## 只有波次生成的敵人計入波次進度；首領召喚的不算。
var counted := true
## 元素抗性：weak / normal / resist / immune，沒列到的都當 normal。
var resistances := {}
var hp := 60.0
var max_hp := 60.0
var speed := 3.0
var damage := 10.0
var attack_range := 1.9
var attack_interval := 1.0
var xp_reward := 10.0

var _cd := 0.0
var _special_cd := 0.0
var _dash_left := 0.0
var _dash_dir := Vector3.ZERO
var _trampled := false
var _summoned := false
var _hp_mult := 1.0
var _sprite: Sprite3D
var _capsule: CapsuleShape3D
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
	_capsule = CapsuleShape3D.new()
	_capsule.radius = 0.35
	_capsule.height = 1.1
	var shape := CollisionShape3D.new()
	shape.shape = _capsule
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
	_hp_mult = hp_mult
	match kind:
		WOLF:
			_stats(50.0, 4.4, 9.0, 2.0, 0.9, 10.0)
			_look(Art.GRUNT, Color(0.80, 0.86, 1.0), 0.078, 0.32, 0.9)
			resistances = {"雷": "weak", "毒": "resist"}
		BOAR:
			_stats(120.0, 2.9, 14.0, 2.0, 1.1, 16.0)
			_look(Art.GRUNT, Color(1.0, 0.72, 0.55), 0.098, 0.42, 1.2)
			resistances = {"火": "weak", "風": "resist"}
		BISON:
			_stats(380.0, 1.9, 26.0, 2.2, 1.3, 40.0)
			_look(Art.SAPPER, Color(0.70, 0.72, 0.82), 0.135, 0.55, 1.5)
			resistances = {"毒": "weak", "冰": "resist"}
		SWARM:
			_stats(16.0, 5.6, 4.0, 1.6, 0.7, 4.0)
			_look(Art.GRUNT, Color(1.0, 0.92, 0.45), 0.05, 0.18, 0.5)
			resistances = {"火": "weak", "毒": "immune"}
		SPIDER:
			_stats(85.0, 3.0, 8.0, 7.5, 2.8, 14.0)
			_look(Art.GRUNT, Color(0.86, 0.62, 1.0), 0.082, 0.34, 0.95)
			resistances = {"光": "weak", "毒": "resist"}
		CENTIPEDE:
			_stats(140.0, 2.6, 11.0, 2.0, 1.0, 12.0)
			_look(Art.SAPPER, Color(0.65, 1.0, 0.66), 0.075, 0.34, 0.9)
			resistances = {"冰": "weak", "雷": "resist"}
		FLOWER:
			_stats(150.0, 0.0, 14.0, 11.0, 2.2, 12.0)
			_look(Art.SAPPER, Color(1.0, 0.58, 0.85), 0.105, 0.4, 1.0)
			resistances = {"火": "weak", "毒": "resist"}
		VINE:
			_stats(130.0, 0.0, 7.0, 4.5, 0.6, 10.0)
			_look(Art.SAPPER, Color(0.50, 0.90, 0.55), 0.09, 0.38, 0.9)
			resistances = {"火": "weak", "冰": "resist"}
		BOSS:
			_stats(1400.0, 2.1, 45.0, 2.6, 1.3, 150.0)
			_look(Art.ELITE, Color(1.0, 0.86, 0.55), 0.2, 0.8, 2.0)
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


func _look(texture: Texture2D, tint: Color, pixel: float, radius: float, height: float) -> void:
	_sprite.texture = texture
	_sprite.modulate = tint
	_sprite.pixel_size = pixel
	_capsule.radius = radius
	_capsule.height = height


func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		return
	_tick_status(delta)
	if hp <= 0.0:
		return
	_cd = maxf(0.0, _cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	if _stun_left > 0.0:
		velocity = Vector3.ZERO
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


# --- 行為 -----------------------------------------------------------------

func _tick_walker(_delta: float) -> void:
	var target := _pick_target()
	if target == null:
		return
	var to := target.global_position - global_position
	to.y = 0.0
	if to.length() > attack_range:
		velocity = to.normalized() * speed * _slow_mult * _rage_mult()
		move_and_slide()
		global_position.y = 0.0
		_face(to)
	else:
		velocity = Vector3.ZERO
		_hit_target(target)


func _tick_charger(delta: float) -> void:
	## 野豬與鹿王：拉開距離後直線衝撞，撞到英雄會把人撞飛。
	var target := _pick_target()
	if target == null:
		return
	var to := target.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		velocity = _dash_dir * speed * CHARGE_SPEED
		move_and_slide()
		global_position.y = 0.0
		_trample()
		return
	if dist > attack_range and dist < 9.0 and _special_cd <= 0.0:
		_dash_dir = to.normalized()
		_dash_left = 0.55
		_trampled = false
		_special_cd = 4.0 if kind == BOAR else 5.0
		return
	_tick_walker(delta)


func _tick_spider(_delta: float) -> void:
	## 停在離水晶 7 單位處，定期朝英雄吐網。
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal == null:
		return
	var to: Vector3 = crystal.global_position - global_position
	to.y = 0.0
	if to.length() > 7.0:
		velocity = to.normalized() * speed * _slow_mult
		move_and_slide()
		global_position.y = 0.0
		_face(to)
	else:
		velocity = Vector3.ZERO
	var hero := _find_hero()
	if hero == null or not hero.alive or _special_cd > 0.0:
		return
	if global_position.distance_to(hero.global_position) > 10.0:
		return
	_special_cd = attack_interval
	_spit(hero, WEB_SLOW, WEB_SLOW_TIME, Color("#c9a6ff"), 16.0, damage * 0.5)


func _tick_siege(delta: float) -> void:
	## 定點敵人：食人花吐種子打塔與水晶，藤蔓把英雄往自己身上拉。
	velocity = Vector3.ZERO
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
	var to := hero.global_position - global_position
	to.y = 0.0
	if to.length() > attack_range or to.length() < 0.8:
		return
	hero.global_position -= to.normalized() * 1.5 * delta
	if _cd <= 0.0:
		_cd = attack_interval
		hero.take_damage(damage)


func _tick_hero_contact() -> void:
	## 貼到英雄身邊就順手補一刀，避免敵人只顧著打水晶。
	var hero := _find_hero()
	if hero == null or not hero.alive or _cd > 0.0:
		return
	if global_position.distance_to(hero.global_position) > 1.5:
		return
	_cd = attack_interval
	hero.take_damage(damage * 0.6)


func _trample() -> void:
	if _trampled:
		return
	var hero := _find_hero()
	if hero == null or not hero.alive:
		return
	if global_position.distance_to(hero.global_position) > 1.8:
		return
	_trampled = true
	hero.take_damage(damage * 1.3)
	hero.push(_dash_dir, 1.8)
	_shake(0.45)
	Fx.impact(hero.global_position + Vector3(0, 0.7, 0), Color("#ffb56b"), 0.9)


func _hit_target(target: Node3D) -> void:
	if _cd > 0.0:
		return
	_cd = attack_interval
	if target.has_method("take_damage"):
		target.take_damage(damage)


func _spit(target: Node3D, slow_mult: float, slow_time: float, tint: Color, shot_speed: float, dmg: float) -> void:
	var shot := EnemyShot.new()
	get_parent().add_child(shot)
	shot.launch(global_position + Vector3(0, 0.8, 0), target, shot_speed, dmg, slow_mult, slow_time, tint)
	Sfx.play("shoot", -16.0, 0.62)


func _rage_mult() -> float:
	## 蜈蚣：血越少跑越快。
	if kind != CENTIPEDE:
		return 1.0
	return 1.0 + (1.0 - hp / maxf(max_hp, 1.0)) * 0.9


# --- 目標 -----------------------------------------------------------------

func _pick_target() -> Node3D:
	## 定點敵人（食人花、藤蔓）各自在 _tick_siege 裡挑目標，不會走到這裡。
	if kind == BISON:
		var tower := _nearest_tower(9.0)
		if tower != null:
			return tower
	var guard := _nearest_guard(8.0)
	if guard != null:
		return guard
	return get_tree().get_first_node_in_group("crystal")


func _nearest_guard(max_distance: float) -> Node3D:
	var best: Node3D
	var best_distance := max_distance
	for node in get_tree().get_nodes_in_group("allied_troops"):
		if not is_instance_valid(node) or not node.get("alive"):
			continue
		var distance := global_position.distance_to(node.global_position)
		var guard_radius := minf(max_distance, float(node.get("taunt_radius")))
		if distance < best_distance and distance <= guard_radius:
			best = node as Node3D
			best_distance = distance
	return best


func _pick_ranged_target() -> Node3D:
	var best := _nearest_tower(attack_range)
	if best != null:
		return best
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal != null and global_position.distance_to(crystal.global_position) < attack_range:
		return crystal
	return null


func _nearest_tower(radius: float) -> Node3D:
	var best: Node3D = null
	var best_dist := radius
	for tower in get_tree().get_nodes_in_group("towers"):
		var d := global_position.distance_to(tower.global_position)
		if d < best_dist:
			best_dist = d
			best = tower
	return best


func _find_hero() -> Hero:
	return get_tree().get_first_node_in_group("hero") as Hero


func _face(to: Vector3) -> void:
	if absf(to.x) > 0.05:
		_sprite.flip_h = to.x < 0.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


# --- 元素與狀態 -----------------------------------------------------------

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
	if kind == BOSS and not _summoned and hp > 0.0 and hp <= max_hp * 0.3:
		_summoned = true
		_summon_pack()
	if hp <= 0.0:
		var effect_position := global_position + Vector3(0, 0.8, 0)
		if Fx.play_sprite_effect("explosion", effect_position, 1.15, Color(1.0, 0.75, 0.65)) == null:
			Fx.impact(effect_position, Color(1.0, 0.45, 0.35), 1.3)
		Sfx.play("enemy_die", -7.0)
		died.emit(self)
		queue_free()


func _summon_pack() -> void:
	## 鹿王血量掉到 30% 時召喚 4 匹野狼。
	for i in 4:
		var angle := TAU * float(i) / 4.0
		var offset := Vector3(cos(angle), 0.0, sin(angle)) * 2.6
		summon_requested.emit(WOLF, global_position + offset, _hp_mult)
	Fx.impact(global_position + Vector3(0, 1.0, 0), Color("#ffcf6b"), 1.8)
	Sfx.play("wave_start", -12.0)
