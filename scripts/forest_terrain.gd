class_name ForestTerrain
extends RefCounted
## 森林地形統一入口（靜態）：讓角色、敵人、掉落物、投射物與鏡頭共用同一份
## 高度／碰撞／通行規則；舊場景（封面、舊測試）沒有地圖時自動退回平面座標。

static var map: ForestMap = null
static var ELEV_PX := 10.0


static func set_map(active: ForestMap) -> void:
	map = active
	ELEV_PX = active.elevation_px if active != null else 10.0


static func clear() -> void:
	map = null
	ELEV_PX = 10.0


static func has_map() -> bool:
	return map != null


static func height_at(w: Vector2) -> int:
	if map == null:
		return 0
	return map.height_at(w)


static func height_px(w: Vector2) -> float:
	if map == null:
		return 0.0
	return map.visual_height_px(w)


static func is_walkable(w: Vector2) -> bool:
	if map == null:
		return true
	return map.is_walkable(w)


static func move(pos: Vector2, delta: Vector2, radius: float = 0.32) -> Vector2:
	if map == null:
		return pos + delta
	return map.move_circle(pos, delta, radius)


static func find_free_near(origin: Vector2, spread: float, rng: RandomNumberGenerator) -> Vector2:
	if map == null:
		return origin
	return map.find_free_near(origin, spread, rng)


static func flow_dir(w: Vector2) -> Vector2:
	if map == null:
		return Vector2.ZERO
	return map.flow_dir(w)
