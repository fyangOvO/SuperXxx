class_name Hero
extends Node2D
## 玩家唯一直接操控的單位：WASD 走位、滑鼠瞄準射擊、升級、倒下倒數重生。
## 路線 B：world_pos 存邏輯座標 (x,z)，global_position = iso(world_pos)。
## 8 向 WASD 按螢幕方向反解（plan §3.4），滑鼠瞄准用 Iso.mouse_to_world。

const PROJECTILE_SPEED := 42.0
const WALK_FPS := 11.0
const IDLE_FPS := 6.0
const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const FRAME_PX := 128
const FRAME_PX_HIRES := 512
const HIRES_MIN_HEIGHT := 512
const HIRES_BASELINE_Y := 518.0
const HIRES_CONTENT_PX := 456.0
const ACTION_FPS := {"attack": 18.0, "hurt": 12.0, "dead": 10.0}
## W1 武器外型 variant_code（與 equipment.gd WEAPON_VARIANTS / 武器層檔名一致）
const WEAPON_VARIANTS := ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
const WEAPON_ACTIONS := ["walk", "idle", "attack", "hurt", "dead"]  ## 武器層覆蓋的 5 動作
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
var camera: Camera2D
var world_pos := Vector2.ZERO
var loadout := {}
var bag: Array = []
var element := Elements.NONE

signal loadout_changed

var slow_mult := 1.0
var slow_left := 0.0

var _melee_cd := 0.0
var _wave_cd := 0.0
var _rig: HeroRig
var _sprite: Sprite2D
var _aim := Vector2(0, -1)    ## world 方向
var _walk_anim := 0.0
var _facing := "S"
var _atlas_cache := {}
var _layered := false
var _was_moving := false
var _action := ""
var _action_time := 0.0
var _action_fps := 0.0

## W1 雙層合成：_weapon_variant 為空表示走原含劍版（向後相容）。
var _weapon_variant := ""
var _weapon_overlay_tex: Texture2D
var _overlay_cache := {}


func refresh_stats() -> void:
	var ratio := hp / maxf(max_hp, 1.0)
	max_hp = Balance.value("hero_hp")
	speed = Balance.value("hero_speed")
	fire_rate = Balance.value("hero_fire_rate")
	base_damage = Balance.value("hero_damage")
	hp = clampf(max_hp * ratio, 1.0, max_hp)


func equip(item: Dictionary) -> void:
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
	_load_weapon_variant()
	loadout_changed.emit()


func pick_up(item: Dictionary) -> void:
	if not Meta.has_gear_slot(String(item["slot"])) or loadout.has(item["slot"]) or bag.size() >= 24:
		bag.append(item)
		loadout_changed.emit()
	else:
		equip(item)


func replace_item(old: Dictionary, item: Dictionary) -> void:
	var slot_name: String = old["slot"]
	if loadout.get(slot_name) == old:
		loadout[slot_name] = item
		Balance.apply_equipment(loadout)
		refresh_stats()
		_load_weapon_variant()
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
	global_position = Iso.to_screen(world_pos)
	var rig: HeroRig = load("res://scenes/hero_rig.tscn").instantiate() as HeroRig
	_rig = rig
	add_child(_rig)
	_sprite = _rig.part("body")
	_load_weapon_variant()
	_refresh_parts()


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.to_screen(p)


