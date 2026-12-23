class_name ForestMap
extends RefCounted
## 資料驅動森林地圖：固定 seed 產生區域、路網、高度、水域、橋樑、坡道、
## 建築配置、出生點與水晶流場。提供統一的高度／通行查詢給角色、敵人、
## 鏡頭、投射物與掉落物使用。
## 生成後會驗證水晶可達、出生點有效、塔位無衝突；失敗時退回安全地圖。

const MAP_PATH := "res://data/forest/forest_map.json"
const BUILDINGS_PATH := "res://data/forest/forest_buildings.json"

enum Terrain {
	GRASS_L, GRASS_M, GRASS_D, WETSTONE, DIRT, LEAF, GRAVEL, PATH,
	WATER, SHORE, BRIDGE_H, BRIDGE_V, RAMP, TERRACE,
}

const F_WALK := 1
const F_RAMP := 2
const F_ROAD := 4
const F_BRIDGE := 8
const F_BLOCK := 16
const F_SANCTUM := 32
const F_SPAWN := 64
const F_WATER := 128

const ZONE_WILDS := 0
const ZONE_SANCTUM := 99

const DX := [1, -1, 0, 0, 1, 1, -1, -1]
const DZ := [0, 0, 1, -1, 1, -1, 1, -1]

var config: Dictionary = {}
var seed_value := 20261223
var radius := 84
var n := 169
var elevation_px := 10.0
var crystal_cell := Vector2i(0, 0)

var terrain: PackedByteArray = PackedByteArray()
var height: PackedByteArray = PackedByteArray()
var flags: PackedByteArray = PackedByteArray()
var zone: PackedByteArray = PackedByteArray()
var road_mask: PackedByteArray = PackedByteArray()
var blocked: PackedByteArray = PackedByteArray()
var flow: PackedInt32Array = PackedInt32Array()
## 每格所屬坡道索引（config.ramps 的序號；255 = 非坡道格）。
var ramp_id_of: PackedByteArray = PackedByteArray()
const RAMP_NONE := 255
## 坡道兩肩（自坡道邊緣起算的世界單位）：此帶內的非坡道格高度對齊坡道的整數層，
## 讓坡道中段兩側的平台與坡道自身的離散層同步，不再被自然地形的斜向台階切斷。
const RAMP_SHOULDER := 1.5
## 視覺高度在坡道足跡外的混合寬度（世界單位）：越過路緣時平滑落到肩帶地面。
const RAMP_VIS_BLEND := 0.6
var _ramp_geo: Array[Dictionary] = []

var spawn_points: Array[Vector2] = []
var tower_slots: Array[Vector2] = []
var barracks_slots: Array[Vector2] = []
var buildings: Array[Dictionary] = []
var landmarks: Array[Dictionary] = []
var start_pos := Vector2(0, 6)
var validation: Dictionary = {}

var _rng := RandomNumberGenerator.new()
var _buildings_config: Dictionary = {}


static func load_config() -> Dictionary:
	if not FileAccess.file_exists(MAP_PATH):
		push_error("[ForestMap] 找不到 %s" % MAP_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_PATH))
	return parsed if parsed is Dictionary else {}


func _init(seed_override: int = -1, config_override: Dictionary = {}) -> void:
	config = load_config()
	for key in config_override:
		config[key] = config_override[key]
	seed_value = int(config.get("seed", 20261223)) if seed_override < 0 else seed_override
	radius = maxi(int(config.get("radius", 84)), 24)
	n = radius * 2 + 1
	elevation_px = float(config.get("elevation_px", 10))
	crystal_cell = Vector2i(0, 0)
	_rng.seed = seed_value
	_generate()


# --- 查詢 API -------------------------------------------------------------

func in_bounds(cx: int, cz: int) -> bool:
	return cx >= -radius and cx <= radius and cz >= -radius and cz <= radius


func index_of(cx: int, cz: int) -> int:
	return (cz + radius) * n + (cx + radius)


func cell_of(w: Vector2) -> Vector2i:
	return Vector2i(clampi(roundi(w.x), -radius, radius), clampi(roundi(w.y), -radius, radius))


func world_of(cx: int, cz: int) -> Vector2:
	return Vector2(float(cx), float(cz))


func terrain_at(w: Vector2) -> int:
	var c := cell_of(w)
	return terrain[index_of(c.x, c.y)]


func height_at(w: Vector2) -> int:
	var c := cell_of(w)
	return height[index_of(c.x, c.y)]


func zone_at(w: Vector2) -> int:
	var c := cell_of(w)
	return zone[index_of(c.x, c.y)]


func is_ramp_at(w: Vector2) -> bool:
	var c := cell_of(w)
	return (flags[index_of(c.x, c.y)] & F_RAMP) != 0


func ramp_index_at_cell(cx: int, cz: int) -> int:
	if not in_bounds(cx, cz):
		return -1
	var r: int = ramp_id_of[index_of(cx, cz)]
	return -1 if r == RAMP_NONE else r


func ramp_index_at(w: Vector2) -> int:
	var c := cell_of(w)
	return ramp_index_at_cell(c.x, c.y)


func _ramp_geometry(ri: int) -> Dictionary:
	var ramps: Array = config.get("ramps", [])
	if ri < 0 or ri >= ramps.size():
		return {}
	var ramp: Dictionary = ramps[ri]
	var from_raw: Array = ramp.get("from", [0, 0])
	var to_raw: Array = ramp.get("to", [0, 0])
	var a := Vector2(float(from_raw[0]), float(from_raw[1]))
	var b := Vector2(float(to_raw[0]), float(to_raw[1]))
	var ab := b - a
	var length := maxf(ab.length(), 0.0001)
	var d := ab / length
	return {
		"a": a, "b": b, "d": d, "n": Vector2(-d.y, d.x), "len": length,
		"half": float(ramp.get("width", 3.0)) * 0.5,
		"fh": float(ramp.get("from_h", 0)), "th": float(ramp.get("to_h", 1)),
	}


