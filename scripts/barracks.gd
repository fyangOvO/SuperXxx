class_name Barracks
extends Node2D
## 局外解鎖的兵營：產生少量守軍，守軍陣亡後按倒數補位。
## 路線 B：world_pos 邏輯座標，建築本體用 Polygon2D 畫方塊。

signal troop_count_changed

const GUARD_TINT := Color("#9ec9ff")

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
	global_position = Iso.to_screen(p)


func _ready() -> void:
	add_to_group("barracks")
	global_position = Iso.to_screen(world_pos)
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
	## 營舍菱形底座 + 屋頂（等角方塊）
	var base := Polygon2D.new()
	base.polygon = PackedVector2Array([
		Vector2(0, 18), Vector2(46, 0), Vector2(0, -18), Vector2(-46, 0),
	])
	base.color = Color("#526a68")
	add_child(base)
	var roof := Polygon2D.new()
	roof.polygon = PackedVector2Array([
		Vector2(0, -10), Vector2(50, -26), Vector2(0, -42), Vector2(-50, -26),
	])
	roof.color = Color("#a27d57")
	roof.z_index = 2
	add_child(roof)
	var flag := Polygon2D.new()
	flag.polygon = PackedVector2Array([
		Vector2(0, -60), Vector2(24, -66), Vector2(0, -72),
	])
	flag.color = GUARD_TINT
	flag.z_index = 3
	add_child(flag)
