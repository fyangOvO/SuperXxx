extends Node2D
## 地形素材接入验证：用真实 atlas(24格) + manifest(21物件) 铺等角森林地图，离屏截图。
## 只读 assets/terrain，不改 main.gd；跑完自动退出。

const TW := 64
const TH := 32
const HALF := 14

var _layer: TileMapLayer
var _actors: Node2D
var _rng := RandomNumberGenerator.new()
var _cam: Camera2D


func _s(w: Vector2) -> Vector2:
	return Vector2((w.x - w.y) * 32.0, (w.x + w.y) * 16.0)


func _ready() -> void:
	print("[TERRAIN] engine=%s" % Engine.get_version_info().string)
	_rng.seed = 20261221
	_build_tileset()
	_paint_ground()
	_setup_camera()
	_place_focus()
	_place_objects()
	_run_numeric_checks()
	await _capture("overview", Vector2(0, 0), 0.48)
	await _capture("focus", Vector2(-96, 96), 1.0)
	print("[TERRAIN] === done ===")
	get_tree().quit()


func _build_tileset() -> void:
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/terrain/tileset_atlas.png")
	src.texture_region_size = Vector2i(TW, TH)
	src.margins = Vector2i(8, 8)
	src.separation = Vector2i(8, 8)
	for r in 4:
		for c in 6:
			src.create_tile(Vector2i(c, r))
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_size = Vector2i(TW, TH)
	ts.add_source(src, 0)
	_layer = TileMapLayer.new()
	_layer.tile_set = ts
	_layer.z_index = -10
	add_child(_layer)
	print("[TERRAIN] atlas regions=%d" % src.get_tiles_count())


func _atlas_coord(x: int, z: int) -> Vector2i:
	var d := sqrt(float(x * x + z * z))
	# 中心湿石广场
	if d < 3.2:
		return Vector2i(3 + _rng.randi_range(0, 2), 1)
	# 泥土小径：从中心向右前方延伸
	if z >= 6 and z <= 8 and x >= -2:
		return Vector2i(_rng.randi_range(0, 2), 2)
	# 零星落叶 / 碎石
	var roll := _rng.randf()
	if roll < 0.05:
		return Vector2i(3 + _rng.randi_range(0, 2), 2)
	if roll < 0.08:
		return Vector2i(_rng.randi_range(0, 2), 3)
	# 草地明暗按纵深分层：近处亮、远处暗
	var row := 0
	if z < -4:
		row = 1
	elif z <= 3:
		row = 0
	var col := _rng.randi_range(0, 2) + row * 0
	if row == 0:
		col = _rng.randi_range(0, 2) + (_rng.randi_range(0, 1) * 3)
	else:
		col = _rng.randi_range(0, 2)
	return Vector2i(col, row)


func _paint_ground() -> void:
	var placed := 0
	for x in range(-HALF, HALF + 1):
		for z in range(-HALF, HALF + 1):
			var cell := _layer.local_to_map(_s(Vector2(float(x), float(z))))
			_layer.set_cell(cell, 0, _atlas_coord(x, z))
			placed += 1
	print("[TERRAIN] ground tiles=%d (expect %d)" % [placed, (HALF * 2 + 1) * (HALF * 2 + 1)])


func _setup_camera() -> void:
	_actors = Node2D.new()
	_actors.y_sort_enabled = true
	add_child(_actors)
	_cam = Camera2D.new()
	_cam.zoom = Vector2(0.48, 0.48)
	add_child(_cam)
	_cam.make_current()


func _add_overlay(path: String, w: Vector2, offset: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.centered = false
	s.position = _s(w) - offset
	s.z_index = -5
	_actors.add_child(s)
	return s


func _place_focus() -> void:
	_add_overlay("res://assets/terrain/rune_ring.png", Vector2(0, 0), Vector2(128, 64))
	_add_overlay("res://assets/terrain/spawn_marker.png", Vector2(2, 8), Vector2(64, 32))


func _place_objects() -> void:
	var f := FileAccess.open("res://assets/terrain/manifest.json", FileAccess.READ)
	if f == null:
		push_error("[TERRAIN] manifest open failed")
		return
	var data: Dictionary = JSON.parse_string(f.get_as_text())
	var objs: Array = data.get("objects", [])
	var placed := 0
	for i in objs.size():
		var o: Dictionary = objs[i]
		var tex: Texture2D = load("res://assets/terrain/" + str(o["file"]))
		if tex == null:
			continue
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		# 环形散布，避开水晶中心与出生口
		var ang := TAU * float(i) / float(objs.size()) + 0.35
		var radius := 5.5 + float(i % 4) * 2.0
		var wx := cos(ang) * radius
		var wz := sin(ang) * radius
		var anchor: Array = o["anchor"]
		s.position = _s(Vector2(wx, wz)) - Vector2(float(anchor[0]), float(anchor[1])) + Vector2(0, 8)
		_actors.add_child(s)
		placed += 1
	print("[TERRAIN] objects placed=%d / %d" % [placed, objs.size()])


func _run_numeric_checks() -> void:
	print("[TERRAIN] --- numeric ---")
	for c in [Vector2(-14, -14), Vector2(14, -14), Vector2(14, 14), Vector2(-14, 14)]:
		var s := _s(c)
		var cell := _layer.local_to_map(s)
		var center := _layer.map_to_local(cell)
		print("[TERRAIN] world(%d,%d) S=%s cell=%s hit=%s" % [
			int(c.x), int(c.y), str(s), str(cell), str(center.is_equal_approx(s))])
	var rune := _s(Vector2(0, 0))
	var spawn := _s(Vector2(2, 8))
	print("[TERRAIN] crystal=%s spawn=%s child_count=%d" % [str(rune), str(spawn), _actors.get_child_count()])


func _capture(tag: String, cam_pos: Vector2, zoom: float) -> void:
	_cam.position = cam_pos
	_cam.zoom = Vector2(zoom, zoom)
	for _i in 4:
		await get_tree().process_frame
	var tex := get_viewport().get_texture()
	if tex == null:
		print("[TERRAIN] capture %s SKIP (no render target in headless)" % tag)
		return
	var img := tex.get_image()
	if img == null or img.is_empty():
		print("[TERRAIN] capture %s SKIP (empty image)" % tag)
		return
	var p := "user://terrain_" + tag + ".png"
	var e := img.save_png(p)
	print("[TERRAIN] capture %s err=%d path=%s" % [tag, e, ProjectSettings.globalize_path(p)])