## 坡道軸向的連續表面高度（世界高度單位，未乘 elevation_px）；
## 與 _apply_ramps 的離散高度同一條 lerp，僅供視覺／腳底對齊使用。
func ramp_continuous_height(ri: int, w: Vector2) -> float:
	if ri < 0 or ri >= _ramp_geo.size():
		return float(height_at(w))
	var g: Dictionary = _ramp_geo[ri]
	var rel: Vector2 = w - (g["a"] as Vector2)
	var t := clampf(rel.dot(g["d"] as Vector2) / float(g["len"]), 0.0, 1.0)
	return lerpf(float(g["fh"]), float(g["th"]), t)


## 視覺高度（px）：坡道條帶足跡（s∈[0,L]、|q|≤寬/2）內沿軸向連續過渡，
## 不依格位取整，所以走在條帶上的任一位置都平滑；出了足跡後在 RAMP_VIS_BLEND
## 距離內平滑落到肩膀地面（整數層），跨過路緣不再突然跳一層。
func visual_height_px(w: Vector2) -> float:
	var c := cell_of(w)
	var ground := float(height[index_of(c.x, c.y)]) * elevation_px
	if _ramp_geo.is_empty():
		return ground
	var best_d := 1.0e9
	var best_h := ground
	for g in _ramp_geo:
		var a: Vector2 = g["a"]
		var d: Vector2 = g["d"]
		var n: Vector2 = g["n"]
		var rel: Vector2 = w - a
		var sc := clampf(rel.dot(d), 0.0, float(g["len"]))
		var qc := clampf(rel.dot(n), -float(g["half"]), float(g["half"]))
		var closest: Vector2 = a + d * sc + n * qc
		var dist := w.distance_to(closest)
		if dist <= 0.0001:
			return lerpf(float(g["fh"]), float(g["th"]), sc / float(g["len"])) * elevation_px
		if dist < best_d:
			best_d = dist
			best_h = lerpf(float(g["fh"]), float(g["th"]), sc / float(g["len"])) * elevation_px
	if best_d < RAMP_VIS_BLEND:
		return lerpf(best_h, ground, smoothstep(0.0, RAMP_VIS_BLEND, best_d))
	return ground


func is_water_at(w: Vector2) -> bool:
	return (flags[index_of(cell_of(w).x, cell_of(w).y)] & F_WATER) != 0


func _passable(cx: int, cz: int) -> bool:
	if not in_bounds(cx, cz):
		return false
	var idx := index_of(cx, cz)
	return (flags[idx] & F_WALK) != 0 and blocked[idx] == 0


func is_walkable_cell(cx: int, cz: int) -> bool:
	return _passable(cx, cz)


func is_walkable(w: Vector2) -> bool:
	var c := cell_of(w)
	return _passable(c.x, c.y)


func cell_dist_at(w: Vector2) -> int:
	return flow[index_of(cell_of(w).x, cell_of(w).y)]


func is_reachable(w: Vector2) -> bool:
	var c := cell_of(w)
	if not _passable(c.x, c.y):
		return false
	return flow[index_of(c.x, c.y)] >= 0


func _height_pair_ok(cx0: int, cz0: int, cx1: int, cz1: int) -> bool:
	var i0 := index_of(cx0, cz0)
	var i1 := index_of(cx1, cz1)
	var dh := absi(int(height[i0]) - int(height[i1]))
	if dh == 0:
		return true
	if dh > 1:
		return false
	return (flags[i0] & F_RAMP) != 0 or (flags[i1] & F_RAMP) != 0


func can_step_cells(cx0: int, cz0: int, cx1: int, cz1: int) -> bool:
	if not _passable(cx0, cz0) or not _passable(cx1, cz1):
		return false
	if not _height_pair_ok(cx0, cz0, cx1, cz1):
		return false
	if cx0 != cx1 and cz0 != cz1:
		# 禁止斜穿牆角
		if not _passable(cx1, cz0) or not _passable(cx0, cz1):
			return false
		if not _height_pair_ok(cx0, cz0, cx1, cz0):
			return false
		if not _height_pair_ok(cx0, cz0, cx0, cz1):
			return false
	return true


## 圓形佔位是否合法：中心與 8 個取樣點都落在可通行格，且高度差只能靠坡道跨越。
func is_circle_free(w: Vector2, r: float) -> bool:
	var c := cell_of(w)
	if not _passable(c.x, c.y):
		return false
	if r <= 0.0:
		return true
	var dirs := [Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r),
		Vector2(0.707, 0.707) * r, Vector2(-0.707, 0.707) * r,
		Vector2(0.707, -0.707) * r, Vector2(-0.707, -0.707) * r]
	for offset in dirs:
		var step: Vector2 = offset
		var p: Vector2 = w + step
		var sc := cell_of(p)
		if not _passable(sc.x, sc.y):
			return false
		if not _height_pair_ok(c.x, c.y, sc.x, sc.y):
			return false
		if sc.x != c.x and sc.y != c.y:
			if not _passable(sc.x, c.y) or not _passable(c.x, sc.y):
				return false
	return true


func _transition_ok(from: Vector2, to: Vector2) -> bool:
	var a := cell_of(from)
	var b := cell_of(to)
	if a == b:
		return _passable(a.x, a.y)
	return can_step_cells(a.x, a.y, b.x, b.y)


