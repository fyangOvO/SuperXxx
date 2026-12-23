extends Node
## 主題戰鬥框架（autoload ThemeCombat）：資料驅動查詢「主題 → 英雄 / 怪物與 Boss 彈道 /
## 水晶光環與攻防 / 箭塔 / 士兵 / 元素攻擊」的特效 id。Main 會注入 ThemeCatalog 的
## selected_theme_id；未註冊的槽位回空字串，呼叫端保留原本行為，不影響戰鬥數值。

const CATALOG_PATH := "res://data/themes_combat.json"
const DEFAULT_THEME := "modern_forest"

var _themes: Dictionary = {}
var _element_attacks: Dictionary = {}
var _slot_specs: Dictionary = {}
var _ambient_specs: Dictionary = {}
var current_theme_id: String = DEFAULT_THEME


func set_current(theme_id: String) -> void:
	## 由 main 在主題選擇/開局時同步；未知主題回退預設。
	current_theme_id = theme_id if _themes.has(theme_id) else DEFAULT_THEME


func current_fx(slot: String) -> String:
	return fx_id(current_theme_id, slot)


func current_registered(slot: String) -> bool:
	return fx_registered(current_theme_id, slot)


func _ready() -> void:
	load_catalog()


func load_catalog() -> int:
	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("ThemeCombat: missing %s" % CATALOG_PATH)
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return 0
	_themes.clear()
	_element_attacks.clear()
	_slot_specs.clear()
	_ambient_specs.clear()
	_slot_specs = parsed.get("slot_specs", {}) as Dictionary
	_element_attacks = parsed.get("element_attacks", {}) as Dictionary
	## 場景氛圍框架（data/scene_ambient.json）與戰鬥框架並列載入。
	var ambient_path := "res://data/scene_ambient.json"
	if FileAccess.file_exists(ambient_path):
		var amb: Variant = JSON.parse_string(FileAccess.get_file_as_string(ambient_path))
		if amb is Dictionary:
			_ambient_specs = (amb as Dictionary).get("slot_specs", {}) as Dictionary
			for amb_theme in (amb as Dictionary).get("themes", []) as Array:
				if amb_theme is Dictionary:
					var tid := str((amb_theme as Dictionary).get("id", ""))
					if not tid.is_empty() and not _themes.has(tid):
						_themes[tid] = amb_theme
	var list: Array = parsed.get("themes", []) as Array
	for item in list:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var id := str(item.get("id", ""))
		if not id.is_empty():
			_themes[id] = item
	return _themes.size()


func has_theme(theme_id: String) -> bool:
	return _themes.has(theme_id)


func theme_ids(enabled_only := false) -> Array:
	var result: Array = []
	for id in _themes:
		if enabled_only and not bool((_themes[id] as Dictionary).get("enabled", false)):
			continue
		result.append(id)
	result.sort()
	return result


func theme_info(theme_id: String) -> Dictionary:
	return _themes.get(theme_id, {}) as Dictionary


func display_name(theme_id: String) -> String:
	return str(theme_info(theme_id).get("display_name", theme_id))


func hero_info(theme_id: String) -> Dictionary:
	return theme_info(theme_id).get("hero", {}) as Dictionary


func hero_name(theme_id: String) -> String:
	return str(hero_info(theme_id).get("name", "英雄"))


func hero_lines(theme_id: String) -> Array:
	return hero_info(theme_id).get("lines", []) as Array


func hero_implemented(theme_id: String) -> bool:
	return bool(hero_info(theme_id).get("implemented", false))


## 主題某槽位的特效 id（id 命名規則與 tools/build_theme_units.mjs 一致）。
func fx_id(theme_id: String, slot: String) -> String:
	if not _themes.has(theme_id) or not _slot_specs.has(slot):
		return ""
	return "unit_%s_%s" % [theme_id, slot]


func fx_registered(theme_id: String, slot: String) -> bool:
	var id := fx_id(theme_id, slot)
	return not id.is_empty() and Fx.has_effect(id)


func slot_spec(slot: String) -> Dictionary:
	return _slot_specs.get(slot, {}) as Dictionary


func element_attack_id(element: String) -> String:
	if not _element_attacks.has(element):
		return ""
	return "element_attack_%s" % element


func element_attack_registered(element: String) -> bool:
	var id := element_attack_id(element)
	return not id.is_empty() and Fx.has_effect(id)


## 場景氛圍：某主題某氛圍槽的特效 id（ amb_<theme>_<slot> ）。
func ambient_id(theme_id: String, slot: String) -> String:
	if not _ambient_specs.has(slot):
		return ""
	return "amb_%s_%s" % [theme_id, slot]


func current_ambient(slot: String) -> String:
	return ambient_id(current_theme_id, slot)


func ambient_registered(theme_id: String, slot: String) -> bool:
	var id := ambient_id(theme_id, slot)
	return not id.is_empty() and Fx.has_effect(id)


func ambient_slots() -> Array:
	var result: Array = []
	for slot in _ambient_specs:
		result.append(slot)
	result.sort()
	return result


func ambient_spec(slot: String) -> Dictionary:
	return _ambient_specs.get(slot, {}) as Dictionary


## 依技能樹 grant（mechanic key）查對應水晶特效；供 main/crystal 上線時接機制。
func grant_fx_id(grant: String) -> String:
	match grant:
		"skill_shock", "skill_shock_mastery":
			return "unit_%s_crystal_active" % DEFAULT_THEME
		"skill_frost", "skill_frost_mastery":
			return "unit_%s_crystal_active" % DEFAULT_THEME
		"skill_wall", "skill_wall_mastery", "crystal_shield":
			return "unit_%s_crystal_aura" % DEFAULT_THEME
		"aura_heal", "aura_heal_mastery":
			return "unit_%s_crystal_aura" % DEFAULT_THEME
		"shatter_nova":
			return "unit_%s_crystal_active" % DEFAULT_THEME
		_:
			return ""


func summary() -> String:
	return "themes=%d elements=%d slots=%d ambient_slots=%d" % [
		_themes.size(), _element_attacks.size(), _slot_specs.size(), _ambient_specs.size()
	]
