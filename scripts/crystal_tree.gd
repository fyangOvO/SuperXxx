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
]


static func node_data(id: String) -> Dictionary:
	for node in NODES:
		if node["id"] == id:
			return node
	return {}
