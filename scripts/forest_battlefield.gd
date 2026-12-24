class_name ForestBattlefield
extends Node2D
## 森林戰場渲染：多高度分層地磚（分區 TileMapLayer）、崖面、橋樑、坡道、
## 地標、批次地表散佈（MultiMesh）、樹木與可破壞建築。
## 只負責視覺與建築事件；碰撞、導航、高度查詢全部走 ForestMap。

signal building_destroyed(building: ForestBuilding)

const SPECS_PATH := "res://data/forest/asset_specs.json"
const BUILDING_SCENE := "res://scenes/forest_building.tscn"
const RUNE_PATH := "res://assets/terrain/rune_ring.png"
const SPAWN_MARKER_PATH := "res://assets/terrain/spawn_marker.png"
const RAMP_DIR := "res://assets/forest/ramps/"
const RAMP_MANIFEST := "res://assets/forest/ramps/ramps.json"
const TILE_W := 64
const TILE_H := 32

const TREE_FILES := [
	"res://assets/forest/props/tree_a.png",
	"res://assets/forest/props/tree_b.png",
	"res://assets/forest/props/tree_c.png",
]
const TREE_ANCHORS := [Vector2(64, 152), Vector2(56, 168), Vector2(56, 168)]

const SCATTER_OBJECTS := [
	{"file": "objects/grass_a.png", "anchor": Vector2(64, 120), "weight": 24, "tag": "grass"},
	{"file": "objects/grass_b.png", "anchor": Vector2(64, 120), "weight": 18, "tag": "grass"},
	{"file": "objects/grass_c.png", "anchor": Vector2(66, 119), "weight": 16, "tag": "grass"},
	{"file": "objects/bush_a.png", "anchor": Vector2(62, 120), "weight": 10, "tag": "wood"},
	{"file": "objects/bush_b.png", "anchor": Vector2(80, 120), "weight": 8, "tag": "wood"},
	{"file": "objects/flower_a.png", "anchor": Vector2(68, 120), "weight": 8, "tag": "any"},
	{"file": "objects/flower_b.png", "anchor": Vector2(62, 120), "weight": 5, "tag": "any"},
	{"file": "objects/mushroom_a.png", "anchor": Vector2(78, 120), "weight": 7, "tag": "wood"},
	{"file": "objects/mushroom_b.png", "anchor": Vector2(63, 120), "weight": 5, "tag": "wood"},
	# 補充林間小物（pixel-grove 調色版）：枯木樁、散石、發光菇
	{"file": "objects/stump.png", "anchor": Vector2(64, 120), "weight": 4, "tag": "wood"},
	{"file": "objects/rock.png", "anchor": Vector2(64, 120), "weight": 4, "tag": "any"},
	{"file": "objects/glowing_mushroom.png", "anchor": Vector2(64, 120), "weight": 5, "tag": "wood"},
	# 遺跡區專屬堆置物：石燈、火把、木箱、木桶、墓碑；tag "ruin" 只生成在 ruins 分區
	{"file": "objects/stonelantern.png", "anchor": Vector2(64, 120), "weight": 2, "tag": "ruin"},
	{"file": "objects/torch.png", "anchor": Vector2(64, 120), "weight": 2, "tag": "ruin"},
	{"file": "objects/crate.png", "anchor": Vector2(64, 120), "weight": 3, "tag": "ruin"},
	{"file": "objects/barrel.png", "anchor": Vector2(64, 120), "weight": 3, "tag": "ruin"},
	{"file": "objects/gravestone.png", "anchor": Vector2(64, 120), "weight": 2, "tag": "ruin"},
	# 路標沿道路與荒野出現
	{"file": "objects/signpost.png", "anchor": Vector2(64, 120), "weight": 2, "tag": "any"},
]