## 角色/敵人共用的移動解析：先試完整位移，再沿 x / z 軸滑動，不穿越水域、岩壁與高低差。
func move_circle(pos: Vector2, delta: Vector2, r: float = 0.32) -> Vector2:
	if delta == Vector2.ZERO:
		return pos
	var target := pos + delta
	if _transition_ok(pos, target) and is_circle_free(target, r):
		return target
	var sx := Vector2(pos.x + delta.x, pos.y)
	if absf(delta.x) > 0.0001 and _transition_ok(pos, sx) and is_circle_free(sx, r):
		var sxz := Vector2(sx.x, pos.y + delta.y)
		if absf(delta.y) > 0.0001 and _transition_ok(sx, sxz) and is_circle_free(sxz, r):
			return sxz
		return sx
	var sz := Vector2(pos.x, pos.y + delta.y)
	if absf(delta.y) > 0.0001 and _transition_ok(pos, sz) and is_circle_free(sz, r):
		return sz
	return pos


## 流場梯度：回傳往水晶前進的世界方向（無解時回零向量）。
func flow_dir(w: Vector2) -> Vector2:
	var c := cell_of(w)
	var idx := index_of(c.x, c.y)
	if flow[idx] <= 0:
		return Vector2.ZERO
	var best := -1
	var best_d := flow[idx]
	for k in 8:
		var nx: int = c.x + int(DX[k])
		var nz: int = c.y + int(DZ[k])
		if not in_bounds(nx, nz):
			continue
		var nidx := index_of(nx, nz)
		if flow[nidx] < 0 or flow[nidx] >= best_d:
			continue
		if not can_step_cells(c.x, c.y, nx, nz):
			continue
		best = nidx
		best_d = flow[nidx]
	if best < 0:
		return Vector2.ZERO
	var bx := best % n - radius
	var bz := best / n - radius
	var dir := (Vector2(float(bx), float(bz)) - w)
	if dir.length_squared() < 0.0001:
		return Vector2.ZERO
	return dir.normalized()


func find_free_near(origin: Vector2, spread: float, rng: RandomNumberGenerator, r: float = 0.4) -> Vector2:
	for _i in 24:
		var angle := rng.randf_range(0.0, TAU)
		var dist := rng.randf_range(0.5, spread)
		var cand := origin + Vector2(cos(angle), sin(angle)) * dist
		if is_reachable(cand) and is_circle_free(cand, r) and absi(height_at(cand) - height_at(origin)) <= 1:
			return cand
	if is_reachable(origin):
		return origin
	return origin


# --- 生成流程 -------------------------------------------------------------

func _generate() -> void:
	terrain.resize(n * n)
	height.resize(n * n)
	flags.resize(n * n)
	zone.resize(n * n)
	road_mask.resize(n * n)
	blocked.resize(n * n)
	flow.resize(n * n)
	ramp_id_of.resize(n * n)
	blocked.fill(0)
	road_mask.fill(0)
	flow.fill(-1)
	ramp_id_of.fill(RAMP_NONE)
	_reset_natural()
	_build_buildings_config()
	_place_landmarks()
	_prepare_spawns_from_config()
	var issues := _generate_layout()
	_validate_and_finalize(issues)


func _reset_natural() -> void:
	## 荒地底色：低頻噪聲成片分佈，不用棋盤格也不均勻撒點。
	for cz in range(-radius, radius + 1):
		for cx in range(-radius, radius + 1):
			var idx := index_of(cx, cz)
			var patch := _noise(float(cx), float(cz), 9.0, 11)
			var t := Terrain.GRASS_M
			if patch > 0.62:
				t = Terrain.GRASS_L
			elif patch < 0.38:
				t = Terrain.GRASS_D
			var speck := _hash01(cx, cz, 23)
			if patch > 0.74 and speck > 0.72:
				t = Terrain.LEAF
			elif patch < 0.24 and speck > 0.82:
				t = Terrain.DIRT
			terrain[idx] = t
			height[idx] = 0
			flags[idx] = F_WALK
			zone[idx] = ZONE_WILDS


func _generate_layout() -> Array:
	_apply_regions()
	_apply_sanctum()
	_apply_creek()
	_apply_roads()
	_apply_ramps()
	_mark_rims()
	_compute_slots()
	_place_buildings()
	rebuild_flow()
	var issues: Array = []
	if not is_reachable(Vector2.ZERO):
		issues.append("crystal_cell_unwalkable")
	_sanitize_spawns(issues)
	_fix_start_pos()
	return issues


func _build_buildings_config() -> void:
	_buildings_config = {}
	if not FileAccess.file_exists(BUILDINGS_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUILDINGS_PATH))
	if parsed is Dictionary:
		_buildings_config = parsed


func _place_landmarks() -> void:
	landmarks.clear()
	var raw: Variant = config.get("landmarks", [])
	if raw is Array:
		for entry in raw:
			if entry is Dictionary and entry.has("pos"):
				var pos: Array = entry["pos"]
				landmarks.append({
					"id": String(entry.get("id", "landmark")),
					"kind": String(entry.get("kind", "grove")),
					"pos": Vector2(float(pos[0]), float(pos[1])),
				})


func _prepare_spawns_from_config() -> void:
	spawn_points.clear()
	var raw: Variant = config.get("spawn_points", [])
	if raw is Array:
		for p in raw:
			if p is Array and p.size() >= 2:
				spawn_points.append(Vector2(float(p[0]), float(p[1])))


