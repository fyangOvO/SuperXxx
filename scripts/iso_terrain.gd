class_name IsoTerrain
extends RefCounted
## 路線 B 地形構建：TileSet + 菱形場地 + 焦點層 + 裝飾物。
## 由 main.gd 呼叫，全部用 assets/terrain/ 已驗收素材。

const ATLAS_PATH := "res://assets/terrain/tileset_atlas.png"
const RUNE_PATH := "res://assets/terrain/rune_ring.png"
const SPAWN_PATH := "res://assets/terrain/spawn_marker.png"
const TILE_W := 64
const TILE_H := 32
const COLS := 6
const ROWS := 4
const GUTTER := 8
const MARGIN := 8


## 建 TileSet：等角菱形，24 格（6×4），用 AtlasSource + 手動 region。
static func build_tile_set() -> TileSet:
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_size = Vector2i(TILE_W, TILE_H)
	var atlas_tex := load(ATLAS_PATH) as Texture2D
	var source := TileSetAtlasSource.new()
	source.texture = atlas_tex
	source.texture_region_size = Vector2i(TILE_W, TILE_H)
	source.margins = Vector2i(MARGIN, MARGIN)
	source.separation = Vector2i(GUTTER, GUTTER)
	for r in ROWS:
		for c in COLS:
			source.create_tile(Vector2i(c, r))
	var sid := ts.add_source(source, 0)
	ts.set_source_id(0, sid)
	return ts


## 鋪設菱形場地：world (x,z) ∈ [-half,half]² 逐格映射到 tile cell。
## 用引擎 local_to_map(Iso.to_screen(world)) 反解，避開 GDScript fmod 取模坑（P2 報告）。
static func fill_arena(layer: TileMapLayer, half: int, source_id := 0) -> int:
	layer.clear()
	var count := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261221
	for x in range(-half, half + 1):
		for z in range(-half, half + 1):
			var screen := Iso.to_screen(Vector2(float(x), float(z)))
			var cell := layer.local_to_map(screen)
			## 24 種材質加權：草地 9 / 濕石 3 / 泥土 3 / 落葉 3 / 碎石 3 / 路徑 3
			var alt := _tile_variant(rng, x, z)
			layer.set_cell(cell, source_id, alt)
			count += 1
	return count


static func _tile_variant(rng: RandomNumberGenerator, x: int, z: int) -> Vector2i:
	## 草地為主，其餘材質成「片」點綴（低頻分區），避免逐格隨機造成棋盤感。
	## 每 7×7 格共享一個材質傾向；格內從該類 3 個變體隨機，保留手繪細節但同色系。
	var region_x := floori(float(x) / 7.0)
	var region_z := floori(float(z) / 7.0)
	var h := (region_x * 73856093) ^ (region_z * 19349663)
	var region_r := float(absf(h % 10000)) / 10000.0
	var base_col := 0
	var base_row := 0
	if region_r < 0.50:
		base_col = 0; base_row = 0          # grass_light
	elif region_r < 0.86:
		base_col = 0; base_row = 1          # grass_dark（row1 左半是 grass_dark）
	elif region_r < 0.93:
		base_col = 3; base_row = 1          # wetstone
	elif region_r < 0.97:
		base_col = 0; base_row = 2          # dirt
	else:
		base_col = 3; base_row = 2          # leaf
	## 隨機取該類 3 個變體（col..col+2）
	return Vector2i(base_col + randi_range(0, 2), base_row)


## 焦點層：水晶基座符文圈 + 出生口標記（透明 PNG 直接 sprite）。
static func build_focus(parent: Node2D) -> void:
	var rune := Sprite2D.new()
	rune.texture = load(RUNE_PATH) as Texture2D
	rune.centered = true
	rune.position = Vector2.ZERO
	rune.z_index = 2
	parent.add_child(rune)
	var spawn := Sprite2D.new()
	spawn.texture = load(SPAWN_PATH) as Texture2D
	spawn.centered = true
	spawn.position = Iso.to_screen(Vector2(0, 5))
	spawn.z_index = 2
	parent.add_child(spawn)


## 裝飾物：讀 manifest，在場地隨機散佈（避開中心與塔/兵營環）。
static func scatter_decor(parent: Node2D, half: int) -> int:
	var path := "res://assets/terrain/manifest.json"
	if not FileAccess.file_exists(path):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return 0
	var objects: Array = parsed.get("objects", [])
	if objects.is_empty():
		return 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 778899
	var placed := 0
	var tries := 0
	while placed < 40 and tries < 400:
		tries += 1
		var wx := rng.randf_range(-half + 1, half - 1)
		var wz := rng.randf_range(-half + 1, half - 1)
		var dist := Vector2(wx, wz).length()
		if dist < 4.5 or (dist > 5.5 and dist < 11.0):
			continue   # 避開水晶基座與塔/兵營環
		var obj: Dictionary = objects[rng.randi_range(0, objects.size() - 1)]
		var spr := Sprite2D.new()
		var tex_path := "res://assets/terrain/" + String(obj["file"])
		if not ResourceLoader.exists(tex_path):
			continue
		spr.texture = load(tex_path) as Texture2D
		var anchor: Array = obj.get("anchor", [64, 120])
		spr.centered = false
		## 讓貼圖 anchor 點落在 world 位置的螢幕點
		var screen := Iso.to_screen(Vector2(wx, wz))
		spr.position = screen - Vector2(float(anchor[0]), float(anchor[1]))
		spr.z_index = int(screen.y)   # y-sort：螢幕 y 越大越前
		parent.add_child(spr)
		placed += 1
	return placed
