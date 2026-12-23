extends Node
## 開發用工具：只在命令列帶 `--park` 時，把遊戲視窗「移到螢幕外 + 最小化」，
## 避免自動化/背景起遊戲時彈窗干擾。
##
## 預設不帶參數時視窗正常顯示（玩家 F5 / 雙擊 exe 的行為）。
## 除錯：帶 `--park-debug` 會打印停放座標與最終視窗模式。

const PARK_MARGIN := 5000  ## 螢幕外偏移，越大越不可能被視窗管理器拉回


func _ready() -> void:
	# headless / 無視窗伺服器直接略過，避免 API 報錯
	if DisplayServer.get_name() == "headless":
		return
	# 只有明確要求停放時才處置視窗
	if not OS.get_cmdline_args().has("--park"):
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
