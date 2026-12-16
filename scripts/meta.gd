extends Node
## 局外存檔（autoload）：水晶精華、已解鎖節點、通關統計。
## 存檔位置 user://meta.cfg，換裝置不會同步。

const SAVE_PATH := "user://meta.cfg"
const ESSENCE_WIN_BONUS := 4
const ESSENCE_FLAWLESS_BONUS := 2

var essence := 0
var wins := 0
var best_wave := 0
var last_gain := 0
var unlocked := {"root": true}


func _ready() -> void:
	load_save()


func is_unlocked(id: String) -> bool:
	return unlocked.has(id)


func can_unlock(id: String) -> bool:
	var node := CrystalTree.node_data(id)
	if node.is_empty() or is_unlocked(id):
		return false
	if not bool(node.get("implemented", true)):
		return false
	var require: String = node.get("requires", "")
	if require != "" and not is_unlocked(require):
		return false
	return essence >= int(node.get("cost", 0))


func unlock(id: String) -> bool:
	if not can_unlock(id):
		return false
	essence -= int(CrystalTree.node_data(id).get("cost", 0))
	unlocked[id] = true
	save_now()
	return true


func has_feature(feature: String) -> bool:
	for node in CrystalTree.NODES:
		if is_unlocked(node["id"]) and (node["grants"] as Array).has(feature):
			return true
	return false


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


func bonus_flat(key: String) -> float:
	return _sum(key + "_flat")


func bonus_pct(key: String) -> float:
	return _sum(key + "_pct")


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
## 精華收益節點加成封頂 +30%。
func finish_run(waves_cleared: int, victory: bool, flawless: bool) -> int:
	var gain := int(run_gain(waves_cleared, victory, flawless)["total"])
	gain = int(round(gain * (1.0 + minf(bonus_pct("essence_gain"), 0.30))))
	essence += gain
	last_gain = gain
	best_wave = maxi(best_wave, waves_cleared)
	if victory:
		wins += 1
	save_now()
	return gain


func save_now() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "essence", essence)
	cfg.set_value("meta", "wins", wins)
	cfg.set_value("meta", "best_wave", best_wave)
	cfg.set_value("meta", "unlocked", unlocked.keys())
	cfg.save(SAVE_PATH)


func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	essence = int(cfg.get_value("meta", "essence", 0))
	wins = int(cfg.get_value("meta", "wins", 0))
	best_wave = int(cfg.get_value("meta", "best_wave", 0))
	for id in cfg.get_value("meta", "unlocked", ["root"]) as Array:
		unlocked[str(id)] = true


func _sum(field: String) -> float:
	var total := 0.0
	for node in CrystalTree.NODES:
		if is_unlocked(node["id"]):
			total += float((node["effects"] as Dictionary).get(field, 0.0))
	return total
