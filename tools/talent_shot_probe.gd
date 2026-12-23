extends Node
## 水晶星盤截圖探針：暫存/還原真實存檔，注入演示進度後開啟面板截圖。
## 用法：<Godot> --path <project> res://tools/talent_shot_probe.tscn --position -3200,-3200 --resolution 1600x900 -- --tag=after
## 輸出目錄：design/ui-export/talent/

const SAVE_PATH := "user://meta.cfg"
const BACKUP_PATH := "user://talent_shot_backup.cfg"
const OUT_DIR := "res://design/ui-export/talent"

var tag := "after"
var panel: TalentPanel
var had_save := false


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			tag = a.substr(6)
		elif a == "--borderless":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	had_save = FileAccess.file_exists(SAVE_PATH)
	if had_save:
		var src := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var dst := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
		dst.store_string(src.get_as_text())
		dst.close()
		src.close()
	call_deferred("run")


func _seed() -> void:
	Meta.talent_ranks = {"crystal": {
		"root": 1, "core_hp_1": 1, "core_hp_2": 1, "core_shield_1": 1, "core_regen_1": 1,
		"tower_dmg_1": 1, "tower_rate_1": 1, "tower_slot_1": 1, "barrack_hp_1": 1,
		"econ_essence_1": 1, "aura_might_1": 1,
		"incr_core_hp": 3, "incr_core_shield": 2, "incr_tower_dmg": 2,
		"incr_barrack_hp": 1, "incr_econ_essence": 1,
	}, "hero": {
		"hero_root": 1,
		"stat_str_1": 1, "stat_str_2": 1, "stat_str_3": 1,
		"stat_agi_1": 1, "stat_vit_1": 1,
		"act_charge_1": 1, "act_charge_2": 1, "act_charge_3": 1, "act_warcry_1": 1,
		"pass_crit_1": 1, "pass_crit_2": 1, "pass_iron_1": 1, "pass_iron_2": 1,
		"mast_chain": 1, "mast_execute": 1,
	}}
	Meta.essence = 24
	Meta.hero_points = 12
	Meta.unlocked = {"root": true}
	for id in Meta.talent_ranks["crystal"]:
		Meta.unlocked[id] = true


func _wait_frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _grab(name: String) -> void:
	await get_tree().process_frame
	RenderingServer.force_draw(true)
	var img := get_viewport().get_texture().get_image()
	var path := "%s/%s_%s.png" % [OUT_DIR, tag, name]
	img.save_png(path)
	print("[TALENT-SHOT] %s %dx%d" % [path, img.get_width(), img.get_height()])


## 自動檢測：全圖節點重疊、標籤遮擋節點/彼此、越界。
func _diag(mode: String) -> void:
	if panel == null:
		return
	var chart: TalentChart = panel.call("debug_chart")
	var rects: Array = panel.call("debug_visible_rects")
	var labels: Array = panel.call("debug_label_rects")
	var bounds := Rect2(Vector2.ZERO, chart.size)
	var overlaps := 0
	var worst := 0.0
	var worst_pair := ""
	var oob := 0
	for i in rects.size():
		var a: Rect2 = rects[i]["rect"]
		if not bounds.encloses(a):
			oob += 1
		for j in range(i + 1, rects.size()):
			var b: Rect2 = rects[j]["rect"]
			var inter := a.intersection(b)
			if inter.has_area():
				var area := inter.get_area()
				if area > 6.0:
					overlaps += 1
				if area > worst:
					worst = area
					worst_pair = "%s/%s" % [String(rects[i]["id"]), String(rects[j]["id"])]
	var label_node := 0
	var label_label := 0
	var label_oob := 0
	var label_over := 0
	for i in labels.size():
		var lr: Rect2 = labels[i]
		if lr.position.x < -0.5 or lr.position.y < -0.5 or lr.end.x > bounds.size.x + 0.5 or lr.end.y > bounds.size.y + 0.5:
			label_oob += 1
		for r in rects:
			var nr: Rect2 = r["rect"]
			var inter2 := lr.intersection(nr)
			if inter2.has_area() and inter2.get_area() > 2.0:
				label_node += 1
				break
		for j in range(i + 1, labels.size()):
			var inter3 := lr.intersection(labels[j])
			if inter3.has_area() and inter3.get_area() > 2.0:
				label_label += 1
				label_over += 1
	print("[TALENT-DIAG] mode=%s nodes=%d labels=%d node_overlaps=%d worst=%.1f(%s) node_oob=%d label_on_node=%d label_label_hits=%d label_oob=%d view=%.0fx%.0f zoom=%.2f" % [
		mode, rects.size(), labels.size(), overlaps, worst, worst_pair, oob, label_node, label_label, label_oob, bounds.size.x, bounds.size.y, chart.cam_zoom])


