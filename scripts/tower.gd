class_name ArrowTower
extends Node2D
## 附屬箭塔：自動索敵射擊；被打爆後癱瘓，倒數結束自動修復。
## 路線 B：world_pos 邏輯座標，Sprite2D 視覺。

signal destroyed(tower: ArrowTower)
signal revived(tower: ArrowTower)

const PROJECTILE_SPEED := 34.0
const RANGE := 12.0

var element := ""
var enhance := ""
var hp := 100.0
var max_hp := 100.0
var disabled := false
var disable_left := 0.0
var world_pos := Vector2.ZERO

var _cd := 0.0
var _damage := 11.0
var _fire_rate := 1.6
var _shots := 1
var _pierce := 0
var _knockback := false
const TEX_BODY := "res://assets/tower/tower_body.png"
const TEX_TOP := "res://assets/tower/tower_top_4dir.png"
const TEX_DISABLED := "res://assets/tower/tower_disabled.png"
const TEX_ARROW := "res://assets/tower/tower_arrow.png"

var _sprite: Sprite2D       ## 塔身（正常/癱瘓切換）
var _top: AnimatedSprite2D  ## 4 向塔頂旋轉層（S/E/N/W）


func _ready() -> void:
	add_to_group("towers")
	global_position = Iso.to_screen(world_pos)
	_sprite = Sprite2D.new()
	_sprite.texture = load(TEX_BODY) as Texture2D
	_sprite.centered = false
	_sprite.offset = Vector2(-64, -144)  ## 貼圖 (64,144) 腳底落在 world 點
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)

	## 塔頂 4 向層：S,E,N,W 四格，每格 96×64；安装座 (48,42) 對齊 body (64,49)。
	var top_tex := load(TEX_TOP) as Texture2D
	var top_frames := SpriteFrames.new()
	if top_frames.has_animation("default"):
		top_frames.remove_animation("default")
	top_frames.add_animation("dir")
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = top_tex
		at.region = Rect2(float(i * 96), 0.0, 96.0, 64.0)
		top_frames.add_frame("dir", at)
	_top = AnimatedSprite2D.new()
	_top.sprite_frames = top_frames
	_top.animation = "dir"
	_top.frame = 0
	_top.centered = false
	## top 左上角 = body 左上角 + (16,7)；body 左上角在 (-64,-144)。
	_top.offset = Vector2(-64 + 16, -144 + 7)
	_top.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_top.z_index = 1
	add_child(_top)

	max_hp = Balance.value("tower_hp")
	hp = max_hp
	_apply_modules()


func _face_target(dir: Vector2) -> void:
	## 由 world 方向選 S/E/N/W 塔頂幀。等角下 x＞0 偏 E，y＞0 偏 S。
	if absf(dir.x) >= absf(dir.y):
		_top.frame = 1 if dir.x > 0.0 else 3   ## E / W
	else:
		_top.frame = 2 if dir.y < 0.0 else 0   ## N / S


func setup(element_name: String, enhance_name: String) -> void:
	element = element_name
	enhance = enhance_name
	_apply_modules()


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.to_screen(p)


func _apply_modules() -> void:
	_damage = Balance.value("tower_damage")
	_fire_rate = Balance.value("tower_fire_rate")
	_shots = 1
	_pierce = 0
	_knockback = false
	match element:
		"風":
			_fire_rate *= 1.2
		"光":
			_damage *= 1.1
	match enhance:
		"破刃":
			_damage *= 1.15
		"擊退":
			_knockback = true
		"穿透":
			_pierce = 1
		"數量":
			_shots = 2
			_damage *= 0.7
	if element != "" and element != Elements.NONE:
		_damage *= 1.0 + Balance.total_pct("element_damage")


func _physics_process(delta: float) -> void:
	if disabled:
		disable_left = maxf(0.0, disable_left - delta)
		if disable_left <= 0.0:
			_revive()
		return
	_cd = maxf(0.0, _cd - delta)
	if _cd > 0.0:
		return
	var target := _nearest_enemy()
	if target == null:
		return
	_cd = 1.0 / _fire_rate
	var origin := world_pos
	var dir: Vector2 = target.world_pos - origin
	if dir.length() < 0.05:
		return
	_face_target(dir)
	for i in _shots:
		var spread := 0.0 if i == 0 else (0.12 if i % 2 == 1 else -0.12)
		var shot_dir := dir.normalized().rotated(spread)
		var shot := Projectile.new()
		get_parent().add_child(shot)
		shot.launch(origin, shot_dir, PROJECTILE_SPEED, _damage, true, target, element, _pierce, _knockback)
	Sfx.play("tower_shoot", -9.0, 1.12)


func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_dist := RANGE
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var d := world_pos.distance_to(enemy.world_pos)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func take_damage(amount: float) -> void:
	if disabled or hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		_disable()


func _disable() -> void:
	disabled = true
	hp = 0.0
	disable_left = Balance.value("tower_disable_time")
	_sprite.texture = load(TEX_DISABLED) as Texture2D
	_top.visible = false
	destroyed.emit(self)


func _revive() -> void:
	disabled = false
	hp = max_hp
	_sprite.texture = load(TEX_BODY) as Texture2D
	_top.visible = true
	revived.emit(self)


func reset() -> void:
	disabled = false
	disable_left = 0.0
	element = ""
	enhance = ""
	max_hp = Balance.value("tower_hp")
	hp = max_hp
	_cd = 0.0
	_sprite.texture = load(TEX_BODY) as Texture2D
	_top.visible = true
	_top.frame = 0
	_apply_modules()