func _apply_regions() -> void:
	var regions: Array = config.get("regions", [])
	for ri in regions.size():
		var region: Dictionary = regions[ri]
		var center: Array = region.get("center", [0, 0])
		var cx0 := float(center[0])
		var cz0 := float(center[1])
		var rx := maxf(float(region.get("rx", 10)), 1.0)
		var rz := maxf(float(region.get("rz", 10)), 1.0)
		var kind := String(region.get("kind", "woodland"))
		var base := _terrain_from_name(String(region.get("base", "grass_m")))
		var density := float(region.get("density", 0.5))
		var zid := ri + 1
		var x0 := maxi(-radius, int(floor(cx0 - rx)))
		var x1 := mini(radius, int(ceil(cx0 + rx)))
		var z0 := maxi(-radius, int(floor(cz0 - rz)))
		var z1 := mini(radius, int(ceil(cz0 + rz)))
		for cz in range(z0, z1 + 1):
			for cx in range(x0, x1 + 1):
				var nx := (float(cx) - cx0) / rx
				var nz := (float(cz) - cz0) / rz
				var d := sqrt(nx * nx + nz * nz)
				if d > 1.0:
					continue
				var idx := index_of(cx, cz)
				zone[idx] = zid
				if kind == "plateau":
					var lv := 0
					var levels: Array = region.get("levels", [])
					for level in levels:
						if d <= float(level.get("norm", 0.5)):
							lv = maxi(lv, int(level.get("height", 1)))
					terrain[idx] = base
					if lv > 0:
						height[idx] = lv
					elif density > 0.0 and _hash01(cx, cz, 41) > density + 0.45:
						terrain[idx] = Terrain.LEAF
				elif kind == "ruins":
					if _hash01(cx, cz, 31) < 0.30:
						terrain[idx] = Terrain.GRAVEL
					elif _hash01(cx, cz, 37) < 0.10:
						terrain[idx] = Terrain.DIRT
					else:
						terrain[idx] = base
				elif kind == "valley":
					if _hash01(cx, cz, 43) < 0.45:
						terrain[idx] = Terrain.LEAF
					else:
						terrain[idx] = Terrain.GRASS_D
				else:
					# 林地：以噪聲成片混入落葉與深草，避免棋盤格
					var blend := _noise(float(cx), float(cz), 6.0, 53)
					if blend > 0.70:
						terrain[idx] = Terrain.LEAF
					elif blend < 0.30:
						terrain[idx] = Terrain.GRASS_D
					else:
						terrain[idx] = base if _hash01(cx, cz, 47) > 0.3 else Terrain.GRASS_M


func _apply_sanctum() -> void:
	var sanctum: Dictionary = config.get("sanctum", {})
	var sr := float(sanctum.get("radius", 15.0))
	var inner := sr * 0.70
	for cz in range(-int(sr) - 1, int(sr) + 2):
		for cx in range(-int(sr) - 1, int(sr) + 2):
			if not in_bounds(cx, cz):
				continue
			var dist := Vector2(float(cx), float(cz)).length()
			if dist > sr:
				continue
			var idx := index_of(cx, cz)
			zone[idx] = ZONE_SANCTUM
			height[idx] = 0
			flags[idx] = (flags[idx] | F_WALK | F_SANCTUM) & ~F_WATER
			if terrain[idx] == Terrain.RAMP:
				continue
			if terrain[idx] == Terrain.PATH:
				continue
			if dist <= inner:
				terrain[idx] = Terrain.WETSTONE
			else:
				# 外環：碎石/濕石交錯成片
				terrain[idx] = Terrain.WETSTONE if _noise(float(cx), float(cz), 3.0, 61) > 0.55 else Terrain.GRAVEL


func _apply_creek() -> void:
	var creek: Dictionary = config.get("creek", {})
	var raw_pts: Array = creek.get("points", [])
	if raw_pts.size() < 2:
		return
	var pts: Array[Vector2] = []
	for p in raw_pts:
		pts.append(Vector2(float(p[0]), float(p[1])))
	var half_w := float(creek.get("width", 4.0)) * 0.5
	var shore := float(creek.get("shore", 2.0))
	var bounds := _polyline_bounds(pts, half_w + shore + 1.0)
	for cz in range(bounds.position.y, bounds.end.y + 1):
		for cx in range(bounds.position.x, bounds.end.x + 1):
			if not in_bounds(cx, cz):
				continue
			var d := _dist_to_polyline(Vector2(float(cx), float(cz)), pts)
			var idx := index_of(cx, cz)
			if d <= half_w:
				if height[idx] > 0 or terrain[idx] == Terrain.RAMP:
					continue
				terrain[idx] = Terrain.WATER
				flags[idx] = F_WATER
				zone[idx] = _zone_id("creek_valley")
			elif d <= half_w + shore:
				if height[idx] > 0 or terrain[idx] == Terrain.RAMP:
					continue
				if terrain[idx] != Terrain.WATER:
					terrain[idx] = Terrain.SHORE
					flags[idx] = (flags[idx] | F_WALK) & ~F_WATER
					if zone[idx] == ZONE_WILDS:
						zone[idx] = _zone_id("creek_valley")


func _apply_roads() -> void:
	var roads: Array = config.get("roads", [])
	var seed_phase := float(seed_value % 1000) / 1000.0 * 0.75
	# 先收集原始路網遮罩，再依水域轉為橋樑
	var temp_road := PackedByteArray()
	temp_road.resize(n * n)
	temp_road.fill(0)
	for road in roads:
		var width := float(road.get("width", 2.4))
		var pts: Array[Vector2] = []
		if String(road.get("type", "polyline")) == "ring":
			var base_r := float(road.get("radius", 28.0))
			var wobble := float(road.get("wobble", 0.0))
			var lobes := int(road.get("lobes", 3))
			var phase := float(road.get("phase", 0.0)) + seed_phase
			var samples := 132
			for i in samples:
				var a := TAU * float(i) / float(samples)
				var r := base_r + wobble * sin(float(lobes) * a + phase)
				pts.append(Vector2(cos(a) * r, sin(a) * r))
			pts.append(pts[0])
		else:
			var raw: Array = road.get("points", [])
			for p in raw:
				pts.append(Vector2(float(p[0]), float(p[1])))
			pts = _catmull(pts, 7)
		if pts.size() < 2:
			continue
		_rasterize_polyline(pts, width, temp_road, 1)
	# 套用到地形
	for cz in range(-radius, radius + 1):
		for cx in range(-radius, radius + 1):
			var idx := index_of(cx, cz)
			if temp_road[idx] == 0:
				continue
			road_mask[idx] = 1
			var t := terrain[idx]
			if t == Terrain.WATER:
				var tangent_x := 0
				var tangent_z := 0
				for k in 8:
					var nx: int = cx + int(DX[k])
					var nz: int = cz + int(DZ[k])
					if not in_bounds(nx, nz):
						continue
					if temp_road[index_of(nx, nz)] == 0:
						continue
					if absi(DX[k]) > absi(DZ[k]):
						tangent_x += 1
					else:
						tangent_z += 1
				terrain[idx] = Terrain.BRIDGE_H if tangent_x >= tangent_z else Terrain.BRIDGE_V
				flags[idx] = F_WALK | F_ROAD | F_BRIDGE
				height[idx] = 0
				zone[idx] = ZONE_WILDS
			elif t != Terrain.RAMP:
				terrain[idx] = Terrain.PATH
				flags[idx] = (flags[idx] | F_WALK | F_ROAD) & ~F_WATER


