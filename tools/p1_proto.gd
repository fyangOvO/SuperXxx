extends Node2D
## P1 最小等角原型：用截图校准 world↔screen 投影与 y-sort 遮挡。
## 不引用、不修改 main.gd 与任何被跟踪源码；仅在本独立场景运行。
##
## 校准三问：
##   Q1 角色用「标准等角投影 S」还是「Godot staggered map_to_local G」踩地砖中心？
##   Q2 两者的 tile 点阵是否其实是同一组菱形格点（只是索引不同）？
##   Q3 y_sort_enabled 下，屏幕重叠的两个角色是否近处正确遮挡远处？

const TILE_W := 64
const TILE_H := 32

var _layer: TileMapLayer


func _ready() -> void:
	print("[P1] engine=%s" % Engine.get_version_info().string)
	_build_ground()
	_build_center_marks()
	_build_projection_actors()
	_build_ysort_probe()
	_setup_camera()
	_run_numeric_checks()
	await _capture()


# ---------- 地面 ----------

func _make_tile_texture() -> ImageTexture:
	# 64x32 菱形地砖：内部深绿、边线亮绿、中心白点，便于肉眼观察密铺与中心对齐。
	var img := Image.create(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	for y in range(TILE_H):
		for x in range(TILE_W):
			var nx: float = absf(float(x) - TILE_W / 2.0) / (TILE_W / 2.0)
			var ny: float = absf(float(y) - TILE_H / 2.0) / (TILE_H / 2.0)
			var d: float = nx + ny
			var c := Color(0, 0, 0, 0)
			if d <= 1.0:
				c = Color(0.16, 0.34, 0.14, 1.0) if d <= 0.86 else Color(0.42, 0.68, 0.36, 1.0)
			if (x - 32) * (x - 32) + (y - 16) * (y - 16) <= 4:
				c = Color(1.0, 1.0, 0.2, 1.0)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


func _make_tile_set() -> TileSet:
	var src := TileSetAtlasSource.new()
	src.texture = _make_tile_texture()
	src.texture_region_size = Vector2i(TILE_W, TILE_H)
	src.create_tile(Vector2i(0, 0))
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_size = Vector2i(TILE_W, TILE_H)
	ts.add_source(src, 0)
	return ts


func _build_ground() -> void:
	_layer = TileMapLayer.new()
	_layer.tile_set = _make_tile_set()
	_layer.z_index = -10
	add_child(_layer)
	# 铺一个足够大的 staggered 矩形，覆盖标准等角投影的活动区域。
	for row in range(-40, 41):
		for col in range(-20, 21):
			_layer.set_cell(Vector2i(col, row), 0, Vector2i(0, 0))


# ---------- 两套候选投影 ----------

# S：标准等角投影（连续、光滑）。world (x,z) -> screen。
func _screen_s(w: Vector2) -> Vector2:
	return Vector2((w.x - w.y) * (TILE_W / 2.0), (w.x + w.y) * (TILE_H / 2.0))


# G：Godot staggered map_to_local（离散 tile 中心）。
func _screen_g(col: int, row: int) -> Vector2:
	return _layer.map_to_local(Vector2i(col, row))


# ---------- 可视化元素 ----------

func _make_actor(color: Color, caption: String, at: Vector2) -> Node2D:
	var root := Node2D.new()
	root.position = at

	var body := ColorRect.new()
	body.color = color
	body.position = Vector2(-9, -50)
	body.size = Vector2(18, 50)
	root.add_child(body)

	var foot := Polygon2D.new()
	foot.color = color.darkened(0.35)
	foot.polygon = PackedVector2Array([
		Vector2(-11, 0), Vector2(0, 6), Vector2(11, 0), Vector2(0, -6)
	])
	root.add_child(foot)

	var label := Label.new()
	label.text = caption
	label.position = Vector2(-46, -74)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 11)
	root.add_child(label)
	return root


