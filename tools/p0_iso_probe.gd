extends Node
## P0 冒烟：实测 Godot 4.7.2 的等角 TileMapLayer API 与坐标公式。
## 已按实测修正：tile_shape=TILE_SHAPE_ISOMETRIC；map_to_local 返回 tile 中心（带半格偏移）；erase_cell 清格。

const TILE_W := 64
const TILE_H := 32

var _pass := 0
var _fail := 0


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[P0][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[P0][FAIL] %s | %s" % [name, detail])


func _ready() -> void:
	print("[P0] Godot %s" % Engine.get_version_info().string)
	_test_api()
	var tile_set := _build_tile_set()
	_test_map_to_local(tile_set)
	_test_local_to_map(tile_set)
	_test_ysort()
	print("[P0] === result: PASS=%d FAIL=%d ===" % [_pass, _fail])


func _test_api() -> void:
	var ts := TileSet.new()
	_check("TILE_SHAPE_ISOMETRIC 枚舉", TileSet.TILE_SHAPE_ISOMETRIC == 1, "value=%d" % TileSet.TILE_SHAPE_ISOMETRIC)
	_check("tile_orientation 不存在", not ("tile_orientation" in ts), "已改用 tile_shape")
	_check("TILE_SHAPE_SQUARE 默认值", ts.tile_shape == TileSet.TILE_SHAPE_SQUARE, "got=%d" % ts.tile_shape)


func _build_tile_set() -> TileSet:
	var image := Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.3, 0.5, 0.3, 1.0))
	var texture := ImageTexture.create_from_image(image)

	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE_W, TILE_H)
	source.create_tile(Vector2i(0, 0))

	var tile_set := TileSet.new()
	tile_set.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tile_set.tile_size = Vector2i(TILE_W, TILE_H)
	tile_set.add_source(source, 0)
	return tile_set


func _test_map_to_local(tile_set: TileSet) -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = tile_set
	add_child(layer)

	# 实测公式（半格偏移菱形网格，tile 中心）：
	#   sx = 32 + 64*col + 32*(row mod 2)
	#   sy = 16 + 16*row
	var cases := [
		[Vector2i(0, 0), Vector2(32, 16)],
		[Vector2i(1, 0), Vector2(96, 16)],
		[Vector2i(0, 1), Vector2(64, 32)],
		[Vector2i(24, 24), Vector2(1568, 400)],
		[Vector2i(48, 48), Vector2(3104, 784)],
	]
	for item in cases:
		var cell: Vector2i = item[0]
		var expected: Vector2 = item[1]
		var actual := layer.map_to_local(cell)
		_check("map_to_local %s" % str(cell), actual.is_equal_approx(expected), "got=%s expected=%s" % [str(actual), str(expected)])

	layer.set_cell(Vector2i(2, 2), 0, Vector2i(0, 0))
	_check("set_cell 生效", layer.get_cell_source_id(Vector2i(2, 2)) == 0, "source_id=0")
	layer.erase_cell(Vector2i(2, 2))
	_check("erase_cell 生效", layer.get_cell_source_id(Vector2i(2, 2)) == -1, "erase 后 source_id=-1")


func _test_local_to_map(tile_set: TileSet) -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = tile_set
	add_child(layer)
	for cell in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(24, 24)]:
		var back := layer.local_to_map(layer.map_to_local(cell))
		_check("local_to_map 往返 %s" % str(cell), back == cell, "got=%s" % str(back))


func _test_ysort() -> void:
	var container := Node2D.new()
	container.y_sort_enabled = true
	add_child(container)
	_check("Node2D.y_sort_enabled 可用", container.y_sort_enabled, "y-sort 排序可用")

	var camera := Camera2D.new()
	camera.zoom = Vector2(0.5, 0.5)
	add_child(camera)
	_check("Camera2D.zoom 可用", camera.zoom.is_equal_approx(Vector2(0.5, 0.5)), "zoom=%s" % str(camera.zoom))