func _physics_process(delta: float) -> void:
	if not alive:
		_tick_dead(delta)
		respawn_left = maxf(0.0, respawn_left - delta)
		if respawn_left <= 0.0:
			revive()
		return
	_tick_slow(delta)

	## 8 向 WASD：按螢幕方向反解到 world 方向
	var dir := Iso.wasd_to_world(
		Input.is_physical_key_pressed(KEY_W),
		Input.is_physical_key_pressed(KEY_S),
		Input.is_physical_key_pressed(KEY_A),
		Input.is_physical_key_pressed(KEY_D)
	)
	if dir.length_squared() > 0.0:
		dir = dir.normalized()
		world_pos += dir * speed * slow_mult * delta
		_apply_facing(dir)
	var limit := arena_half - 1.0
	world_pos.x = clampf(world_pos.x, -limit, limit)
	world_pos.y = clampf(world_pos.y, -limit, limit)
	global_position = Iso.to_screen(world_pos)

	_animate(delta)
	_update_aim()
	_melee_cd = maxf(0.0, _melee_cd - delta)
	_wave_cd = maxf(0.0, _wave_cd - delta)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _melee_cd <= 0.0:
		_melee()
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and _wave_cd <= 0.0:
		_wave()


func _apply_facing(dir: Vector2) -> void:
	var next := Iso.facing(dir)
	if next == _facing:
		return
	_facing = next
	_refresh_parts()


func _animate(delta: float) -> void:
	var moving := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S) \
		or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D)
	if _action != "":
		_action_time += delta
		_advance_action()
		if _action == "dead":
			return
		var frames := float(_sprite.hframes) if _sprite != null else 1.0
		if _action_time < frames / maxf(_action_fps, 1.0):
			return
		_action = ""
		_action_time = 0.0
		_walk_anim = 0.0
		_refresh_weapon_overlay()  ## 動作結束回到 idle/walk 武器層
	if _layered:
		if moving != _was_moving:
			_was_moving = moving
			_rig.play("walk" if moving else "idle")
		return
	var cur_action := "walk" if moving else "idle"
	var texture := _atlas_texture(cur_action, _facing)
	if _sprite != null and _sprite.texture != texture:
		_apply_body_texture(texture)
		_walk_anim = 0.0
	if moving != _was_moving:
		_was_moving = moving
		_walk_anim = 0.0
		_refresh_weapon_overlay()  ## walk↔idle 切換武器層
	if _sprite == null or _sprite.hframes <= 1:
		return
	if not moving and not _has_atlas("idle"):
		_set_frame(0)
		return
	_walk_anim += delta * (WALK_FPS if moving else IDLE_FPS)
	_set_frame(int(_walk_anim) % _sprite.hframes)


func _play_action(action: String) -> bool:
	if not _has_atlas("walk") or not _has_atlas(action):
		return false
	if _action == "dead":
		return true
	if _action == "hurt" and action == "attack":
		return true
	if _action == action and action != "attack":
		return true
	_action = action
	_action_time = 0.0
	_action_fps = float(ACTION_FPS.get(action, 12.0))
	_apply_body_texture(_atlas_texture(action, _facing))
	_refresh_weapon_overlay()  ## 切到 attack/hurt/dead 對應武器層
	return true


func _advance_action() -> void:
	if _sprite == null or _sprite.hframes <= 1:
		return
	_set_frame(mini(int(_action_time * _action_fps), _sprite.hframes - 1))


func _tick_dead(delta: float) -> void:
	if _action != "dead":
		return
	_action_time += delta
	_advance_action()


func _refresh_parts() -> void:
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_was_moving = false
		_walk_anim = 0.0
		if _action != "" and _has_atlas(_action):
			_apply_body_texture(_atlas_texture(_action, _facing))
			_advance_action()
		else:
			_action = ""
			_action_time = 0.0
			_apply_body_texture(_atlas_texture("walk", _facing))
		_refresh_weapon_overlay()  ## 轉向時武器層換對應方向
		return
	var rig_facing := "E" if _facing == "W" else _facing
	_layered = _rig.apply_character_skin(rig_facing)
	_rig.set_flip(not _layered and _facing == "W")
	if _layered:
		_was_moving = false
		_rig.play("walk" if _was_moving else "idle")
	else:
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("walk", _facing))


func _has_atlas(action: String) -> bool:
	return ResourceLoader.exists(_atlas_path(action, _facing))


