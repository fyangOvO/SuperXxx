class_name CrystalTree
extends RefCounted
## 水晶樹節點表（局外解鎖）。id 唯一，requires 指向前置節點，cost 單位為水晶精華。
## effects 的鍵 = 數值層的鍵名 + _flat / _pct，由 Balance 統一換算。
## grants 是機制型解鎖（不是數值），用 Meta.has_feature() 查詢。
## 八主幹照 design/crystal-tree.md 表格逐一搬入；軍械庫為第九主幹。

const NODES := [
	{
		"id": "root", "name": "水晶核心", "cost": 0, "requires": "",
		"desc": "起點", "effects": {}, "grants": [],
	},

	# --- 主幹一：本體強化（13 節點）---
	{
		"id": "core_hp_1", "name": "堅岩 I", "cost": 2, "requires": "root",
		"desc": "水晶生命 +300", "effects": {"crystal_hp_flat": 300.0}, "grants": [],
	},
	{
		"id": "core_hp_2", "name": "堅岩 II", "cost": 4, "requires": "core_hp_1",
		"desc": "水晶生命 +400", "effects": {"crystal_hp_flat": 400.0}, "grants": [],
	},
	{
		"id": "core_hp_3", "name": "堅岩 III", "cost": 6, "requires": "core_hp_2",
		"desc": "水晶生命 +600", "effects": {"crystal_hp_flat": 600.0}, "grants": [],
	},
	{
		"id": "core_shield_1", "name": "護盾 I", "cost": 3, "requires": "core_hp_1",
		"desc": "開局水晶護盾 150", "effects": {"crystal_shield_flat": 150.0}, "grants": ["crystal_shield"],
	},
	{
		"id": "core_shield_2", "name": "護盾 II", "cost": 5, "requires": "core_shield_1",
		"desc": "開局水晶護盾 250", "effects": {"crystal_shield_flat": 250.0}, "grants": [],
	},
	{
		"id": "core_regen_1", "name": "再生 I", "cost": 3, "requires": "root",
		"desc": "水晶修復速度 +20%", "effects": {"crystal_repair_per_sec_pct": 0.20}, "grants": [],
	},
	{
		"id": "core_regen_2", "name": "再生 II", "cost": 6, "requires": "core_regen_1",
		"desc": "水晶修復速度 +35%", "effects": {"crystal_repair_per_sec_pct": 0.35}, "grants": [],
	},
	{
		"id": "core_collapse_1", "name": "韌性 I", "cost": 3, "requires": "root",
		"desc": "崩解倒數 +10 秒", "effects": {"crystal_collapse_time_flat": 10.0}, "grants": [],
	},
	{
		"id": "core_collapse_2", "name": "韌性 II", "cost": 5, "requires": "core_collapse_1",
		"desc": "崩解倒數 +15 秒", "effects": {"crystal_collapse_time_flat": 15.0}, "grants": [],
	},
	{
		"id": "core_resist_1", "name": "抗性 I", "cost": 4, "requires": "core_hp_2",
		"desc": "水晶受擊減傷 8%", "effects": {"crystal_damage_taken_pct": -0.08}, "grants": [],
	},
	{
		"id": "core_resist_2", "name": "抗性 II", "cost": 7, "requires": "core_resist_1",
		"desc": "水晶受擊減傷 12%", "effects": {"crystal_damage_taken_pct": -0.12}, "grants": [],
	},
	{
		"id": "core_shatter_1", "name": "碎晶爆 I", "cost": 4, "requires": "root",
		"desc": "碎裂時 8m 內 150 傷害 + 擊退", "effects": {}, "grants": ["shatter_nova"],
	},
	{
		"id": "core_shatter_2", "name": "碎晶爆 II", "cost": 7, "requires": "core_shatter_1",
		"desc": "250 傷害、範圍加大", "effects": {}, "grants": ["shatter_nova"],
	},

	# --- 主幹二：附屬箭塔（31 節點）---
	{
		"id": "tower_slot_1", "name": "塔座 I", "cost": 3, "requires": "root",
		"desc": "上限 2 座", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "tower_slot_2", "name": "塔座 II", "cost": 6, "requires": "tower_slot_1",
		"desc": "上限 3 座", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "tower_slot_3", "name": "塔座 III", "cost": 10, "requires": "tower_slot_2",
		"desc": "上限 4 座", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "tower_fire_1", "name": "火元素", "cost": 4, "requires": "root",
		"desc": "灼燒 3 傷/秒", "effects": {}, "grants": ["tower_fire"],
	},
	{
		"id": "tower_fire_2", "name": "火·爆燃", "cost": 7, "requires": "tower_fire_1",
		"desc": "擊殺時小範圍爆炸", "effects": {}, "grants": ["tower_fire_mastery"],
	},
	{
		"id": "tower_ice_1", "name": "冰元素", "cost": 4, "requires": "root",
		"desc": "減速 25%", "effects": {}, "grants": ["tower_ice"],
	},
	{
		"id": "tower_ice_2", "name": "冰·凍結", "cost": 7, "requires": "tower_ice_1",
		"desc": "機率定身 1 秒", "effects": {}, "grants": ["tower_ice_mastery"],
	},
	{
		"id": "tower_lightning_1", "name": "雷元素", "cost": 5, "requires": "root",
		"desc": "麻痺 0.5 秒", "effects": {}, "grants": ["tower_lightning"],
	},
	{
		"id": "tower_lightning_2", "name": "雷·連鎖", "cost": 8, "requires": "tower_lightning_1",
		"desc": "跳到第 2 個目標", "effects": {}, "grants": ["tower_lightning_mastery"],
	},
	{
		"id": "tower_poison_1", "name": "毒元素", "cost": 4, "requires": "root",
		"desc": "中毒 2 傷/秒", "effects": {}, "grants": ["tower_poison"],
	},
	{
		"id": "tower_poison_2", "name": "毒·擴散", "cost": 7, "requires": "tower_poison_1",
		"desc": "死亡時傳染鄰近", "effects": {}, "grants": ["tower_poison_mastery"],
	},
	{
		"id": "tower_wind_1", "name": "風元素", "cost": 3, "requires": "root",
		"desc": "攻速 +20%", "effects": {}, "grants": ["tower_wind"],
	},
	{
		"id": "tower_wind_2", "name": "風·穿透", "cost": 6, "requires": "tower_wind_1",
		"desc": "一支箭打 2 個", "effects": {}, "grants": ["tower_wind_mastery"],
	},
	{
		"id": "tower_light_1", "name": "光元素", "cost": 5, "requires": "root",
		"desc": "對暗屬性敵人 +20%", "effects": {}, "grants": ["tower_light"],
	},
	{
		"id": "tower_light_2", "name": "光·淨化", "cost": 8, "requires": "tower_light_1",
		"desc": "驅散敵方增益", "effects": {}, "grants": ["tower_light_mastery"],
	},
	{
		"id": "tower_dark_1", "name": "暗元素", "cost": 5, "requires": "root",
		"desc": "吸取 5% 傷害回水晶", "effects": {}, "grants": ["tower_dark"],
	},
	{
		"id": "tower_dark_2", "name": "暗·腐蝕", "cost": 8, "requires": "tower_dark_1",
		"desc": "降低敵人抗性", "effects": {}, "grants": ["tower_dark_mastery"],
	},
	{
		"id": "tower_enh_armorpen_1", "name": "破刃", "cost": 3, "requires": "root",
		"desc": "無視 30% 減傷", "effects": {}, "grants": ["enh_armorpen"],
	},
	{
		"id": "tower_enh_armorpen_2", "name": "破刃·精英", "cost": 6, "requires": "tower_enh_armorpen_1",
		"desc": "對精英 +25% 傷害", "effects": {}, "grants": ["enh_armorpen_mastery"],
	},
	{
		"id": "tower_enh_knockback_1", "name": "擊退", "cost": 3, "requires": "root",
		"desc": "每次擊退 0.8 公尺", "effects": {}, "grants": ["enh_knockback"],
	},
	{
		"id": "tower_enh_knockback_2", "name": "擊退·撞牆", "cost": 5, "requires": "tower_enh_knockback_1",
		"desc": "撞牆額外傷害", "effects": {}, "grants": ["enh_knockback_mastery"],
	},
	{
		"id": "tower_enh_pierce_1", "name": "穿透", "cost": 4, "requires": "root",
		"desc": "穿透 1 個目標", "effects": {}, "grants": ["enh_pierce"],
	},
	{
		"id": "tower_enh_pierce_2", "name": "穿透·不衰減", "cost": 6, "requires": "tower_enh_pierce_1",
		"desc": "穿透不衰減", "effects": {}, "grants": ["enh_pierce_mastery"],
	},
	{
		"id": "tower_enh_multi_1", "name": "數量", "cost": 5, "requires": "root",
		"desc": "每發 2 箭", "effects": {}, "grants": ["enh_multi"],
	},
	{
		"id": "tower_enh_multi_2", "name": "數量·分裂", "cost": 8, "requires": "tower_enh_multi_1",
		"desc": "分裂成 3 箭", "effects": {}, "grants": ["enh_multi_mastery"],
	},
	{
		"id": "tower_dmg_1", "name": "塔傷 I", "cost": 3, "requires": "root",
		"desc": "傷害 +15%", "effects": {"tower_damage_pct": 0.15}, "grants": [],
	},
	{
		"id": "tower_dmg_2", "name": "塔傷 II", "cost": 5, "requires": "tower_dmg_1",
		"desc": "傷害 +15%", "effects": {"tower_damage_pct": 0.15}, "grants": [],
	},
	{
		"id": "tower_rate_1", "name": "塔速 I", "cost": 3, "requires": "root",
		"desc": "射速 +12%", "effects": {"tower_fire_rate_pct": 0.12}, "grants": [],
	},
	{
		"id": "tower_rate_2", "name": "塔速 II", "cost": 5, "requires": "tower_rate_1",
		"desc": "射速 +12%", "effects": {"tower_fire_rate_pct": 0.12}, "grants": [],
	},
	{
		"id": "tower_range_1", "name": "塔距 I", "cost": 3, "requires": "root",
		"desc": "射程 +1 公尺", "effects": {"tower_range_flat": 1.0}, "grants": [],
	},
	{
		"id": "tower_range_2", "name": "塔距 II", "cost": 5, "requires": "tower_range_1",
		"desc": "射程 +1 公尺", "effects": {"tower_range_flat": 1.0}, "grants": [],
	},

	# --- 主幹三：兵營（14 節點）---
	{
		"id": "barrack_count_1", "name": "兵營 I", "cost": 5, "requires": "root",
		"desc": "1 座兵營", "effects": {}, "grants": ["barrack_1"],
	},
	{
		"id": "barrack_count_2", "name": "兵營 II", "cost": 9, "requires": "barrack_count_1",
		"desc": "2 座兵營", "effects": {}, "grants": ["barrack_2"],
	},
	{
		"id": "barrack_troops_1", "name": "兵力 I", "cost": 4, "requires": "root",
		"desc": "每營上限 2 名", "effects": {}, "grants": ["barrack_troops_1"],
	},
	{
		"id": "barrack_troops_2", "name": "兵力 II", "cost": 7, "requires": "barrack_troops_1",
		"desc": "每營上限 3 名", "effects": {}, "grants": ["barrack_troops_2"],
	},
	{
		"id": "barrack_respawn_1", "name": "重生 I", "cost": 3, "requires": "root",
		"desc": "重生 5 秒", "effects": {}, "grants": ["barrack_respawn_1"],
	},
	{
		"id": "barrack_respawn_2", "name": "重生 II", "cost": 6, "requires": "barrack_respawn_1",
		"desc": "重生 3 秒", "effects": {}, "grants": ["barrack_respawn_2"],
	},
	{
		"id": "barrack_sword_1", "name": "劍士", "cost": 3, "requires": "root",
		"desc": "守軍生命 +30%、攻擊 +25%", "effects": {}, "grants": ["unit_sword"],
	},
	{
		"id": "barrack_sword_2", "name": "劍士·嘲諷", "cost": 6, "requires": "barrack_sword_1",
		"desc": "生命/攻擊再 +20%，攔截範圍擴大", "effects": {}, "grants": ["unit_sword_mastery"],
	},
	{
		"id": "barrack_archer_1", "name": "弓手", "cost": 4, "requires": "root",
		"desc": "遠程輸出（後續版本）", "effects": {}, "grants": ["unit_archer"], "implemented": false,
	},
	{
		"id": "barrack_archer_2", "name": "弓手·穿透", "cost": 7, "requires": "barrack_archer_1",
		"desc": "穿透射擊（後續版本）", "effects": {}, "grants": ["unit_archer_mastery"], "implemented": false,
	},
	{
		"id": "barrack_spear_1", "name": "槍兵", "cost": 4, "requires": "root",
		"desc": "同時攔 2 人（後續版本）", "effects": {}, "grants": ["unit_spear"], "implemented": false,
	},
	{
		"id": "barrack_spear_2", "name": "槍兵·攔 3", "cost": 7, "requires": "barrack_spear_1",
		"desc": "同時攔 3 人（後續版本）", "effects": {}, "grants": ["unit_spear_mastery"], "implemented": false,
	},
	{
		"id": "barrack_hp_1", "name": "兵營本體 I", "cost": 3, "requires": "root",
		"desc": "兵 HP +20%", "effects": {}, "grants": ["barrack_hp_1"],
	},
	{
		"id": "barrack_hp_2", "name": "兵營本體 II", "cost": 5, "requires": "barrack_hp_1",
		"desc": "兵 HP 再 +35%", "effects": {}, "grants": ["barrack_hp_2"],
	},

	# --- 主幹四：光環（13 節點）---
	{
		"id": "aura_heal_1", "name": "癒合光環", "cost": 4, "requires": "root",
		"desc": "英雄每秒回 2 生命", "effects": {}, "grants": ["aura_heal"],
	},
	{
		"id": "aura_heal_2", "name": "癒合·精通", "cost": 6, "requires": "aura_heal_1",
		"desc": "回血量 +2、半徑 +2m", "effects": {}, "grants": ["aura_heal_mastery"],
	},
	{
		"id": "aura_might_1", "name": "銳鋒光環", "cost": 5, "requires": "root",
		"desc": "英雄與塔傷害 +10%", "effects": {}, "grants": ["aura_might"],
	},
	{
		"id": "aura_might_2", "name": "銳鋒·精通", "cost": 8, "requires": "aura_might_1",
		"desc": "對精英額外 +15%", "effects": {}, "grants": ["aura_might_mastery"],
	},
	{
		"id": "aura_frost_1", "name": "霜息光環", "cost": 4, "requires": "root",
		"desc": "敵人移速 -15%", "effects": {}, "grants": ["aura_frost"],
	},
	{
		"id": "aura_frost_2", "name": "霜息·精通", "cost": 7, "requires": "aura_frost_1",
		"desc": "減速加深至 -25%", "effects": {}, "grants": ["aura_frost_mastery"],
	},
	{
		"id": "aura_break_1", "name": "破甲光環", "cost": 6, "requires": "root",
		"desc": "敵人受到傷害 +10%", "effects": {}, "grants": ["aura_break"],
	},
	{
		"id": "aura_break_2", "name": "破甲·精通", "cost": 9, "requires": "aura_break_1",
		"desc": "對首領同樣生效", "effects": {}, "grants": ["aura_break_mastery"],
	},
	{
		"id": "aura_guard_1", "name": "堅壁光環", "cost": 4, "requires": "root",
		"desc": "塔與兵受到傷害 -15%", "effects": {}, "grants": ["aura_guard"],
	},
	{
		"id": "aura_guard_2", "name": "堅壁·精通", "cost": 7, "requires": "aura_guard_1",
		"desc": "水晶也獲得減傷", "effects": {}, "grants": ["aura_guard_mastery"],
	},
	{
		"id": "aura_focus_1", "name": "專注光環", "cost": 4, "requires": "root",
		"desc": "塔攻速 +12%", "effects": {}, "grants": ["aura_focus"],
	},
	{
		"id": "aura_focus_2", "name": "專注·精通", "cost": 7, "requires": "aura_focus_1",
		"desc": "兵攻速 +12%", "effects": {}, "grants": ["aura_focus_mastery"],
	},
	{
		"id": "aura_resonance", "name": "光環共振", "cost": 8, "requires": "aura_heal_1",
		"desc": "半徑衰減 -25% → -15%", "effects": {}, "grants": ["aura_resonance"],
	},

	# --- 主幹五：主動技能（13 節點）---
	{
		"id": "skill_slot_1", "name": "技能槽 I", "cost": 5, "requires": "root",
		"desc": "可用 2 個技能", "effects": {}, "grants": ["skill_slot_2"],
	},
	{
		"id": "skill_slot_2", "name": "技能槽 II", "cost": 9, "requires": "skill_slot_1",
		"desc": "可用 3 個技能", "effects": {}, "grants": ["skill_slot_3"],
	},
	{
		"id": "skill_shock_1", "name": "震盪波", "cost": 5, "requires": "root",
		"desc": "8m 內 300 傷害", "effects": {}, "grants": ["skill_shock"],
	},
	{
		"id": "skill_shock_2", "name": "震盪波·精通", "cost": 8, "requires": "skill_shock_1",
		"desc": "範圍 12m + 擊退", "effects": {}, "grants": ["skill_shock_mastery"],
	},
	{
		"id": "skill_frost_1", "name": "冰封領域", "cost": 6, "requires": "root",
		"desc": "全場定身 1.5 秒", "effects": {}, "grants": ["skill_frost"],
	},
	{
		"id": "skill_frost_2", "name": "冰封·精通", "cost": 9, "requires": "skill_frost_1",
		"desc": "2.5 秒 + 受傷 +20%", "effects": {}, "grants": ["skill_frost_mastery"],
	},
	{
		"id": "skill_wall_1", "name": "晶壁", "cost": 5, "requires": "root",
		"desc": "水晶 400 護盾 5 秒", "effects": {}, "grants": ["skill_wall"],
	},
	{
		"id": "skill_wall_2", "name": "晶壁·精通", "cost": 8, "requires": "skill_wall_1",
		"desc": "護盾期間反彈 20% 傷害", "effects": {}, "grants": ["skill_wall_mastery"],
	},
	{
		"id": "skill_guard_1", "name": "召喚守衛", "cost": 6, "requires": "root",
		"desc": "2 名臨時守衛 15 秒", "effects": {}, "grants": ["skill_guard"],
	},
	{
		"id": "skill_guard_2", "name": "守衛·精通", "cost": 9, "requires": "skill_guard_1",
		"desc": "3 名 + 更強", "effects": {}, "grants": ["skill_guard_mastery"],
	},
	{
		"id": "skill_frenzy_1", "name": "英雄狂熱", "cost": 6, "requires": "root",
		"desc": "8 秒攻速 +50%、吸血 15%", "effects": {}, "grants": ["skill_frenzy"],
	},
	{
		"id": "skill_frenzy_2", "name": "狂熱·精通", "cost": 9, "requires": "skill_frenzy_1",
		"desc": "12 秒 + 傷害 +30%", "effects": {}, "grants": ["skill_frenzy_mastery"],
	},
	{
		"id": "skill_cooldown", "name": "冷卻共鳴", "cost": 8, "requires": "root",
		"desc": "所有技能冷卻 -20%", "effects": {}, "grants": ["skill_cooldown"],
	},

	# --- 主幹六：元素系統（26 節點）---
	{
		"id": "reaction_fire_wind", "name": "煽焰", "cost": 3, "requires": "root",
		"desc": "火＋風：火傷 +50%，灼燒延長 2 秒", "effects": {}, "grants": ["reaction_fire_wind"],
	},
	{
		"id": "reaction_fire_ice", "name": "融解", "cost": 3, "requires": "root",
		"desc": "火＋冰：立即 80 傷害，目標攻速 -20%", "effects": {}, "grants": ["reaction_fire_ice"],
	},
	{
		"id": "reaction_fire_lightning", "name": "電漿", "cost": 4, "requires": "root",
		"desc": "火＋雷：3m 內 120 範圍傷害", "effects": {}, "grants": ["reaction_fire_lightning"],
	},
	{
		"id": "reaction_fire_poison", "name": "爆燃", "cost": 4, "requires": "root",
		"desc": "火＋毒：4m 內 180 傷害，留火海 3 秒", "effects": {}, "grants": ["reaction_fire_poison"],
	},
	{
		"id": "reaction_fire_light", "name": "淨焰", "cost": 3, "requires": "root",
		"desc": "火＋光：灼燒期間敵人無法回血", "effects": {}, "grants": ["reaction_fire_light"],
	},
	{
		"id": "reaction_fire_dark", "name": "焦土", "cost": 4, "requires": "root",
		"desc": "火＋暗：地面 5 秒焦土，每秒 30 傷", "effects": {}, "grants": ["reaction_fire_dark"],
	},
	{
		"id": "reaction_wind_ice", "name": "霜爆", "cost": 3, "requires": "root",
		"desc": "風＋冰：凍結 1 秒並擊退 2m", "effects": {}, "grants": ["reaction_wind_ice"],
	},
	{
		"id": "reaction_wind_lightning", "name": "風暴", "cost": 3, "requires": "root",
		"desc": "風＋雷：雷傷連鎖 3 個目標", "effects": {}, "grants": ["reaction_wind_lightning"],
	},
	{
		"id": "reaction_wind_poison", "name": "毒霧", "cost": 3, "requires": "root",
		"desc": "風＋毒：毒擴散 4m，全體中毒", "effects": {}, "grants": ["reaction_wind_poison"],
	},
	{
		"id": "reaction_wind_light", "name": "聖風", "cost": 3, "requires": "root",
		"desc": "風＋光：驅散增益，我方加速 3 秒", "effects": {}, "grants": ["reaction_wind_light"],
	},
	{
		"id": "reaction_wind_dark", "name": "裂隙", "cost": 4, "requires": "root",
		"desc": "風＋暗：吸附 3m 敵人 1 秒，60 傷害", "effects": {}, "grants": ["reaction_wind_dark"],
	},
	{
		"id": "reaction_ice_lightning", "name": "導電", "cost": 3, "requires": "root",
		"desc": "冰＋雷：凍結中傷害 ×2，麻痺 1.5 秒", "effects": {}, "grants": ["reaction_ice_lightning"],
	},
	{
		"id": "reaction_ice_poison", "name": "凍毒", "cost": 3, "requires": "root",
		"desc": "冰＋毒：減速至 50%，中毒時間 ×2", "effects": {}, "grants": ["reaction_ice_poison"],
	},
	{
		"id": "reaction_ice_light", "name": "折射", "cost": 3, "requires": "root",
		"desc": "冰＋光：傷害分裂至 2 個額外目標", "effects": {}, "grants": ["reaction_ice_light"],
	},
	{
		"id": "reaction_ice_dark", "name": "寒寂", "cost": 4, "requires": "root",
		"desc": "冰＋暗：凍結 2 秒，期間受傷 +30%", "effects": {}, "grants": ["reaction_ice_dark"],
	},
	{
		"id": "reaction_lightning_poison", "name": "痺毒", "cost": 3, "requires": "root",
		"desc": "雷＋毒：麻痺期間中毒不中斷", "effects": {}, "grants": ["reaction_lightning_poison"],
	},
	{
		"id": "reaction_lightning_light", "name": "聖裁", "cost": 4, "requires": "root",
		"desc": "雷＋光：對暗 300 傷害，其他 100", "effects": {}, "grants": ["reaction_lightning_light"],
	},
	{
		"id": "reaction_lightning_dark", "name": "暗雷", "cost": 3, "requires": "root",
		"desc": "雷＋暗：3m 內暈眩 1.2 秒", "effects": {}, "grants": ["reaction_lightning_dark"],
	},
	{
		"id": "reaction_poison_light", "name": "淨化", "cost": 3, "requires": "root",
		"desc": "毒＋光：中毒傷害轉為治療水晶", "effects": {}, "grants": ["reaction_poison_light"],
	},
	{
		"id": "reaction_poison_dark", "name": "瘟疫", "cost": 4, "requires": "root",
		"desc": "毒＋暗：擊殺時把毒傳給 2 個敵人", "effects": {}, "grants": ["reaction_poison_dark"],
	},
	{
		"id": "reaction_light_dark", "name": "湮滅", "cost": 4, "requires": "root",
		"desc": "光＋暗：5m 內 200 真實傷害", "effects": {}, "grants": ["reaction_light_dark"],
	},
	{
		"id": "element_pen_1", "name": "抗性穿透 I", "cost": 6, "requires": "root",
		"desc": "無視敵人 15% 抗性", "effects": {}, "grants": ["resist_pen_1"],
	},
	{
		"id": "element_pen_2", "name": "抗性穿透 II", "cost": 10, "requires": "element_pen_1",
		"desc": "無視敵人 30% 抗性", "effects": {}, "grants": ["resist_pen_2"],
	},
	{
		"id": "element_mastery_1", "name": "反應精通 I", "cost": 5, "requires": "root",
		"desc": "反應傷害 +15%", "effects": {}, "grants": ["reaction_mastery_1"],
	},
	{
		"id": "element_mastery_2", "name": "反應精通 II", "cost": 8, "requires": "element_mastery_1",
		"desc": "反應傷害 +30%", "effects": {}, "grants": ["reaction_mastery_2"],
	},
	{
		"id": "element_resonance", "name": "元素共鳴", "cost": 9, "requires": "root",
		"desc": "反應後返還 30% 狀態時間", "effects": {}, "grants": ["element_resonance"],
	},

	# --- 主幹七：經濟與塔位（14 節點）---
	{
		"id": "econ_essence_1", "name": "精華收益 I", "cost": 3, "requires": "root",
		"desc": "結算精華 +10%", "effects": {"essence_gain_pct": 0.10}, "grants": [],
	},
	{
		"id": "econ_essence_2", "name": "精華收益 II", "cost": 6, "requires": "econ_essence_1",
		"desc": "結算精華 +20%", "effects": {"essence_gain_pct": 0.20}, "grants": [],
	},
	{
		"id": "econ_essence_3", "name": "精華收益 III", "cost": 10, "requires": "econ_essence_2",
		"desc": "結算精華 +30%", "effects": {"essence_gain_pct": 0.30}, "grants": [],
	},
	{
		"id": "econ_gold_1", "name": "金幣掉落 I", "cost": 3, "requires": "root",
		"desc": "擊殺金幣 +20%", "effects": {}, "grants": ["gold_drop_1"],
	},
	{
		"id": "econ_gold_2", "name": "金幣掉落 II", "cost": 6, "requires": "econ_gold_1",
		"desc": "擊殺金幣 +35%", "effects": {}, "grants": ["gold_drop_2"],
	},
	{
		"id": "econ_startgold_1", "name": "初始金幣 I", "cost": 3, "requires": "root",
		"desc": "開局 30 金幣", "effects": {}, "grants": ["start_gold_1"],
	},
	{
		"id": "econ_startgold_2", "name": "初始金幣 II", "cost": 6, "requires": "econ_startgold_1",
		"desc": "開局 60 金幣", "effects": {}, "grants": ["start_gold_2"],
	},
	{
		"id": "econ_discount_1", "name": "商店折扣 I", "cost": 4, "requires": "root",
		"desc": "商品價格 -15%", "effects": {}, "grants": ["shop_discount_1"],
	},
	{
		"id": "econ_discount_2", "name": "商店折扣 II", "cost": 7, "requires": "econ_discount_1",
		"desc": "商品價格 -25%", "effects": {}, "grants": ["shop_discount_2"],
	},
	{
		"id": "econ_stock", "name": "商品擴充", "cost": 5, "requires": "root",
		"desc": "商店每次多 1 件商品", "effects": {}, "grants": ["shop_stock"],
	},
	{
		"id": "econ_shield", "name": "開局護盾", "cost": 6, "requires": "root",
		"desc": "開局水晶護盾 200", "effects": {"crystal_shield_flat": 200.0}, "grants": ["start_shield"],
	},
	{
		"id": "econ_skill_slot", "name": "額外技能槽", "cost": 8, "requires": "root",
		"desc": "技能槽 +1", "effects": {}, "grants": ["skill_slot_extra"],
	},
	{
		"id": "econ_tower_slot", "name": "額外塔座", "cost": 10, "requires": "root",
		"desc": "附屬箭塔上限 +1", "effects": {"tower_limit_flat": 1.0}, "grants": [],
	},
	{
		"id": "econ_mercenary", "name": "雇傭英雄", "cost": 7, "requires": "root",
		"desc": "商店可買援軍助陣 1 波", "effects": {}, "grants": ["mercenary"],
	},

	# --- 主幹八：局內事件（7 節點）---
	{
		"id": "event_freq", "name": "事件頻率", "cost": 5, "requires": "root",
		"desc": "每 3 波 → 每 2 波", "effects": {}, "grants": ["event_freq"],
	},
	{
		"id": "event_rarity", "name": "稀有提升", "cost": 7, "requires": "root",
		"desc": "稀有 +15%、傳說 +5% 機率", "effects": {}, "grants": ["event_rarity"],
	},
	{
		"id": "event_preview", "name": "事件預覽", "cost": 4, "requires": "root",
		"desc": "開波前顯示下一個事件", "effects": {}, "grants": ["event_preview"],
	},
	{
		"id": "event_reward", "name": "事件收益", "cost": 6, "requires": "root",
		"desc": "事件獎勵 +25%", "effects": {}, "grants": ["event_reward"],
	},
	{
		"id": "event_immunity", "name": "負面免疫", "cost": 8, "requires": "root",
		"desc": "每局首次負面事件自動無效", "effects": {}, "grants": ["event_immunity"],
	},
	{
		"id": "event_expand", "name": "事件擴充", "cost": 6, "requires": "root",
		"desc": "事件池 +2 個新事件", "effects": {}, "grants": ["event_expand"],
	},
	{
		"id": "event_chain", "name": "連鎖事件", "cost": 4, "requires": "root",
		"desc": "連續選同類事件得額外獎勵", "effects": {}, "grants": ["event_chain"],
	},

	# --- 主幹九：軍械庫（13 節點）---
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
