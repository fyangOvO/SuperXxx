extends Node
## 底層硬性規則：遊戲視窗一啟動就停放到螢幕外右下角，避免突然彈出干擾。
##
## 任何啟動方式（編輯器 F5 / 命令列 / 雙擊 exe）都生效。
## 喚醒：啟動時帶 `--show-window` 參數，視窗才會留在螢幕內正常顯示。
## 除錯：帶 `--park-debug` 會打印實際停放座標。

const PARK_MARGIN := 5000  ## 螢幕外偏移，越大越不可能被視窗管理器拉回


func _ready() -> void:
	# headless / 無視窗伺服器直接略過，避免 API 報錯
	if DisplayServer.get_name() == "headless":
		return
	# 喚醒開關：玩家想正常玩時帶 --show-window
	if OS.get_cmdline_args().has("--show-window"):
		return
	# 等一幀，確保視窗已建立完成再移動
	await get_tree().process_frame
	var screen: Vector2i = DisplayServer.screen_get_size()
	var target := Vector2i(screen.x + PARK_MARGIN, screen.y + PARK_MARGIN)
	DisplayServer.window_set_position(target)
	if OS.get_cmdline_args().has("--park-debug"):
		print("[PARK] window moved to ", target, " (screen ", screen, ")")