func _apply_ramps() -> void:
	var ramps: Array = config.get("ramps", [])
	_ramp_geo.clear()
	for ri in ramps.size():
		_ramp_geo.append(_ramp_geometry(ri))
	for ri in ramps.size():
		var ramp: Dictionary = ramps[ri]
		var from_raw: Array = ramp.get("from", [0, 0])
		var to_raw: Array = ramp.get("to", [0, 0])
		var a := Vector2(float(from_raw[0]), float(from_raw[1]))
		var b := Vector2(float(to_raw[0]), float(to_raw[1]))
		var width := float(ramp.get("width", 3.0))
		var from_h := int(ramp.get("from_h", 0))
		var to_h := int(ramp.get("to_h", 1))
		var ab := b - a
		var len2 := maxf(ab.length_squared(), 0.0001)
		var bounds := _segment_bounds(a, b, width * 0.5 + 1.0)
		for cz in range(bounds.position.y, bounds.end.y + 1):
			for cx in range(bounds.position.x, bounds.end.x + 1):
				if not in_bounds(cx, cz):
					continue
				var p := Vector2(float(cx), float(cz))
				var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
				var closest := a + ab * t
				if p.distance_to(closest) > width * 0.5 + 0.15:
					continue
				var idx := index_of(cx, cz)
				if terrain[idx] == Terrain.WATER and from_h == 0 and to_h == 0:
					continue
				height[idx] = roundi(lerpf(float(from_h), float(to_h), t))
				terrain[idx] = Terrain.RAMP
				flags[idx] = (flags[idx] | F_WALK | F_RAMP) & ~F_WATER
				ramp_id_of[idx] = ri
				zone[idx] = _zone_id("plateau_sw") if p.x < 10.0 and p.y > 15.0 and to_h >= 1 and from_h == 0 and b.y < a.y else zone[idx]
				if p.x < 0.0 and p.y < -40.0:
					zone[idx] = _zone_id("hill_n")
	_conform_ramp_shoulders()


func _conform_ramp_shoulders() -> void:
	## 坡道兩肩帶（|q| ≤ 寬/2 + RAMP_SHOULDER、s∈[0,L]）內的非坡道格，
	## 高度改為最近坡道在該格軸向位置的四捨五入整數層：兩側地形於是與坡道自身
	## 的離散層在同一條垂直線換層，坡道中段不再被自然地形的斜向台階切斷。
	## 兩條坡道的肩帶重疊時以「離坡道邊緣較近」者為準（excess = |q| - 寬/2）。
	if _ramp_geo.is_empty():
		return
	var bx0 := radius
	var bx1 := -radius
	var bz0 := radius
	var bz1 := -radius
	for g in _ramp_geo:
		var a0: Vector2 = g["a"]
		var b0: Vector2 = g["b"]
		var reach := float(g["half"]) + RAMP_SHOULDER + 1.0
		bx0 = mini(bx0, int(floor(minf(a0.x, b0.x) - reach)))
		bx1 = maxi(bx1, int(ceil(maxf(a0.x, b0.x) + reach)))
		bz0 = mini(bz0, int(floor(minf(a0.y, b0.y) - reach)))
		bz1 = maxi(bz1, int(ceil(maxf(a0.y, b0.y) + reach)))
	bx0 = maxi(bx0, -radius)
	bx1 = mini(bx1, radius)
	bz0 = maxi(bz0, -radius)
	bz1 = mini(bz1, radius)
	for cz in range(bz0, bz1 + 1):
		for cx in range(bx0, bx1 + 1):
			var idx := index_of(cx, cz)
			if ramp_id_of[idx] != RAMP_NONE or (flags[idx] & F_WATER) != 0:
				continue
			var p := Vector2(float(cx), float(cz))
			var best := -1
			var best_excess := 1.0e9
			var best_s := 0.0
			for ri in _ramp_geo.size():
				var g: Dictionary = _ramp_geo[ri]
				var rel: Vector2 = p - (g["a"] as Vector2)
				var d: Vector2 = g["d"]
				var s := rel.dot(d)
				var length := float(g["len"])
				if s < 0.0 or s > length:
					continue
				var excess := absf(rel.dot(g["n"] as Vector2)) - float(g["half"])
				if excess <= RAMP_SHOULDER and excess < best_excess:
					best_excess = excess
					best = ri
					best_s = s
			if best < 0:
				continue
			var bg: Dictionary = _ramp_geo[best]
			var fh := float(bg["fh"])
			var th := float(bg["th"])
			var new_h := clampi(roundi(lerpf(fh, th, best_s / float(bg["len"]))), mini(int(fh), int(th)), maxi(int(fh), int(th)))
			if height[idx] == new_h:
				continue
			height[idx] = new_h
			if new_h == 0 and terrain[idx] == Terrain.TERRACE:
				terrain[idx] = Terrain.GRASS_M


