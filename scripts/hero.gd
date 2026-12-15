class_name Hero
extends CharacterBody3D
## 玩家唯一直接操控的單位：WASD 走位、滑鼠瞄準射擊、升級、倒下倒數重生。

const PROJECTILE_SPEED := 42.0
const WALK_FPS := 11.0
const IDLE_FPS := 6.0
const FRAME_PX := 128

## 分部件骨架身體：這 12 片齊了就用骨骼模式，缺任何一片就退回單張逐幀圖。
const BODY_PARTS := [
	"foot_l", "foot_r", "shin_l", "shin_r", "thigh_l", "thigh_r",
	"torso", "arm_l", "arm_r", "forearm_l", "forearm_r", "head",
]

## 7 部位裝備（頭/身/首飾/手×2/腿×2/護腿×2/鞋×2/披風），有圖才顯示。
const GEAR_PARTS := [
	"gear_head", "gear_body", "gear_neck", "gear_hand_l", "gear_hand_r",
	"gear_leg_l", "gear_leg_r", "gear_shin_l", "gear_shin_r",
	"gear_foot_l", "gear_foot_r", "cape",
]

const MELEE_RANGE := 2.8
const MELEE_ARC := deg_to_rad(115.0)
const MELEE_MULTIPLIER := 1.6
const MELEE_COOLDOWN := 0.34

var max_hp := 160.0
var speed := 9.0
var fire_rate := 4.0
var base_damage := 16.0
var respawn_time := 6.0

var hp := 160.0
var level := 1
var xp := 0.0
var xp_need := 100.0
var alive := true
var respawn_left := 0.0
var arena_half := 24.0
var camera: Camera3D
var loadout := {}
var bag: Array = []
var element := Elements.NONE

signal loadout_changed

var slow_mult := 1.0
var slow_left := 0.0

var _melee_cd := 0.0
var _wave_cd := 0.0
var _rig: HeroRig
var _sprite: Sprite3D
var _aim := Vector3(0, 0, 1)
var _walk_anim := 0.0
var _facing := "S"
var _atlas_cache := {}
var _layered := false
var _was_moving := false


func refresh_stats() -> void:
	## 裝備或卡片變動後重算數值；血量按比例保留，避免穿裝備瞬間補滿或歸零。
	var ratio := hp / maxf(max_hp, 1.0)
	max_hp = Balance.value("hero_hp")
	speed = Balance.value("hero_speed")
	fire_rate = Balance.value("hero_fire_rate")
	base_damage = Balance.value("hero_damage")
	hp = clampf(max_hp * ratio, 1.0, max_hp)


func equip(item: Dictionary) -> void:
	## 穿上裝備：同槽直接替換，被換下來的回到背包，數值立即生效。
	var slot_name: String = item["slot"]
	if not Meta.has_gear_slot(slot_name):
		return
	var previous: Dictionary = loadout.get(slot_name, {})
	if not previous.is_empty() and previous != item and bag.size() < 24:
		bag.append(previous)
	bag.erase(item)
	loadout[slot_name] = item
	Balance.apply_equipment(loadout)
	refresh_stats()
	loadout_changed.emit()


func pick_up(item: Dictionary) -> void:
	## 撿到裝備：槽位已解鎖且空著就直接穿，否則進背包等玩家自己換。
	if not Meta.has_gear_slot(String(item["slot"])) or loadout.has(item["slot"]) or bag.size() >= 24:
		bag.append(item)
		loadout_changed.emit()
	else:
		equip(item)


func replace_item(old: Dictionary, item: Dictionary) -> void:
	## 重鑄後換掉同一件：裝備中的直接生效，背包裡的原地換掉。
	var slot_name: String = old["slot"]
	if loadout.get(slot_name, {}) == old:
		loadout[slot_name] = item
		Balance.apply_equipment(loadout)
		refresh_stats()
	else:
		var index := bag.find(old)
		if index >= 0:
			bag[index] = item
		else:
			return
	loadout_changed.emit()


func _ready() -> void:
	add_to_group("hero")
	respawn_time = Balance.value("hero_respawn")
	refresh_stats()
	hp = max_hp
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.2
	shape.shape = cap
	shape.position.y = 0.6
	add_child(shape)

	var rig: HeroRig = load("res://scenes/hero_rig.tscn").instantiate()
	_rig = rig
	add_child(_rig)
	_sprite = _rig.part("body")
	_refresh_parts()


