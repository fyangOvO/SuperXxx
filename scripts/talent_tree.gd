class_name TalentTree
extends RefCounted
## 雙天賦星盤資料層（英雄 / 水晶）：讀取 data/talents/*.json，提供前置、成本、增量結算。
## 兩棵星盤各讀一份 layout（crystal_layout.json / hero_layout.json）：扇區放射座標、升級鏈叢集、視覺分支。
## 不碰存檔與戰鬥；Meta 負責等級與貨幣，Balance 負責把 effects 換算成最終數值。

const INDEX_PATH := "res://data/talents/index.json"
const LAYOUT_PATHS := {
	"crystal": "res://data/talents/crystal_layout.json",
	"hero": "res://data/talents/hero_layout.json",
}

## 缺少 layout 檔時的英雄星盤後備分區定義（正常情況由 hero_layout.json 提供）。
const HERO_BRANCHES := [
	{"id": "stat", "name": "四維", "tagline": "基礎屬性", "color": "#8FD8F2", "bright": "#E6FAFF",
		"deep": "#17384C", "icon": "badge_core.png", "legacy": ["stat"], "sector": [-180.0, 0.0]},
	{"id": "act", "name": "主動", "tagline": "技能強化", "color": "#D9B36C", "bright": "#F8E4B4",
		"deep": "#3F2C14", "icon": "badge_defense.png", "legacy": ["act"], "sector": [0.0, 90.0]},
	{"id": "pass", "name": "被動", "tagline": "被動專精", "color": "#7EDB8F", "bright": "#DDFFE4",
		"deep": "#173A24", "icon": "badge_harvest.png", "legacy": ["pass"], "sector": [90.0, 180.0]},
	{"id": "mast", "name": "質變", "tagline": "玩法質變", "color": "#B08CE0", "bright": "#EBDCFF",
		"deep": "#241740", "icon": "badge_resonance.png", "legacy": ["mast"], "sector": [-90.0, 0.0]},
]

## 效果鍵 → 顯示名稱 / 單位 / 小數位（pct 為比例，顯示時 ×100）
const EFFECT_META := {
	"crystal_hp_flat": ["水晶生命", "", 0],
	"crystal_shield_flat": ["開局護盾", "", 0],
	"crystal_repair_per_sec_pct": ["修復速度", "%", 0],
	"crystal_damage_taken_pct": ["水晶減傷", "%", 0],
	"crystal_collapse_time_flat": ["崩解倒數", " 秒", 0],
	"shatter_damage_pct": ["碎晶爆傷害", "%", 0],
	"tower_damage_pct": ["箭塔傷害", "%", 0],
	"tower_fire_rate_pct": ["箭塔射速", "%", 0],
	"tower_range_flat": ["箭塔射程", " 公尺", 1],
	"tower_projectiles_flat": ["每發箭數", " 支", 0],
	"tower_crit_chance_pct": ["箭塔暴擊率", "%", 0],
	"tower_limit_flat": ["箭塔上限", " 座", 0],
	"barrack_troops_flat": ["每營兵力", " 名", 0],
	"barrack_respawn_flat": ["守軍重生", " 秒", 1],
	"barrack_hp_pct": ["守軍生命", "%", 0],
	"barrack_damage_pct": ["守軍攻擊", "%", 0],
	"barrack_block_flat": ["同時攔截", " 名", 0],
	"barrack_damage_taken_pct": ["兵營承受傷害", "%", 0],
	"aura_radius_flat": ["光環半徑", " 公尺", 2],
	"aura_power_pct": ["光環強度", "%", 0],
	"resist_pen_pct": ["抗性穿透", "%", 0],
	"armor_pen_pct": ["護甲穿透", "%", 1],
	"reaction_mastery_pct": ["元素反應傷害", "%", 0],
	"cooldown_pct": ["技能冷卻", "%", 0],
	"status_duration_pct": ["元素狀態持續", "%", 0],
	"essence_gain_pct": ["精華收益", "%", 0],
	"gold_drop_pct": ["金幣掉落", "%", 0],
	"start_gold_flat": ["開局金幣", "", 0],
	"affix_scale_pct": ["裝備詞綴", "%", 0],
	"drop_grade_pct": ["高品級權重", "%", 0],
	"event_reward_pct": ["事件獎勵", "%", 0],
	"equipment_drop_pct": ["裝備掉落", "%", 0],
	"hero_damage_pct": ["英雄傷害", "%", 1],
	"hero_fire_rate_pct": ["英雄攻速", "%", 1],
	"hero_speed_pct": ["英雄移速", "%", 1],
	"hero_hp_flat": ["英雄生命", "", 0],
	"hero_damage_taken_pct": ["英雄減傷", "%", 1],
	"lifesteal_pct": ["吸血", "%", 1],
	"crit_chance_pct": ["暴擊率", "%", 1],
	"charge_damage_pct": ["衝鋒傷害", "%", 0],
	"whirl_damage_pct": ["旋斬傷害", "%", 0],
	"warcry_duration_pct": ["戰吼持續", "%", 0],
}