const LANDMARK_PROPS := {
	"grove": [
		{"file": "objects/pillar_b.png", "anchor": Vector2(96, 184), "offset": Vector2(1.6, 0.4)},
		{"file": "objects/campfire.png", "anchor": Vector2(64, 120), "offset": Vector2(-1.8, 1.4)},
		{"file": "objects/stonelantern.png", "anchor": Vector2(64, 120), "offset": Vector2(2.6, -1.4)},
	],
	"plateau": [
		{"file": "objects/pillar_c.png", "anchor": Vector2(96, 184), "offset": Vector2(0.0, 0.0)},
		{"file": "objects/signpost.png", "anchor": Vector2(64, 120), "offset": Vector2(1.8, 0.9)},
	],
	"ruin": [
		{"file": "objects/pillar_b.png", "anchor": Vector2(96, 184), "offset": Vector2(-1.0, 1.2)},
		{"file": "objects/stone_arch.png", "anchor": Vector2(96, 184), "offset": Vector2(2.4, -0.6)},
		{"file": "objects/mossy_wall.png", "anchor": Vector2(96, 184), "offset": Vector2(-2.8, -0.8)},
		{"file": "objects/stone_column.png", "anchor": Vector2(96, 184), "offset": Vector2(3.4, 1.8)},
	],
	# 聚落水井（聖域廣場邊緣，介於兵營與木棚之間）
	"settlement": [
		{"file": "objects/well.png", "anchor": Vector2(96, 184), "offset": Vector2(0.0, 0.0)},
	],
	# 溪流渡口：沿 +x 接長至 340×206 的石橋，覆蓋 5 格木橋地磚
	"bridge": [
		{"file": "objects/stone_bridge.png", "anchor": Vector2(170, 100), "offset": Vector2(0.0, 0.0)},
	],
}

var map: ForestMap
var specs: Dictionary = {}
var unit_layer: Node2D
var buildings: Array[ForestBuilding] = []
var building_by_id: Dictionary = {}
var stats: Dictionary = {"tiles": 0, "chunks": 0, "cliffs": 0, "trees": 0, "scatter": 0, "buildings": 0, "landmarks": 0, "ramps": 0, "ramp_fallback": 0}

var _tileset: TileSet
var _ground_root: Node2D
var _focus_root: Node2D
var _chunks: Array[Dictionary] = []
var _chunk_units: Dictionary = {}
var _map_probe: TileMapLayer
var _chunk_size := 32
var _cull_margin := 120.0
var _cull_timer := 0.0
var _last_view_rect := Rect2()
var _rng := RandomNumberGenerator.new()
var _tree_positions: Array[Vector2i] = []
var _tree_occupy: Dictionary = {}
var _zone_density: Dictionary = {}
## tag "ruin" 的散佈物只允許出現在 kind == "ruins" 的分區（分區索引 + 1）。
var _ruin_zones: Array[int] = []
## 每條坡道是否有可用的精確方向條帶素材（false 時退回舊石階地磚）。
var _ramp_ok: Array[bool] = []
var _ramp_assets: Dictionary = {}


func build(active_map: ForestMap, actors_container: Node2D) -> void:
	map = active_map
	unit_layer = actors_container
	specs = _load_specs()
	_rng.seed = map.seed_value ^ 0x5F3759DF
	_chunk_size = maxi(int(map.config.get("render", {}).get("chunk_cells", 32)), 8)
	_cull_margin = float(map.config.get("render", {}).get("cull_margin", 120.0))
	_cache_zone_density()
	_prepare_ramps()
	_tileset = _build_tileset()
	_ground_root = Node2D.new()
	_ground_root.name = "ForestGround"
	_ground_root.z_index = -10
	add_child(_ground_root)
	_map_probe = TileMapLayer.new()
	_map_probe.name = "MapProbe"
	_map_probe.tile_set = _tileset
	_map_probe.visible = false
	add_child(_map_probe)
	_build_chunks_and_tiles()
	_build_cliffs()
	_build_ramps()
	_build_focus_markers()
	_build_scatter()
	_build_trees()
	_build_landmarks()
	_build_buildings()
	_setup_chunk_visibility()
	print("[ForestBattlefield] built: %s validation=%s" % [str(stats), str(map.validation)])


func _load_specs() -> Dictionary:
	if not FileAccess.file_exists(SPECS_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SPECS_PATH))
	return parsed if parsed is Dictionary else {}


func _cache_zone_density() -> void:
	_zone_density = {ForestMap.ZONE_WILDS: 0.32, ForestMap.ZONE_SANCTUM: 0.0}
	_ruin_zones.clear()
	var regions: Array = map.config.get("regions", [])
	for i in regions.size():
		_zone_density[i + 1] = float(regions[i].get("density", 0.4))
		if String(regions[i].get("kind", "")) == "ruins":
			_ruin_zones.append(i + 1)


