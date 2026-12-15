extends Node
## 局外存檔（autoload）：水晶精華、已解鎖節點、通關統計。
## 存檔位置 user://meta.cfg，換裝置不會同步。

const SAVE_PATH := "user://meta.cfg"
const ESSENCE_PER_WAVE := 1
const ESSENCE_WIN_BONUS := 6
const ESSENCE_FLAWLESS_BONUS := 3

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


func bonus_flat(key: String) -> float:
	return _sum(key + "_flat")


func bonus_pct(key: String) -> float:
	return _sum(key + "_pct")


## 局末結算：清波數 ×1、通關 +6、全程未破水晶 +3。失敗也照波數給。
func finish_run(waves_cleared: int, victory: bool, flawless: bool) -> int:
	var gain := maxi(waves_cleared, 0) * ESSENCE_PER_WAVE
	if victory:
		gain += ESSENCE_WIN_BONUS
	if flawless:
		gain += ESSENCE_FLAWLESS_BONUS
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
