extends Node3D
## 英雄 8 向整圖接入探針：乾淨地面 + 固定相機，擺 8 個 Hero 各朝一向（上排 S/SE/E/NE，下排 N/NW/W/SW），
## 全部走真實 _refresh_parts / _animate 路徑，檢查貼圖、幀數、腳底基線與朝向切換。

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const VECTORS := {
	"S": Vector3(0, 0, 1), "SE": Vector3(1, 0, 1), "E": Vector3(1, 0, 0), "NE": Vector3(1, 0, -1),
	"N": Vector3(0, 0, -1), "NW": Vector3(-1, 0, -1), "W": Vector3(-1, 0, 0), "SW": Vector3(-1, 0, 1),
}


func _ready() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(22, 14)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.44, 0.28)
	ground.material_override = mat
	add_child(ground)

	# 2.196 參照柱（英雄目標視覺身高）
	var ref := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.05
	cyl.bottom_radius = 0.05
	cyl.height = 2.196
	ref.mesh = cyl
	ref.position = Vector3(-4.6, 1.098, -1.2)
	var ref_mat := StandardMaterial3D.new()
	ref_mat.albedo_color = Color(0.9, 0.85, 0.3)
	ref.material_override = ref_mat
	add_child(ref)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)

	var cam := Camera3D.new()
	cam.fov = 42.0
	cam.position = Vector3(0, 4.4, 11.2)
	add_child(cam)
	cam.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true

	var heroes: Array = []
	for i in DIRS.size():
		var hero := Hero.new()
		add_child(hero)
		var col := i % 4
		var row := i / 4
		hero.global_position = Vector3((col - 1.5) * 2.4, 0, -1.5 + row * 3.0)
		hero.set_physics_process(false)
		hero.set("_facing", DIRS[i])
		hero.call("_refresh_parts")
		hero.set("_was_moving", true)
		hero.set("_walk_anim", 0.0)
		for k in 3:
			hero.call("_animate", 0.08)
		heroes.append(hero)

	await get_tree().process_frame
	await get_tree().process_frame

	for i in DIRS.size():
		var hero: Hero = heroes[i]
		var rig: HeroRig = hero.get("_rig")
		var sp := rig.part("body")
		if sp == null:
			print("[HERO] %s body sprite MISSING" % DIRS[i])
			continue
		print("[HERO] %s tex=%s hframes=%d frame=%d visible=%s flip=%s px=%.6f offset=(%.1f,%.1f)" % [
			DIRS[i], sp.texture.resource_path, sp.hframes, sp.frame, str(sp.visible),
			str(sp.flip_h), sp.pixel_size, sp.offset.x, sp.offset.y])

	var probe: Hero = heroes[0]
	var feet := cam.unproject_position(probe.global_position)
	print("[HERO] S ground anchor screen=(%.1f, %.1f)" % [feet.x, feet.y])

	# 8 扇區 facing 判定檢查（用真實 _apply_facing）
	var sect: Hero = heroes[0]
	sect.set("_facing", "")
	var ok := true
	for d in DIRS:
		sect.call("_apply_facing", (VECTORS[d] as Vector3).normalized())
		var got: String = sect.get("_facing")
		print("[FACING] vec=%s -> %s" % [str(VECTORS[d]), got])
		if got != d:
			ok = false
	print("[FACING] all_ok=", ok)

	# idle / walk 切換：動 → 停 → 動
	var walker: Hero = heroes[2]
	walker.set("velocity", Vector3.ZERO)
	walker.set("_was_moving", true)
	walker.call("_animate", 0.08)
	var idle_frame: int = (walker.get("_rig") as HeroRig).part("body").frame
	walker.set("velocity", Vector3(4, 0, 0))
	walker.call("_animate", 0.08)
	var walk_frame: int = (walker.get("_rig") as HeroRig).part("body").frame
	walker.call("_animate", 0.08)
	var walk_frame2: int = (walker.get("_rig") as HeroRig).part("body").frame
	print("[ANIM] stop->frame=%d  move->frame=%d  next->frame=%d" % [idle_frame, walk_frame, walk_frame2])

	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var out_path := ProjectSettings.globalize_path("res://design/reference/hero_8dir_walk/ingecheck_8dir.png")
	img.save_png(out_path)
	print("[PROBE] screenshot -> ", out_path)

	# offset 方向驗證：只留 S 英雄，分別用 offset=0 與計算值截圖，之後用像素比對上下位移方向
	for i in range(1, heroes.size()):
		(heroes[i] as Node3D).visible = false
	var sp0: Sprite3D = (heroes[0].get("_rig") as HeroRig).part("body")
	sp0.offset = Vector2.ZERO
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(
		ProjectSettings.globalize_path("res://design/reference/hero_8dir_walk/_offset0.png"))
	sp0.offset = Vector2(0.0, 13.2)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(
		ProjectSettings.globalize_path("res://design/reference/hero_8dir_walk/_offset_calc.png"))
	print("[OFFSET] captured offset0 / offset_calc")
	get_tree().quit()
