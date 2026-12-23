extends Node
## 雙天賦星盤無頭驗收探針：由 tools/talent_probe.tscn 啟動，跑完自動 quit。
## 只暫存並還原 user://meta.cfg，不改動玩家既有存檔。

const BACKUP_PATH := "user://talent_probe_meta_backup.cfg"
const SAVE_PATH := "user://meta.cfg"

var _pass := 0
var _fail := 0


class CrystalStub extends Node2D:
	var world_pos := Vector2.ZERO


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[TALENT PASS] %s" % label)
	else:
		_fail += 1
		print("[TALENT FAIL] %s %s" % [label, detail])


func _ready() -> void:
	var had_save := FileAccess.file_exists(SAVE_PATH)
	if had_save:
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var backup := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
		backup.store_string(f.get_as_text())
		backup.close()
		f.close()
	run(had_save)


func run(had_save: bool) -> void:
	_check("TalentTree 樹清單", TalentTree.tree_ids().size() == 2)
	_check("水晶星盤節點數", TalentTree.nodes("crystal").size() == 175)
	_check("英雄星盤節點數", TalentTree.nodes("hero").size() == 58)
	var incr_count := 0
	for n in TalentTree.nodes("crystal"):
		if String(n["branch"]) == "incr":
			incr_count += 1
	_check("增量樞紐數", incr_count == 30)
	_check("既有水晶節點保留", TalentTree.node_data("crystal", "core_hp_1")["cost"] == 2)
	_check("既有機制 flag 保留", CrystalTree.node_data("armory_slot_1") != null)
	_check("起點已點亮", Meta.rank_of("crystal", "root") == 1 and Meta.rank_of("hero", "hero_root") == 1)

	Meta.reset_tree("crystal")
	Meta.reset_tree("hero")
	Meta.essence = 100
	Meta.hero_points = 20
	_check("樹切換可點亮", Meta.can_rank_up("crystal", "core_hp_1"))
	_check("增量樞紐前置未滿不可點", not Meta.can_rank_up("crystal", "incr_core_hp"))

	_check("點亮堅岩 I", Meta.rank_up("crystal", "core_hp_1"))
	_check("水晶生命 +300", is_equal_approx(Meta.bonus_flat("crystal_hp"), 300.0))
	_check("增量樞紐解鎖", Meta.can_rank_up("crystal", "incr_core_hp"))
	_check("增量第 1 級", Meta.rank_up("crystal", "incr_core_hp"))
	_check("增量第 2 級成本遞增", TalentTree.cost_of(TalentTree.node_data("crystal", "incr_core_hp"), 1) == 6)
	_check("增量第 2 級", Meta.rank_up("crystal", "incr_core_hp"))
	_check("增量疊加生效 (300+240)", is_equal_approx(Meta.bonus_flat("crystal_hp"), 540.0))
	_check("進度等級", Meta.rank_of("crystal", "incr_core_hp") == 2)

	_check("英雄力量第 1 級", Meta.rank_up("hero", "stat_str_1"))
	_check("英雄天賦計入 Balance", is_equal_approx(Meta.bonus_pct("hero_damage"), 0.02))
	_check("英雄點數扣減", Meta.hero_points == 19)

	# 佈局資料完整性（放射佈局覆蓋全部節點、自檢無重疊/越界）
	var lay := TalentTree.layout("crystal")
	var hlay := TalentTree.layout("hero")
	_check("水晶佈局覆蓋全部節點", (lay.get("nodes", {}) as Dictionary).size() == 175)
	_check("英雄佈局覆蓋全部節點", (hlay.get("nodes", {}) as Dictionary).size() == 58)
	_check("水晶佈局自檢無衝突", ((lay.get("stats", {}) as Dictionary).get("issues", []) as Array).is_empty())
	_check("英雄佈局自檢無衝突", ((hlay.get("stats", {}) as Dictionary).get("issues", []) as Array).is_empty())
	_check("五大星域定義", TalentTree.visual_branches("crystal").size() == 5)
	_check("英雄四大星域定義", TalentTree.visual_branches("hero").size() == 4)
	var kinds := {}
	for n in TalentTree.nodes("crystal"):
		var k := TalentTree.kind_of("crystal", String(n["id"]))
		kinds[k] = int(kinds.get(k, 0)) + 1
	_check("節點類型齊全(核心/主幹/普通/關鍵/增量)", kinds.has("core") and kinds.has("trunk") and kinds.has("normal") and kinds.has("key") and kinds.has("increment"), str(kinds))

	# 英雄星盤：類型、專屬徽章與素材、主題切換
	_check("英雄核心類型", TalentTree.kind_of("hero", "hero_root") == "core")
	_check("英雄關鍵節點(質變/四維終階)", TalentTree.kind_of("hero", "mast_chain") == "key" and TalentTree.kind_of("hero", "stat_str_3") == "key")
	_check("英雄主幹/普通類型", TalentTree.kind_of("hero", "stat_str_1") == "trunk" and TalentTree.kind_of("hero", "stat_str_2") == "normal")
	var hkinds := {}
	for n in TalentTree.nodes("hero"):
		var hk := TalentTree.kind_of("hero", String(n["id"]))
		hkinds[hk] = int(hkinds.get(hk, 0)) + 1
	_check("英雄類型分佈(核心1/關鍵13/主幹14/普通30)", int(hkinds.get("core", 0)) == 1 and int(hkinds.get("key", 0)) == 13 and int(hkinds.get("trunk", 0)) == 14 and int(hkinds.get("normal", 0)) == 30, str(hkinds))
	_check("英雄四星域附專屬徽章", String(TalentTree.branch_def("hero", "stat").get("icon", "")) == "badge_stat.png" and String(TalentTree.branch_def("hero", "mast").get("icon", "")) == "badge_mast.png")
	var hero_assets_ok := TalentStyle.tex("hero_core.png") != null
	for hb in ["stat", "act", "pass", "mast"]:
		hero_assets_ok = hero_assets_ok and TalentStyle.tex("badge_%s.png" % hb) != null
		for hk2 in ["normal", "trunk", "key"]:
			hero_assets_ok = hero_assets_ok and TalentStyle.node_tex(hk2, hb, "lit", "hero") != null
	_check("英雄專屬素材齊全(核心/四徽章/三類節點)", hero_assets_ok)
	_check("英雄核心與水晶核心貼圖不同", TalentStyle.core_tex("hero") != TalentStyle.core_tex("crystal") and TalentStyle.core_tex("hero") != null)
	_check("英雄核心類型名稱", TalentStyle.kind_name("core", "hero") == "英雄紋章" and TalentStyle.kind_name("core", "crystal") == "水晶核心")
	_check("英雄節點貼圖不借用晶核家族", TalentStyle.node_tex("trunk", "stat", "lit", "hero") != TalentStyle.node_tex("trunk", "core", "lit", "crystal"))

	var panel := TalentPanel.new()
	add_child(panel)
	panel.open("crystal")
	_check("星盤面板開啟水晶", panel.visible and panel.current_tree == "crystal")
	var chart: TalentChart = panel.call("debug_chart")
	chart.cam_zoom = 0.4
	_check("遠景預設收合子組", not chart.is_cluster_open("core_hp"))
	chart.open_cluster("core_hp")
	_check("可展開子組", chart.is_cluster_open("core_hp"))
	panel.set_tree("hero")
	_check("星盤面板切換英雄", panel.current_tree == "hero")
	_check("英雄星盤子組常駐展開(不收起)", chart.is_cluster_open("stat_str") and chart.is_cluster_open("act_charge"))
	panel.call("debug_set_show_all", true)
	_check("英雄全圖 58 節點可見", chart.visible_records().size() == 58, "vis=%d" % chart.visible_records().size())
	panel.call("debug_set_show_all", false)
	panel.set_tree("crystal")
	panel.call("debug_set_show_all", true)
	_check("全圖模式全部節點可見", chart.visible_records().size() == 175, "vis=%d" % chart.visible_records().size())
	panel.call("debug_set_show_all", false)
	panel.close()
	panel.queue_free()

	var refund := Meta.reset_tree("crystal")
	_check("重設全額退還", refund == 12 and Meta.essence == 100, "refund=%d essence=%d" % [refund, Meta.essence])
	_check("重設後水晶加成歸零", is_equal_approx(Meta.bonus_flat("crystal_hp"), 0.0))
	_check("重設後起點仍在", Meta.rank_of("crystal", "root") == 1)

	Meta.reset_tree("hero")
	_check("英雄重設退還", Meta.hero_points == 20 and is_equal_approx(Meta.bonus_pct("hero_damage"), 0.0))

	# 成本階梯 / 一次購買可負擔等級 / 返還預覽
	Meta.reset_tree("crystal")
	Meta.essence = 50
	_check("重置後返還預覽為 0", Meta.reset_refund("crystal") == 0)
	Meta.rank_up("crystal", "core_hp_1")
	var ladder := 0
	for r in 5:
		ladder += TalentTree.cost_of(TalentTree.node_data("crystal", "incr_core_hp"), r)
	_check("增量成本階梯 4/6/8/10/12", ladder == 40, "ladder=%d" % ladder)
	var n_bought := Meta.buy_affordable("crystal", "incr_core_hp")
	_check("一次購買直達滿級", n_bought == 5 and Meta.rank_of("crystal", "incr_core_hp") == 5, "n=%d rank=%d" % [n_bought, Meta.rank_of("crystal", "incr_core_hp")])
	_check("滿級原因", TalentTree.block_reason("crystal", "incr_core_hp", Meta.talent_ranks["crystal"], Meta.essence) == "已達等級上限")
	_check("餘額不足原因", TalentTree.block_reason("crystal", "core_regen_1", Meta.talent_ranks["crystal"], 0) != "")
	var preview_refund := Meta.reset_refund("crystal")
	_check("返還預覽=實際(42)", preview_refund == 42 and Meta.reset_tree("crystal") == 42 and Meta.essence == 50, "preview=%d essence=%d" % [preview_refund, Meta.essence])
	# 舊存檔欄位遷移：僅有 unlocked 時仍可讀
	Meta.talent_ranks = {"crystal": {"core_hp_1": 1}, "hero": {}}
	_check("舊格式等級表相容", Meta.rank_of("crystal", "core_hp_1") == 1 and TalentTree.is_visible("crystal", "core_hp_2", {"core_hp_1": 1}, false))

	# --- 戰鬥接入：30 增量鍵 → Balance / Meta 通道 ---
	Meta.talent_ranks = {"crystal": {"root": 1}, "hero": {"hero_root": 1}}
	Balance.run_bonus.clear()
	Balance.reset_run()
	var incr_nodes := {}
	for n in TalentTree.nodes("crystal"):
		var ep: Dictionary = n.get("effects_per_rank", {})
		if not ep.is_empty():
			incr_nodes[String(n["id"])] = ep
			(Meta.talent_ranks["crystal"] as Dictionary)[String(n["id"])] = 1
	_check("30 個增量樞紐皆已建檔", incr_nodes.size() == 30)
	var incr_wired := 0
	for id in incr_nodes:
		for k in (incr_nodes[id] as Dictionary):
			var key := String(k)
			var v := float(incr_nodes[id][k])
			if key.ends_with("_flat"):
				if is_equal_approx(Meta.bonus_flat(key.substr(0, key.length() - 5)), v):
					incr_wired += 1
			elif key.ends_with("_pct"):
				if is_equal_approx(Meta.bonus_pct(key.substr(0, key.length() - 4)), v):
					incr_wired += 1
	_check("30 增量鍵全部經 Meta 匯總", incr_wired == 30, "wired=%d" % incr_wired)
	_check("增量接入：晶核生命 1200+120", is_equal_approx(Balance.value("crystal_hp"), 1320.0), str(Balance.value("crystal_hp")))
	_check("增量接入：晶核護盾 +40", is_equal_approx(Balance.value("crystal_shield"), 40.0))
	_check("增量接入：晶核韌性 +3s", is_equal_approx(Balance.value("crystal_collapse_time"), 33.0))
	_check("增量接入：塔傷/塔速/塔距/塔上限", is_equal_approx(Balance.total_pct("tower_damage"), 0.04) and is_equal_approx(Balance.value("tower_fire_rate"), 1.03) and is_equal_approx(Balance.value("tower_range"), 12.3) and is_equal_approx(Balance.value("tower_limit"), 5.0))
	_check("增量接入：塔暴/塔彈", is_equal_approx(Balance.total_pct("tower_crit_chance"), 0.02) and is_equal_approx(Meta.bonus_flat("tower_projectiles"), 1.0))
	_check("增量接入：兵營兵力/補員/攔截", is_equal_approx(Meta.bonus_flat("barrack_troops"), 1.0) and is_equal_approx(Meta.bonus_flat("barrack_respawn"), -0.4) and is_equal_approx(Meta.bonus_flat("barrack_block"), 1.0))
	_check("增量接入：冷卻/穿透/反應/狀態", is_equal_approx(Balance.total_pct("cooldown"), -0.03) and is_equal_approx(Meta.bonus_pct("resist_pen"), 0.03) and is_equal_approx(Meta.bonus_pct("reaction_mastery"), 0.05) and is_equal_approx(Meta.bonus_pct("status_duration"), 0.05))
	_check("增量接入：經濟(精華/金幣/開局/詞綴/品級/事件)", is_equal_approx(Meta.bonus_pct("essence_gain"), 0.04) and is_equal_approx(Meta.bonus_pct("gold_drop"), 0.05) and is_equal_approx(Balance.value("start_gold"), 15.0) and is_equal_approx(Meta.affix_scale(), 1.03) and is_equal_approx(Meta.bonus_pct("drop_grade"), 0.05) and is_equal_approx(Meta.bonus_pct("event_reward"), 0.05))

	# --- 共振光環：半徑/強度/精通行為 ---
	var stub := CrystalStub.new()
	stub.world_pos = Vector2.ZERO
	stub.add_to_group("crystal")
	add_child(stub)
	Meta.talent_ranks["crystal"] = {"root": 1, "aura_heal_1": 1}
	_check("光環基礎：半徑 8 / 治療 2", is_equal_approx(Aura.radius(), 8.0) and is_equal_approx(Aura.heal_per_sec(Vector2.ZERO), 2.0), "r=%.2f heal=%.2f" % [Aura.radius(), Aura.heal_per_sec(Vector2.ZERO)])
	Meta.talent_ranks["crystal"] = {
		"root": 1, "aura_heal_1": 1, "aura_heal_2": 1, "aura_might_1": 1, "aura_might_2": 1,
		"aura_frost_1": 1, "aura_frost_2": 1, "aura_break_1": 1, "aura_break_2": 1,
		"aura_guard_1": 1, "aura_guard_2": 1, "aura_focus_1": 1, "aura_focus_2": 1,
		"aura_resonance": 1, "incr_res_aura_radius": 5, "incr_res_aura_power": 5,
	}
	var exp_radius: float = (8.0 + 1.25 + 2.0) * pow(0.85, 5.0)
	_check("光環半徑(增量+精通+共振衰減)", is_equal_approx(Aura.radius(), exp_radius), "r=%.3f exp=%.3f" % [Aura.radius(), exp_radius])
	_check("光環強度 +15%", is_equal_approx(Aura.power(), 1.15))
	_check("癒合·精通 4×1.15", is_equal_approx(Aura.heal_per_sec(Vector2.ZERO), 4.0 * 1.15))
	_check("銳鋒 10%×1.15 / 首領追加 15%×1.15", is_equal_approx(Aura.might_mult(Vector2.ZERO), 1.0 + 0.10 * 1.15) and is_equal_approx(Aura.might_boss_bonus(Vector2.ZERO), 1.0 + 0.15 * 1.15))
	_check("霜息 -25%×1.15", is_equal_approx(Aura.frost_mult(Vector2.ZERO), 1.0 - 0.25 * 1.15))
	_check("破甲 10%×1.15（含首領）", is_equal_approx(Aura.break_mult(Vector2.ZERO, 8), 1.0 + 0.10 * 1.15))
	_check("堅壁：塔兵 -15%×1.15、水晶 -15%×1.15", is_equal_approx(Aura.guard_taken_mult(Vector2.ZERO), 1.0 - 0.15 * 1.15) and is_equal_approx(Aura.crystal_taken_mult(Vector2.ZERO), 1.0 - 0.15 * 1.15))
	_check("專注：塔 +12%×1.15、兵需精通", is_equal_approx(Aura.focus_mult(Vector2.ZERO), 1.0 + 0.12 * 1.15) and is_equal_approx(Aura.focus_mult(Vector2.ZERO, true), 1.0 + 0.12 * 1.15))
	_check("光環範圍判定", Aura.in_range(Vector2.ZERO) and not Aura.in_range(Vector2(50, 0)))

	# --- 英雄星盤：效果鍵與主動技能接入 ---
	Meta.talent_ranks["crystal"] = {"root": 1}
	Meta.talent_ranks["hero"] = {
		"hero_root": 1,
		"act_charge_1": 1, "act_charge_2": 1, "act_charge_3": 1, "act_charge_4": 1, "act_charge_5": 1,
		"act_warcry_1": 1, "act_warcry_2": 1, "act_warcry_3": 1, "act_warcry_4": 1, "act_warcry_5": 1,
		"act_whirl_1": 1, "act_whirl_2": 1, "act_whirl_3": 1, "act_whirl_4": 1, "act_whirl_5": 1,
		"pass_pen_1": 1, "pass_pen_2": 1, "pass_pen_3": 1,
		"pass_blood_1": 1, "pass_blood_2": 1, "pass_blood_3": 1,
		"pass_iron_1": 1, "pass_iron_2": 1, "pass_iron_3": 1,
		"pass_loot_1": 1, "pass_loot_2": 1, "pass_loot_3": 1,
		"mast_chain": 1, "mast_execute": 1, "mast_parry": 1, "mast_dash": 1,
		"mast_taunt": 1, "mast_storm": 1, "mast_guard": 1, "mast_relic": 1,
	}
	_check("英雄鍵：吸血/衝鋒/旋風/破甲/減傷", is_equal_approx(Balance.total_pct("lifesteal"), 0.06) and is_equal_approx(Balance.total_pct("charge_damage"), 1.0) and is_equal_approx(Balance.total_pct("whirl_damage"), 0.9) and is_equal_approx(Balance.total_pct("armor_pen"), 0.45) and is_equal_approx(Balance.total_pct("hero_damage_taken"), -0.25), "ls=%.3f cd=%.2f wd=%.2f pen=%.2f dt=%.2f" % [Balance.total_pct("lifesteal"), Balance.total_pct("charge_damage"), Balance.total_pct("whirl_damage"), Balance.total_pct("armor_pen"), Balance.total_pct("hero_damage_taken")])
	_check("英雄鍵：戰吼時長/尋寶掉落", is_equal_approx(Balance.total_pct("warcry_duration"), 0.5) and is_equal_approx(Balance.total_pct("equipment_drop"), 0.3) and is_equal_approx(Balance.total_pct("gold_drop"), 0.3))
	_check("英雄 grants：主動與質變", Meta.has_feature("hero_act_charge") and Meta.has_feature("hero_act_warcry") and Meta.has_feature("hero_act_whirl") and Meta.has_feature("hero_mast_chain") and Meta.has_feature("hero_mast_execute") and Meta.has_feature("hero_mast_guard") and Meta.has_feature("hero_mast_relic"))

	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	hero.set_world_pos(Vector2(1, 0))
	hero.call("reset_actives")
	_check("衝鋒可施放並位移", hero.cast_charge() and hero.world_pos.distance_to(Vector2(1, 0)) > 1.0, str(hero.world_pos))
	_check("戰吼可施放並進入減傷", hero.cast_warcry() and float(hero.get("_warcry_left")) > 0.0)
	_check("旋風斬可施放並啟動持續傷害", hero.cast_whirl() and float(hero.get("_whirl_left")) > 0.0)
	hero.set("_warcry_left", 0.0)
	hero.set("_parry_cd", 99.0)
	hero.set_world_pos(Vector2.ZERO)
	hero.hp = hero.max_hp
	hero.take_damage(100.0)
	## 鋼鐵/戰吼節點 -25%，守晶護佑（水晶 stub 在 0,0）-20% → 實扣 60
	_check("英雄減傷：鋼鐵 + 守晶護佑", is_equal_approx(hero.max_hp - hero.hp, 60.0), "loss=%.2f" % (hero.max_hp - hero.hp))

	var enemy := Enemy.new()
	add_child(enemy)
	enemy.setup(Enemy.WOLF, 1.0)
	enemy.set_world_pos(Vector2(4, 0))
	enemy.taunt(hero, 3.0)
	_check("戰吼嘲諷：敵人改以英雄為目標", enemy.call("_pick_target") == hero)
	enemy.hp = enemy.max_hp * 0.1
	_check("斬殺：低於 20% 生命傷害 ×2", is_equal_approx(float(hero.call("_execute_damage", enemy, 100.0)), 200.0))
	_check("衝鋒二段：兩次充能", int(hero.call("_charge_max")) == 2)

	# 質變「熟練極意」：天賦效果 ×1.1、英雄屬性 +5%
	(Meta.talent_ranks["hero"] as Dictionary)["mast_mastery"] = 1
	_check("熟練極意：天賦效果 +10%", is_equal_approx(Balance.total_pct("lifesteal"), 0.06 * 1.1), str(Balance.total_pct("lifesteal")))
	_check("熟練極意：英雄屬性 +5%", is_equal_approx(Balance.value("hero_damage"), 22.0 * 1.05), str(Balance.value("hero_damage")))
	enemy.queue_free()
	# 守晶護佑：英雄靠近水晶時水晶也減傷 20%
	var crystal_node := Crystal.new()
	add_child(crystal_node)
	crystal_node.set_world_pos(Vector2.ZERO)
	crystal_node.max_hp = 1000.0
	crystal_node.hp = 1000.0
	crystal_node.shield = 0.0
	crystal_node.take_damage(100.0)
	_check("守晶護佑：水晶近英雄減傷 20%", is_equal_approx(1000.0 - crystal_node.hp, 80.0), "loss=%.1f" % (1000.0 - crystal_node.hp))
	hero.set_world_pos(Vector2(20, 0))
	crystal_node.hp = 1000.0
	crystal_node.take_damage(100.0)
	_check("守晶護佑：英雄遠離無減傷", is_equal_approx(1000.0 - crystal_node.hp, 100.0), "loss=%.1f" % (1000.0 - crystal_node.hp))
	crystal_node.queue_free()
	hero.queue_free()
	stub.queue_free()

	# 還原玩家存檔
	if had_save:
		var src := FileAccess.open(BACKUP_PATH, FileAccess.READ)
		var dst := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		dst.store_string(src.get_as_text())
		dst.close()
		src.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

	print("[TALENT RESULT] %d PASS / %d FAIL" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)