func _atlas_path(action: String, facing: String) -> String:
	## W1：只有裝備了武器(variant 非空)時 body 才用無劍底板 + 武器層；
	## 無武器/武器層動作(attack_wave)回落原含劍版，避免空手。
	if _weapon_variant != "" and WEAPON_ACTIONS.has(action):
		var nosword := "res://assets/sprites/hero_%s_nosword_%s.png" % [action, facing]
		if ResourceLoader.exists(nosword):
			return nosword
	return "res://assets/sprites/hero_%s_%s.png" % [action, facing]


func _weapon_path(action: String, facing: String) -> String:
	return "res://assets/sprites/gear_weapon_%s_%s_%s.png" % [_weapon_variant, action, facing]


func _load_weapon_variant() -> void:
	## 從武器槽 item 的 variant 欄位讀外型；無效則清空（走含劍版）。
	var weapon: Dictionary = loadout.get("weapon", {})
	var v := String(weapon.get("variant", ""))
	if v != "" and WEAPON_VARIANTS.has(v):
		_weapon_variant = v
	else:
		_weapon_variant = ""
	_overlay_cache.clear()
	_atlas_cache.clear()  ## body 貼圖快取也含新舊含劍/無劍版本，需失效
	## variant 改變會讓 _atlas_path 結果改變（含劍↔無劍），需重刷 body。
	if is_instance_valid(_rig) and is_instance_valid(_sprite):
		_refresh_parts()
	else:
		_refresh_weapon_overlay()


func _weapon_overlay_texture(action: String, facing: String) -> Texture2D:
	if _weapon_variant == "" or not WEAPON_ACTIONS.has(action):
		return null  ## attack_wave 等動作無武器層，回落含劍版
	var key := _weapon_variant + "_" + action + "_" + facing
	if _overlay_cache.has(key):
		return _overlay_cache[key]
	var path := _weapon_path(action, facing)
	var texture: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_overlay_cache[key] = texture
	return texture


func _refresh_weapon_overlay() -> void:
	if _weapon_variant == "":
		_rig.set_weapon_overlay(null)
		_weapon_overlay_tex = null
		return
	var action := _action if _action != "" else ("walk" if _was_moving else "idle")
	var texture := _weapon_overlay_texture(action, _facing)
	_weapon_overlay_tex = texture
	_rig.set_weapon_overlay(texture, _frame_count(texture) if texture != null else 1)
	_rig.sync_weapon_frame(_sprite.frame if _sprite != null else 0)


func _atlas_texture(action: String, facing: String) -> Texture2D:
	var key := action + "_" + facing
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	var texture := _try_load(action, facing)
	if texture == null:
		texture = _try_load("walk", facing)
	if texture == null:
		texture = Art.HERO_WALK
	_atlas_cache[key] = texture
	return texture


func _try_load(action: String, facing: String) -> Texture2D:
	var path := _atlas_path(action, facing)
	if not ResourceLoader.exists(path):
		return null
	return load(path)


func _apply_body_texture(texture: Texture2D) -> void:
	if _sprite == null or texture == null:
		return
	_rig.set_part("body", texture, _frame_count(texture))
	_rig.sync_weapon_frame(0)


func _set_frame(frame: int) -> void:
	if _sprite == null:
		return
	_sprite.frame = frame
	_rig.sync_weapon_frame(frame)


func _frame_count(texture: Texture2D) -> int:
	if texture == null:
		return 1
	var frame_px := FRAME_PX_HIRES if texture.get_height() > HIRES_MIN_HEIGHT else FRAME_PX
	if texture.get_width() < frame_px:
		return 1
	return maxi(int(texture.get_width() / frame_px), 1)


func _update_aim() -> void:
	if camera == null:
		return
	var mouse_world := Iso.mouse_to_world(camera, get_viewport().get_mouse_position())
	var dir := mouse_world - world_pos
	if dir.length_squared() < 0.01:
		return
	_aim = dir.normalized()


