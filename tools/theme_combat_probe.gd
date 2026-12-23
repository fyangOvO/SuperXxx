extends Node
## 驗證主題戰鬥框架：7 主題 × 11 槽位 + 7 元素攻擊全部註冊，查詢 API 正常。

func _ready() -> void:
	var themes: Array = ThemeCombat.theme_ids()
	var slots: Array = ThemeCombat._slot_specs.keys()
	var ok := themes.size() == 7 and slots.size() == 11
	var missing: Array = []
	for theme_id in themes:
		for slot in slots:
			var id := ThemeCombat.fx_id(String(theme_id), String(slot))
			if not Fx.has_effect(id):
				missing.append(id)
	var elements: Array = Elements.LIST
	for element in elements:
		if not ThemeCombat.element_attack_registered(String(element)):
			missing.append("element_attack_%s" % element)
	ThemeCombat.set_current("modern_forest")
	if ThemeCombat.current_fx("crystal_aura") != "unit_modern_forest_crystal_aura":
		ok = false
	if ThemeCombat.fx_id("unknown_theme", "mob_bolt") != "":
		ok = false
	if not missing.is_empty():
		ok = false
	print("THEMEPROBE %s themes=%d slots=%d elements=%d missing=%s" % [
		ThemeCombat.summary(), themes.size(), slots.size(), elements.size(), str(missing)
	])
	get_tree().quit(0 if ok else 1)
