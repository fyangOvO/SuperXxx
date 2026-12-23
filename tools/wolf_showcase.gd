extends Node2D
## 森林狼 2D 接入展示探針：乾淨等角畫布 + _fixed 相機，擺一隻 idle（左）一隻 walk（右），
## 用 Enemy 真實類別 + 真實 _animate_wolf 路徑檢查腳底基線、169px 比例與幀切換。

var _pass := 0
var _fail := 0


func check(ok: bool, label: String) -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		print("[FAIL] ", label)


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#1a222c")
	bg.size = Vector2(1200, 700)
	bg.position = Vector2(-600, -350)
	add_child(bg)

	var cam := Camera2D.new()
	cam.zoom = Vector2(1.5, 1.5)
	add_child(cam)
	cam.make_current()

	# 身高 169px 的參照柱（狼目標顯示高度 = 768 * WOLF_SCALE）
	var ref := Line2D.new()
	ref.points = PackedVector2Array([Vector2(0, 0), Vector2(0, -169)])
	ref.width = 2.0
	ref.default_color = Color(0.9, 0.85, 0.3)
	add_child(ref)

	var baseline := Line2D.new()
	baseline.points = PackedVector2Array([Vector2(-260, 0), Vector2(260, 0)])
	baseline.width = 1.0
	baseline.default_color = Color(0.28, 0.38, 0.44)
	add_child(baseline)

	var idle_wolf := Enemy.new()
	add_child(idle_wolf)
	idle_wolf.remove_from_group("enemies")
	idle_wolf.set_world_pos(Vector2(-1.9, 1.9))
	idle_wolf.setup(Enemy.WOLF, 1.0)
	idle_wolf.set_physics_process(false)

	var walk_wolf := Enemy.new()
	add_child(walk_wolf)
	walk_wolf.remove_from_group("enemies")
	walk_wolf.set_world_pos(Vector2(1.9, -1.9))
	walk_wolf.setup(Enemy.WOLF, 1.0)
	walk_wolf.set_physics_process(false)
	walk_wolf._velocity = Vector2(4.0, 0.0)

	var sp: Sprite2D = walk_wolf.get("_sprite") as Sprite2D
	var isp: Sprite2D = idle_wolf.get("_sprite") as Sprite2D
	check(sp != null and isp != null, "both sprites are Sprite2D")
	check(absf(sp.scale.x - Enemy.WOLF_SCALE) < 0.0001, "WOLF_SCALE=0.22")
	check(absf(sp.offset.y - Enemy.WOLF_OFFSET_Y) < 0.001, "WOLF_OFFSET_Y=-55 baseline offset")
	check(sp.texture != null and sp.texture.resource_path.ends_with("wolf_idle.png"), "initial idle texture")
	check(sp.hframes == 8 and sp.vframes == 1, "hframes=8 vframes=1")
	print("[SHOW] walk sprite tex=", sp.texture.resource_path, " hframes=", sp.hframes,
		" scale=", sp.scale, " offset=", sp.offset)

	# 手動推進 _animate_wolf：idle 靜止、walk 有速度
	for _i in 20:
		idle_wolf.call("_animate_wolf", 0.05)
		walk_wolf.call("_animate_wolf", 0.05)
	check(sp.texture.resource_path.ends_with("wolf_walk.png"), "walk -> wolf_walk.png")
	check(isp.texture.resource_path.ends_with("wolf_idle.png"), "idle -> wolf_idle.png")
	check(sp.frame != isp.frame, "walk frame %d differs from idle frame %d" % [sp.frame, isp.frame])
	print("[SHOW] walk_frame=", sp.frame, " idle_frame=", isp.frame)
	print("RESULT PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(0 if _fail == 0 else 1)
