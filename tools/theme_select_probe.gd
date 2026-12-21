extends Node
## 驗證 M4 主題選擇鏈路（單主題現況）：Catalog 讀取 / 面板單主題不顯示 /
## reload_campaign 同路短路 / 進度重置。不依賴臨時主題，可常駐回歸。

var fails := 0


func _ready() -> void:
	await get_tree().process_frame
	var ids: Array[String] = ThemeCatalog.available_theme_ids()
	_check(ids.size() >= 1, "至少有 1 個啟用主題", "實際 %d" % ids.size())
	var first_id: String = ids[0]
	var display := ThemeCatalog.theme_display_name(first_id)
	_check(not display.is_empty() and display != first_id, "display_name 可讀", display)

	# 面板：單主題時不顯示（向後相容）
	var panel := ThemeSelectPanel.new()
	add_child(panel)
	await get_tree().process_frame
	if ids.size() <= 1:
		_check(not panel.show_if_multiple(), "單主題時面板不顯示", "")
		_check(not panel.is_showing(), "面板保持隱藏", "")

	# reload_campaign：同路徑短路（不重载）
	var wm := WaveManager.new()
	add_child(wm)
	wm.campaign_path = ThemeCatalog.selected_campaign_path()
	await get_tree().process_frame
	_check(not wm.reload_campaign(wm.campaign_path), "同路徑 reload 短路", "")
	_check(wm.run == 0 and wm.current_wave == -1, "進度指針重置", "run=%d wave=%d" % [wm.run, wm.current_wave])

	print("[THEME] fails=%d" % fails)
	get_tree().quit(0 if fails == 0 else 1)


func _check(cond: bool, label: String, detail: String) -> void:
	if cond:
		print("[OK] ", label)
	else:
		fails += 1
		print("[FAIL] ", label, " ", detail)