static var _index: Dictionary = {}
static var _trees: Dictionary = {}
static var _nodes: Dictionary = {}
static var _node_index: Dictionary = {}      # tree_id -> {id: node}
static var _layouts: Dictionary = {}          # tree_id -> layout dict
static var _branches: Dictionary = {}         # tree_id -> Array[Dictionary]
static var _clusters: Dictionary = {}         # tree_id -> Array[Dictionary]
static var _cluster_map: Dictionary = {}      # tree_id -> {cluster_id: cluster}


static func ensure_loaded() -> void:
	if not _trees.is_empty():
		return
	var idx: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
	if not (idx is Dictionary):
		push_error("[TalentTree] 無法讀取 %s" % INDEX_PATH)
		return
	_index = idx as Dictionary
	for entry_v in _index.get("trees", []):
		if not (entry_v is Dictionary):
			continue
		var entry := entry_v as Dictionary
		var tree_id := String(entry.get("id", ""))
		var path := String(entry.get("file", ""))
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (parsed is Dictionary):
			push_error("[TalentTree] 無法讀取 %s" % path)
			continue
		var list: Array[Dictionary] = []
		var lookup := {}
		for item_v in (parsed as Dictionary).get("nodes", []):
			if item_v is Dictionary:
				var node := item_v as Dictionary
				list.append(node)
				lookup[String(node.get("id", ""))] = node
		_trees[tree_id] = entry
		_nodes[tree_id] = list
		_node_index[tree_id] = lookup
		_apply_layout(tree_id, entry, list, lookup)


static func tree_ids() -> Array:
	ensure_loaded()
	return _trees.keys()


static func tree_info(tree_id: String) -> Dictionary:
	ensure_loaded()
	return _trees.get(tree_id, {})


static func nodes(tree_id: String) -> Array[Dictionary]:
	ensure_loaded()
	return _nodes.get(tree_id, [])


static func node_data(tree_id: String, id: String) -> Dictionary:
	ensure_loaded()
	var lookup: Dictionary = _node_index.get(tree_id, {})
	return lookup.get(id, {})


static func root_id(tree_id: String) -> String:
	for node in nodes(tree_id):
		if int(node.get("tier", 0)) == 0:
			return String(node.get("id", ""))
	return ""


static func currency_of(tree_id: String, node: Dictionary = {}) -> String:
	if not node.is_empty():
		return String(node.get("currency", "essence"))
	return String(tree_info(tree_id).get("currency", "essence"))


# --- 佈局 / 視覺分支 / 叢集 ------------------------------------------------

static func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed as Dictionary if parsed is Dictionary else {}


static func _cluster_key(tree_id: String, node: Dictionary) -> String:
	var nid := String(node.get("id", ""))
	var parts := nid.rsplit("_", true, 1)
	if parts.size() == 2 and parts[1].is_valid_int():
		return parts[0]
	return nid


