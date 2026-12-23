class_name Barracks
extends Node2D
## 局外解鎖的兵營：產生少量守軍，守軍陣亡後按倒數補位。
## 路線 B：world_pos 邏輯座標，global_position = iso(world_pos) 只用於渲染。
## 兵營素材：body/damaged 貼圖 + 4 幀旗幟；API（configure/補兵/信號）與戰鬥數值零改動。

signal troop_count_changed

const GUARD_TINT := Color("#9ec9ff")

const TEX_BODY := "res://assets/barracks/barracks_body.png"
const TEX_DAMAGED := "res://assets/barracks/barracks_damaged.png"
const TEX_BANNER := "res://assets/fx/barracks_banner.png"   ## 4 幀横表 48×96×4
const ANCHOR_BODY := Vector2(64, 144)      ## 貼圖腳底 → world 點
const ANCHOR_BANNER := Vector2(8, 88)      ## 旗杆底 → body px(47,57)
const BANNER_MOUNT := Vector2(47, 57)

var troop_capacity := 1
var respawn_seconds := 8.0
var sword_training := false
var sword_mastery := false
var hp_training_1 := false
var hp_training_2 := false
var world_pos := Vector2.ZERO
var _troops: Array[GuardSoldier] = []
var _occupied_slots := {}
var _spawn_left := 0.0
var _index := 0

var _sprite: Sprite2D       ## 本體貼圖（正常/受損換圖）
var _banner: AnimatedSprite2D  ## 4 幀飄動旗幟
var _damaged := false


func configure(
	capacity: int, respawn_time: float,
	has_sword_training := false, has_sword_mastery := false,
	has_hp_training_1 := false, has_hp_training_2 := false
) -> void:
	troop_capacity = maxi(capacity, 1)
	respawn_seconds = maxf(respawn_time, 1.0)
	sword_training = has_sword_training
	sword_mastery = has_sword_mastery
	hp_training_1 = has_hp_training_1
	hp_training_2 = has_hp_training_2
	for troop in _troops:
		if is_instance_valid(troop):
			troop.apply_upgrade(sword_training, sword_mastery, hp_training_1, hp_training_2)


func set_index(index: int) -> void:
	_index = index


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.view_pos(p)


func _ready() -> void:
	add_to_group("barracks")
	global_position = Iso.view_pos(world_pos)
	_build_visual()
	for i in troop_capacity:
		_spawn_troop(i)


func _process(delta: float) -> void:
	_spawn_left = maxf(0.0, _spawn_left - delta)
	_prune_troops()
	if _troops.size() < troop_capacity and _spawn_left <= 0.0:
		if _spawn_troop():
			_spawn_left = respawn_seconds


func reset() -> void:
	set_damaged(false)
	for troop in _troops:
		if is_instance_valid(troop):
			troop.queue_free()
	_troops.clear()
	_occupied_slots.clear()
	_spawn_left = 0.0
	for i in troop_capacity:
		_spawn_troop(i)
	troop_count_changed.emit()


func alive_count() -> int:
	_prune_troops()
	return _troops.size()


func _spawn_troop(requested_slot := -1) -> bool:
	var slot := requested_slot
	if slot < 0:
		for i in troop_capacity:
			if not _occupied_slots.has(i):
				slot = i
				break
	if slot < 0 or slot >= troop_capacity or _occupied_slots.has(slot):
		return false
	var angle := TAU * float(slot) / float(maxi(troop_capacity, 1)) + float(_index) * 0.7
	var spawn_world := world_pos + Vector2(cos(angle), sin(angle)) * 1.7
	var troop := GuardSoldier.new()
	troop.spawn_slot = slot
	troop.setup(spawn_world, GUARD_TINT, sword_training, sword_mastery, hp_training_1, hp_training_2)
	troop.set_world_pos(spawn_world)
	troop.died.connect(_on_troop_died)
	_troops.append(troop)
	_occupied_slots[slot] = true
	get_parent().add_child(troop)
	troop_count_changed.emit()
	return true


func _on_troop_died(troop: GuardSoldier) -> void:
	_troops.erase(troop)
	_occupied_slots.erase(troop.spawn_slot)
	_spawn_left = respawn_seconds
	troop_count_changed.emit()


func _prune_troops() -> void:
	for i in range(_troops.size() - 1, -1, -1):
		if not is_instance_valid(_troops[i]) or not _troops[i].alive:
			_troops.remove_at(i)


func _build_visual() -> void:
	## 本體貼圖：貼圖腳底 (64,144) → world 點，與 tower_body y=144 同基線
	_sprite = Sprite2D.new()
	_sprite.texture = load(TEX_BODY) as Texture2D
	_sprite.centered = false
	_sprite.offset = -ANCHOR_BODY
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)

	## 旗幟 4 幀：杆底 (8,88) 對齊 body 的 (47,57)
	## offset = body 左上角(-64,-144) + (47,57) - (8,88) = (-25,-175)
	var banner_tex := load(TEX_BANNER) as Texture2D
	var banner_frames := SpriteFrames.new()
	if banner_frames.has_animation("default"):
		banner_frames.remove_animation("default")
	banner_frames.add_animation("banner")
	banner_frames.set_animation_speed("banner", 8.0)
	banner_frames.set_animation_loop("banner", true)
	for i in 4:
		var at := AtlasTexture.new()
		at.atlas = banner_tex
		at.region = Rect2(float(i * 48), 0.0, 48.0, 96.0)
		banner_frames.add_frame("banner", at)
	_banner = AnimatedSprite2D.new()
	_banner.sprite_frames = banner_frames
	_banner.animation = "banner"
	_banner.centered = false
	_banner.offset = -ANCHOR_BODY + BANNER_MOUNT - ANCHOR_BANNER
	_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_banner.z_index = 2
	add_child(_banner)
	_banner.play("banner")


func set_damaged(value: bool) -> void:
	## 預留 API：受損態換圖，不影響補兵/數值
	if _damaged == value:
		return
	_damaged = value
	if _sprite != null:
		_sprite.texture = load(TEX_DAMAGED if value else TEX_BODY) as Texture2D

