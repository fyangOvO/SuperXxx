class_name WaveManager
extends Node
## 通用波次流程；主題名稱、敵群、倍率與首領突襲由 campaign JSON 提供。

signal spawn_requested(kind: int, position: Vector2, hp_mult: float)
signal wave_started(index: int, act: int, total: int)
signal wave_cleared(index: int, act: int)
signal all_cleared()
## 主題資料指定的非波次首領突襲。
signal ambush_requested()

const DEFAULT_CAMPAIGN_PATH := "res://data/themes/modern_forest/campaign.json"
## Forest 為向後相容別名；各主題 enemy_ids 逐字對齊 theme-pack-contract.md §3.2。
const ENEMY_KIND_BY_ID := {
	"wolf": Enemy.WOLF,
	"boar": Enemy.BOAR,
	"bison": Enemy.BISON,
	"swarm": Enemy.SWARM,
	"spider": Enemy.SPIDER,
	"centipede": Enemy.CENTIPEDE,
	"flower": Enemy.FLOWER,
	"vine": Enemy.VINE,
	"boss": Enemy.BOSS,
}
const ENEMY_KIND_BY_THEME := {
	"modern_forest": ENEMY_KIND_BY_ID,
	"modern_street": {
		"barricade_bruiser": Enemy.BARRICADE_BRUISER,
		"rooftop_thrower": Enemy.ROOFTOP_THROWER,
		"street_punk": Enemy.STREET_PUNK,
		"street_racer": Enemy.STREET_RACER,
		"street_bomber": Enemy.STREET_BOMBER,
		"street_sniper": Enemy.STREET_SNIPER,
		"street_lieutenant": Enemy.STREET_LIEUTENANT,
		"street_riot_mob": Enemy.STREET_RIOT_MOB,
		## 街道首領素材尚未就緒，boss 暫沿用森林 BOSS（不啟用主題）
		"boss": Enemy.BOSS,
	},
}

@export_file("*.json") var campaign_path := DEFAULT_CAMPAIGN_PATH

var theme_id := ""
var arena_half := 24.0
var spawn_points: Array[Vector2] = []
var run := 0
var current_wave := -1
var alive := 0
var spawning := false
var act := 0

var _display_name := ""
var _run_names: Array[String] = []
var _act_names: Array[String] = []
var _waves_per_act := 4
var _run_hp_multipliers: Array[float] = []
var _campaign: Array = []
var _ambush_run := -1
var _ambush_wave := -1
var _ambush_kind := Enemy.BOSS
var _ambush_label := "首領"
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_load_campaign()


func reload_campaign(path: String) -> bool:
	## 主題切換用：換戰役資料並重置進度指針。失敗時保留原戰役。
	if path.is_empty() or path == campaign_path:
		return false
	var previous_path := campaign_path
	campaign_path = path
	if not _load_campaign():
		campaign_path = previous_path
		_load_campaign()  # 回滾到原戰役
		return false
	run = 0
	current_wave = -1
	alive = 0
	spawning = false
	act = 0
	return true


func _load_campaign() -> bool:
	if not FileAccess.file_exists(campaign_path):
		return _campaign_error("找不到戰役資料：%s" % campaign_path)
	var file := FileAccess.open(campaign_path, FileAccess.READ)
	if file == null:
		return _campaign_error("無法讀取戰役資料：%s" % campaign_path)
	var raw_data: Variant = JSON.parse_string(file.get_as_text())
	if not raw_data is Dictionary:
		return _campaign_error("戰役 JSON 根節點必須是物件：%s" % campaign_path)

	var data: Dictionary = raw_data
	theme_id = String(data.get("theme_id", ""))
	_display_name = String(data.get("display_name", ""))
	if theme_id.is_empty() or _display_name.is_empty():
		return _campaign_error("戰役資料缺少 theme_id 或 display_name：%s" % campaign_path)
	var kind_by_id := _kind_by_id(theme_id)

	var raw_runs: Variant = data.get("runs", [])
	if not raw_runs is Array or raw_runs.is_empty():
		return _campaign_error("戰役資料至少需要一局：%s" % campaign_path)
	_campaign.clear()
	for run_data in raw_runs:
		if not run_data is Array or run_data.is_empty():
			return _campaign_error("每局都必須包含波次：%s" % campaign_path)
		var normalized_run: Array = []
		for wave_data in run_data:
			if not wave_data is Array:
				return _campaign_error("每波的敵群必須是陣列：%s" % campaign_path)
			var normalized_wave: Array = []
			for group_data in wave_data:
				if not group_data is Array or group_data.size() != 2:
					return _campaign_error("敵群格式需為 [enemy_id, count]：%s" % campaign_path)
				var enemy_id := String(group_data[0])
				if not kind_by_id.has(enemy_id):
					return _campaign_error("未知的敵人 ID（%s）：%s" % [theme_id, enemy_id])
				var count := int(group_data[1])
				if count < 1:
					return _campaign_error("敵群數量必須大於 0：%s" % enemy_id)
				normalized_wave.append([kind_by_id[enemy_id], count])
			normalized_run.append(normalized_wave)
		_campaign.append(normalized_run)

	_run_names.clear()
	var raw_run_names: Variant = data.get("run_names", [])
	for index in _campaign.size():
		if raw_run_names is Array and index < raw_run_names.size():
			_run_names.append(String(raw_run_names[index]))
		else:
			_run_names.append("第 %d 局" % (index + 1))

	_act_names.clear()
	var raw_act_names: Variant = data.get("act_names", [])
	if raw_act_names is Array:
		for name in raw_act_names:
			_act_names.append(String(name))
	if _act_names.is_empty():
		_act_names.append("戰鬥")
	_waves_per_act = maxi(int(data.get("waves_per_act", 4)), 1)

	_run_hp_multipliers.clear()
	var raw_multipliers: Variant = data.get("run_hp_multipliers", [])
	if raw_multipliers is Array:
		for multiplier in raw_multipliers:
			_run_hp_multipliers.append(maxf(float(multiplier), 0.1))
	if _run_hp_multipliers.is_empty():
		_run_hp_multipliers.append(1.0)

	_ambush_run = -1
	_ambush_wave = -1
	var raw_ambush: Variant = data.get("boss_ambush", {})
	if raw_ambush is Dictionary:
		_ambush_run = int(raw_ambush.get("run", -1))
		_ambush_wave = int(raw_ambush.get("wave", -1))
		var ambush_enemy_id := String(raw_ambush.get("enemy", "boss"))
		_ambush_label = String(raw_ambush.get("label", "首領"))
		if _ambush_run >= 0 and _ambush_wave >= 0 and kind_by_id.has(ambush_enemy_id):
			_ambush_kind = int(kind_by_id[ambush_enemy_id])
		else:
			_ambush_run = -1
			_ambush_wave = -1
	return true


