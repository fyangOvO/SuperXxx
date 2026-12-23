extends Node
## 離屏截圖驗收：把視窗移出螢幕，渲染穩定後在遊戲內截圖，完成立即 quit。
## 不走 CDP / 不開調試埠 / 不留 GUI 在桌面。由 --position -3000,-3000 啟動。

const MAIN_SCENE := "res://scenes/main.tscn"
const OUT_DIR := "C:/Users/11265/AppData/Local/Temp"


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		print("[SHOT] FAIL 場景載入失敗")
		get_tree().quit(1)
		return
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	# 等渲染穩定（含材質、字型、CanvasLayer 排版）
	for _i in 12:
		await get_tree().process_frame
	## 收起開局配置面板（只改截圖用實例，不動原始碼）
	main.set("first_wave_started", true)
	var loadout = main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	await get_tree().process_frame

	var ok1 := _grab("%s/accept_prep.png" % OUT_DIR)
	print("[SHOT] prep=%s" % str(ok1))

	# 開波後再截一張：驗證戰鬥畫面與 HUD 更新
	if main.has_method("_start_next_wave"):
		main.call("_start_next_wave")
	for _i in 90:
		await get_tree().process_frame
	var ok2 := _grab("%s/accept_wave.png" % OUT_DIR)
	print("[SHOT] wave=%s" % str(ok2))

	var enemy_count := get_tree().get_nodes_in_group("enemies").size()
	print("[SHOT] enemies_on_screen=%d" % enemy_count)
	print("[SHOT] === DONE prep=%s wave=%s enemies=%d ===" % [str(ok1), str(ok2), enemy_count])
	get_tree().quit(0 if ok1 and ok2 else 1)


func _grab(path: String) -> bool:
	var tex := get_viewport().get_texture()
	if tex == null:
		return false
	var img := tex.get_image()
	if img == null or img.is_empty():
		return false
	var err := img.save_png(path)
	if err != OK:
		print("[SHOT] save_png error=%d path=%s" % [err, path])
		return false
	print("[SHOT] saved %s size=%dx%d" % [path, img.get_width(), img.get_height()])
	return true