func _build_center_marks() -> void:
	var marks := Node2D.new()
	marks.z_index = 2
	add_child(marks)
	for cell in [Vector2i(0, 0), Vector2i(5, 5), Vector2i(-5, -5), Vector2i(10, 0), Vector2i(0, 10)]:
		var p := _screen_g(cell.x, cell.y)
		var ring := ColorRect.new()
		ring.color = Color(1, 1, 1, 1)
		ring.position = p - Vector2(3, 3)
		ring.size = Vector2(6, 6)
		marks.add_child(ring)
		var lbl := Label.new()
		lbl.text = "tile(%d,%d)" % [cell.x, cell.y]
		lbl.position = p + Vector2(8, -26)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_font_size_override("font_size", 11)
		marks.add_child(lbl)


func _build_projection_actors() -> void:
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	# 同一 world 坐标同时放 S（红）与 G（蓝）两套角色，看谁踩在白点上。
	for w in [Vector2(0, 0), Vector2(4, 4), Vector2(-4, -4), Vector2(8, -4), Vector2(-8, 4)]:
		var ci := int(w.x)
		var ri := int(w.y)
		actors.add_child(_make_actor(Color(1.0, 0.28, 0.28), "S(%d,%d)" % [ci, ri], _screen_s(w)))
		actors.add_child(_make_actor(Color(0.35, 0.62, 1.0), "G(%d,%d)" % [ci, ri], _screen_g(ci, ri)))


func _build_ysort_probe() -> void:
	var ys := Node2D.new()
	ys.y_sort_enabled = true
	ys.position = Vector2(880, -220)
	add_child(ys)
	# 两个角色屏幕 x 相同、y 相差 16px（身体高 50px 必重叠）；近处 world(2.5,2.5) 应遮挡远处 (2,2)。
	ys.add_child(_make_actor(Color(1.0, 0.2, 0.2), "FAR (2,2) z=4", _screen_s(Vector2(2, 2))))
	ys.add_child(_make_actor(Color(0.2, 0.85, 1.0), "NEAR (2.5,2.5) z=5", _screen_s(Vector2(2.5, 2.5))))

	var hint := Label.new()
	hint.text = "Y-SORT: cyan(near) MUST cover red(far)"
	hint.position = Vector2(-120, -110)
	hint.add_theme_color_override("font_color", Color.WHITE)
	hint.add_theme_font_size_override("font_size", 13)
	ys.add_child(hint)


func _setup_camera() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2(360, 0)
	cam.zoom = Vector2(0.62, 0.62)
	add_child(cam)
	cam.make_current()


# ---------- 数值自检（配合截图） ----------

func _run_numeric_checks() -> void:
	print("[P1] === world↔screen↔tile 数值自检 ===")
	for cr in [Vector2i(0, 0), Vector2i(4, 4), Vector2i(-4, -4), Vector2i(8, -4)]:
		var s := _screen_s(Vector2(cr.x, cr.y))          # 公式 S：world=(col,row)
		var g := _layer.map_to_local(cr)                 # 公式 G：tile 中心
		var back := _layer.local_to_map(s)               # S 点反解回 tile 索引
		var s_lands_on_center := _layer.map_to_local(back).is_equal_approx(s)
		print("[P1] tile(%d,%d) G_center=%s | S(world=tile)=%s -> local_to_map=%s -> 该tile中心=%s 命中=%s" % [
			cr.x, cr.y, str(g), str(s), str(back), str(_layer.map_to_local(back)), str(s_lands_on_center)])
	print("[P1] === y-sort 顺序（Node2D 子节点按 position.y 升序绘制）===")
	print("[P1] FAR y=%.1f  NEAR y=%.1f  → NEAR 后绘制=在上层" % [
		_screen_s(Vector2(2, 2)).y, _screen_s(Vector2(2.5, 2.5)).y])


func _capture() -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := "user://p1_calibration.png"
	var err := img.save_png(path)
	print("[P1] screenshot=%s err=%d size=%s" % [
		ProjectSettings.globalize_path(path), err, str(img.get_size())])
	print("[P1] === done ===")
	get_tree().quit()