func _kind_by_id(theme: String) -> Dictionary:
	## 主題分區映射；未知主題回落森林表，維持既有戰役相容。
	return ENEMY_KIND_BY_THEME.get(theme, ENEMY_KIND_BY_ID)


func _campaign_error(message: String) -> bool:
	push_error(message)
	_campaign.clear()
	return false


func campaign_display_name() -> String:
	return _display_name


func boss_ambush_kind() -> int:
	return _ambush_kind


func boss_ambush_label() -> String:
	return _ambush_label


func run_hp_multiplier(run_index := -1) -> float:
	var index := run if run_index < 0 else run_index
	if _run_hp_multipliers.is_empty():
		return 1.0
	return _run_hp_multipliers[clampi(index, 0, _run_hp_multipliers.size() - 1)]


func act_name() -> String:
	return _act_names[clampi(act, 0, _act_names.size() - 1)]


func run_name() -> String:
	if run < 0 or run >= _run_names.size():
		return "戰役結束"
	return _run_names[run]


func total_waves() -> int:
	if run < 0 or run >= _campaign.size():
		return 0
	return _campaign[run].size()


func has_next() -> bool:
	return run >= 0 and run < _campaign.size() and current_wave + 1 < total_waves()


func is_last_run() -> bool:
	return _campaign.is_empty() or run + 1 >= _campaign.size()


func start_next_wave() -> bool:
	if spawning or alive > 0 or not has_next():
		return false
	current_wave += 1
	act = mini(current_wave / _waves_per_act, _act_names.size() - 1)
	spawning = true
	wave_started.emit(current_wave, act, total_waves())
	_spawn_wave(_campaign[run][current_wave])
	return true


## 進入下一局：波次歸零。局內成長由 main 負責清空。
func next_run() -> bool:
	if is_last_run():
		return false
	run += 1
	current_wave = -1
	alive = 0
	spawning = false
	act = 0
	return true


func on_enemy_died() -> void:
	alive = maxi(0, alive - 1)
	if alive == 0 and not spawning:
		_finish_wave()


func _spawn_wave(groups: Array) -> void:
	var hp_mult := run_hp_multiplier() * (1.0 + 0.08 * float(current_wave))
	for group in groups:
		var kind: int = group[0]
		var count: int = group[1]
		for _i in count:
			if not is_inside_tree():
				return
			alive += 1
			spawn_requested.emit(kind, edge_position(), hp_mult)
			await get_tree().create_timer(0.32).timeout
	spawning = false
	if alive == 0:
		_finish_wave()


func _finish_wave() -> void:
	wave_cleared.emit(current_wave, act)
	if run == _ambush_run and current_wave == _ambush_wave:
		ambush_requested.emit()
	if not has_next():
		all_cleared.emit()


func edge_position() -> Vector2:
	## 優先使用森林地圖驗證過的出生點（可達、可站立）；舊場景才退回圓周取點。
	if not spawn_points.is_empty():
		for _i in 8:
			var base: Vector2 = spawn_points[_rng.randi_range(0, spawn_points.size() - 1)]
			var cand := base + Vector2(_rng.randf_range(-2.2, 2.2), _rng.randf_range(-2.2, 2.2))
			var map := ForestTerrain.map
			if map == null:
				return cand
			if map.is_reachable(cand) and map.is_circle_free(cand, 0.45):
				return cand
		return spawn_points[_rng.randi_range(0, spawn_points.size() - 1)]
	var angle := _rng.randf() * TAU
	var radius := arena_half - 2.0
	return Vector2(cos(angle) * radius, sin(angle) * radius)
