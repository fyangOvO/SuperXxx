extends Node
## 離屏截圖驗收：視窗移出螢幕，逐畫面截圖到 design/ui-export/ 後立即 quit。
## 不開調試埠、不留視窗在桌面。

const OUT_DIR := "res://design/ui-export"

var _cover: Node2D


func _ready() -> void:
	call_deferred("run")


func _grab(name: String) -> void:
	for _i in 6:
		await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUT_DIR + "/" + name)
	img.save_png(path)
	print("[UICAP] ", name, " ", img.get_width(), "x", img.get_height())


func run() -> void:
	# 保底計時：即使某段卡住也會自動退出，不留視窗
	get_tree().create_timer(60.0).timeout.connect(func() -> void:
		print("[UICAP] TIMEOUT QUIT")
		get_tree().quit(1)
	)
	await get_tree().process_frame
	var packed := load("res://scenes/cover.tscn") as PackedScene
	_cover = packed.instantiate()
	get_tree().root.add_child(_cover)
	await _grab("shot_cover.png")

	# 序幕對話
	print("[UICAP] step dialogue")
	var dlg: StoryDialogue = null
	for child in _cover.get_children():
		if child is StoryDialogue:
			dlg = child
	if dlg != null:
		if not dlg.is_showing():
			dlg.play("prologue")
		print("[UICAP] dialogue playing")
		await get_tree().create_timer(1.2).timeout
		print("[UICAP] dialogue timer done")
		await _grab("shot_dialogue.png")
		dlg.close()

	# 水晶樹子面板
	var info: CoverInfoPanel = null
	for child in _cover.get_children():
		if child is CoverInfoPanel:
			info = child
	if info != null:
		info.show_page("tree")
		await _grab("shot_info_tree.png")
		info.close()

	_cover.queue_free()
	await get_tree().process_frame

	# 主場景 HUD + 章節開場
	var main_packed := load("res://scenes/main.tscn") as PackedScene
	var main := main_packed.instantiate()
	get_tree().root.add_child(main)
	await _grab("shot_main_hud.png")

	main.cinematic.play_chapter_intro("第一幕 · 巡獵", "現代森林 · 守護水晶", main.cam_rig)
	await get_tree().create_timer(1.10).timeout
	print("[UICAP] chapter busy=", main.cinematic.is_busy(), " trans_busy=", UiTrans.is_busy())
	await _grab("shot_chapter_intro.png")
	await get_tree().create_timer(1.90).timeout

	main.cinematic.play_boss_intro("巨角鹿王", "水晶防線告急 · 擊倒首領", main.cam_rig)
	await get_tree().create_timer(0.65).timeout
	await _grab("shot_boss_intro.png")
	await get_tree().create_timer(1.40).timeout

	main.cinematic.play_victory("現代森林戰役 · 全數通關",
		["現代森林　·　第 12 / 12 波", "水晶殘存 1000 / 1000　·　未破水晶", "水晶精華 +6　·　現有 18"],
		["冰晶徽記\n全數通關", "精華 +6\n局外成長", "新章節\n待解鎖"])
	await _grab("shot_victory.png")

	print("[UICAP] === DONE ===")
	get_tree().quit(0)