func _mark_rims() -> void:
	## 高地邊緣（非坡道）用石台地磚，並保留崖壁旗標供渲染。
	for cz in range(-radius, radius + 1):
		for cx in range(-radius, radius + 1):
			var idx := index_of(cx, cz)
			if height[idx] == 0:
				continue
			var rim := false
			for k in 8:
				var nx: int = cx + int(DX[k])
				var nz: int = cz + int(DZ[k])
				if not in_bounds(nx, nz):
					continue
				var nidx := index_of(nx, nz)
				if height[nidx] < height[idx] and (flags[idx] & F_RAMP) == 0:
					rim = true
					break
			if rim and terrain[idx] != Terrain.RAMP and (flags[idx] & F_ROAD) == 0:
				terrain[idx] = Terrain.TERRACE


func _compute_slots() -> void:
	tower_slots.clear()
	barracks_slots.clear()
	var sanctum: Dictionary = config.get("sanctum", {})
	var tower_ring := float(sanctum.get("tower_ring", 7.4))
	var tower_count := maxi(int(sanctum.get("tower_count", 8)), 1)
	for i in tower_count:
		var angle := TAU * float(i) / float(tower_count)
		tower_slots.append(Vector2(cos(angle), sin(angle)) * tower_ring)
	var b_ring := float(sanctum.get("barracks_ring", 11.0))
	var angles: Array = sanctum.get("barracks_angles_deg", [-90.0, 90.0])
	for deg in angles:
		var a := deg_to_rad(float(deg))
		barracks_slots.append(Vector2(cos(a), sin(a)) * b_ring)


func _place_buildings() -> void:
	buildings.clear()
	var types: Dictionary = _buildings_config.get("types", {})
	var placements: Array = _buildings_config.get("placements", [])
	for entry in placements:
		if not (entry is Dictionary):
			continue
		var placed := _try_place_building(entry, types)
		if placed.is_empty():
			print("[ForestMap] 略過建築 %s @ %s：%s" % [String(entry.get("id", "")), str(entry.get("pos", [])), last_reject])
			continue
		for idx in placed["cells"]:
			if bool(placed["spec"].get("block_nav", true)):
				blocked[idx] = 1
				flags[idx] = flags[idx] | F_BLOCK
		buildings.append(placed)


var last_reject := ""


func _try_place_building(entry: Dictionary, types: Dictionary) -> Dictionary:
	var type_id := String(entry.get("type", ""))
	last_reject = ""
	if not types.has(type_id):
		last_reject = "unknown_type"
		return {}
	var spec: Dictionary = types[type_id]
	var pos_raw: Array = entry.get("pos", [0, 0])
	var cx := roundi(float(pos_raw[0]))
	var cz := roundi(float(pos_raw[1]))
	var fp: Array = spec.get("footprint", [1, 1])
	var w := maxi(int(fp[0]), 1)
	var d := maxi(int(fp[1]), 1)
	var x0 := cx - int(floor(float(w - 1) * 0.5))
	var z0 := cz - int(floor(float(d - 1) * 0.5))
	var sanctum: Dictionary = config.get("sanctum", {})
	var sr := float(sanctum.get("radius", 15.0))
	var cells := PackedInt32Array()
	for z in range(z0, z0 + d):
		for x in range(x0, x0 + w):
			if not in_bounds(x, z):
				last_reject = "out_of_bounds"
				return {}
			var idx := index_of(x, z)
			if (flags[idx] & F_WALK) == 0 or (flags[idx] & F_RAMP) != 0:
				last_reject = "not_walkable_or_ramp@%d,%d" % [x, z]
				return {}
			if blocked[idx] != 0:
				last_reject = "blocked@%d,%d" % [x, z]
				return {}
			if height[idx] != 0:
				last_reject = "height!=0@%d,%d" % [x, z]
				return {}
			var t := terrain[idx]
			if t == Terrain.WATER or t == Terrain.SHORE or t == Terrain.BRIDGE_H or t == Terrain.BRIDGE_V:
				last_reject = "water_or_shore@%d,%d" % [x, z]
				return {}
			if Vector2(float(x), float(z)).length() < sr + 2.5:
				last_reject = "sanctum_buffer@%d,%d" % [x, z]
				return {}
			# 與路網保持一格緩衝，避免擋住通行
			for dz in range(-1, 2):
				for dx in range(-1, 2):
					var nx := x + dx
					var nz := z + dz
					if in_bounds(nx, nz) and road_mask[index_of(nx, nz)] == 1:
						last_reject = "road_buffer@%d,%d" % [x, z]
						return {}
			for slot in tower_slots:
				if Vector2(float(x), float(z)).distance_to(slot) < 2.6:
					last_reject = "tower_slot@%d,%d" % [x, z]
					return {}
			for slot in barracks_slots:
				if Vector2(float(x), float(z)).distance_to(slot) < 2.8:
					last_reject = "barracks_slot@%d,%d" % [x, z]
					return {}
			cells.append(idx)
	if cells.is_empty():
		return {}
	var center := Vector2(float(x0 + x1_of(x0, w)) * 0.5, float(z0 + z1_of(z0, d)) * 0.5)
	return {
		"id": String(entry.get("id", "%s_%d_%d" % [type_id, cx, cz])),
		"type": type_id,
		"pos": center,
		"cells": cells,
		"spec": spec,
	}


func x1_of(x0: int, w: int) -> int:
	return x0 + w - 1


func z1_of(z0: int, d: int) -> int:
	return z0 + d - 1


func rebuild_flow() -> void:
	## 以水晶為源點做 8 向 BFS；尊重水域、岩壁、崖差、坡道與建築阻擋。
	flow.fill(-1)
	var sx := crystal_cell.x
	var sz := crystal_cell.y
	if not _passable(sx, sz):
		return
	var queue := PackedInt32Array()
	queue.resize(n * n)
	var head := 0
	var tail := 0
	var sidx := index_of(sx, sz)
	flow[sidx] = 0
	queue[tail] = sidx
	tail += 1
	while head < tail:
		var idx := queue[head]
		head += 1
		var cz := idx / n - radius
		var cx := idx % n - radius
		var next_d := flow[idx] + 1
		for k in 8:
			var nx: int = cx + int(DX[k])
			var nz: int = cz + int(DZ[k])
			if not in_bounds(nx, nz):
				continue
			var nidx := index_of(nx, nz)
			if flow[nidx] >= 0:
				continue
			if not can_step_cells(cx, cz, nx, nz):
				continue
			flow[nidx] = next_d
			queue[tail] = nidx
			tail += 1


