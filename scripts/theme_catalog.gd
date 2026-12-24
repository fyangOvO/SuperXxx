extends Node
## 主題目錄：管理可選主題 ID 與各主題的戰役資料入口。

const CATALOG_PATH := "res://data/themes/index.json"
## 本版支援的 index.json 格式版本上限（ADR-002 D-6：讀到更高版本要顯式失敗，不能當舊格式吞掉）。
const CATALOG_FORMAT_SUPPORTED := 2
## 未知主題回落目標（Sprint-2 主理人口徑；H0 是目前唯一有素材的英雄）。
const HERO_ROSTER_FALLBACK := "h0_forest_monkey"
## 十界英雄對照（ADR-002 D-11②／01-design-baseline §3.4.1）：index.json 沒帶 `hero_roster`
## 或某鍵缺席時的唯一來源。**十行一次內建齊**，不在 hero.gd 裡再硬編一份。
const DEFAULT_HERO_ROSTER := {
	"modern_forest": "h0_forest_monkey",
	"modern_street": "h1_street_block_patrol",
	"modern_corp": "h2_corp_data_reaper",
	"ancient": "h3_ancient_halberdier",
	"xuanhuan": "h4_xuanhuan_sect_disciple",
	"magic": "h5_magic_arcane_magus",
	"tech": "h6_tech_mech_tech",
	"demon": "h7_demon_abyss_warlock",
	"divine": "h8_divine_celestial_paladin",
	"chaos": "h9_chaos_rift_chimera",
}

var selected_theme_id := ""
var default_theme_id := ""
var _themes: Dictionary = {}
var _roster: Dictionary = {}   ## index.json 帶的 hero_roster（JSON 優先於 DEFAULT_HERO_ROSTER）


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
	var format_version: int = int(catalog.get("format_version", 1))
	if format_version > CATALOG_FORMAT_SUPPORTED:
		return _catalog_error("主題目錄 format_version=%d 高於本版支援的 %d：%s" % [
			format_version, CATALOG_FORMAT_SUPPORTED, CATALOG_PATH])
	## hero_roster（format_version >= 2 才有；舊檔沒有這個鍵也照載，缺鍵回內建表）
	_roster.clear()
	var raw_roster: Variant = catalog.get("hero_roster", {})
	if raw_roster is Dictionary:
		for roster_key in raw_roster:
			var roster_theme := String(roster_key)
			var roster_hero := String(raw_roster[roster_key])
			if roster_hero == "":
				continue
			_roster[roster_theme] = roster_hero
			if DEFAULT_HERO_ROSTER.has(roster_theme) and String(DEFAULT_HERO_ROSTER[roster_theme]) != roster_hero:
				push_error("hero_roster[%s] 與 DEFAULT_HERO_ROSTER 不一致：JSON=%s 內建=%s（以 JSON 為準）" % [
					roster_theme, roster_hero, str(DEFAULT_HERO_ROSTER[roster_theme])])
	elif raw_roster != null:
		return _catalog_error("主題目錄的 hero_roster 必須是物件（theme_id → hero_id）")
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


## 合併後的有效英雄對照表（JSON 優先、缺鍵回內建表）。**回傳副本**——呼叫端改它不影響目錄。
## 斷言／工具用；正常路徑走 hero_id_for() / current_hero_id()。
func hero_roster() -> Dictionary:
	var merged: Dictionary = DEFAULT_HERO_ROSTER.duplicate()
	for roster_theme in _roster:
		merged[roster_theme] = _roster[roster_theme]
	return merged


## 主題 → hero_id。未知主題回落 H0（HERO_ROSTER_FALLBACK），不回空字串、不 crash。
func hero_id_for(theme_id: String) -> String:
	if _roster.has(theme_id):
		return String(_roster[theme_id])
	if DEFAULT_HERO_ROSTER.has(theme_id):
		return String(DEFAULT_HERO_ROSTER[theme_id])
	return HERO_ROSTER_FALLBACK


## 當前主題的 hero_id —— Hero._atlas_path 的唯一入口（ADR-002 D-2）。
func current_hero_id() -> String:
	return hero_id_for(selected_theme_id)
