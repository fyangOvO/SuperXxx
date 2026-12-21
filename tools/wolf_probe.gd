extends Node
## 森林狼接入探针：主場景實戰環境下驗證
## 1) 屬性（真透明精靈表 / hframes=8 / pixel_size / offset / 原色不染色）
## 2) 行為：走動時切 wolf_walk、被暈時切回 wolf_idle、逐幀推進
## 3) 其他敵人（boar）仍走佔位圖不受影響
## 4) 開波後截實機畫面

func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var hero = main.get("hero")
	var base_pos: Vector3 = Vector3.ZERO
	if hero != null:
		base_pos = hero.global_position

	var wolf := Enemy.new()
	main.add_child(wolf)
	wolf.global_position = base_pos + Vector3(2.4, 0, 1.0)
	wolf.setup(Enemy.WOLF, 1.0)
	# 探針用：加血避免在鏡頭/動畫檢查期間被箭塔打死
	wolf.max_hp = 99999.0
	wolf.hp = 99999.0
	await get_tree().process_frame
	var sp: Sprite3D = wolf.get("_sprite")
	print("[WOLF] tex=", sp.texture.resource_path, " hframes=", sp.hframes, " vframes=", sp.vframes,
		" pixel_size=", sp.pixel_size, " offset=", sp.offset, " modulate=", sp.modulate,
		" alpha_cut=", sp.alpha_cut, " billboard=", sp.billboard, " filter=", sp.texture_filter)

	# 暈眩 → 速度歸零 → 切回 idle 並逐幀（開波前測，避免被箭塔打死）
	wolf.apply_element("雷")
	await get_tree().create_timer(0.12).timeout
	var idle_tex: String = sp.texture.resource_path
	var g_a := sp.frame
	await get_tree().create_timer(0.3).timeout
	var g_b := sp.frame
	print("[WOLF] stunned/idle: tex=", idle_tex, " frames ", g_a, "->", g_b,
		" switched_to_idle=", idle_tex.ends_with("wolf_idle.png"), " frame_advanced=", g_a != g_b)
	await get_tree().create_timer(0.2).timeout

	# 暈眩結束後恢復走動 → 應切回 wolf_walk（開波前測）
	await get_tree().create_timer(0.35).timeout
	var walk_tex: String = sp.texture.resource_path
	var f_a := sp.frame
	await get_tree().create_timer(0.25).timeout
	var f_b := sp.frame
	print("[WOLF] moving: tex=", walk_tex, " frames ", f_a, "->", f_b,
		" switched_to_walk=", walk_tex.ends_with("wolf_walk.png"), " frame_advanced=", f_a != f_b)

	# 進波：真實鏡頭跟隨英雄（立刻截圖，避免狼被箭塔打死）
	main.call("_start_next_wave")
	await get_tree().create_timer(0.75).timeout
	var img := get_viewport().get_texture().get_image()
	var out_path := ProjectSettings.globalize_path("res://design/reference/pixellab_test/wolf_v3/inengine_check.png")
	img.save_png(out_path)
	print("[PROBE] screenshot -> ", out_path)

	# 非狼敵人不受影響
	var boar := Enemy.new()
	main.add_child(boar)
	boar.global_position = base_pos + Vector3(-3.0, 0, 1.4)
	boar.setup(Enemy.BOAR, 1.0)
	await get_tree().process_frame
	var bs: Sprite3D = boar.get("_sprite")
	print("[BOAR] tex=", bs.texture.resource_path, " hframes=", bs.hframes, " pixel_size=", bs.pixel_size,
		" modulate=", bs.modulate)
	get_tree().quit()