## 建築破壞後更新阻擋格並重算流場（不重建地形）。
func set_cells_blocked(cell_indices: PackedInt32Array, is_blocked: bool) -> void:
	if cell_indices.is_empty():
		return
	for idx in cell_indices:
		if idx < 0 or idx >= n * n:
			continue
		blocked[idx] = 1 if is_blocked else 0
		if is_blocked:
			flags[idx] = flags[idx] | F_BLOCK
		else:
			flags[idx] = flags[idx] & ~F_BLOCK
	rebuild_flow()


func _sanitize_spawns(issues: Array) -> void:
	var fixed: Array[Vector2] = []
	for p in spawn_points:
		var spot := _nearest_reachable(p, 26.0)
		if spot == Vector2(INF, INF):
			issues.append("spawn_unreachable:%s" % str(p))
		else:
			if spot.distance_to(p) > 0.01:
				issues.append("spawn_relocated:%s->%s" % [str(p), str(spot)])
			fixed.append(spot)
	spawn_points = fixed
	if spawn_points.is_empty():
		issues.append("no_spawn_points")
		# 後備：沿半徑 70 掃描 12 個方向
		for i in 12:
			var a := TAU * float(i) / 12.0
			var cand := Vector2(cos(a), sin(a)) * float(radius - 14)
			if is_reachable(cand):
				spawn_points.append(cand)


func _nearest_reachable(p: Vector2, max_r: float) -> Vector2:
	if _spawn_ok(p):
		return p
	var steps := int(max_r)
	for r in range(1, steps + 1):
		var count := maxi(8, r * 4)
		for i in count:
			var a := TAU * float(i) / float(count)
			var cand := p + Vector2(cos(a), sin(a)) * float(r)
			if _spawn_ok(cand):
				return cand
	return Vector2(INF, INF)


func _spawn_ok(p: Vector2) -> bool:
	if not in_bounds(roundi(p.x), roundi(p.y)):
		return false
	if not is_reachable(p):
		return false
	return is_circle_free(p, 0.45)


func _fix_start_pos() -> void:
	var raw: Array = config.get("start_pos", [0, 6])
	var p := Vector2(float(raw[0]), float(raw[1]))
	if not (is_reachable(p) and is_circle_free(p, 0.45)):
		p = _nearest_reachable(Vector2(0, 6), 10.0)
		if p == Vector2(INF, INF):
			p = Vector2.ZERO
	start_pos = p


func _validate_and_finalize(issues: Array) -> void:
	var tower_ok := true
	for slot in tower_slots:
		if not is_circle_free(slot, 0.35):
			tower_ok = false
			issues.append("tower_slot_blocked:%s" % str(slot))
	var barracks_ok := true
	for slot in barracks_slots:
		if not is_circle_free(slot, 0.5):
			barracks_ok = false
			issues.append("barracks_slot_blocked:%s" % str(slot))
	var crystal_ok := is_reachable(Vector2.ZERO)
	if not crystal_ok:
		issues.append("crystal_unreachable")
	var critical := not crystal_ok or not tower_ok or not barracks_ok or spawn_points.is_empty()
	if critical:
		var attempt := issues.duplicate()
		_build_safe_fallback()
		validation = {
			"ok": true,
			"fallback_used": true,
			"attempt_issues": attempt,
			"seed": seed_value,
			"radius": radius,
		}
		validation.merge(_collect_stats(), true)
		push_warning("[ForestMap] seed=%d 驗證失敗，已改用安全地圖：%s" % [seed_value, str(attempt)])
		return
	validation = {
		"ok": true,
		"fallback_used": false,
		"issues": issues,
		"seed": seed_value,
		"radius": radius,
		"crystal_reachable": crystal_ok,
		"tower_slots_ok": tower_ok,
		"barracks_slots_ok": barracks_ok,
		"spawn_count": spawn_points.size(),
		"spawn_reachable": spawn_points.size(),
		"building_count": buildings.size(),
	}
	validation.merge(_collect_stats(), true)


func _collect_stats() -> Dictionary:
	var counts := {"walkable": 0, "water": 0, "road": 0, "ramps": 0, "bridges": 0, "blocked": 0, "high_ground": 0}
	for idx in n * n:
		var f := flags[idx]
		if (f & F_WALK) != 0 and blocked[idx] == 0:
			counts["walkable"] += 1
		if (f & F_WATER) != 0:
			counts["water"] += 1
		if (f & F_ROAD) != 0:
			counts["road"] += 1
		if (f & F_RAMP) != 0:
			counts["ramps"] += 1
		if (f & F_BRIDGE) != 0:
			counts["bridges"] += 1
		if blocked[idx] != 0:
			counts["blocked"] += 1
		if height[idx] > 0:
			counts["high_ground"] += 1
	counts["cells"] = n * n
	counts["landmarks"] = landmarks.size()
	return counts


