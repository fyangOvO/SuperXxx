extends Node2D
## 独立原型：验证「放大画布 + 拉近相机」的真实效果，不碰任何旧代码。
## 三种配置各截一张图，回答「实现出来是什么样」：
##   A 原规格：96px 角色 / zoom 1.0（对照基线）
##   B 放大画布：384px 角色 / zoom 1.0（只放大，不拉近 → 预期占满屏幕）
##   C 放大画布+拉近相机：384px 角色 / zoom 2.2（看得清细节，视野窄）
## 全部离屏运行、跑完即退。

const HIRES := "res://design/reference/preview_hero_hires.png"

var _hires: Texture2D
var _cam: Camera2D
var _hero: Sprite2D
var _ground: Polygon2D


func _ready() -> void:
	print("[SCALE] engine=%s" % Engine.get_version_info().string)
	_hires = load(HIRES)
	if _hires == null:
		print("[SCALE] ERROR: cannot load hires texture")
		get_tree().quit()
		return
	_build_ground()
	_build_hero()
	_build_camera()
	_capture_all()


func _build_ground() -> void:
	# 用几个等角菱形色块当地面参照，让「视野变窄」肉眼可辨
	_ground = Polygon2D.new()
	var pts := PackedVector2Array([
		Vector2(0,-60), Vector2(120,0), Vector2(0,60), Vector2(-120,0)
	])
	_ground.polygon = pts
	_ground.color = Color(0.16,0.32,0.15,1.0)
	add_child(_ground)
	# 网格线：标出 5x5 参考格，视野变化一眼可见
	for gx in range(-3,4):
		for gz in range(-3,4):
			var d := Polygon2D.new()
			var cx: float = float(gx-gz)*120.0
			var cy: float = float(gx+gz)*60.0
			d.polygon = PackedVector2Array([
				Vector2(cx,cy-60),Vector2(cx+120,cy),Vector2(cx,cy+60),Vector2(cx-120,cy)
			])
			d.color = Color(0.16,0.32,0.15,1.0) if (gx+gz)%2==0 else Color(0.19,0.36,0.18,1.0)
			d.z_index = -10
			add_child(d)


func _build_hero() -> void:
	_hero = Sprite2D.new()
	_hero.texture = _hires
	# 脚底对齐原点：centered 模式下把图上移半个高度，使底边落在 position 上
	_hero.centered = true
	_hero.offset = Vector2(0, 315)
	add_child(_hero)
	print("[SCALE] hires texture size=%s" % str(_hires.get_size()))


func _build_camera() -> void:
	_cam = Camera2D.new()
	_cam.position = Vector2(0, 0)
	add_child(_cam)
	_cam.make_current()


func _shot(tag: String, display_h: int, zoom: float) -> void:
	# display_h: 目标显示高度(px)；由纹理原高630缩放得到 → scale=display_h/630
	var s: float = float(display_h) / 630.0
	_hero.scale = Vector2(s, s)
	_cam.zoom = Vector2(zoom, zoom)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "user://scale_%s.png" % tag
	var e := img.save_png(path)
	print("[SCALE] %s: display_h=%dpx zoom=%.1f scale=%.3f screen_span=%dpx err=%d path=%s" % [
		tag, display_h, zoom, s, int(display_h*zoom), e, ProjectSettings.globalize_path(path)])


func _capture_all() -> void:
	await _shot("A_orig", 96, 1.0)
	await _shot("B_bigcanvas", 384, 1.0)
	await _shot("C_big_zoom", 384, 2.2)
	await _shot("D_zoom_only", 96, 2.2)
	print("[SCALE] === done ===")
	get_tree().quit()