static func _apply_layout(tree_id: String, entry: Dictionary, list: Array[Dictionary], lookup: Dictionary) -> void:
	var layout := _load_json(String(LAYOUT_PATHS.get(tree_id, "")))
	if not layout.is_empty():
		_layouts[tree_id] = layout
		# 五分支定義
		var branches: Array[Dictionary] = []
		for b_v in layout.get("branches", []):
			if b_v is Dictionary:
				var b := b_v as Dictionary
				branches.append(b)
		_branches[tree_id] = branches
		# 座標與視覺欄位覆寫
		var lnode: Dictionary = layout.get("nodes", {})
		for node in list:
			var id := String(node.get("id", ""))
			var ln: Dictionary = lnode.get(id, {})
			if ln.is_empty():
				continue
			var pos: Array = ln.get("pos", node.get("pos", [0.0, 0.0]))
			node["pos"] = [float(pos[0]), float(pos[1])]
			node["visual_branch"] = String(ln.get("branch", "core"))
			node["kind"] = String(ln.get("kind", "normal"))
			node["cluster"] = String(ln.get("cluster", id))
			node["is_trunk"] = bool(ln.get("is_trunk", true))
			node["depth"] = int(ln.get("depth", 0))
			node["angle"] = float(ln.get("angle", 0.0))
			node["radius"] = float(ln.get("r", 0.0))
			node["ring"] = int(ln.get("ring", -1))
			node["is_increment"] = String(ln.get("kind", "")) == "increment"
		# 叢集
		var clusters: Array[Dictionary] = []
		var cmap := {}
		for c_v in layout.get("clusters", []):
			if not (c_v is Dictionary):
				continue
			var c := c_v as Dictionary
			var cid := String(c.get("id", ""))
			c["trunk"] = String(c.get("trunk", ""))
			c["nodes"] = c.get("nodes", [])
			c["size"] = (c["nodes"] as Array).size()
			c["expandable"] = c["size"] > 1 and not bool(c.get("increment", false))
			clusters.append(c)
			cmap[cid] = c
		_clusters[tree_id] = clusters
		_cluster_map[tree_id] = cmap
		return

	# 後備（英雄樹或缺少 layout 的水晶樹）：沿用原座標、依尾碼數字合成升級鏈
	var fallback_branches: Array[Dictionary] = []
	for b in HERO_BRANCHES:
		var copy: Dictionary = b.duplicate(true)
		var info_colors: Dictionary = entry.get("branches", {})
		for leg in copy.get("legacy", []):
			if info_colors.has(leg):
				copy["color"] = String(info_colors[leg])
		if tree_id == "crystal":
			copy["id"] = "f_" + String(copy["id"])
			copy["legacy"] = [String(copy["legacy"][0])]
			if not info_colors.is_empty():
				var keys := info_colors.keys()
				var key := String(keys[abs(hash(String(copy["name"]))) % keys.size()])
				copy["color"] = String(info_colors.get(key, copy["color"]))
		fallback_branches.append(copy)
	_branches[tree_id] = fallback_branches
	var branch_for := {}
	for b in fallback_branches:
		for leg in b.get("legacy", []):
			branch_for[String(leg)] = String(b["id"])
	if tree_id == "crystal":
		# 舊 10 條 legacy 分支無法對應四區時，隨機但穩定地指派
		for leg in entry.get("branches", {}).keys():
			if not branch_for.has(String(leg)):
				branch_for[String(leg)] = String(fallback_branches[abs(hash(String(leg))) % fallback_branches.size()]["id"])
	var cmap2 := {}
	var clist: Array[Dictionary] = []
	for node in list:
		var id := String(node.get("id", ""))
		var leg := String(node.get("branch", "stat"))
		if int(node.get("tier", 0)) == 0:
			node["kind"] = "core"
		node["visual_branch"] = String(branch_for.get(leg, fallback_branches[0]["id"])) if not fallback_branches.is_empty() else "core"
		var ck := "root" if int(node.get("tier", 0)) == 0 else _cluster_key(tree_id, node)
		node["cluster"] = ck
		if not cmap2.has(ck):
			var c := {"id": ck, "branch": node["visual_branch"], "legacy": leg, "nodes": [], "increment": false}
			cmap2[ck] = c
			clist.append(c)
		cmap2[ck]["nodes"].append(id)
	for c in clist:
		var arr: Array = c["nodes"]
		arr.sort_custom(func(a: String, b: String) -> bool:
			return int(node_data(tree_id, a).get("tier", 0)) < int(node_data(tree_id, b).get("tier", 0)))
		c["trunk"] = String(arr[0])
		c["size"] = arr.size()
		c["expandable"] = arr.size() > 1
		for nid in arr:
			var nd := node_data(tree_id, String(nid))
			nd["is_trunk"] = String(nid) == String(c["trunk"])
			if int(nd.get("tier", 0)) != 0:
				nd["kind"] = String(nd.get("kind", "normal")) if nd.has("kind") and String(nd["kind"]) in ["key", "core"] else ("trunk" if bool(nd["is_trunk"]) else "normal")
			nd["depth"] = int(nd.get("tier", 0)) - int(node_data(tree_id, String(c["trunk"])).get("tier", 0))
	_clusters[tree_id] = clist
	_cluster_map[tree_id] = cmap2


static func layout(tree_id: String) -> Dictionary:
	ensure_loaded()
	return _layouts.get(tree_id, {})


static func visual_branches(tree_id: String) -> Array[Dictionary]:
	ensure_loaded()
	return _branches.get(tree_id, [])


