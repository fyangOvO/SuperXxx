class_name Barracks
extends Node3D
## 局外解鎖的兵營：產生少量守軍，守軍陣亡後按倒數補位。

signal troop_count_changed

const GUARD_TINT := Color("#9ec9ff")

var troop_capacity := 1
var respawn_seconds := 8.0
var sword_training := false
var sword_mastery := false
var hp_training_1 := false
var hp_training_2 := false
var _troops: Array[GuardSoldier] = []
var _occupied_slots := {}
var _spawn_left := 0.0
var _index := 0


func configure(
	capacity: int,
	respawn_time: float,
	has_sword_training := false,
	has_sword_mastery := false,
	has_hp_training_1 := false,
	has_hp_training_2 := false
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


func _ready() -> void:
	add_to_group("barracks")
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
	var spawn_position := global_position + Vector3(cos(angle), 0.0, sin(angle)) * 1.7
	var troop := GuardSoldier.new()
	troop.spawn_slot = slot
	troop.setup(spawn_position, GUARD_TINT, sword_training, sword_mastery, hp_training_1, hp_training_2)
	troop.position = to_local(spawn_position)
	troop.died.connect(_on_troop_died)
	_troops.append(troop)
	_occupied_slots[slot] = true
	add_child(troop)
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
	_add_box("營舍", Vector3(2.4, 1.4, 2.2), Vector3(0, 0.7, 0), Color("#526a68"))
	_add_box("屋頂", Vector3(2.8, 0.45, 2.6), Vector3(0, 1.55, 0), Color("#a27d57"))
	_add_box("門", Vector3(0.6, 0.9, 0.12), Vector3(0, 0.48, 1.12), Color("#29394a"))
	_add_box("旗杆", Vector3(0.12, 1.25, 0.12), Vector3(0.85, 2.35, 0.75), Color("#d5e5ee"))
	_add_box("守軍旗", Vector3(0.75, 0.42, 0.08), Vector3(1.2, 2.55, 0.75), GUARD_TINT)


func _add_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh_instance.material_override = material
	mesh_instance.position = at
	add_child(mesh_instance)
