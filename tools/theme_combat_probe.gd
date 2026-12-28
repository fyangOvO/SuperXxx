extends Node
## 驗證主題戰鬥框架：7 個完整主題 × 11 槽位 + 街道 2 彈道槽 + 7 元素攻擊全部註冊，查詢 API 正常。

const FULL_THEMES := ["modern_forest", "ember_candle", "void_cult", "sunfire_host",
                      "frost_ice", "blood_moon", "venom_forest"]
const STREET_SLOTS := ["mob_bolt", "mob_special"]

func _ready() -> void:
	var themes: Array = ThemeCombat.theme_ids()
	var slots: Array = ThemeCombat._slot_specs.keys()
	var ok := themes.size() == 8 and slots.size() == 11
	var missing: Array = []
	for theme_id in FULL_THEMES:
		for slot in slots:
			var id := ThemeCombat.fx_id(theme_id, String(slot))
			if not Fx.has_effect(id):
				missing.append(id)
	## 街道 1.1 目前只補 2 個彈道槽，其餘 9 槽未註冊時呼叫端保留 fallback
	for slot in STREET_SLOTS:
		if not ThemeCombat.fx_registered("modern_street", slot):
			missing.append(ThemeCombat.fx_id("modern_street", slot))
	var elements: Array = Elements.LIST
	for element in elements:
		if not ThemeCombat.element_attack_registered(String(element)):
			missing.append("element_attack_%s" % element)
	ThemeCombat.set_current("modern_forest")
	if ThemeCombat.current_fx("crystal_aura") != "unit_modern_forest_crystal_aura":
		ok = false
	ThemeCombat.set_current("modern_street")
	if ThemeCombat.current_fx("mob_bolt") != "unit_modern_street_mob_bolt" \
		or ThemeCombat.current_fx("mob_special") != "unit_modern_street_mob_special":
		ok = false
	if ThemeCombat.fx_id("unknown_theme", "mob_bolt") != "":
		ok = false
	ThemeCombat.set_current("modern_forest")
	if not missing.is_empty():
		ok = false
	print("THEMEPROBE %s themes=%d slots=%d elements=%d missing=%s" % [
		ThemeCombat.summary(), themes.size(), slots.size(), elements.size(), str(missing)
	])
	get_tree().quit(0 if ok else 1)