func _melee() -> void:
	_melee_cd = MELEE_COOLDOWN
	if not _play_action("attack"):
		_rig.play("attack_melee")
	var dir := _aim
	if dir.length() < 0.05:
		return
	world_pos += dir * 0.22
	global_position = Iso.to_screen(world_pos)
	Sfx.play("shoot", -4.0)
	Fx.arc(world_pos, dir, MELEE_RANGE, MELEE_ARC)

	var damage := _damage(base_damage * MELEE_MULTIPLIER + (level - 1) * 5.0)
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to: Vector2 = enemy.world_pos - world_pos
		if to.length() > MELEE_RANGE or to.length() < 0.01:
			continue
		if dir.angle_to(to) > MELEE_ARC * 0.5:
			continue
		enemy.take_damage(damage, element)
		if enemy.has_method("apply_element"):
			enemy.apply_element(element)
		if enemy.has_method("knockback"):
			enemy.knockback(1.5, world_pos)
		if _last_crit:
			Fx.play_sprite_effect("critical_hit", enemy.world_pos, 1.0, Color.WHITE)
		Fx.impact(enemy.world_pos, Elements.color(element), 1.1)
		hits += 1
	if hits > 0:
		_hit_stop(0.06)
		_shake(0.28)


func _wave() -> void:
	_wave_cd = 1.0 / fire_rate
	if not _play_action("attack"):
		_rig.play("attack_wave")
	var dir := _aim
	if dir.length() < 0.05:
		return
	var shot := Projectile.new()
	get_parent().add_child(shot)
	shot.launch(world_pos, dir, PROJECTILE_SPEED, _damage(base_damage + (level - 1) * 4.0), true, null, element)
	Sfx.play("shoot", -5.0)
	Fx.muzzle(world_pos, dir)
	_recoil(dir)
	_shake(0.09)


func _recoil(dir: Vector2) -> void:
	world_pos -= dir.normalized() * 0.12
	global_position = Iso.to_screen(world_pos)


var _last_crit := false


func _damage(base: float) -> float:
	var value := base
	if element != Elements.NONE:
		value *= 1.0 + Balance.total_pct("element_damage")
	_last_crit = randf() < Balance.total_pct("crit_chance")
	if _last_crit:
		value *= 1.5 + Balance.total_pct("crit_damage")
	return value


func _hit_stop(duration: float) -> void:
	Engine.time_scale = 0.12
	await get_tree().create_timer(duration * 0.12, true, false, true).timeout
	if get_parent().get("_paused") == true:
		return
	Engine.time_scale = 1.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


func _tick_slow(delta: float) -> void:
	if slow_left <= 0.0:
		return
	slow_left = maxf(0.0, slow_left - delta)
	if slow_left <= 0.0:
		slow_mult = 1.0


func apply_slow(mult: float, duration: float) -> void:
	slow_mult = minf(slow_mult, mult)
	slow_left = maxf(slow_left, duration)


func push(direction: Vector2, distance: float) -> void:
	world_pos += direction.normalized() * distance
	global_position = Iso.to_screen(world_pos)


func take_damage(amount: float) -> void:
	if not alive:
		return
	hp = maxf(0.0, hp - amount)
	_rig.flash()
	if hp <= 0.0:
		alive = false
		respawn_left = respawn_time
		if not _play_action("dead"):
			_rig.play("dead")
		Sfx.play("hero_down", -5.0)
	elif amount >= 1.0:
		if not _play_action("hurt"):
			_rig.play("hurt")


func revive() -> void:
	alive = true
	hp = max_hp * 0.5
	set_world_pos(Vector2(0, 5))
	_action = ""
	_action_time = 0.0
	_walk_anim = 0.0
	_was_moving = false
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("idle", _facing))
		_set_frame(0)
		_refresh_weapon_overlay()
	else:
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