func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_size = Vector2i(TILE_W, TILE_H)
	var base_spec: Dictionary = specs.get("terrain_atlas", {})
	var extra_spec: Dictionary = specs.get("forest_atlas", {})
	_add_atlas_source(ts, String(base_spec.get("path", "res://assets/terrain/tileset_atlas.png")), base_spec, 0)
	_add_atlas_source(ts, String(extra_spec.get("path", "res://assets/forest/forest_extra.png")), extra_spec, 1)
	return ts


func _add_atlas_source(ts: TileSet, path: String, spec: Dictionary, expected_id: int) -> void:
	if not ResourceLoader.exists(path):
		push_warning("[ForestBattlefield] 缺少地磚圖集：%s" % path)
		return
	var tex := load(path) as Texture2D
	if tex == null:
		return
	var source := TileSetAtlasSource.new()
	source.texture = tex
	var tile_size: Array = spec.get("tile", [TILE_W, TILE_H])
	source.texture_region_size = Vector2i(int(tile_size[0]), int(tile_size[1]))
	var margin := int(spec.get("margin", 8))
	var gutter := int(spec.get("gutter", 8))
	source.margins = Vector2i(margin, margin)
	source.separation = Vector2i(gutter, gutter)
	var cols := int(spec.get("cols", 6))
	var rows := int(spec.get("rows", 4))
	for r in rows:
		for c in cols:
			source.create_tile(Vector2i(c, r))
	ts.add_source(source, expected_id)


func _chunk_index(cx: int, cz: int) -> int:
	var span := map.n
	var per_axis := int(ceil(float(span) / float(_chunk_size)))
	var ix := clampi((cx + map.radius) / _chunk_size, 0, per_axis - 1)
	var iz := clampi((cz + map.radius) / _chunk_size, 0, per_axis - 1)
	return iz * per_axis + ix


func _get_or_create_chunk(cx: int, cz: int) -> Dictionary:
	var span := map.n
	var per_axis := int(ceil(float(span) / float(_chunk_size)))
	var ix := clampi((cx + map.radius) / _chunk_size, 0, per_axis - 1)
	var iz := clampi((cz + map.radius) / _chunk_size, 0, per_axis - 1)
	var cid := iz * per_axis + ix
	for chunk in _chunks:
		if int(chunk["id"]) == cid:
			return chunk
	var node := Node2D.new()
	node.name = "Chunk_%d_%d" % [ix, iz]
	_ground_root.add_child(node)
	var x0 := -map.radius + ix * _chunk_size
	var x1 := mini(map.radius, x0 + _chunk_size - 1)
	var z0 := -map.radius + iz * _chunk_size
	var z1 := mini(map.radius, z0 + _chunk_size - 1)
	var bounds := Rect2(
		Vector2(float(x0 - z1) * Iso.HALF_W - 32.0, float(x0 + z0) * Iso.HALF_H - 72.0),
		Vector2(float(x1 - x0 + z1 - z0) * Iso.HALF_W + 64.0, float(x1 + z1 - x0 - z0) * Iso.HALF_H + 128.0)
	)
	var chunk := {"id": cid, "node": node, "layers": {}, "bounds": bounds, "visible": true}
	_chunks.append(chunk)
	stats["chunks"] = _chunks.size()
	return chunk


func _layer_for(chunk: Dictionary, level: int) -> TileMapLayer:
	var layers: Dictionary = chunk["layers"]
	if layers.has(level):
		return layers[level]
	var layer := TileMapLayer.new()
	layer.name = "Layer_h%d" % level
	layer.tile_set = _tileset
	layer.position = Vector2(0.0, -float(level) * map.elevation_px)
	layer.z_index = 0
	(chunk["node"] as Node2D).add_child(layer)
	layers[level] = layer
	return layer


func _build_chunks_and_tiles() -> void:
	var t0 := Time.get_ticks_msec()
	for cz in range(-map.radius, map.radius + 1):
		for cx in range(-map.radius, map.radius + 1):
			var level: int = map.height[map.index_of(cx, cz)]
			var chunk := _get_or_create_chunk(cx, cz)
			var layer := _layer_for(chunk, level)
			var tile := _tile_id(cx, cz)
			var world_screen := Iso.to_screen(Vector2(float(cx), float(cz)))
			var cell := _map_probe.local_to_map(world_screen)
			layer.set_cell(cell, tile.x, Vector2i(tile.y, tile.z))
			stats["tiles"] = int(stats["tiles"]) + 1
	print("[ForestBattlefield] tiles=%d chunks=%d in %d ms" % [int(stats["tiles"]), _chunks.size(), Time.get_ticks_msec() - t0])


