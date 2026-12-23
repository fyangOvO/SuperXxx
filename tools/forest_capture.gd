extends Node
## 森林垂直樣板截圖（合規做法）：
## 真實視窗以離屏座標啟動且「絕不調整大小、不置中、不搶焦點」；
## 所有畫面改在 SubViewport 內渲染（各解析度獨立 stage），擷取後立即結束行程。
## 用法：godot --path . --position -20000,-20000 --show-window res://tools/forest_capture.tscn

const OUT_DIR := "res://design/forest/shots/"
const OFFSCREEN := Vector2i(-20000, -20000)


func _enter_tree() -> void:
	## 保險：若視窗管理器忽略啟動座標，立刻移出所有螢幕外
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_position(OFFSCREEN)


func _ready() -> void:
	call_deferred("run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _settle(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _make_stage(sz: Vector2i) -> Dictionary:
	var vp := SubViewport.new()
	vp.name = "Stage_%dx%d" % [sz.x, sz.y]
	vp.size = sz
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.gui_disable_input = true
	add_child(vp)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	vp.add_child(main)
	await _frames(8)
	main.set("first_wave_started", true)  ## 收起開局配置面板（截圖用）
	return {"vp": vp, "main": main}


func _grab(vp: SubViewport, name: String) -> void:
	for _i in 4:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if img == null:
		print("[FORESTCAP] FAILED ", name)
		return
	var path := ProjectSettings.globalize_path(OUT_DIR + name)
	var err := img.save_png(path)
	print("[FORESTCAP] %s err=%d %dx%d" % [name, err, img.get_width(), img.get_height()])


func run() -> void:
	get_tree().create_timer(75.0).timeout.connect(func() -> void:
		print("[FORESTCAP] TIMEOUT")
		get_tree().quit(1)
	)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	await get_tree().process_frame
	print("[FORESTCAP] window pos=%s (offscreen expected)" % str(DisplayServer.window_get_position()))

	# --- Stage A: 1600x900 主要畫面 -------------------------------------
	var a := await _make_stage(Vector2i(1600, 900))
	var vp: SubViewport = a["vp"]
	var main: Node = a["main"]
	var bf: ForestBattlefield = main.get("battlefield")
	var cam: CameraRig = main.get("cam_rig")
	var hero: Hero = main.get("hero")
	var hud: Hud = main.get("hud")
	var map: ForestMap = main.get("forest_map")
	print("[FORESTCAP] map seed=%d" % map.seed_value)

	cam.set_overview(true, true)
	await _settle(0.5)
	bf.force_cull_now()
	await _grab(vp, "01_overview_1600x900.png")

	# 戰鬥跟隨：溪谷橋梁
	hero.set_world_pos(Vector2(42, 2))
	cam.set_overview(false, true)
	await _settle(0.9)
	bf.force_cull_now()
	await _grab(vp, "02_follow_bridge_valley.png")

	# 高低地形：西南石階台地（高度 2）
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var plateau := map.find_free_near(Vector2(-36, 32), 2.5, rng)
	hero.set_world_pos(plateau)
	cam.set_overview(false, true)
	await _settle(0.9)
	bf.force_cull_now()
	await _grab(vp, "03_plateau_high_ground.png")

	# 坡道入口（台地石階坡）
	var ramp_pt := map.find_free_near(Vector2(-24, 43.5), 2.0, rng)
	hero.set_world_pos(ramp_pt)
	cam.set_overview(false, true)
	await _settle(0.6)
	bf.force_cull_now()
	await _grab(vp, "04_ramp_slope.png")

	# 建築破壞前 / 受損 / 殘骸
	var shed: ForestBuilding = bf.building_by_id.get("shed_east_road")
	if shed != null:
		var near := map.find_free_near(shed.world_pos + Vector2(-2.5, 1.5), 1.5, rng)
		hero.set_world_pos(near)
		cam.set_overview(false, true)
		await _settle(0.8)
		bf.force_cull_now()
		await _grab(vp, "05_shed_before.png")
		bf.hit_buildings(shed.world_pos, 1.5, shed.max_hp * 0.6)
		await _settle(0.25)
		await _grab(vp, "06_shed_damaged.png")
		bf.hit_buildings(shed.world_pos, 1.5, shed.max_hp)
		await _settle(0.18)
		await _grab(vp, "07_shed_destroyed.png")

	# 立繪 A 方向：半身對話立繪與全身章節圖
	hud.hide_alert()
	hud.set_hint("第 1 局開局　·　空白鍵開波　·　Q/E 技能　·　I 背包　·　K 水晶星盤　·　H 英雄星盤　·　F1 操作說明　·　共 4 局 48 波")
	cam.set_overview(true, true)
	hero.set_world_pos(map.start_pos)
	await _settle(0.3)
	var story: StoryDialogue = main.get("story")
	if story != null:
		story.play("prologue")
		await _settle(1.4)
		await _grab(vp, "13_dialogue_portrait_A.png")
		story.close()
		await _frames(3)
	var cinematic: UiCinematic = main.get("cinematic")
	if cinematic != null:
		cam.set_overview(false, true)
		cinematic.play_chapter_intro("第一幕 · 巡獵", "水晶防線 · 森林樣板", cam)
		await _settle(1.15)
		await _grab(vp, "14_chapter_fullbody_A.png")
		await _settle(2.2)

	vp.queue_free()
	await _frames(4)

	# --- Stage B/C/D/E: 各解析度與比例（各自獨立畫面，不調整真實視窗） --
	var layouts := [
		[Vector2i(1280, 720), "08_overview_1280x720.png", true],
		[Vector2i(1920, 1080), "09_overview_1920x1080.png", false],
		[Vector2i(1024, 768), "10_overview_1024x768_4x3.png", false],
		[Vector2i(1720, 720), "12_overview_1720x720_ultrawide.png", false],
	]
	for entry in layouts:
		var b := await _make_stage(entry[0])
		var bvp: SubViewport = b["vp"]
		var bmain: Node = b["main"]
		var bbf: ForestBattlefield = bmain.get("battlefield")
		var bcam: CameraRig = bmain.get("cam_rig")
		bcam.set_overview(true, true)
		await _settle(0.45)
		bbf.force_cull_now()
		await _grab(bvp, String(entry[1]))
		if bool(entry[2]):
			# 720p 展開操作說明
			var bhud: Hud = bmain.get("hud")
			bhud.toggle_controls()
			await _frames(3)
			await _grab(bvp, "11_controls_1280x720.png")
			bhud.toggle_controls()
		bvp.queue_free()
		await _frames(4)
	print("[FORESTCAP] done")
	get_tree().quit(0)
