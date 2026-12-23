class_name Iso
extends RefCounted
## 路線 B 等角投影工具：邏輯 world (x,z) ↔ 螢幕 (sx,sy)。
## 公式為 P1 報告實測鎖定的 S 投影，全工程唯一來源，禁止各腳本自行重寫。
## world 1 單位 = 1 個 64×32 等角地磚；場地 world ∈ [-24,24]² 投影成 3072×1536 菱形。

const HALF_W := 32.0   ## 地磚半寬
const HALF_H := 16.0   ## 地磚半高

## 8 向順時針：atan2(x, z)，0=S，+45=SE…（與 hero.gd FACINGS_8 一致）
const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]


## world (x,z) → 螢幕 (sx,sy)。等角邏輯座標（不含高度）。
static func to_screen(w: Vector2) -> Vector2:
	return Vector2((w.x - w.y) * HALF_W, (w.x + w.y) * HALF_H)


## world (x,z) → 場景螢幕座標（含森林地形高度抬升）。角色、敵人、掉落物、
## 投射物與特效的 global_position 都用這個，確保高低地形上腳底對齊。
static func view_pos(w: Vector2) -> Vector2:
	var p := Vector2((w.x - w.y) * HALF_W, (w.x + w.y) * HALF_H)
	if ForestTerrain.map != null:
		p.y -= ForestTerrain.height_px(w)
	return p


## 螢幕 (sx,sy) → world (x,z)。滑鼠瞄准用。
static func to_world(s: Vector2) -> Vector2:
	var a := s.x / HALF_W
	var b := s.y / HALF_H
	return Vector2((a + b) * 0.5, (b - a) * 0.5)


## 相機座標系下的滑鼠螢幕點 → world 座標（考慮 CameraRig 父節點位移、震屏 offset 與 zoom）。
static func mouse_to_world(camera: Camera2D, mouse_viewport: Vector2) -> Vector2:
	var viewport_center := camera.get_viewport_rect().size * 0.5
	var screen := camera.global_position + camera.offset + (mouse_viewport - viewport_center) / camera.zoom
	var w := to_world(screen)
	if ForestTerrain.map != null:
		# 疊代修正高度抬升，讓滑鼠瞄準在高地也對得上
		for _i in 2:
			w = to_world(screen + Vector2(0.0, ForestTerrain.height_px(w)))
	return w


## world 方向 → 8 向 facing 字串。dir 為 world 座標 (x,z)。
static func facing(dir: Vector2) -> String:
	if dir.length_squared() < 0.0001:
		return "S"
	var angle := atan2(dir.x, dir.y)   # atan2(x, z)，0=S 順時針
	var index := int(round((angle / TAU) * 8.0)) % 8
	if index < 0:
		index += 8
	return FACINGS_8[index]


## 8 向 WASD → world 方向（plan §3.4）。回傳未正規化向量，由呼叫方正規化。
## W 走螢幕上、D 走螢幕右。斜向用方向鍵也可以複合，這裡處理 WASD 四鍵。
static func wasd_to_world(up: bool, down: bool, left: bool, right: bool) -> Vector2:
	var w := Vector2.ZERO
	if up:
		w += Vector2(-1.0, -1.0)   # W → (0,-32) 螢幕上
	if down:
		w += Vector2(1.0, 1.0)     # S → (0,+32) 螢幕下
	if left:
		w += Vector2(-1.0, 1.0)    # A → (-64,0) 螢幕左
	if right:
		w += Vector2(1.0, -1.0)    # D → (+64,0) 螢幕右
	return w


## world 方向的深度鍵（y-sort 用）；等價於 position.y，保留以便顯式呼叫。
static func depth(w: Vector2) -> float:
	return (w.x + w.y) * HALF_H
