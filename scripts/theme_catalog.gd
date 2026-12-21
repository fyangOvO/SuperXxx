extends Node
## 主題目錄：管理可選主題 ID 與各主題的戰役資料入口。

const CATALOG_PATH := "res://data/themes/index.json"

var selected_theme_id := ""
var default_theme_id := ""
var _themes: Dictionary = {}


func _ready() -> void:
	_load_catalog()


func _load_catalog() -> bool:
	if not FileAccess.file_exists(CATALOG_PATH):
		return _catalog_error("找不到主題目錄：%s" % CATALOG_PATH)
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return _catalog_error("無法讀取主題目錄：%s" % CATALOG_PATH)
	var raw_catalog: Variant = JSON.parse_string(file.get_as_text())
	if not raw_catalog is Dictionary:
		return _catalog_error("主題目錄 JSON 根節點必須是物件")

	var catalog: Dictionary = raw_catalog
	var raw_themes: Variant = catalog.get("themes", [])
	if not raw_themes is Array:
		return _catalog_error("主題目錄的 themes 必須是陣列")
	_themes.clear()
	for theme_data in raw_themes:
		if not theme_data is Dictionary:
			return _catalog_error("每個主題項目必須是物件")
		var theme_id := String(theme_data.get("id", ""))
		var campaign_path := String(theme_data.get("campaign_path", ""))
		if theme_id.is_empty() or campaign_path.is_empty():
			return _catalog_error("每個主題需要 id 和 campaign_path")
		if _themes.has(theme_id):
			return _catalog_error("主題 ID 重複：%s" % theme_id)
		_themes[theme_id] = theme_data

	default_theme_id = String(catalog.get("default_theme_id", ""))
	if not _themes.has(default_theme_id):
		return _catalog_error("預設主題不在主題目錄中：%s" % default_theme_id)
	if not bool(_themes[default_theme_id].get("enabled", false)):
		return _catalog_error("預設主題必須啟用：%s" % default_theme_id)
	selected_theme_id = default_theme_id
	return true


func _catalog_error(message: String) -> bool:
	push_error(message)
	_themes.clear()
	return false


func available_theme_ids() -> Array[String]:
	var result: Array[String] = []
	for theme_id in _themes:
		if bool(_themes[theme_id].get("enabled", false)):
			result.append(String(theme_id))
	result.sort()
	return result


func theme_display_name(theme_id: String) -> String:
	## 主題選擇 UI 用：回傳可讀顯示名，找不到時回退 ID。
	if not _themes.has(theme_id):
		return theme_id
	return String(_themes[theme_id].get("display_name", theme_id))


func theme_count() -> int:
	return available_theme_ids().size()


func select_theme(theme_id: String) -> bool:
	if not _themes.has(theme_id) or not bool(_themes[theme_id].get("enabled", false)):
		return false
	selected_theme_id = theme_id
	return true


func selected_campaign_path() -> String:
	return campaign_path_for(selected_theme_id)


func campaign_path_for(theme_id: String) -> String:
	if not _themes.has(theme_id):
		return ""
	return String(_themes[theme_id].get("campaign_path", ""))
