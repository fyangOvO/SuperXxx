extends Node
## 底層硬性規則：遊戲視窗一啟動就「移到螢幕外 + 最小化」，避免突然彈出干擾。
##
## 任何啟動方式（編輯器 F5 / 命令列 / 雙擊 exe）都生效。
## 喚醒：啟動時帶 `--show-window` 參數，視窗才會正常顯示。
## 除錯：帶 `--park-debug` 會打印停放座標與最終視窗模式。

const PARK_MARGIN := 5000  ## 螢幕外偏移，越大越不可能被視窗管理器拉回


func _ready() -> void:
	# headless / 無視窗伺服器直接略過，避免 API 報錯
	if DisplayServer.get_name() == "headless":
		return
	# 喚醒開關：玩家想正常玩時帶 --show-window
	if OS.get_cmdline_args().has("--show-window"):
		return
	# 等一幀，確保視窗已建立完成再處置
	await get_tree().process_frame
	var screen: Vector2i = DisplayServer.screen_get_size()
	var target := Vector2i(screen.x + PARK_MARGIN, screen.y + PARK_MARGIN)
	DisplayServer.window_set_position(target)
	# 系統級強制最小化：即使視窗管理器忽略座標，也不會彈在螢幕上
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MINIMIZED)
	if OS.get_cmdline_args().has("--park-debug"):
		await get_tree().process_frame
		var mode: int = DisplayServer.window_get_mode()
		print("[PARK] target=%s mode=%s (minimized=%d)" % [
			target, mode, DisplayServer.WINDOW_MODE_MINIMIZED])
