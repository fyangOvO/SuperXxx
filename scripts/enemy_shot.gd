class_name EnemyShot
extends Node2D
## 敵方投射物：蜘蛛網、食人花種子。追著目標飛，命中造成傷害，可附帶減速。
## 路線 B：world_pos 邏輯座標，global_position = iso(world_pos) 渲染。

const HOMING := 9.0

var target: Node2D
var speed := 15.0
var damage := 8.0
var slow_mult := 1.0
var slow_time := 0.0
var life := 2.6

var world_pos := Vector2.ZERO
var _velocity := Vector2.ZERO
var _sprite: Polygon2D
var _anim: AnimatedSprite2D
var visual_effect := ""


func _ready() -> void:
	_sprite = Polygon2D.new()
	_sprite.polygon = PackedVector2Array([
		Vector2(0, -6), Vector2(6, 0), Vector2(0, 6), Vector2(-6, 0),
	])
	_sprite.color = Color("#c9a6ff")
	_sprite.z_index = 30
	add_child(_sprite)


func launch(
	from: Vector2,
	aim: Node2D,
	shot_speed: float,
	dmg: float,
	slow: float,
	slow_duration: float,
	tint: Color,
	visual_effect_name := ""
) -> void:
	visual_effect = visual_effect_name
	if not visual_effect.is_empty():
		var fx := get_node_or_null("/root/Fx")
		var frames: SpriteFrames = fx.get("get_effect_frames").call(visual_effect) if fx != null else null
		if frames != null:
			_anim = AnimatedSprite2D.new()
			_anim.sprite_frames = frames
			_anim.animation = "effect"
			_anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_anim.z_index = 30
			add_child(_anim)
			_anim.play("effect")
			_sprite.visible = false
	world_pos = from
	global_position = Iso.view_pos(world_pos)
	target = aim
	speed = shot_speed
	damage = dmg
	slow_mult = slow
	slow_time = slow_duration
	if _sprite != null:
		_sprite.color = tint
	var to: Vector2 = aim.world_pos - from
	_velocity = to.normalized() * speed


func _physics_process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		queue_free()
		return
	var to: Vector2 = target.world_pos - world_pos
	if to.length() < 0.7:
		_hit()
		return
	_velocity = _velocity.lerp(to.normalized() * speed, clampf(HOMING * delta, 0.0, 1.0))
	world_pos += _velocity * delta
	global_position = Iso.view_pos(world_pos)
	life -= delta
	if life <= 0.0:
		queue_free()


func _hit() -> void:
	if target.has_method("take_damage"):
		target.take_damage(damage)
	if slow_mult < 1.0 and target.has_method("apply_slow"):
		target.apply_slow(slow_mult, slow_time)
	var tint := Color.WHITE
	if _sprite != null:
		tint = _sprite.color
	Fx.impact(world_pos, tint, 0.7)
	queue_free()