func _physics_process(delta: float) -> void:
	if not alive:
		respawn_left = maxf(0.0, respawn_left - delta)
		if respawn_left <= 0.0:
			revive()
		return

	_tick_slow(delta)

	var dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		dir.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		dir.z += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		dir.x += 1.0
	velocity = dir.normalized() * speed * slow_mult
	_apply_facing(dir)
	move_and_slide()
	_animate(delta)
	var limit := arena_half - 1.0
	global_position = Vector3(
		clampf(global_position.x, -limit, limit),
		0.0,
		clampf(global_position.z, -limit, limit)
	)

	_update_aim()
	_melee_cd = maxf(0.0, _melee_cd - delta)
	_wave_cd = maxf(0.0, _wave_cd - delta)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _melee_cd <= 0.0:
		_melee()
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and _wave_cd <= 0.0:
		_wave()


func _apply_facing(dir: Vector3) -> void:
	if dir.length() < 0.01:
		return
	var next := _facing
	if absf(dir.x) > absf(dir.z):
		next = "E" if dir.x > 0.0 else "W"
	else:
		next = "S" if dir.z > 0.0 else "N"
	if next == _facing:
		return
	_facing = next
	_rig.set_flip(_facing == "W")
	_refresh_parts()


func _animate(delta: float) -> void:
	var moving := velocity.length() > 0.1
	if _layered:
		if moving != _was_moving:
			_was_moving = moving
			_rig.play("walk" if moving else "idle")
		return
	var texture := _atlas_texture("walk" if moving else "idle", _facing)
	if _sprite.texture != texture:
		_rig.set_part("body", texture, _frame_count(texture))
		_walk_anim = 0.0
	if _sprite.hframes <= 1:
		_sprite.frame = 0
		return
	if not moving and not _has_atlas("idle"):
		_sprite.frame = 0
		return
	_walk_anim += delta * (WALK_FPS if moving else IDLE_FPS)
	_sprite.frame = int(_walk_anim) % _sprite.hframes


func _refresh_parts() -> void:
	## 12 片分部件圖齊了走骨架模式；缺一片就退回單張逐幀圖，保證遊戲永遠能跑。
	var lookup := "E" if _facing == "W" else _facing
	_rig.set_direction(lookup)
	_layered = true
	for part_name in BODY_PARTS:
		if not ResourceLoader.exists(_part_path(part_name, lookup)):
			_layered = false
			break

	if _layered:
		for part_name in BODY_PARTS:
			_rig.set_part(part_name, load(_part_path(part_name, lookup)))
		_rig.set_part("body", null)
		var weapon_path := "res://assets/sprites/weapon_r_%s.png" % lookup
		_rig.set_part("wield", load(weapon_path) if ResourceLoader.exists(weapon_path) else null)
		_refresh_gear(lookup)
		_was_moving = velocity.length() > 0.1
		_rig.play("walk" if _was_moving else "idle")
	else:
		for part_name in BODY_PARTS:
			_rig.set_part(part_name, null)
		var texture := _atlas_texture("walk", _facing)
		_rig.set_part("body", texture, _frame_count(texture))


func _refresh_gear(lookup: String) -> void:
	## 7 部位裝備：有圖就穿上，沒圖就藏起來。圖名 gear_<部位>_<方向>.png。
	for part_name in GEAR_PARTS:
		var path := "res://assets/sprites/%s_%s.png" % [part_name, lookup]
		_rig.set_part(part_name, load(path) if ResourceLoader.exists(path) else null)


func _part_path(part_name: String, lookup: String) -> String:
	return "res://assets/sprites/body_%s_%s.png" % [part_name, lookup]


func _has_atlas(action: String) -> bool:
	return ResourceLoader.exists(_atlas_path(action, "E" if _facing == "W" else _facing))


func _atlas_path(action: String, lookup: String) -> String:
	return "res://assets/sprites/hero_%s_%s.png" % [action, lookup]


func _atlas_texture(action: String, facing: String) -> Texture2D:
	## 缺素材時退回同方向的走路圖，再退回朝南走路圖，先保證遊戲能跑。
	var lookup := "E" if facing == "W" else facing
	var key := action + "_" + lookup
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	var texture := _try_load(action, lookup)
	if texture == null:
		texture = _try_load("walk", lookup)
	if texture == null:
		texture = Art.HERO_WALK
	_atlas_cache[key] = texture
	return texture


func _try_load(action: String, lookup: String) -> Texture2D:
	var path := _atlas_path(action, lookup)
	if not ResourceLoader.exists(path):
		return null
	return load(path)


func _frame_count(texture: Texture2D) -> int:
	if texture == null or texture.get_width() < FRAME_PX:
		return 1
	return maxi(int(texture.get_width() / FRAME_PX), 1)