static func branch_def(tree_id: String, branch_id: String) -> Dictionary:
	for b in visual_branches(tree_id):
		if String(b.get("id", "")) == branch_id:
			return b
	return {}


static func visual_branch(tree_id: String, id: String) -> String:
	var node := node_data(tree_id, id)
	if node.is_empty():
		return ""
	return String(node.get("visual_branch", node.get("branch", "")))


static func kind_of(tree_id: String, id: String) -> String:
	var node := node_data(tree_id, id)
	if node.is_empty():
		return "normal"
	return String(node.get("kind", "normal"))


static func clusters(tree_id: String) -> Array[Dictionary]:
	ensure_loaded()
	return _clusters.get(tree_id, [])


static func cluster_data(tree_id: String, cluster_id: String) -> Dictionary:
	ensure_loaded()
	var cmap: Dictionary = _cluster_map.get(tree_id, {})
	return cmap.get(cluster_id, {})


## 座標中心（邏輯座標）
static func center_of(tree_id: String) -> Vector2:
	var layout_data := layout(tree_id)
	var center: Array = layout_data.get("center", tree_info(tree_id).get("center", [1000.0, 800.0]))
	return Vector2(float(center[0]), float(center[1]))


static func canvas_size(tree_id: String) -> Vector2:
	var layout_data := layout(tree_id)
	var canvas: Array = layout_data.get("canvas", tree_info(tree_id).get("canvas", [2000.0, 1600.0]))
	return Vector2(float(canvas[0]), float(canvas[1]))


static func position_of(tree_id: String, id: String) -> Vector2:
	var pos: Array = node_data(tree_id, id).get("pos", [0.0, 0.0])
	return Vector2(float(pos[0]), float(pos[1]))


static func sector_of_angle(tree_id: String, angle_deg: float) -> String:
	for b in visual_branches(tree_id):
		var sector: Array = b.get("sector", [])
		if sector.size() == 2 and angle_deg >= float(sector[0]) and angle_deg <= float(sector[1]):
			return String(b.get("id", ""))
	return ""


# --- 成本 / 前置 / 效果 -----------------------------------------------------

## 第 current_rank 級（0 起算）升至下一級所需花費
static func cost_of(node: Dictionary, current_rank: int) -> int:
	var base := int(node.get("cost", 0))
	var step := int(node.get("cost_step", 0))
	return maxi(0, base + step * current_rank)


## 從 0 級升到 rank 級的總花費（重設退還用）
static func total_cost(node: Dictionary, rank: int) -> int:
	var total := 0
	for r in range(rank):
		total += cost_of(node, r)
	return total


## 從 current_rank 升到 target_rank 的總花費
static func cost_to_rank(node: Dictionary, current_rank: int, target_rank: int) -> int:
	var total := 0
	for r in range(current_rank, target_rank):
		total += cost_of(node, r)
	return total


## 增量解鎖霧：起點或「至少一個前置已達標」才顯形；show_all 可預覽全圖
static func is_visible(tree_id: String, id: String, ranks: Dictionary, show_all: bool = false) -> bool:
	if show_all:
		return true
	var node := node_data(tree_id, id)
	if node.is_empty():
		return false
	var reqs: Array = node.get("requires", [])
	if reqs.is_empty():
		return true
	for req in reqs:
		if int(ranks.get(String(req), 0)) > 0:
			return true
	return false


static func can_rank_up(tree_id: String, id: String, ranks: Dictionary, currency: int) -> bool:
	var node := node_data(tree_id, id)
	if node.is_empty():
		return false
	if not bool(node.get("implemented", true)):
		return false
	var rank := int(ranks.get(id, 0))
	if rank >= int(node.get("max_rank", 1)):
		return false
	for req in node.get("requires", []):
		if int(ranks.get(String(req), 0)) <= 0:
			return false
	return currency >= cost_of(node, rank)


## 前置是否全部滿足（不含貨幣檢查），供 UI 顯示原因
static func requirements_met(tree_id: String, id: String, ranks: Dictionary) -> bool:
	var node := node_data(tree_id, id)
	if node.is_empty():
		return false
	for req in node.get("requires", []):
		if int(ranks.get(String(req), 0)) <= 0:
			return false
	return true


## 目前可買的等級數（受貨幣、上限、前置限制）
static func affordable_ranks(tree_id: String, id: String, ranks: Dictionary, currency: int) -> int:
	var node := node_data(tree_id, id)
	if node.is_empty() or not bool(node.get("implemented", true)):
		return 0
	if not requirements_met(tree_id, id, ranks):
		return 0
	var rank := int(ranks.get(id, 0))
	var max_rank := int(node.get("max_rank", 1))
	var bought := 0
	var left := currency
	while rank + bought < max_rank:
		var c := cost_of(node, rank + bought)
		if left < c:
			break
		left -= c
		bought += 1
	return bought


