class_name SpriteStack
extends Node2D
## Sprite stacking 渲染器（依 skills/sprite-stacking 的 Godot 4 規範）。
## 讀取水平切片條帶（地面層在最左），逐層旋轉、壓扁、抬升，形成可 360° 旋轉的 2.5D 立體精靈。
## 靜態條帶見 assets/stacking/*_slices.png；本節點目前未接入主場景，供需要真旋轉的物件选用。

@export var sheet: Texture2D
@export var slices := 36:
	set(v):
		slices = maxi(1, v)
		queue_redraw()
@export var squash := 0.75:
	set(v):
		squash = clampf(v, 0.1, 1.0)
		queue_redraw()
@export var spacing := 1.0:
	set(v):
		spacing = v
		queue_redraw()
@export var turn := 0.0:
	set(v):
		turn = v
		queue_redraw()
@export var display_scale := 1.0:
	set(v):
		display_scale = maxf(0.1, v)
		queue_redraw()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func load_strip(path: String, slice_count: int) -> bool:
	if not ResourceLoader.exists(path):
		return false
	sheet = load(path) as Texture2D
	slices = slice_count
	queue_redraw()
	return sheet != null and sheet.get_width() % slice_count == 0


func _draw() -> void:
	if sheet == null or slices <= 0:
		return
	if sheet.get_width() % slices != 0:
		push_warning("SpriteStack: 條帶寬度 %d 無法被 slices=%d 整除" % [sheet.get_width(), slices])
		return
	var w := float(sheet.get_width()) / float(slices)
	var h := float(sheet.get_height())
	## 對稱旋轉中心 (w-1)*0.5，避免偶數尺寸在 90°/180° 產生的 0.5 art px 抖動
	var rect := Rect2(-(w - 1.0) * 0.5, -(h - 1.0) * 0.5, w, h)
	var spin := Transform2D(turn, Vector2.ZERO)
	var scale_m := Transform2D(Vector2(display_scale, 0), Vector2(0, display_scale), Vector2.ZERO)
	for z in slices:
		var lift := Transform2D(Vector2(1, 0), Vector2(0, squash), Vector2(0, -roundf(z * spacing)))
		draw_set_transform_matrix(scale_m * lift * spin)
		draw_texture_rect_region(sheet, rect, Rect2(z * w, 0.0, w, h))
	draw_set_transform_matrix(Transform2D.IDENTITY)