func _road_at(cx: int, cz: int) -> bool:
	if not map.in_bounds(cx, cz):
		return false
	return (map.flags[map.index_of(cx, cz)] & ForestMap.F_ROAD) != 0


func _tile_id(cx: int, cz: int) -> Vector3i:
	var idx := map.index_of(cx, cz)
	var t: int = map.terrain[idx]
	var f: int = map.flags[idx]
	var h := map._hash01(cx, cz, 71)
	var v := int(h * 3.0) % 3
	match t:
		ForestMap.Terrain.GRASS_L:
			return Vector3i(0, v, 0)
		ForestMap.Terrain.GRASS_M:
			return Vector3i(0, 3 + v, 0)
		ForestMap.Terrain.GRASS_D:
			return Vector3i(0, v, 1)
		ForestMap.Terrain.WETSTONE:
			return Vector3i(0, 3 + v, 1)
		ForestMap.Terrain.DIRT:
			return Vector3i(0, v, 2)
		ForestMap.Terrain.LEAF:
			return Vector3i(0, 3 + v, 2)
		ForestMap.Terrain.GRAVEL:
			return Vector3i(0, v, 3)
		ForestMap.Terrain.PATH:
			if _road_at(cx + 1, cz) != _road_at(cx - 1, cz) and _road_at(cx, cz + 1) != _road_at(cx, cz - 1):
				return Vector3i(0, 3 + v, 3)  # 路面轉角
			if (f & ForestMap.F_SANCTUM) != 0:
				return Vector3i(0, 3 + v, 1)
			if (f & ForestMap.F_BRIDGE) != 0:
				return Vector3i(0, v, 2)
			return Vector3i(0, v, 2) if h > 0.22 else Vector3i(0, v, 3)
		ForestMap.Terrain.WATER:
			return Vector3i(1, v, 0)
		ForestMap.Terrain.SHORE:
			return Vector3i(1, 3 + v, 0)
		ForestMap.Terrain.BRIDGE_H:
			return Vector3i(1, 0, 1)
		ForestMap.Terrain.BRIDGE_V:
			return Vector3i(1, 1, 1)
		ForestMap.Terrain.RAMP:
			var ri := map.ramp_index_at_cell(cx, cz)
			if ri >= 0 and ri < _ramp_ok.size() and _ramp_ok[ri]:
				return Vector3i(1, 5, 1)  # 條帶下方與兩肩的岩面底磚（梯面由 _build_ramps 畫）
			return Vector3i(1, 2 + v, 1)
		ForestMap.Terrain.TERRACE:
			return Vector3i(1, 5, 1)
	# 草地與路/岸交界：部分換成碎石或泥土，形成過渡邊
	if h > 0.88 and (_road_at(cx + 1, cz) or _road_at(cx - 1, cz) or _road_at(cx, cz + 1) or _road_at(cx, cz - 1)):
		return Vector3i(0, v, 3)
	return Vector3i(0, 3 + v, 0)


