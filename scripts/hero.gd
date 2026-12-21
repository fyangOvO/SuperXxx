class_name Hero
extends CharacterBody3D
## 玩家唯一直接操控的單位：WASD 走位、滑鼠瞄準射擊、升級、倒下倒數重生。

const PROJECTILE_SPEED := 42.0
const WALK_FPS := 11.0
const IDLE_FPS := 6.0
## 8 向順時針：atan2(x, z)，0=S，+45=SE…；正向仍走分件骨架，斜向退整圖原畫。
const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const FRAME_PX := 128           ## 舊規格幀寬（1024×128 = 8 幀）
const FRAME_PX_HIRES := 512     ## 新規格幀寬（4096×576 = 8 幀 8 向原畫）
const HIRES_MIN_HEIGHT := 512   ## 圖高超過此值視為新規格
const HERO_WORLD_HEIGHT := 2.304 ## 舊規格整圖高換算(128×0.018)，只用於 128 級回落
## 2K 英雄表（hero_swordswoman_8dir_walk）：角色內容 y 62..518、腳底基線 y=518。
## 角色視覺身高沿用舊規格 122px×0.018=2.196 世界單位，避免換素材後角色忽大忽小。
const HIRES_BASELINE_Y := 518.0
const HIRES_CONTENT_PX := 456.0
const HERO_CONTENT_HEIGHT := 2.196
## body 幀中心在無 offset 時的世界高度：root 0.792 + (78-64)×0.018 = 1.044。
const HERO_RIG_CENTER_Y := 1.044

## 8 向整圖動作表（SE 先行）：attack 8f@18fps / hurt 8f@12fps / dead 8f@10fps（末幀保持）。
const ACTION_FPS := {"attack": 18.0, "hurt": 12.0, "dead": 10.0}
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
var _action := ""
var _action_time := 0.0
var _action_fps := 0.0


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
		_tick_dead(delta)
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
	## 8 向：atan2(x,z) 得 -PI..PI(-S→SE→E…)，+PI 後 mod 8 得索引；@ 22.5° 為扇區邊界。
	var angle := atan2(dir.x, dir.z)
	var index := int(round((angle / TAU) * 8.0)) % 8
	if index < 0:
		index += 8
	var next: String = FACINGS_8[index]
	if next == _facing:
		return
	_facing = next
	_refresh_parts()


func _animate(delta: float) -> void:
	var moving := velocity.length() > 0.1
	if _action != "":
		_action_time += delta
		_advance_action()
		if _action == "dead":
			return
		var frames := float(_sprite.hframes)
		if _action_time < frames / maxf(_action_fps, 1.0):
			return
		## 單次動作播完：落回行走/待機（下面照常換表並重置相位）。
		_action = ""
		_action_time = 0.0
		_walk_anim = 0.0
	if _layered:
		if moving != _was_moving:
			_was_moving = moving
			_rig.play("walk" if moving else "idle")
		return
	var texture := _atlas_texture("walk" if moving else "idle", _facing)
	if _sprite.texture != texture:
		_apply_body_texture(texture)
		_walk_anim = 0.0
	if moving != _was_moving:
		_was_moving = moving
		_walk_anim = 0.0
	if _sprite.hframes <= 1:
		_sprite.frame = 0
		return
	if not moving and not _has_atlas("idle"):
		_sprite.frame = 0
		return
	_walk_anim += delta * (WALK_FPS if moving else IDLE_FPS)
	_sprite.frame = int(_walk_anim) % _sprite.hframes


func _play_action(action: String) -> bool:
	## 整圖動作狀態機：dead > hurt > attack；缺表時回傳 false，由呼叫方走舊骨架。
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
	return true


func _advance_action() -> void:
	if _sprite == null or _sprite.hframes <= 1:
		return
	_sprite.frame = mini(int(_action_time * _action_fps), _sprite.hframes - 1)


func _tick_dead(delta: float) -> void:
	## 倒下期間 _physics_process 提前返回，這裡單獨推進 death 表到末幀並停住。
	if _action != "dead":
		return
	_action_time += delta
	_advance_action()


func _refresh_parts() -> void:
	## 8 向整圖原畫優先：當前方向有整圖 walk 表就走整圖（不翻轉、不疊分件骨架）。
	## 否則回落：正向 12 片分件齊走骨架，斜向退整圖。
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_was_moving = velocity.length() > 0.1
		_walk_anim = 0.0
		if _action != "" and _has_atlas(_action):
			_apply_body_texture(_atlas_texture(_action, _facing))
			_advance_action()
		else:
			_action = ""
			_action_time = 0.0
			_apply_body_texture(_atlas_texture("walk", _facing))
		return
	var rig_facing := "E" if _facing == "W" else _facing
	_layered = _rig.apply_character_skin(rig_facing)
	_rig.set_flip(not _layered and _facing == "W")
	if _layered:
		_was_moving = velocity.length() > 0.1
		_rig.play("walk" if _was_moving else "idle")
	else:
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("walk", _facing))


func _has_atlas(action: String) -> bool:
	return ResourceLoader.exists(_atlas_path(action, _facing))


func _atlas_path(action: String, facing: String) -> String:
	return "res://assets/sprites/hero_%s_%s.png" % [action, facing]


func _atlas_texture(action: String, facing: String) -> Texture2D:
	## 8 向原名查找；缺素材退回同方向 walk，再退回朝南 walk，最後退回內建佔位圖。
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
	## 整圖逐幀：2K 表按角色內容高標定 pixel_size，並把腳底基線 y=518 對到世界 y=0；
	## 舊 128 表沿用 0.018 口徑。
	var hires := texture != null and texture.get_height() > HIRES_MIN_HEIGHT
	var sprite := _rig.set_part("body", texture, _frame_count(texture))
	if sprite == null or texture == null:
		return
	if hires:
		var px := HERO_CONTENT_HEIGHT / HIRES_CONTENT_PX
		sprite.pixel_size = px
		var center_y := (HIRES_BASELINE_Y - float(texture.get_height()) * 0.5) * px
		sprite.offset = Vector2(0.0, (center_y - HERO_RIG_CENTER_Y) / px)
	else:
		sprite.pixel_size = HERO_WORLD_HEIGHT / float(texture.get_height())
		sprite.offset = Vector2.ZERO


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
	if not _play_action("attack"):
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
	if not _play_action("attack"):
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
	## 暫停時由主流程持有 time_scale；命中停頓不可搶先恢復遊戲。
	if get_parent().get("_paused") == true:
		return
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
		if not _play_action("dead"):
			_rig.play("dead")
		Sfx.play("hero_down", -5.0)
	elif amount >= 1.0:
		if not _play_action("hurt"):
			_rig.play("hurt")


func revive() -> void:
	alive = true
	hp = max_hp * 0.5
	global_position = Vector3(0, 0, 5)
	_action = ""
	_action_time = 0.0
	_walk_anim = 0.0
	_was_moving = false
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("idle", _facing))
		_sprite.frame = 0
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
