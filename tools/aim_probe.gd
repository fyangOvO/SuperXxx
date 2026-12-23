extends Node
## 滑鼠瞄準／劍氣方向回環探針：驗證 Iso.mouse_to_world 正確計入 CameraRig 父節點位移、
## 震屏 offset 與 zoom，並驗證英雄 _wave() 生成的劍氣速度方向與瞄準方向一致。

const MAIN_SCENE := "res://scenes/main.tscn"
const ZOOMS := [1.15, 1.65]
const CAM_OFFSETS := [Vector2.ZERO, Vector2(3200.0, -1800.0), Vector2(-2400.0, 2100.0)]
const MOUSE_DELTAS := [Vector2.ZERO, Vector2(300.0, 0.0), Vector2(-400.0, 180.0), Vector2(250.0, -220.0)]

var _pass := 0
var _fail := 0


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		print("[AIM][FAIL] %s %s" % [label, detail])


func _ready() -> void:
	await run()


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func run() -> void:
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		print("[AIM][FAIL] main scene load")
		get_tree().quit(1)
		return
	var main := packed.instantiate()
	get_tree().root.add_child.call_deferred(main)
	await _frames(20)

	var hero: Node = main.get("hero")
	var rig: Node = main.get("cam_rig")
	var cam: Camera2D = rig.get("camera") as Camera2D
	if hero == null or cam == null:
		print("[AIM][FAIL] hero/camera missing")
		get_tree().quit(1)
		return

	## 1. 開局即英雄居中放大
	_check("開局 follow 模式", not bool(rig.get("is_overview")))
	_check("開局 follow_zoom=1.65", absf(cam.zoom.x - 1.65) < 0.01, "zoom=%.3f" % cam.zoom.x)
	_check("英雄正中", cam.get_screen_center_position().distance_to(hero.global_position) < 2.0,
		"cam=%s hero=%s" % [str(cam.get_screen_center_position()), str(hero.global_position)])

	var center := cam.get_viewport_rect().size * 0.5
	var parent: Node = hero.get_parent()
	var old_offset := cam.offset
	cam.offset = Vector2.ZERO

	## 2. 不同相機位置 / 縮放 / 滑鼠點下的反投影與劍氣方向
	for zoom in ZOOMS:
		for cam_off in CAM_OFFSETS:
			for delta in MOUSE_DELTAS:
				rig.set("global_position", cam_off)
				cam.zoom = Vector2(zoom, zoom)
				var mouse: Vector2 = center + (delta as Vector2)
				var expected_screen: Vector2 = (cam_off as Vector2) + (delta as Vector2) / float(zoom)
				var w: Vector2 = Iso.mouse_to_world(cam, mouse)
				var got_screen := Iso.to_screen(w)
				## ForestTerrain 高度修正可能收斂出數像素差；舊公式在 cam_off!=0 時會差數千像素
				_check("反投影 z=%.2f cam=%s m=%s" % [zoom, str(cam_off), str(delta)],
					got_screen.distance_to(expected_screen) < 8.0,
					"expected=%s got=%s old=%s" % [
						str(expected_screen), str(got_screen),
						str(Iso.to_screen(Iso.to_world(Vector2.ZERO + delta / zoom)))])

				var aim_dir: Vector2 = (w - (hero.get("world_pos") as Vector2)).normalized()
				hero.set("_aim", aim_dir)
				hero.set("_wave_cd", 0.0)
				var before := parent.get_child_count()
				hero.call("_wave")
				var shot: Node = null
				for _i in range(parent.get_child_count() - 1, before - 1, -1):
					var c := parent.get_child(_i)
					if c is Projectile:
						shot = c
						break
				if shot == null:
					_check("劍氣生成 z=%.2f" % zoom, false, "no projectile")
					continue
				var vel: Vector2 = shot.get("velocity")
				var angle_err := rad_to_deg(vel.normalized().angle_to(aim_dir))
				_check("劍氣方向 z=%.2f cam=%s" % [zoom, str(cam_off)], angle_err < 0.5,
					"err=%.3fdeg vel=%s aim=%s" % [angle_err, str(vel.normalized()), str(aim_dir)])
				var anim: AnimatedSprite2D = shot.get("_anim") as AnimatedSprite2D
				if anim != null:
					var vis_err := rad_to_deg(absf(anim.rotation - Iso.to_screen(vel).angle()))
					_check("劍氣貼圖朝向 z=%.2f" % zoom, vis_err < 0.5, "err=%.3fdeg" % vis_err)
				shot.queue_free()

	## 3. 震屏 offset 也計入
	cam.offset = Vector2(14.0, -9.0)
	rig.set("global_position", Vector2(1200.0, 700.0))
	cam.zoom = Vector2(1.65, 1.65)
	var m_shake := center + Vector2(180.0, -120.0)
	var w_shake := Iso.mouse_to_world(cam, m_shake)
	var exp_shake := Vector2(1200.0, 700.0) + cam.offset + Vector2(180.0, -120.0) / 1.65
	_check("震屏 offset 計入", Iso.to_screen(w_shake).distance_to(exp_shake) < 8.0,
		"expected=%s got=%s" % [str(exp_shake), str(Iso.to_screen(w_shake))])
	cam.offset = old_offset

	print("[AIM] PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)