func _build_safe_fallback() -> void:
	## 安全地圖：全平地草地 + 聖域 + 單一環路，無水域、無高地、無建築阻擋。
	blocked.fill(0)
	road_mask.fill(0)
	flow.fill(-1)
	buildings.clear()
	landmarks.clear()
	for cz in range(-radius, radius + 1):
		for cx in range(-radius, radius + 1):
			var idx := index_of(cx, cz)
			terrain[idx] = Terrain.GRASS_M
			height[idx] = 0
			flags[idx] = F_WALK
			zone[idx] = ZONE_WILDS
	_compute_slots()
	# 聖域與環路
	var sr := float(config.get("sanctum", {}).get("radius", 15.0))
	for cz in range(-int(sr) - 1, int(sr) + 2):
		for cx in range(-int(sr) - 1, int(sr) + 2):
			if not in_bounds(cx, cz):
				continue
			var dist := Vector2(float(cx), float(cz)).length()
			if dist > sr:
				continue
			var idx := index_of(cx, cz)
			zone[idx] = ZONE_SANCTUM
			terrain[idx] = Terrain.WETSTONE if dist <= sr * 0.7 else Terrain.GRAVEL
			flags[idx] = F_WALK | F_SANCTUM
	var ring_pts: Array[Vector2] = []
	for i in 96:
		var a := TAU * float(i) / 96.0
		ring_pts.append(Vector2(cos(a), sin(a)) * 28.0)
	ring_pts.append(ring_pts[0])
	_rasterize_polyline(ring_pts, 2.4, road_mask, 1)
	for idx in n * n:
		if road_mask[idx] == 1:
			terrain[idx] = Terrain.PATH
			flags[idx] = flags[idx] | F_WALK | F_ROAD
	rebuild_flow()
	spawn_points.clear()
	for i in 8:
		var a := TAU * float(i) / 8.0
		var cand := Vector2(cos(a), sin(a)) * float(radius - 14)
		if is_reachable(cand):
			spawn_points.append(cand)
	start_pos = Vector2(0, 6)
	road_mask.fill(0)
	# 重建道路遮罩供渲染（環路）
	_rasterize_polyline(ring_pts, 2.4, road_mask, 1)


# --- 工具 -----------------------------------------------------------------

func _terrain_from_name(name: String) -> int:
	match name:
		"grass_light": return Terrain.GRASS_L
		"grass_mid": return Terrain.GRASS_M
		"grass_dark": return Terrain.GRASS_D
		"wetstone": return Terrain.WETSTONE
		"dirt": return Terrain.DIRT
		"leaf": return Terrain.LEAF
		"gravel": return Terrain.GRAVEL
		"path": return Terrain.PATH
		"terrace": return Terrain.TERRACE
	return Terrain.GRASS_M


func _zone_id(region_id: String) -> int:
	var regions: Array = config.get("regions", [])
	for i in regions.size():
		if String(regions[i].get("id", "")) == region_id:
			return i + 1
	return ZONE_WILDS


func _hash01(x: int, z: int, salt: int) -> float:
	var h: int = (x * 73856093) ^ (z * 19349663) ^ (salt * 83492791) ^ (seed_value * 2654435761)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFF) / 65535.0


func _noise(x: float, z: float, scale: float, salt: int) -> float:
	var gx := x / scale
	var gz := z / scale
	var x0 := floori(gx)
	var z0 := floori(gz)
	var fx := gx - float(x0)
	var fz := gz - float(z0)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var a := _hash01(x0, z0, salt)
	var b := _hash01(x0 + 1, z0, salt)
	var c := _hash01(x0, z0 + 1, salt)
	var d := _hash01(x0 + 1, z0 + 1, salt)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fz)


func _catmull(points: Array[Vector2], samples: int) -> Array[Vector2]:
	if points.size() < 3:
		return points
	var out: Array[Vector2] = []
	for i in points.size() - 1:
		var p0: Vector2 = points[maxi(i - 1, 0)]
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[i + 1]
		var p3: Vector2 = points[mini(i + 2, points.size() - 1)]
		for s in samples:
			var t := float(s) / float(samples)
			var t2 := t * t
			var t3 := t2 * t
			var pt := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			out.append(pt)
	out.append(points[points.size() - 1])
	return out


func _rasterize_polyline(pts: Array[Vector2], width: float, mask: PackedByteArray, value: int) -> void:
	var half_w := width * 0.5
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ab := b - a
		var len2 := maxf(ab.length_squared(), 0.0001)
		var bounds := _segment_bounds(a, b, half_w + 1.0)
		for cz in range(bounds.position.y, bounds.end.y + 1):
			for cx in range(bounds.position.x, bounds.end.x + 1):
				if not in_bounds(cx, cz):
					continue
				var p := Vector2(float(cx), float(cz))
				var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
				var closest := a + ab * t
				if p.distance_to(closest) <= half_w:
					mask[index_of(cx, cz)] = value


func _segment_bounds(a: Vector2, b: Vector2, pad: float) -> Rect2i:
	var min_x := int(floor(minf(a.x, b.x) - pad))
	var max_x := int(ceil(maxf(a.x, b.x) + pad))
	var min_z := int(floor(minf(a.y, b.y) - pad))
	var max_z := int(ceil(maxf(a.y, b.y) + pad))
	return Rect2i(min_x, min_z, max_x - min_x + 1, max_z - min_z + 1)


func _polyline_bounds(pts: Array[Vector2], pad: float) -> Rect2i:
	var min_x := 1e9
	var max_x := -1e9
	var min_z := 1e9
	var max_z := -1e9
	for p in pts:
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_z = minf(min_z, p.y)
		max_z = maxf(max_z, p.y)
	var x0 := clampi(int(floor(min_x - pad)), -radius, radius)
	var x1 := clampi(int(ceil(max_x + pad)), -radius, radius)
	var z0 := clampi(int(floor(min_z - pad)), -radius, radius)
	var z1 := clampi(int(ceil(max_z + pad)), -radius, radius)
	return Rect2i(x0, z0, x1 - x0 + 1, z1 - z0 + 1)


func _dist_to_polyline(p: Vector2, pts: Array[Vector2]) -> float:
	var best := 1e9
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ab := b - a
		var len2 := maxf(ab.length_squared(), 0.0001)
		var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
		var closest := a + ab * t
		best = minf(best, p.distance_to(closest))
	return best