func _update_aim() -> void:
	if camera == null:
		return
	var mouse := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mouse)
	var normal := camera.project_ray_normal(mouse)
	if absf(normal.y) < 0.001:
		return
	var t := -from.y / normal.y
	if t <= 0.0:
		return
	_aim = from + normal * t


func _melee() -> void:
	## 左鍵：身前扇形揮砍。命中多個敵人、帶擊退，命中時做頓幀與震屏。
	_melee_cd = MELEE_COOLDOWN
	_rig.play("attack_melee")
	var origin := global_position + Vector3(0, 0.75, 0)
	var dir := _aim - origin
	dir.y = 0.0
	if dir.length() < 0.05:
		return
	dir = dir.normalized()
	global_position += dir * 0.22
	Sfx.play("shoot", -4.0)
	Fx.arc(global_position + Vector3(0, 0.06, 0), dir, MELEE_RANGE, MELEE_ARC)

	var damage := _damage(base_damage * MELEE_MULTIPLIER + (level - 1) * 5.0)
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to: Vector3 = enemy.global_position - global_position
		to.y = 0.0
		if to.length() > MELEE_RANGE or to.length() < 0.01:
			continue
		if dir.angle_to(to) > MELEE_ARC * 0.5:
			continue
		enemy.take_damage(damage, element)
		if enemy.has_method("apply_element"):
			enemy.apply_element(element)
		if enemy.has_method("knockback"):
			enemy.knockback(1.5, global_position)
		Fx.impact(enemy.global_position + Vector3(0, 0.8, 0), Elements.color(element), 1.1)
		hits += 1

	if hits > 0:
		_hit_stop(0.06)
		_shake(0.28)


func _wave() -> void:
	## 右鍵：從劍尖砍出一道劍氣，飛行中命中敵人。
	_wave_cd = 1.0 / fire_rate
	_rig.play("attack_wave")
	var origin := global_position + Vector3(0, 0.75, 0)
	var dir := _aim - origin
	dir.y = 0.0
	if dir.length() < 0.05:
		return
	var shot := Projectile.new()
	get_parent().add_child(shot)
	shot.launch(origin, dir, PROJECTILE_SPEED, _damage(base_damage + (level - 1) * 4.0), true, null, element)
	Sfx.play("shoot", -5.0)
	Fx.muzzle(origin, dir)
	_recoil(dir)
	_shake(0.09)


func _recoil(dir: Vector3) -> void:
	## 劍氣後座：出劍瞬間人被推後一點點，補一點反作用力。
	global_position -= dir.normalized() * 0.12


func _damage(base: float) -> float:
	## 元素加成只在有元素時套用；暴擊按暴擊率與暴擊傷害滾。
	var value := base
	if element != Elements.NONE:
		value *= 1.0 + Balance.total_pct("element_damage")
	if randf() < Balance.total_pct("crit_chance"):
		value *= 1.5 + Balance.total_pct("crit_damage")
	return value


func _hit_stop(duration: float) -> void:
	## 命中瞬間把時間放慢一點，讓打擊有重量。
	Engine.time_scale = 0.12
	await get_tree().create_timer(duration * 0.12, true, false, true).timeout
	Engine.time_scale = 1.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


func _tick_slow(delta: float) -> void:
	## 蜘蛛網之類的減速，時間到自動恢復原速。
	if slow_left <= 0.0:
		return
	slow_left = maxf(0.0, slow_left - delta)
	if slow_left <= 0.0:
		slow_mult = 1.0


func apply_slow(mult: float, duration: float) -> void:
	slow_mult = minf(slow_mult, mult)
	slow_left = maxf(slow_left, duration)


func push(direction: Vector3, distance: float) -> void:
	## 被衝撞撞飛：直接位移，之後仍受場地邊界限制。
	global_position += direction.normalized() * distance


func take_damage(amount: float) -> void:
	if not alive:
		return
	hp = maxf(0.0, hp - amount)
	_rig.flash()
	if hp <= 0.0:
		alive = false
		respawn_left = respawn_time
		_rig.play("dead")
		Sfx.play("hero_down", -5.0)
	else:
		_rig.play("hurt")


func revive() -> void:
	alive = true
	hp = max_hp * 0.5
	global_position = Vector3(0, 0, 5)
	_rig.play("idle")


func add_xp(amount: float) -> void:
	if not alive:
		amount *= 0.5
	xp += amount
	while xp >= xp_need:
		xp -= xp_need
		level += 1
		xp_need *= 1.25
		hp = minf(max_hp, hp + 20.0)