func run() -> void:
	await get_tree().process_frame
	_seed()
	panel = TalentPanel.new()
	add_child(panel)
	panel.open("crystal")
	await _wait_frames(10)
	_diag("full")
	await _grab("01_full")

	# 聚焦放大：核心 + 晶核區
	panel.call("debug_focus_node", "incr_core_hp", 1.0, true)
	await _wait_frames(8)
	_diag("zoom")
	await _grab("02_zoom")

	# 選中可升級的增量樞紐（升級前）
	panel.call("debug_select", "incr_core_hp")
	await _wait_frames(6)
	await _grab("03_before_upgrade")

	# 升級一次：捕捉升級回饋中的畫面，再等回饋結束
	var before_rank := Meta.rank_of("crystal", "incr_core_hp")
	panel.call("debug_upgrade", "incr_core_hp")
	await _wait_frames(3)
	await _grab("04_upgrade_flash")
	await _wait_frames(30)
	await _grab("05_after_upgrade")
	print("[TALENT-SHOT] rank %d -> %d" % [before_rank, Meta.rank_of("crystal", "incr_core_hp")])

	# 滿級樞紐
	Meta.talent_ranks["crystal"]["incr_core_hp"] = 5
	panel.call("debug_refresh")
	await _wait_frames(8)
	await _grab("06_max_rank")

	# 重置確認
	panel.call("debug_reset_confirm")
	await _wait_frames(6)
	await _grab("07_reset_confirm")

	# 關閉確認彈窗，切到全圖（顯示全部節點，含未解鎖）
	panel.call("debug_close_modal")
	await _wait_frames(3)
	panel.call("debug_clear_selection")
	panel.call("debug_set_show_all", true)
	panel.call("debug_fit", true)
	await _wait_frames(10)
	_diag("show_all")
	await _grab("08_show_all")

	# 英雄星盤：預設全圖（不收起節點、完整像素節點）
	panel.set_tree("hero")
	await _wait_frames(10)
	_diag("hero_full")
	await _grab("09_hero")

	# 英雄圖例與操作（左側可折疊面板，示例圖示換成英雄素材）
	panel.call("_toggle_legend")
	await _wait_frames(6)
	await _grab("13_hero_legend")
	panel.call("_toggle_legend")
	await _wait_frames(4)

	# 英雄星盤聚焦：質變關鍵節點（選中 + 右側詳情）
	panel.call("debug_select", "mast_execute")
	panel.call("debug_focus_node", "mast_execute", 1.05, true)
	await _wait_frames(10)
	_diag("hero_zoom")
	await _grab("10_hero_zoom")

	# 英雄星盤全圖（清除選取，看全部 58 節點）
	panel.call("debug_clear_selection")
	panel.call("debug_set_show_all", true)
	panel.call("debug_fit", true)
	await _wait_frames(10)
	_diag("hero_all")
	await _grab("11_hero_all")

	# 英雄星盤重設確認（返還天賦點）
	panel.call("debug_select", "mast_execute")
	await _wait_frames(4)
	panel.call("debug_reset_confirm")
	await _wait_frames(6)
	await _grab("12_hero_confirm")
	panel.call("debug_close_modal")
	await _wait_frames(3)

	panel.close()
	_restore()
	print("[TALENT-SHOT] DONE tag=%s" % tag)
	get_tree().quit(0)


func _restore() -> void:
	if had_save:
		var src := FileAccess.open(BACKUP_PATH, FileAccess.READ)
		var dst := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		dst.store_string(src.get_as_text())
		dst.close()
		src.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