func _build_cliffs() -> void:
	var tex_cache := {}
	var files := {
		"left_10": "res://assets/forest/cliff_left_10.png",
		"right_10": "res://assets/forest/cliff_right_10.png",
		"left_20": "res://assets/forest/cliff_left_20.png",
		"right_20": "res://assets/forest/cliff_right_20.png",
	}
	for k in files:
		if ResourceLoader.exists(files[k]):
			tex_cache[k] = load(files[k]) as Texture2D
	var count := 0
	for cz in range(-map.radius, map.radius + 1):
		for cx in range(-map.radius, map.radius + 1):
			var idx := map.index_of(cx, cz)
			var h: int = map.height[idx]
			if h <= 0:
				continue
			var is_ramp_cell := (map.flags[idx] & ForestMap.F_RAMP) != 0
			# 舊式石階磚坡道維持不長崖面；改畫精確條帶的坡道則照常長崖面，
			# 用來封住量化高度差在兩側留下的縫隙（條帶本身 z 較高，會蓋在上層）。
			if is_ramp_cell and not _ramp_strip_at(cx, cz):
				continue
			var center := Iso.view_pos(Vector2(float(cx), float(cz)))
			# x+ 鄰格較低 → 右下崖面（cliff_right）
			if cx < map.radius:
				var nidx := map.index_of(cx + 1, cz)
				var nh: int = map.height[nidx]
				if nh < h and (_ramp_strip_at(cx + 1, cz) or (map.flags[nidx] & ForestMap.F_RAMP) == 0):
					var key := "right_20" if h - nh >= 2 else "right_10"
					if tex_cache.has(key):
						var spr := Sprite2D.new()
						spr.texture = tex_cache[key]
						spr.centered = false
						spr.position = center
						spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
						var chunk := _get_or_create_chunk(cx, cz)
						chunk["node"].add_child(spr)
						spr.z_index = 2
						count += 1
			# z+ 鄰格較低 → 左下崖面（cliff_left）
			if cz < map.radius:
				var nidx2 := map.index_of(cx, cz + 1)
				var nh2: int = map.height[nidx2]
				if nh2 < h and (_ramp_strip_at(cx, cz + 1) or (map.flags[nidx2] & ForestMap.F_RAMP) == 0):
					var key2 := "left_20" if h - nh2 >= 2 else "left_10"
					if tex_cache.has(key2):
						var spr2 := Sprite2D.new()
						spr2.texture = tex_cache[key2]
						spr2.centered = false
						spr2.position = center + Vector2(-float(Iso.HALF_W), 0.0)
						spr2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
						var chunk2 := _get_or_create_chunk(cx, cz)
						chunk2["node"].add_child(spr2)
						spr2.z_index = 2
						count += 1
	stats["cliffs"] = count


# --- 坡道條帶（精確走向）----------------------------------------------------

func _ramp_strip_at(cx: int, cz: int) -> bool:
	var ri := map.ramp_index_at_cell(cx, cz)
	return ri >= 0 and ri < _ramp_ok.size() and _ramp_ok[ri]


func _ramp_geometry_key(ramp: Dictionary) -> Dictionary:
	## 只比對影響像素幾何的欄位；STEP_LEN 等美術參數可自由重生成。
	var from_raw: Array = ramp.get("from", [0, 0])
	var to_raw: Array = ramp.get("to", [0, 0])
	return {
		"from": [snappedf(float(from_raw[0]), 0.001), snappedf(float(from_raw[1]), 0.001)],
		"to": [snappedf(float(to_raw[0]), 0.001), snappedf(float(to_raw[1]), 0.001)],
		"width": snappedf(float(ramp.get("width", 3.0)), 0.001),
		"from_h": int(ramp.get("from_h", 0)),
		"to_h": int(ramp.get("to_h", 1)),
		"elevation_px": snappedf(map.elevation_px, 0.001),
	}


func _prepare_ramps() -> void:
	## 讀 assets/forest/ramps/ramps.json，逐條核對幾何簽名；不符或欠檔就標記退回舊地磚。
	var ramps: Array = map.config.get("ramps", [])
	_ramp_ok.clear()
	_ramp_assets.clear()
	_ramp_ok.resize(ramps.size())
	_ramp_ok.fill(false)
	if not FileAccess.file_exists(RAMP_MANIFEST):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(RAMP_MANIFEST))
	if not (parsed is Dictionary):
		return
	var entries: Dictionary = (parsed as Dictionary).get("ramps", {})
	for i in ramps.size():
		var ramp: Dictionary = ramps[i]
		var rid := String(ramp.get("id", "ramp"))
		if not entries.has(rid):
			continue
		var entry: Dictionary = entries[rid]
		var sig_raw: Variant = entry.get("signature", {})
		if not (sig_raw is Dictionary):
			continue
		var sig: Dictionary = sig_raw
		var want := _ramp_geometry_key(ramp)
		var match_ok := true
		for key in ["from_h", "to_h"]:
			if int(sig.get(key, -999)) != int(want[key]):
				match_ok = false
		for key in ["width", "elevation_px"]:
			if absf(float(sig.get(key, -999.0)) - float(want[key])) > 0.002:
				match_ok = false
		for key in ["from", "to"]:
			var a: Array = sig.get(key, [])
			var b: Array = want[key]
			if a.size() < 2 or absf(float(a[0]) - float(b[0])) > 0.002 or absf(float(a[1]) - float(b[1])) > 0.002:
				match_ok = false
		var path := RAMP_DIR + String(entry.get("file", rid + ".png"))
		if not match_ok or not ResourceLoader.exists(path):
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var anchor_raw: Array = entry.get("anchor", [0, 0])
		_ramp_assets[i] = {"tex": tex, "anchor": Vector2(float(anchor_raw[0]), float(anchor_raw[1]))}
		_ramp_ok[i] = true


