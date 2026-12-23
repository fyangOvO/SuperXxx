extends Node
## 局外存檔（autoload）：水晶精華、英雄天賦點、雙天賦星盤進度、通關統計。
## 存檔位置 user://meta.cfg，換裝置不會同步；舊存檔的 unlocked 會自動遷移為水晶星盤 rank。

const SAVE_PATH := "user://meta.cfg"
const ESSENCE_WIN_BONUS := 4
const ESSENCE_FLAWLESS_BONUS := 2
const HERO_XP_BASE := 40
const HERO_XP_STEP := 15

var essence := 0
var wins := 0
var best_wave := 0
var last_gain := 0
var unlocked := {"root": true}

## 雙天賦星盤：{ "crystal": {id: rank}, "hero": {id: rank} }
var talent_ranks := {"crystal": {}, "hero": {}}
var hero_points := 0
var hero_level := 1
var hero_xp := 0


func _ready() -> void:
	load_save()
	_ensure_roots()


func _ensure_roots() -> void:
	for tree_id in TalentTree.tree_ids():
		var rid := TalentTree.root_id(tree_id)
		if rid != "":
			var ranks: Dictionary = talent_ranks.get(tree_id, {})
			ranks[rid] = 1
			talent_ranks[tree_id] = ranks
	unlocked["root"] = true


# --- 既有 API（保持簽名，内部改查雙星盤）-----------------------------------

func is_unlocked(id: String) -> bool:
	return rank_of("crystal", id) > 0


func can_unlock(id: String) -> bool:
	return can_rank_up("crystal", id)


func unlock(id: String) -> bool:
	return rank_up("crystal", id)


func has_feature(feature: String) -> bool:
	for tree_id in TalentTree.tree_ids():
		if TalentTree.active_grants(tree_id, talent_ranks.get(tree_id, {})).has(feature):
			return true
	return false


func bonus_flat(key: String) -> float:
	return _sum_effect(key + "_flat")


func bonus_pct(key: String) -> float:
	return _sum_effect(key + "_pct")


# --- 雙天賦星盤 API ---------------------------------------------------------

