extends Node2D
## P2 原型：菱形场地 + 静态单位落位 + y-sort 遮挡，不动 main.gd。
##
## 验收三问：
##   Q1 按 world 菱形铺砖，地面是否 3072×1536 菱形、四角落在 (±1536,0)/(0,±768)？
##   Q2 水晶/4塔/兵营/6石柱是否按 main.gd 真实坐标落到预期屏幕点？
##   Q3 前角色(12,14) 遮 石柱(11,13) 遮 后角色(9,11) 的遮挡链是否成立？

const TILE_W := 64
const TILE_H := 32
const HALF := 24

var _layer: TileMapLayer
var _units: Node2D


func _ready() -> void:
	print("[P2] engine=%s" % Engine.get_version_info().string)
	_build_ground()
	_build_static_units()
	_build_occlusion_test()
	_setup_camera()
	_run_numeric_checks()
	await _capture()


# ---------- 投影 ----------

func _s(w: Vector2) -> Vector2:
	return Vector2((w.x - w.y) * 32.0, (w.x + w.y) * 16.0)


# ---------- 地面（菱形） ----------

func _make_tile_texture() -> ImageTexture:
	var img := Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	for y in range(TILE_H):
		for x in range(TILE_W):
			var nx: float = absf(float(x) - TILE_W / 2.0) / (TILE_W / 2.0)
			var ny: float = absf(float(y) - TILE_H / 2.0) / (TILE_H / 2.0)
			var d: float = nx + ny
			var c := Color(0, 0, 0, 0)
			if d <= 1.0:
				c = Color(0.14, 0.30, 0.13, 1.0) if d <= 0.86 else Color(0.36, 0.60, 0.31, 1.0)
			if (x - 32) * (x - 32) + (y - 16) * (y - 16) <= 5:
				c = Color(1.0, 0.9, 0.25, 1.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _build_ground() -> void:
	var src := TileSetAtlasSource.new()
	src.texture = _make_tile_texture()
	src.texture_region_size = Vector2i(TILE_W, TILE_H)
	src.create_tile(Vector2i(0, 0))
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_size = Vector2i(TILE_W, TILE_H)
	ts.add_source(src, 0)

	_layer = TileMapLayer.new()
	_layer.tile_set = ts
	_layer.z_index = -10
	add_child(_layer)

	# 用引擎 local_to_map 反解 cell，绕开 GDScript 负数取模与数学取模不一致的坑。
	var placed := 0
	for x in range(-HALF, HALF + 1):
		for z in range(-HALF, HALF + 1):
			var cell := _layer.local_to_map(_s(Vector2(float(x), float(z))))
			_layer.set_cell(cell, 0, Vector2i(0, 0))
			placed += 1
	print("[P2] ground tiles placed=%d (预期 49x49=2401)" % placed)


# ---------- 静态单位占位 ----------

func _make_unit(caption: String, w: Vector2, width: float, height: float, color: Color) -> Node2D:
	var root := Node2D.new()
	root.position = _s(w)

	var body := ColorRect.new()
	body.color = color
	body.position = Vector2(-width / 2.0, -height)
	body.size = Vector2(width, height)
	root.add_child(body)

	var foot := Polygon2D.new()
	foot.color = color.darkened(0.4)
	foot.polygon = PackedVector2Array([
		Vector2(-width * 0.7, 0), Vector2(0, width * 0.35),
		Vector2(width * 0.7, 0), Vector2(0, -width * 0.35)
	])
	root.add_child(foot)

	var label := Label.new()
	label.text = caption
	label.position = Vector2(-48, -height - 22)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 13)
	root.add_child(label)
	return root