func _build_ramps() -> void:
	## 每條坡道一張連續條帶：踏面垂直於實際走向、沿軸向連續爬升。
	var placed := 0
	for i in _ramp_ok.size():
		if not _ramp_ok[i] or not _ramp_assets.has(i):
			continue
		var asset: Dictionary = _ramp_assets[i]
		var spr := Sprite2D.new()
		spr.name = "RampStrip_%d" % i
		spr.texture = asset["tex"] as Texture2D
		spr.centered = false
		spr.position = asset["anchor"] as Vector2
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 3  # 相對 _ground_root(-10) => 絕對 -7：蓋過地磚(-10)與崖面(-8)
		_ground_root.add_child(spr)
		placed += 1
	stats["ramps"] = placed
	stats["ramp_fallback"] = _ramp_ok.size() - placed


func _build_focus_markers() -> void:
	_focus_root = Node2D.new()
	_focus_root.name = "ForestFocus"
	_focus_root.z_index = -5
	add_child(_focus_root)
	if ResourceLoader.exists(RUNE_PATH):
		var rune := Sprite2D.new()
		rune.texture = load(RUNE_PATH) as Texture2D
		rune.centered = true
		rune.position = Iso.view_pos(Vector2.ZERO)
		rune.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_focus_root.add_child(rune)
	if ResourceLoader.exists(SPAWN_MARKER_PATH):
		var marker_tex := load(SPAWN_MARKER_PATH) as Texture2D
		for spawn in map.spawn_points:
			var marker := Sprite2D.new()
			marker.texture = marker_tex
			marker.centered = true
			marker.position = Iso.view_pos(spawn)
			marker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			marker.modulate = Color(1, 1, 1, 0.9)
			_focus_root.add_child(marker)


func _build_scatter() -> void:
	## 批次散佈：每種地表物件一個 MultiMeshInstance2D，依區域密度與噪聲成簇。
	var count_target := int(map.config.get("render", {}).get("scatter_count", 2400))
	var weights: Array[int] = []
	var total_weight := 0
	for obj in SCATTER_OBJECTS:
		total_weight += int(obj["weight"])
		weights.append(total_weight)
	var placed: Dictionary = {}
	var positions: Array = []
	for _i in count_target:
		var cx := _rng.randi_range(-map.radius + 3, map.radius - 3)
		var cz := _rng.randi_range(-map.radius + 3, map.radius - 3)
		var p := Vector2(float(cx) + _rng.randf_range(-0.45, 0.45), float(cz) + _rng.randf_range(-0.45, 0.45))
		var idx := map.index_of(cx, cz)
		var t: int = map.terrain[idx]
		if t == ForestMap.Terrain.WATER or t == ForestMap.Terrain.BRIDGE_H or t == ForestMap.Terrain.BRIDGE_V or t == ForestMap.Terrain.RAMP:
			continue
		if p.length() < 13.0 or map.blocked[idx] != 0:
			continue
		var zn: int = map.zone[idx]
		var dens := float(_zone_density.get(zn, 0.3))
		if t == ForestMap.Terrain.SHORE:
			dens *= 0.4
		var noise := map._noise(p.x, p.y, 7.0, 97)
		if _rng.randf() > dens * (0.25 + noise * 1.1):
			continue
		var roll := _rng.randf() * float(total_weight)
		var pick := 0
		for k in weights.size():
			if roll <= float(weights[k]):
				pick = k
				break
		var obj: Dictionary = SCATTER_OBJECTS[pick]
		var tag := String(obj["tag"])
		if tag == "wood" and zn == ForestMap.ZONE_SANCTUM:
			continue
		if tag == "wood" and dens < 0.3:
			continue
		if tag == "ruin" and not _ruin_zones.has(zn):
			continue
		if not placed.has(pick):
			placed[pick] = []
		(placed[pick] as Array).append(p)
		positions.append(p)
	for pick in placed:
		var obj: Dictionary = SCATTER_OBJECTS[pick]
		var tex_path := "res://assets/terrain/" + String(obj["file"])
		if not ResourceLoader.exists(tex_path):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_2D
		mm.use_colors = true
		mm.mesh = _quad_mesh()
		var list: Array = placed[pick]
		mm.instance_count = list.size()
		var anchor: Vector2 = obj["anchor"]
		for i in list.size():
			var wp: Vector2 = list[i]
			var screen := Iso.view_pos(wp) - anchor
			var s := _rng.randf_range(0.82, 1.08)
			var xf := Transform2D(0.0, Vector2(s, s), 0.0, screen)
			mm.set_instance_transform_2d(i, xf)
			var tint := _rng.randf_range(0.86, 1.0)
			mm.set_instance_color(i, Color(tint, tint, minf(1.0, tint + 0.04), 1.0))
		var mmi := MultiMeshInstance2D.new()
		mmi.name = "Scatter_" + str(pick)
		mmi.multimesh = mm
		mmi.texture = load(tex_path) as Texture2D
		mmi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mmi.z_index = -7
		add_child(mmi)
		stats["scatter"] = int(stats["scatter"]) + list.size()


