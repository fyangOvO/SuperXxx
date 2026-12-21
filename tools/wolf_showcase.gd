extends Node3D
## 森林狼接入展示探针：乾淨地面 + 固定相機，擺一隻 idle（左）一隻 walk（右），
## 用 Enemy 真實類別 + 真實 _animate_wolf 路徑，截圖檢查腳底落在地面、比例與幀切換。

func _ready() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(16, 10)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.44, 0.28)
	ground.material_override = mat
	add_child(ground)

	# 身高 1.0 的參照柱（狼身目標高度）
	var ref := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.08
	cyl.bottom_radius = 0.08
	cyl.height = 1.0
	ref.mesh = cyl
	ref.position = Vector3(0, 0.5, -1.4)
	var ref_mat := StandardMaterial3D.new()
	ref_mat.albedo_color = Color(0.9, 0.85, 0.3)
	ref.material_override = ref_mat
	add_child(ref)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)

	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.position = Vector3(0, 2.2, 6.4)
	add_child(cam)
	cam.look_at(Vector3(0, 0.5, 0), Vector3.UP)
	cam.current = true

	var idle_wolf := Enemy.new()
	add_child(idle_wolf)
	idle_wolf.global_position = Vector3(-1.9, 0, 0)
	idle_wolf.setup(Enemy.WOLF, 1.0)
	idle_wolf.set_physics_process(false)

	var walk_wolf := Enemy.new()
	add_child(walk_wolf)
	walk_wolf.global_position = Vector3(1.9, 0, 0)
	walk_wolf.setup(Enemy.WOLF, 1.0)
	walk_wolf.set_physics_process(false)
	walk_wolf.velocity = Vector3(4.0, 0, 0)

	var sp: Sprite3D = walk_wolf.get("_sprite")
	print("[SHOW] walk sprite tex=", sp.texture.resource_path, " hframes=", sp.hframes, " pixel_size=", sp.pixel_size, " offset=", sp.offset)

	# 手動推進 _animate_wolf：idle 靜止、walk 有速度
	for i in 20:
		await get_tree().process_frame
		idle_wolf.call("_animate_wolf", 0.05)
		walk_wolf.call("_animate_wolf", 0.05)

	var img := get_viewport().get_texture().get_image()
	var out_path := ProjectSettings.globalize_path("res://design/reference/pixellab_test/wolf_v3/inengine_showcase.png")
	img.save_png(out_path)
	print("[SHOW] screenshot -> ", out_path, " walk_frame=", sp.frame, " idle_frame=", (idle_wolf.get("_sprite") as Sprite3D).frame)
	get_tree().quit()
