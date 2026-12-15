class_name CrystalTree
extends RefCounted
## 水晶樹節點表（局外解鎖）。id 唯一，requires 指向前置節點，cost 單位為水晶精華。
## effects 的鍵 = 數值層的鍵名 + _flat / _pct，由 Balance 統一換算。
## grants 是機制型解鎖（不是數值），用 Meta.has_feature() 查詢。

const NODES := [
	{
		"id": "root", "name": "水晶核心", "cost": 0, "requires": "",
		"desc": "起點", "effects": {}, "grants": [],
	},
	{
		"id": "core_hp_1", "name": "堅岩共生 I", "cost": 3, "requires": "root",
		"desc": "水晶生命 +300", "effects": {"crystal_hp_flat": 300.0}, "grants": [],
	},
	{
		"id": "core_hp_2", "name": "堅岩共生 II", "cost": 6, "requires": "core_hp_1",
		"desc": "水晶生命 +400", "effects": {"crystal_hp_flat": 400.0}, "grants": [],
	},
	{
		"id": "tower_slot_1", "name": "塔座擴充 I", "cost": 4, "requires": "root",
		"desc": "開局可配置塔數 +1", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "tower_slot_2", "name": "塔座擴充 II", "cost": 7, "requires": "tower_slot_1",
		"desc": "開局可配置塔數 +1", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "frost_tower", "name": "霜凍塔", "cost": 10, "requires": "tower_slot_1",
		"desc": "解鎖冰塔，局內可配置", "effects": {}, "grants": ["frost_tower"],
	},
	{
		"id": "repair_1", "name": "快速修復 I", "cost": 5, "requires": "root",
		"desc": "箭塔癱瘓時間 -5 秒", "effects": {"tower_disable_time_flat": -5.0}, "grants": [],
	},
	{
		"id": "repair_2", "name": "快速修復 II", "cost": 8, "requires": "repair_1",
		"desc": "箭塔癱瘓時間 -5 秒", "effects": {"tower_disable_time_flat": -5.0}, "grants": [],
	},
	{
		"id": "aura_heal", "name": "癒合光環", "cost": 6, "requires": "core_hp_1",
		"desc": "水晶 6 公尺內英雄每秒回復生命", "effects": {"aura_heal_flat": 2.0}, "grants": [],
	},
	{
		"id": "aura_might", "name": "銳鋒光環", "cost": 9, "requires": "aura_heal",
		"desc": "水晶 8 公尺內英雄傷害 +15%", "effects": {"hero_damage_pct": 0.15}, "grants": [],
	},
	{
		"id": "hero_vigor", "name": "英雄歷練", "cost": 5, "requires": "root",
		"desc": "英雄生命 +20", "effects": {"hero_hp_flat": 20.0}, "grants": [],
	},
	# --- 第九主幹：軍械庫（裝備槽、品級上限、詞條強度、重鑄、套裝、第二武器）---
	{
		"id": "armory_slot_1", "name": "裝備槽 I", "cost": 3, "requires": "root",
		"desc": "解鎖頭、身、鞋", "effects": {},
		"grants": ["gear_head", "gear_body", "gear_foot"],
	},
	{
		"id": "armory_slot_2", "name": "裝備槽 II", "cost": 5, "requires": "armory_slot_1",
		"desc": "解鎖手、腿、護腿", "effects": {},
		"grants": ["gear_hand", "gear_leg", "gear_shin"],
	},
	{
		"id": "armory_slot_3", "name": "裝備槽 III", "cost": 7, "requires": "armory_slot_2",
		"desc": "解鎖首飾、披風", "effects": {},
		"grants": ["gear_neck", "gear_cape"],
	},
	{
		"id": "armory_grade_1", "name": "品級上限 I", "cost": 3, "requires": "root",
		"desc": "可掉落精良", "effects": {}, "grants": ["grade_1"],
	},
	{
		"id": "armory_grade_2", "name": "品級上限 II", "cost": 5, "requires": "armory_grade_1",
		"desc": "可掉落稀有", "effects": {}, "grants": ["grade_2"],
	},
	{
		"id": "armory_grade_3", "name": "品級上限 III", "cost": 8, "requires": "armory_grade_2",
		"desc": "可掉落史詩", "effects": {}, "grants": ["grade_3"],
	},
	{
		"id": "armory_grade_4", "name": "品級上限 IV", "cost": 11, "requires": "armory_grade_3",
		"desc": "可掉落神話", "effects": {}, "grants": ["grade_4"],
	},
	{
		"id": "armory_affix_1", "name": "詞條強度 I", "cost": 3, "requires": "root",
		"desc": "詞條數值 +8%", "effects": {"affix_scale_pct": 0.08}, "grants": [],
	},
	{
		"id": "armory_affix_2", "name": "詞條強度 II", "cost": 6, "requires": "armory_affix_1",
		"desc": "詞條數值 +16%", "effects": {"affix_scale_pct": 0.16}, "grants": [],
	},
	{
		"id": "armory_reforge_1", "name": "重鑄 I", "cost": 4, "requires": "root",
		"desc": "波間可重鑄 1 次詞條", "effects": {}, "grants": ["reforge"],
	},
	{
		"id": "armory_reforge_2", "name": "重鑄 II", "cost": 6, "requires": "armory_reforge_1",
		"desc": "重鑄可鎖定 1 條詞條", "effects": {}, "grants": ["reforge_lock"],
	},
	{
		"id": "armory_set_1", "name": "套裝 I", "cost": 5, "requires": "armory_slot_2",
		"desc": "同元素 2 件 → 元素傷害 +20%", "effects": {}, "grants": ["set_bonus"],
	},
	{
		"id": "armory_second_weapon", "name": "第二武器 I", "cost": 8, "requires": "armory_grade_1",
		"desc": "開局多一把武器詞條抽選", "effects": {}, "grants": ["second_weapon"],
	},
]


static func node_data(id: String) -> Dictionary:
	for node in NODES:
		if node["id"] == id:
			return node
	return {}