func _quad_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(0, 0), Vector2(128, 0), Vector2(128, 128), Vector2(0, 128)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _tree_density_at(p: Vector2, zn: int) -> float:
	var dens := float(_zone_density.get(zn, 0.32))
	for lm in map.landmarks:
		if String(lm["kind"]) == "grove" and p.distance_to(lm["pos"]) < 11.0:
			dens = maxf(dens, 0.95)
	return dens


func _build_trees() -> void:
	var target := int(map.config.get("render", {}).get("tree_count", 170))
	var textures: Array[Texture2D] = []
	for path in TREE_FILES:
		if ResourceLoader.exists(path):
			textures.append(load(path) as Texture2D)
	if textures.is_empty():
		return
	var placed := 0
	var attempts := 0
	var max_attempts := target * 30
	while placed < target and attempts < max_attempts:
		attempts += 1
		var cx := _rng.randi_range(-map.radius + 4, map.radius - 4)
		var cz := _rng.randi_range(-map.radius + 4, map.radius - 4)
		var p := Vector2(float(cx) + _rng.randf_range(-0.4, 0.4), float(cz) + _rng.randf_range(-0.4, 0.4))
		var idx := map.index_of(cx, cz)
		var t: int = map.terrain[idx]
		if t == ForestMap.Terrain.WATER or t == ForestMap.Terrain.SHORE or t == ForestMap.Terrain.BRIDGE_H or t == ForestMap.Terrain.BRIDGE_V or t == ForestMap.Terrain.RAMP or t == ForestMap.Terrain.WETSTONE or t == ForestMap.Terrain.PATH:
			continue
		if p.length() < 17.0 or map.blocked[idx] != 0:
			continue
		if (t == ForestMap.Terrain.TERRACE) and _rng.randf() > 0.22:
			continue
		if _road_at(cx + 1, cz) or _road_at(cx - 1, cz) or _road_at(cx, cz + 1) or _road_at(cx, cz - 1):
			continue
		var dens := _tree_density_at(p, map.zone[idx])
		var noise := map._noise(p.x, p.y, 8.0, 131)
		if _rng.randf() > dens * (0.22 + noise * 1.15):
			continue
		var key := Vector2i(cx, cz)
		if _tree_occupy.has(key):
			continue
		var blocked_near := false
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				if _tree_occupy.has(Vector2i(cx + dx, cz + dz)):
					blocked_near = true
					break
			if blocked_near:
				break
		if blocked_near:
			continue
		_tree_occupy[key] = true
		var ti := _rng.randi_range(0, textures.size() - 1)
		var node := Node2D.new()
		node.name = "Tree_%d_%d" % [cx, cz]
		node.position = Iso.view_pos(p)
		var spr := Sprite2D.new()
		spr.texture = textures[ti]
		spr.centered = false
		spr.position = -TREE_ANCHORS[ti % TREE_ANCHORS.size()]
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.modulate = Color(0.92, 0.97, 1.0, 1.0)
		node.add_child(spr)
		unit_layer.add_child(node)
		_register_chunk_unit(cx, cz, node)
		placed += 1
	stats["trees"] = placed