func _build_static_units() -> void:
	_units = Node2D.new()
	_units.y_sort_enabled = true
	add_child(_units)

	# 水晶基座（main.gd: (0,0)）
	_units.add_child(_make_unit("水晶(0,0)", Vector2(0, 0), 110, 150, Color(0.25, 0.85, 1.0)))

	# 4 座箭塔（main.gd: angle=TAU*i/count, 半径6.5；count=4）
	for i in 4:
		var angle := TAU * float(i) / 4.0
		var w := Vector2(cos(angle), sin(angle)) * 6.5
		_units.add_child(_make_unit("塔%d" % i, w, 44, 84, Color(1.0, 0.78, 0.25)))

	# 2 座兵营（main.gd: angle=TAU*i/2 - PI/2, 半径9.5）
	for i in 2:
		var angle := TAU * float(i) / 2.0 - PI * 0.5
		var w := Vector2(cos(angle), sin(angle)) * 9.5
		_units.add_child(_make_unit("兵营%d" % i, w, 56, 70, Color(0.72, 0.45, 1.0)))

	# 6 根石柱（main.gd spots 原值）
	var spots := [
		Vector2(-13, -11), Vector2(14, -9), Vector2(-15, 10),
		Vector2(11, 13), Vector2(-8, -16), Vector2(17, 4),
	]
	for i in spots.size():
		_units.add_child(_make_unit("石柱%d" % i, spots[i], 34, 96, Color(0.55, 0.60, 0.68)))


func _build_occlusion_test() -> void:
	# 三者 sx 均为 -64，sy 依次 320/384/416，身体在纵向重叠 → 验 y-sort 遮挡链。
	_units.add_child(_make_unit("后角色(9,11)", Vector2(9, 11), 26, 52, Color(0.25, 0.45, 1.0)))
	# 石柱(11,13) 已在静态单位里，它就是中间遮挡物
	_units.add_child(_make_unit("前角色(12,14)", Vector2(12, 14), 26, 52, Color(1.0, 0.25, 0.25)))


func _setup_camera() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(0, 0)
	cam.zoom = Vector2(0.5, 0.5)
	add_child(cam)
	cam.make_current()


# ---------- 数值自检 ----------

func _run_numeric_checks() -> void:
	print("[P2] === 菱形四角（world→S→cell→S中心）===")
	for c in [Vector2(-24, -24), Vector2(24, -24), Vector2(24, 24), Vector2(-24, 24)]:
		var s := _s(c)
		var cell := _layer.local_to_map(s)
		var center := _layer.map_to_local(cell)
		print("[P2] world(%d,%d) S=%s cell=%s 中心=%s 命中=%s" % [
			int(c.x), int(c.y), str(s), str(cell), str(center), str(center.is_equal_approx(s))])

	print("[P2] === 静态单位落位 ===")
	var t0 := _s(Vector2(6.5, 0))
	var b0 := _s(Vector2(0, -9.5))
	var p3 := _s(Vector2(11, 13))
	print("[P2] 塔0(6.5,0)→%s  兵营0(0,-9.5)→%s  石柱3(11,13)→%s" % [str(t0), str(b0), str(p3)])

	print("[P2] === 遮挡链（sx 相同、sy 递增→后绘制在上层）===")
	var back := _s(Vector2(9, 11))
	var pillar := _s(Vector2(11, 13))
	var front := _s(Vector2(12, 14))
	print("[P2] 后(9,11)=%s  柱(11,13)=%s  前(12,14)=%s" % [str(back), str(pillar), str(front)])
	print("[P2] 期望：前(红) 盖 柱(灰) 盖 后(蓝)；sy %.0f < %.0f < %.0f" % [back.y, pillar.y, front.y])


func _capture() -> void:
	# 第一张：全场概览
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var p1 := "user://p2_overview.png"
	var e1 := img.save_png(p1)
	print("[P2] overview=%s err=%d size=%s" % [ProjectSettings.globalize_path(p1), e1, str(img.get_size())])

	# 第二张：放大遮挡链区域（移除相机 zoom 影响，聚焦 sx=-64 附近）
	var cam := get_viewport().get_camera_2d()
	cam.zoom = Vector2(1.4, 1.4)
	cam.position = Vector2(-64, 360)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img2 := get_viewport().get_texture().get_image()
	var p2 := "user://p2_occlusion.png"
	var e2 := img2.save_png(p2)
	print("[P2] occlusion=%s err=%d" % [ProjectSettings.globalize_path(p2), e2])
	print("[P2] === done ===")
	get_tree().quit()
