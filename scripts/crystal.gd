class_name Crystal
extends Node2D
## 中心水晶塔：會被打破，碎掉後英雄站進圈內讀條修復，超時則本局結束。
## 路線 B：world_pos (0,0)；P0 素材接入：idle/pulse/broken 動畫 + 基座 + 符文圈貼圖。

signal broken
signal repaired
signal collapse_failed

const REPAIR_RADIUS := 3.6

const TEX_IDLE := "res://assets/crystal/crystal_idle.png"
const TEX_PULSE := "res://assets/crystal/crystal_pulse.png"
const TEX_BASE := "res://assets/crystal/crystal_base.png"
const TEX_RING := "res://assets/crystal/crystal_ring.png"
const TEX_BROKEN := "res://assets/crystal/crystal_broken.png"
const TEX_REPAIR := "res://assets/crystal/crystal_repair.png"

var max_hp := 1200.0
var hp := 1200.0
var is_broken := false
var collapse_left := 0.0
var repair_progress := 0.0
var world_pos := Vector2.ZERO

var _crystal: AnimatedSprite2D
var _base: Sprite2D
var _ring: Sprite2D
var _repair: AnimatedSprite2D
var _t := 0.0


func _ready() -> void:
	add_to_group("crystal")
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	global_position = Iso.to_screen(world_pos)
	_build_visual()


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.to_screen(p)


static func _sheet(path: String, fw: int, fh: int, count: int) -> SpriteFrames:
	## 從橫向等格圖集建立 SpriteFrames（單一動畫 "effect"）。
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("effect")
	var tex := load(path) as Texture2D
	for i in count:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(float(i * fw), 0.0, float(fw), float(fh))
		frames.add_frame("effect", at)
	return frames


func _anim_sprite(path: String, fw: int, fh: int, count: int, fps: float,
		loop: bool, anchor: Vector2, z: int) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = _sheet(path, fw, fh, count)
	sprite.animation = "effect"
	sprite.sprite_frames.set_animation_speed("effect", fps)
	sprite.sprite_frames.set_animation_loop("effect", loop)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	## 讓貼圖的 anchor 點落在節點原點（world 投影點）。
	sprite.offset = Vector2(fw, fh) * 0.5 - anchor
	sprite.z_index = z
	add_child(sprite)
	return sprite


func _build_visual() -> void:
	## 地面貼花：符文圈（最底層），修復輝光疊其上。
	_ring = Sprite2D.new()
	_ring.texture = load(TEX_RING) as Texture2D
	_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ring.offset = Vector2(256, 128) * 0.5 - Vector2(128, 64)
	_ring.z_index = 5
	_ring.visible = false
	add_child(_ring)

	_repair = _anim_sprite(TEX_REPAIR, 256, 128, 4, 8.0, true, Vector2(128, 64), 6)
	_repair.visible = false

	## 基隻（菱形石台），anchor (64,32)。
	_base = Sprite2D.new()
	_base.texture = load(TEX_BASE) as Texture2D
	_base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_base.offset = Vector2(128, 64) * 0.5 - Vector2(64, 32)
	_base.z_index = 9
	add_child(_base)

	## 水晶本體：脈動迴圈，anchor (64,176) 腳底落在 world 點。
	_crystal = _anim_sprite(TEX_PULSE, 128, 192, 4, 8.0, true, Vector2(64, 176), 10)
	_crystal.play("effect")


func _process(delta: float) -> void:
	if is_broken:
		collapse_left = maxf(0.0, collapse_left - delta)
		if collapse_left <= 0.0:
			set_process(false)
			collapse_failed.emit()
		return
	_t += delta


func take_damage(amount: float) -> void:
	if is_broken or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	if hp <= 0.0:
		_break_down()
	else:
		Sfx.play("crystal_hit", -12.0)


func reset() -> void:
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	is_broken = false
	collapse_left = 0.0
	repair_progress = 0.0
	_ring.visible = false
	_repair.visible = false
	_crystal.sprite_frames = _sheet(TEX_PULSE, 128, 192, 4)
	_crystal.sprite_frames.set_animation_loop("effect", true)
	_crystal.sprite_frames.set_animation_speed("effect", 8.0)
	_crystal.play("effect")
	_crystal.scale = Vector2.ONE
	_crystal.modulate = Color.WHITE
	set_process(true)


func repair_tick(delta: float) -> void:
	if not is_broken:
		return
	repair_progress = minf(1.0, repair_progress + Balance.value("crystal_repair_per_sec") * delta)
	if repair_progress >= 1.0:
		is_broken = false
		hp = max_hp * 0.35
		_ring.visible = false
		_repair.visible = false
		_crystal.sprite_frames = _sheet(TEX_IDLE, 128, 192, 1)
		_crystal.sprite_frames.set_animation_loop("effect", true)
		_crystal.play("effect")
		_crystal.scale = Vector2.ONE
		_crystal.modulate = Color.WHITE
		Sfx.play("repair_done", -4.0)
		repaired.emit()


func _break_down() -> void:
	is_broken = true
	collapse_left = Balance.value("crystal_collapse_time")
	repair_progress = 0.0
	_ring.visible = true
	_repair.visible = true
	_crystal.sprite_frames = _sheet(TEX_BROKEN, 128, 192, 8)
	_crystal.sprite_frames.set_animation_loop("effect", false)
	_crystal.sprite_frames.set_animation_speed("effect", 12.0)
	_crystal.play("effect")
	_crystal.modulate = Color.WHITE
	Sfx.play("crystal_break", -2.0)
	Fx.play_sprite_effect("shatter", world_pos, 1.5, Color.WHITE)
	broken.emit()