## 無法購買的原因（可購買時回傳空字串）
static func block_reason(tree_id: String, id: String, ranks: Dictionary, currency: int) -> String:
	var node := node_data(tree_id, id)
	if node.is_empty():
		return "節點不存在"
	if not bool(node.get("implemented", true)):
		return "此節點尚未實裝"
	var rank := int(ranks.get(id, 0))
	if rank >= int(node.get("max_rank", 1)):
		return "已達等級上限"
	if not requirements_met(tree_id, id, ranks):
		return "需先點亮前置節點"
	var cost := cost_of(node, rank)
	if currency < cost:
		return "還差 %d %s" % [cost - currency, "精華" if currency_of(tree_id, node) == "essence" else "天賦點"]
	return ""


## 單一節點在 rank 級時提供的數值加成
static func node_effects(node: Dictionary, rank: int) -> Dictionary:
	var result := {}
	if rank <= 0:
		return result
	var once: Dictionary = node.get("effects", {})
	var per_rank: Dictionary = node.get("effects_per_rank", {})
	for key in once:
		result[key] = float(once[key])
	for key in per_rank:
		result[key] = float(result.get(key, 0.0)) + float(per_rank[key]) * float(rank)
	return result


## 整棵樹的數值加成（key_flat / key_pct 分開由 Balance 讀取）
static func effect_sum(tree_id: String, ranks: Dictionary) -> Dictionary:
	var total := {}
	for node in nodes(tree_id):
		var rank := int(ranks.get(String(node.get("id", "")), 0))
		if rank <= 0:
			continue
		var eff := node_effects(node, rank)
		for key in eff:
			total[key] = float(total.get(key, 0.0)) + float(eff[key])
	return total


## 整棵樹已解鎖的機制 flag（供 Meta.has_feature 查詢）
static func active_grants(tree_id: String, ranks: Dictionary) -> Dictionary:
	var flags := {}
	for node in nodes(tree_id):
		var id := String(node.get("id", ""))
		if int(ranks.get(id, 0)) <= 0:
			continue
		for flag in node.get("grants", []):
			flags[str(flag)] = true
	return flags


## 節點顯示用效果文案（含增量每級數值）
static func effect_lines(node: Dictionary, next_rank: int) -> PackedStringArray:
	var lines := PackedStringArray()
	if next_rank <= 0:
		return lines
	var once: Dictionary = node.get("effects", {})
	var per_rank: Dictionary = node.get("effects_per_rank", {})
	for key in once:
		lines.append("%s %s" % [_format_value(key, float(once[key])), key])
	for key in per_rank:
		var unit := float(per_rank[key]) * float(next_rank)
		lines.append("%s %s（每級 %s）" % [
			_format_value(key, unit), key, _format_value(key, float(per_rank[key]))])
	return lines


## 效果鍵的顯示名稱
static func effect_label(key: String) -> String:
	if EFFECT_META.has(key):
		return String(EFFECT_META[key][0])
	return key


## 數值文字：pct 自動 ×100 並附 %，flat 依網站位數；signed=true 帶正負號
static func format_effect_amount(key: String, amount: float, signed: bool = true) -> String:
	var meta: Array = EFFECT_META.get(key, ["", "", -1])
	var unit := String(meta[1])
	var decimals := int(meta[2])
	var value := amount
	if unit == "%":
		value = amount * 100.0
		if decimals <= 0 and absf(value - roundf(value)) > 0.05:
			decimals = 1
	if decimals < 0:
		decimals = 0 if absf(value - roundf(value)) < 0.005 else 1
	var text := ""
	if decimals <= 0:
		text = ("%+d" if signed else "%d") % int(roundf(value))
	else:
		text = ("%+." + str(decimals) + "f") if signed else ("%." + str(decimals) + "f")
		text = text % value
	return text + unit


static func effect_line(key: String, amount: float, signed: bool = true) -> String:
	return "%s %s" % [effect_label(key), format_effect_amount(key, amount, signed)]


static func _format_value(key: String, amount: float) -> String:
	if key.ends_with("_pct"):
		return "%+d%%" % int(round(amount * 100.0))
	if absf(amount - roundf(amount)) < 0.001:
		return "%+d" % int(round(amount))
	return "%+.1f" % amount
