class_name WaveManager
extends Node
## 三幕制波次：玩家手動開波，敵人自地圖邊緣四面八方生成。

signal spawn_requested(kind: int, position: Vector3, hp_mult: float)
signal wave_started(index: int, act: int, total: int)
signal wave_cleared(index: int, act: int)
signal all_cleared()

const GRUNT := 0
const SAPPER := 1
const ELITE := 2
const ACT_NAMES := ["第一幕 · 巡獵", "第二幕 · 圍攻", "第三幕 · 首領"]
const WAVES_PER_ACT := 4

# 每波內容：[敵人種類, 數量]
const WAVES := [
	[[GRUNT, 6]],
	[[GRUNT, 9]],
	[[GRUNT, 13]],
	[[GRUNT, 16]],
	[[GRUNT, 14], [SAPPER, 2]],
	[[SAPPER, 4], [GRUNT, 10]],
	[[GRUNT, 18], [SAPPER, 4]],
	[[SAPPER, 6], [GRUNT, 14], [ELITE, 1]],
	[[ELITE, 1], [GRUNT, 20]],
	[[ELITE, 2], [SAPPER, 6]],
	[[GRUNT, 24], [SAPPER, 6], [ELITE, 2]],
	[[ELITE, 4], [GRUNT, 20]],
]

var current_wave := -1
var alive := 0
var spawning := false
var arena_half := 24.0
var act := 0

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func act_name() -> String:
	return ACT_NAMES[act]


func total_waves() -> int:
	return WAVES.size()


func has_next() -> bool:
	return current_wave + 1 < WAVES.size()


func start_next_wave() -> bool:
	if spawning or alive > 0 or not has_next():
		return false
	current_wave += 1
	act = mini(current_wave / WAVES_PER_ACT, ACT_NAMES.size() - 1)
	spawning = true
	wave_started.emit(current_wave, act, WAVES.size())
	_spawn_wave(WAVES[current_wave])
	return true


func on_enemy_died() -> void:
	alive = maxi(0, alive - 1)
	if alive == 0 and not spawning:
		_finish_wave()


func _spawn_wave(groups: Array) -> void:
	var hp_mult := 1.0 + 0.12 * current_wave
	for group in groups:
		var kind: int = group[0]
		var count: int = group[1]
		for i in count:
			if not is_inside_tree():
				return
			alive += 1
			spawn_requested.emit(kind, _edge_position(), hp_mult)
			await get_tree().create_timer(0.32).timeout
	spawning = false
	if alive == 0:
		_finish_wave()


func _finish_wave() -> void:
	wave_cleared.emit(current_wave, act)
	if not has_next():
		all_cleared.emit()


func _edge_position() -> Vector3:
	var angle := _rng.randf() * TAU
	var radius := arena_half - 2.0
	return Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