func rank_of(tree_id: String, id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	return int(ranks.get(id, 0))


func talent_points(tree_id: String) -> int:
	return essence if tree_id == "crystal" else hero_points


func can_rank_up(tree_id: String, id: String) -> bool:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	return TalentTree.can_rank_up(tree_id, id, ranks, talent_points(tree_id))


func rank_up(tree_id: String, id: String) -> bool:
	if not can_rank_up(tree_id, id):
		return false
	var node := TalentTree.node_data(tree_id, id)
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	var current := int(ranks.get(id, 0))
	var cost := TalentTree.cost_of(node, current)
	if tree_id == "crystal":
		essence -= cost
	else:
		hero_points -= cost
	ranks[id] = current + 1
	talent_ranks[tree_id] = ranks
	if tree_id == "crystal":
		unlocked[id] = true
	save_now()
	return true


## 一次購買同一節點多級（例如點擊「購買可負擔等級」），全部成功才寫入存檔。
func rank_up_many(tree_id: String, id: String, count: int) -> int:
	var bought := 0
	for _i in range(maxi(count, 0)):
		if not rank_up(tree_id, id):
			break
		bought += 1
	return bought


## 買到目前精華/天賦點能負擔的最高等級，回傳實際買到的級數。
func buy_affordable(tree_id: String, id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	var count := TalentTree.affordable_ranks(tree_id, id, ranks, talent_points(tree_id))
	if count <= 0:
		return 0
	return rank_up_many(tree_id, id, count)


## 重設可退還的數量（不實際重設，供確認框顯示）。
func reset_refund(tree_id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	var refund := 0
	var rid := TalentTree.root_id(tree_id)
	for node in TalentTree.nodes(tree_id):
		var id := String(node.get("id", ""))
		if id == rid:
			continue
		var rank := int(ranks.get(id, 0))
		if rank > 0:
			refund += TalentTree.total_cost(node, rank)
	return refund


func reset_tree(tree_id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	var refund := 0
	var rid := TalentTree.root_id(tree_id)
	for node in TalentTree.nodes(tree_id):
		var id := String(node.get("id", ""))
		var rank := int(ranks.get(id, 0))
		if rank > 0 and id != rid:
			refund += TalentTree.total_cost(node, rank)
	if refund <= 0:
		return 0
	if tree_id == "crystal":
		essence += refund
		unlocked = {"root": true}
	else:
		hero_points += refund
	talent_ranks[tree_id] = {}
	_ensure_roots()
	save_now()
	return refund


func unlock_count(tree_id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	return ranks.size()


func total_invested(tree_id: String) -> int:
	var ranks: Dictionary = talent_ranks.get(tree_id, {})
	var total := 0
	for node in TalentTree.nodes(tree_id):
		var rank := int(ranks.get(String(node.get("id", "")), 0))
		if rank > 0:
			total += TalentTree.total_cost(node, rank)
	return total


func hero_xp_need() -> int:
	return HERO_XP_BASE + (hero_level - 1) * HERO_XP_STEP


func award_hero_xp(amount: int) -> void:
	if amount <= 0:
		return
	hero_xp += amount
	var leveled := 0
	while hero_xp >= hero_xp_need():
		hero_xp -= hero_xp_need()
		hero_level += 1
		hero_points += 1
		leveled += 1
	if leveled > 0:
		save_now()


# --- 軍械庫（第九主幹）-----------------------------------------------------

const BASE_GEAR_SLOTS := ["weapon"]
const LOCKABLE_GEAR_SLOTS := ["head", "body", "foot", "hand", "leg", "shin", "neck", "cape"]


func has_gear_slot(slot_name: String) -> bool:
	return BASE_GEAR_SLOTS.has(slot_name) or has_feature("gear_" + slot_name)


func gear_slots() -> Array:
	## 目前解鎖的槽位；武器永遠開放，其餘靠軍械庫逐段解鎖。
	var slots := BASE_GEAR_SLOTS.duplicate()
	for slot_name in LOCKABLE_GEAR_SLOTS:
		if has_feature("gear_" + slot_name):
			slots.append(slot_name)
	return slots


func grade_cap() -> int:
	## 可掉落的最高品級索引（0 = 只能普通）。
	var cap := 0
	for i in 4:
		if has_feature("grade_%d" % (i + 1)):
			cap = i + 1
	return cap


func affix_scale() -> float:
	return 1.0 + bonus_pct("affix_scale")


func reforge_count() -> int:
	return 1 if has_feature("reforge") else 0


func can_lock_affix() -> bool:
	return has_feature("reforge_lock")


## 本局精華明細（不寫入存檔）。清波每 2 波 +1、通關 +4、全程未破水晶 +2。
func run_gain(waves_cleared: int, victory: bool, flawless: bool) -> Dictionary:
	var clear := maxi(waves_cleared, 0) / 2
	var win := ESSENCE_WIN_BONUS if victory else 0
	var perfect := ESSENCE_FLAWLESS_BONUS if flawless else 0
	return {
		"waves": maxi(waves_cleared, 0),
		"clear": clear,
		"win": win,
		"flawless": perfect,
		"total": clear + win + perfect,
	}


## 局末結算：把 run_gain 的總和寫入存檔，失敗也照清波數給。
## 精華收益節點加成封頂 +30%；同時結算英雄局外經驗與天賦點。
func finish_run(waves_cleared: int, victory: bool, flawless: bool) -> int:
	var gain := int(run_gain(waves_cleared, victory, flawless)["total"])
	gain = int(round(gain * (1.0 + minf(bonus_pct("essence_gain"), 0.30))))
	essence += gain
	last_gain = gain
	best_wave = maxi(best_wave, waves_cleared)
	if victory:
		wins += 1
		hero_points += 2
	award_hero_xp(maxi(waves_cleared, 0) * 10 + (30 if victory else 0))
	save_now()
	return gain


func save_now() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "essence", essence)
	cfg.set_value("meta", "wins", wins)
	cfg.set_value("meta", "best_wave", best_wave)
	cfg.set_value("meta", "unlocked", unlocked.keys())
	cfg.set_value("talents", "ranks", talent_ranks)
	cfg.set_value("talents", "hero_points", hero_points)
	cfg.set_value("talents", "hero_level", hero_level)
	cfg.set_value("talents", "hero_xp", hero_xp)
	cfg.save(SAVE_PATH)


func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	essence = int(cfg.get_value("meta", "essence", 0))
	wins = int(cfg.get_value("meta", "wins", 0))
	best_wave = int(cfg.get_value("meta", "best_wave", 0))
	hero_points = int(cfg.get_value("talents", "hero_points", 0))
	hero_level = maxi(1, int(cfg.get_value("talents", "hero_level", 1)))
	hero_xp = int(cfg.get_value("talents", "hero_xp", 0))
	var legacy: Array = cfg.get_value("meta", "unlocked", ["root"])
	var saved_ranks: Variant = null
	if cfg.has_section_key("talents", "ranks"):
		saved_ranks = cfg.get_value("talents", "ranks")
	talent_ranks = {"crystal": {}, "hero": {}}
	if saved_ranks is Dictionary:
		for tree_id in (saved_ranks as Dictionary):
			var src: Dictionary = saved_ranks[tree_id]
			var dst := {}
			for id in src:
				dst[str(id)] = maxi(1, int(src[id]))
			talent_ranks[str(tree_id)] = dst
	else:
		# 舊存檔遷移：unlocked 內每個水晶節點轉為 rank 1
		for id in legacy:
			talent_ranks["crystal"][str(id)] = 1
	# 同步 unlocked 供舊程式讀取
	unlocked = {"root": true}
	for id in talent_ranks["crystal"]:
		unlocked[str(id)] = true


func _sum_effect(field: String) -> float:
	var total := 0.0
	for tree_id in TalentTree.tree_ids():
		var eff := TalentTree.effect_sum(tree_id, talent_ranks.get(tree_id, {}))
		total += float(eff.get(field, 0.0))
	return total