func _build_landmarks() -> void:
	var placed := 0
	for lm in map.landmarks:
		var kind := String(lm["kind"])
		var props: Array = LANDMARK_PROPS.get(kind, [])
		for prop in props:
			var path := "res://assets/terrain/" + String(prop["file"])
			if not ResourceLoader.exists(path):
				continue
			var wp: Vector2 = lm["pos"] + (prop["offset"] as Vector2)
			if not map.is_walkable(wp) or map.is_water_at(wp):
				continue
			var node := Node2D.new()
			node.name = "Landmark_%s" % String(lm["id"])
			node.position = Iso.view_pos(wp)
			var spr := Sprite2D.new()
			spr.texture = load(path) as Texture2D
			spr.centered = false
			spr.position = -(prop["anchor"] as Vector2)
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			node.add_child(spr)
			unit_layer.add_child(node)
			_register_chunk_unit(roundi(wp.x), roundi(wp.y), node)
			placed += 1
	stats["landmarks"] = placed


func _register_chunk_unit(cx: int, cz: int, node: Node2D) -> void:
	var cid := _chunk_index(cx, cz)
	if not _chunk_units.has(cid):
		_chunk_units[cid] = []
	(_chunk_units[cid] as Array).append(node)


func _build_buildings() -> void:
	var scene: PackedScene = null
	if ResourceLoader.exists(BUILDING_SCENE):
		scene = load(BUILDING_SCENE) as PackedScene
	for data in map.buildings:
		var building: ForestBuilding = null
		if scene != null:
			building = scene.instantiate() as ForestBuilding
		if building == null:
			building = ForestBuilding.new()
		building.setup(map, data)
		unit_layer.add_child(building)
		building.destroyed.connect(_on_building_destroyed)
		buildings.append(building)
		building_by_id[building.id] = building
	stats["buildings"] = buildings.size()


func _on_building_destroyed(building: ForestBuilding) -> void:
	stats["destroyed"] = int(stats.get("destroyed", 0)) + 1
	building_destroyed.emit(building)


## 由英雄近戰呼叫：命中範圍內最近的可破壞建築。
func hit_buildings(origin: Vector2, reach: float, damage_amount: float, facing_dir: Vector2 = Vector2.ZERO) -> int:
	var hits := 0
	for building in buildings:
		if not building.is_destructible():
			continue
		var to := building.world_pos - origin
		var dist := to.length()
		if dist > reach + building.contact_radius:
			continue
		if facing_dir != Vector2.ZERO and dist > 0.1 and to.normalized().dot(facing_dir.normalized()) < 0.15:
			continue
		if building.damage(damage_amount, origin):
			hits += 1
		elif building.state_name() != "":
			hits += 1
	# 只回報有實際受擊的數量
	return hits


func building_state(id: String) -> String:
	var b: ForestBuilding = building_by_id.get(id)
	return b.state_name() if b != null else "missing"


# --- 視距剔除 -------------------------------------------------------------

func _setup_chunk_visibility() -> void:
	_update_culling(true)


func _process(delta: float) -> void:
	_cull_timer -= delta
	if _cull_timer <= 0.0:
		_cull_timer = 0.1
		_update_culling(false)


func _update_culling(force: bool) -> void:
	var cam := get_viewport().get_camera_2d() if is_inside_tree() else null
	if cam == null:
		return
	var center := cam.get_screen_center_position()
	var vp := get_viewport_rect().size / cam.zoom
	var view_rect := Rect2(center - vp * 0.5, vp).grow(_cull_margin)
	if not force and view_rect == _last_view_rect:
		return
	_last_view_rect = view_rect
	for chunk in _chunks:
		var bounds: Rect2 = chunk["bounds"]
		var vis := view_rect.intersects(bounds)
		if bool(chunk["visible"]) != vis or force:
			chunk["visible"] = vis
			(chunk["node"] as Node2D).visible = vis
			var units: Variant = _chunk_units.get(int(chunk["id"]), null)
			if units is Array:
				for node in units:
					if is_instance_valid(node):
						(node as Node2D).visible = vis


## 測試/截圖輔助：切換鏡頭後立即更新剔除，回傳可見 chunk 數。
func force_cull_now() -> int:
	_update_culling(true)
	var visible_count := 0
	for chunk in _chunks:
		if bool(chunk["visible"]):
			visible_count += 1
	return visible_count

## 新一局重置：把已破壞且可通行的建築格位重新阻擋，還原外觀並重算流場。
func reset_destructibles() -> void:
	var any := false
	for building in buildings:
		if building.is_destroyed():
			if building.passable_after_destroy:
				map.set_cells_blocked(building.cells, true)
			any = true
		building.reset_state()
	if any:
		map.rebuild_flow()
