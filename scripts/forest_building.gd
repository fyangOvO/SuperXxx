class_name ForestBuilding
extends Node2D
## 可重用建築：資料驅動（data/forest/forest_buildings.json）。
## 不可破壞（岩壁／遺跡）與可破壞（木棚／柵欄）共用同一套介面；
## 破壞時同步解除阻擋格、重算流場、限額碎片並防止重複觸發。

signal destroyed(building: ForestBuilding)
signal damaged(building: ForestBuilding, hp_left: float)

const DEBRIS_LIMIT := 5

var id := ""
var type_id := ""
var label := ""
var category := "ancient"
var destructible := false
var max_hp := 0.0
var hp := 0.0
var state := "base"
var world_pos := Vector2.ZERO
var cells := PackedInt32Array()
var map: ForestMap = null
var spec: Dictionary = {}
var passable_after_destroy := false
var contact_radius := 0.8

var _sprite: Sprite2D
var _anchor := Vector2.ZERO
var _destroyed := false
var _debris_spawned := false
var _hit_flash := 0.0


func setup(target_map: ForestMap, data: Dictionary) -> void:
	map = target_map
	id = String(data.get("id", ""))
	type_id = String(data.get("type", ""))
	spec = data.get("spec", {})
	label = String(spec.get("label", type_id))
	category = String(spec.get("category", "ancient"))
	destructible = bool(spec.get("destructible", false))
	max_hp = float(spec.get("hp", 0.0))
	hp = max_hp
	passable_after_destroy = bool(spec.get("passable_after_destroy", false))
	contact_radius = float(spec.get("contact_radius", 0.8))
	state = "base"
	_destroyed = false
	_debris_spawned = false
	var pos_raw: Variant = data.get("pos", Vector2.ZERO)
	world_pos = pos_raw if pos_raw is Vector2 else Vector2.ZERO
	var cell_raw: Variant = data.get("cells", PackedInt32Array())
	if cell_raw is PackedInt32Array:
		cells = cell_raw
	var anchor_raw: Variant = spec.get("anchor", [64, 110])
	if anchor_raw is Array and anchor_raw.size() >= 2:
		_anchor = Vector2(float(anchor_raw[0]), float(anchor_raw[1]))
	name = "ForestBuilding_" + id
	add_to_group("forest_buildings")
	position = Iso.view_pos(world_pos)
	z_as_relative = false
	z_index = 0
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite"
	_sprite.centered = false
	_sprite.position = -_anchor
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_apply_state_texture("base")
	# 不可破壞建築以冷色微亮外框區分（不依賴額外素材）
	if not destructible:
		_sprite.modulate = Color(0.92, 0.96, 1.0, 1.0)


func _apply_state_texture(state_name: String) -> void:
	var states: Dictionary = spec.get("states", {})
	var path := String(states.get(state_name, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		path = String(states.get("base", ""))
	if not path.is_empty() and ResourceLoader.exists(path):
		_sprite.texture = load(path) as Texture2D


func state_name() -> String:
	return state


func is_destroyed() -> bool:
	return _destroyed


func is_destructible() -> bool:
	return destructible and not _destroyed


func damage(amount: float, _from_world: Vector2 = Vector2.INF) -> bool:
	## 回傳是否本次造成破壞。不可破壞或已破壞者直接忽略，不會重複觸發碎片。
	if _destroyed or not destructible or amount <= 0.0:
		return false
	hp = maxf(0.0, hp - amount)
	_hit_flash = 0.12
	if hp <= 0.0:
		_destroy()
		return true
	if state == "base" and hp <= max_hp * 0.55:
		state = "damaged"
		_apply_state_texture("damaged")
	damaged.emit(self, hp)
	return false


func _destroy() -> void:
	if _destroyed:
		return
	_destroyed = true
	state = "rubble"
	_apply_state_texture("rubble")
	_sprite.modulate = Color(0.9, 0.92, 0.95, 1.0)
	if passable_after_destroy and map != null:
		map.set_cells_blocked(cells, false)
	_spawn_debris_once()
	destroyed.emit(self)


func _spawn_debris_once() -> void:
	if _debris_spawned:
		return
	_debris_spawned = true
	var count: int = mini(int(spec.get("fragments", 4)), DEBRIS_LIMIT)
	if count <= 0:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) ^ int(world_pos.x * 17.0) ^ int(world_pos.y * 31.0)
	var layer := get_parent()
	if layer == null:
		return
	for i in count:
		var shard := Polygon2D.new()
		var size := rng.randf_range(2.0, 4.0)
		shard.polygon = PackedVector2Array([Vector2(-size, -size * 0.5), Vector2(size, -size * 0.6), Vector2(size * 0.7, size * 0.6), Vector2(-size * 0.8, size * 0.4)])
		shard.color = [Color("#695947"), Color("#524436"), Color("#8E7C66"), Color("#34434B")][i % 4]
		shard.position = Iso.view_pos(world_pos) + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-12.0, 4.0))
		shard.z_index = 45
		layer.add_child(shard)
		var dest := shard.position + Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(-6.0, 14.0))
		var tw := shard.create_tween()
		tw.set_parallel(true)
		tw.tween_property(shard, "position", dest, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(shard, "modulate:a", 0.0, 0.55).set_delay(0.35)
		tw.chain().tween_callback(shard.queue_free)


func _process(delta: float) -> void:
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta)
		var k := _hit_flash / 0.12
		if not destructible:
			_sprite.modulate = Color(0.92 + 0.35 * k, 0.96 + 0.35 * k, 1.0 + 0.2 * k, 1.0)
		else:
			_sprite.modulate = Color(1.0 + 0.6 * k, 1.0 + 0.6 * k, 1.0 + 0.6 * k, 1.0)
	elif _hit_flash == 0.0 and _sprite != null:
		if not destructible:
			_sprite.modulate = Color(0.92, 0.96, 1.0, 1.0)
		elif not _destroyed:
			_sprite.modulate = Color.WHITE

func reset_state() -> void:
	## 新一局開始時還原可破壞建築（不可破壞者不動）。
	if not destructible:
		return
	hp = max_hp
	state = "base"
	_destroyed = false
	_debris_spawned = false
	_hit_flash = 0.0
	if _sprite != null:
		_sprite.modulate = Color.WHITE
	_apply_state_texture("base")
