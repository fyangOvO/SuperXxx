extends Node
## 數值層（autoload）：最終值 = (基底 + 局外固定) × (1 + 局外百分比 + 局內百分比)。
## 戰鬥程式碼只問 Balance.value("hero_hp")，不直接寫死數字。

const BASE := {
	"hero_hp": 160.0,
	"hero_damage": 22.0,   ## 低頻起手補償：3.2×22=70.4 DPS > 原 4.0×16=64，後期 6.0×22=132
	"hero_fire_rate": 3.0,
	"hero_speed": 5.4,
	"hero_respawn": 6.0,
	"crystal_hp": 1200.0,
	"crystal_repair_per_sec": 0.13,
	"tower_hp": 140.0,
	"tower_damage": 12.0,
	"tower_fire_rate": 1.0,
	"tower_limit": 4.0,
	"tower_disable_time": 30.0,
	"aura_heal": 0.0,
	"crystal_shield": 0.0,
	"crystal_collapse_time": 30.0,
	"crystal_damage_taken": 0.0,
	"tower_range": 12.0,
	"essence_gain": 0.0,
	"start_gold": 0.0,
}

## 英雄攻速隨等級成長：初始慢、後期快，封頂避免後段過載
const HERO_FIRE_RATE_MIN := 3.2
const HERO_FIRE_RATE_PER_LEVEL := 0.30
const HERO_FIRE_RATE_MAX := 6.0

## 局內卡片加成，開新局時清空
var run_bonus := {}
## 英雄等級（由 Hero.refresh_stats 同步，驅動攻速成長）
var hero_level := 1

## 裝備詞條加成：固定值與百分比分開放，最後才在 value() 合併
var equipment_flat := {}
var equipment_pct := {}

## 詞條 → 數值 key（詞條本身不直接當 key，避免跟既有 BASE 混在一起）
const AFFIX_KEY := {
	"damage_pct": "hero_damage", "attack_speed": "hero_fire_rate",
	"hp_flat": "hero_hp", "move_speed": "hero_speed",
	"armor": "hero_armor", "crit_chance": "crit_chance",
	"crit_damage": "crit_damage", "element_damage": "element_damage",
	"essence_gain": "essence_gain", "cooldown": "cooldown",
}

## 這些詞條是固定值，其餘都當百分比
const AFFIX_FLAT := ["hp_flat", "armor"]


func _talent_scale() -> float:
	## 英雄質變「熟練極意」：所有天賦效果 +10%
	return 1.1 if Meta.has_feature("hero_mast_mastery") else 1.0


func set_hero_level(level: int) -> void:
	hero_level = maxi(level, 1)


func hero_fire_rate_base() -> float:
	return clampf(HERO_FIRE_RATE_MIN + HERO_FIRE_RATE_PER_LEVEL * float(hero_level - 1),
		HERO_FIRE_RATE_MIN, HERO_FIRE_RATE_MAX)


func value(key: String) -> float:
	var base := hero_fire_rate_base() if key == "hero_fire_rate" else float(BASE.get(key, 0.0))
	var scale := _talent_scale()
	var flat := Meta.bonus_flat(key) * scale + float(equipment_flat.get(key, 0.0))
	var pct := Meta.bonus_pct(key) * scale + float(run_bonus.get(key, 0.0)) + float(equipment_pct.get(key, 0.0))
	## 英雄質變「熟練極意」：全屬性 +5%
	if Meta.has_feature("hero_mast_mastery") and (key == "hero_hp" or key == "hero_damage" or key == "hero_fire_rate" or key == "hero_speed"):
		pct += 0.05
	return (base + flat) * (1.0 + pct)


func total_pct(key: String) -> float:
	## 純百分比類的 key（暴擊、元素傷害）沒有基礎值，不能走 value()，要單獨讀。
	return Meta.bonus_pct(key) * _talent_scale() + float(run_bonus.get(key, 0.0)) + float(equipment_pct.get(key, 0.0))


func apply_equipment(slots: Dictionary) -> void:
	## 全部重算：換裝時不會殘留上一件的加成。
	equipment_flat.clear()
	equipment_pct.clear()
	for slot_name in slots:
		var item: Dictionary = slots[slot_name]
		if item.is_empty():
			continue
		var affixes: Dictionary = item.get("affixes", {})
		for affix in affixes:
			var key: String = AFFIX_KEY.get(affix, affix)
			var amount := float(affixes[affix])
			if AFFIX_FLAT.has(affix):
				equipment_flat[key] = float(equipment_flat.get(key, 0.0)) + amount
			else:
				## 冷卻縮減詞條存成負值，與天賦 cooldown_pct（負值＝減 CD）同號。
				var signed_amount := -amount if affix == "cooldown" else amount
				equipment_pct[key] = float(equipment_pct.get(key, 0.0)) + signed_amount / 100.0
		if item.has("damage"):
			equipment_flat["hero_damage"] = float(equipment_flat.get("hero_damage", 0.0)) + float(item["damage"])
	_apply_set_bonus(slots)


func _apply_set_bonus(slots: Dictionary) -> void:
	## 軍械庫套裝 I：兩件同元素 → 元素傷害 +20%；英雄質變「遺物共鳴」只需 1 件。
	if not Meta.has_feature("set_bonus"):
		return
	var needed := 1 if Meta.has_feature("hero_mast_relic") else 2
	var counts := {}
	for slot_name in slots:
		var item: Dictionary = slots[slot_name]
		var element := String(item.get("element", ""))
		if element == "":
			continue
		counts[element] = int(counts.get(element, 0)) + 1
	for element in counts:
		if int(counts[element]) >= needed:
			equipment_pct["element_damage"] = float(equipment_pct.get("element_damage", 0.0)) + 0.2
			return


func preview(slots: Dictionary, keys: Array) -> Dictionary:
	## 試算「如果換成這套裝備」的數值，算完立刻還原，不會動到實際狀態。
	var saved_flat := equipment_flat
	var saved_pct := equipment_pct
	apply_equipment(slots)
	var result := {}
	for key in keys:
		result[key] = value(String(key))
	equipment_flat = saved_flat
	equipment_pct = saved_pct
	return result


func reset_run() -> void:
	hero_level = 1
	run_bonus.clear()
	equipment_flat.clear()
	equipment_pct.clear()
