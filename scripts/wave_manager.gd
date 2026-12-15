class_name WaveManager
extends Node
## 森林戰役：4 局 × 12 波，逐局解鎖敵人，局與局之間不繼承任何局內成長。
## 第 2 局第 6 波清完後首領突襲；第 4 局第 12 波是首領終局。
## 血量倍率 = 局倍率 × (1 + 0.08 × 波序)。

signal spawn_requested(kind: int, position: Vector3, hp_mult: float)
signal wave_started(index: int, act: int, total: int)
signal wave_cleared(index: int, act: int)
signal all_cleared()
## 首領突襲：不算波次，由 main 額外生成。
signal ambush_requested()

const ACT_NAMES := ["第一幕 · 巡獵", "第二幕 · 圍攻", "第三幕 · 首領"]
const WAVES_PER_ACT := 4
## 第 1~4 局的整體血量倍率
const RUN_HP_MULT := [1.0, 1.35, 1.7, 2.1]
## 首領突襲：第 2 局（索引 1）、第 6 波（索引 5）清完後
const BOSS_AMBUSH_RUN := 1
const BOSS_AMBUSH_WAVE := 5

## 每局 12 波的敵人組成：[敵人種類, 數量]
const CAMPAIGN := [
	# --- 第 1 局：野狼、野豬、蜂群、食人花 ---
	[
		[[Enemy.WOLF, 4]],
		[[Enemy.BOAR, 3], [Enemy.WOLF, 2]],
		[[Enemy.SWARM, 8]],
		[[Enemy.WOLF, 5], [Enemy.FLOWER, 1]],
		[[Enemy.BOAR, 4], [Enemy.SWARM, 6]],
		[[Enemy.SWARM, 10], [Enemy.BOAR, 4]],
		[[Enemy.WOLF, 8], [Enemy.FLOWER, 2]],
		[[Enemy.BOAR, 5], [Enemy.WOLF, 6]],
		[[Enemy.SWARM, 14], [Enemy.FLOWER, 2]],
		[[Enemy.WOLF, 10], [Enemy.BOAR, 6]],
		[[Enemy.WOLF, 8], [Enemy.BOAR, 5], [Enemy.SWARM, 10]],
		[[Enemy.BOAR, 8], [Enemy.WOLF, 12], [Enemy.SWARM, 16], [Enemy.FLOWER, 3]],
	],
	# --- 第 2 局：+ 蜘蛛、藤蔓，第 6 波後鹿王突襲 ---
	[
		[[Enemy.WOLF, 6], [Enemy.SPIDER, 1]],
		[[Enemy.BOAR, 4], [Enemy.SWARM, 6]],
		[[Enemy.SPIDER, 4], [Enemy.WOLF, 8]],
		[[Enemy.FLOWER, 2], [Enemy.VINE, 2], [Enemy.WOLF, 6]],
		[[Enemy.BOAR, 6], [Enemy.SWARM, 8]],
		[[Enemy.SPIDER, 5], [Enemy.VINE, 4], [Enemy.WOLF, 10]],
		[[Enemy.WOLF, 12], [Enemy.FLOWER, 3]],
		[[Enemy.BOAR, 8], [Enemy.SPIDER, 4]],
		[[Enemy.VINE, 6], [Enemy.BOAR, 8], [Enemy.SWARM, 12]],
		[[Enemy.WOLF, 14], [Enemy.FLOWER, 4]],
		[[Enemy.SPIDER, 6], [Enemy.BOAR, 10], [Enemy.SWARM, 14]],
		[[Enemy.BOAR, 10], [Enemy.WOLF, 16], [Enemy.SPIDER, 6], [Enemy.VINE, 4], [Enemy.FLOWER, 4]],
	],
	# --- 第 3 局：+ 野牛、蜈蚣 ---
	[
		[[Enemy.BISON, 1], [Enemy.WOLF, 6]],
		[[Enemy.CENTIPEDE, 3], [Enemy.SWARM, 8]],
		[[Enemy.BISON, 2], [Enemy.BOAR, 6], [Enemy.SPIDER, 3]],
		[[Enemy.CENTIPEDE, 4], [Enemy.WOLF, 10]],
		[[Enemy.BISON, 3], [Enemy.FLOWER, 3], [Enemy.VINE, 3]],
		[[Enemy.CENTIPEDE, 6], [Enemy.SWARM, 16], [Enemy.BISON, 2]],
		[[Enemy.BOAR, 10], [Enemy.SPIDER, 5]],
		[[Enemy.BISON, 4], [Enemy.WOLF, 14]],
		[[Enemy.CENTIPEDE, 8], [Enemy.VINE, 6], [Enemy.BISON, 3]],
		[[Enemy.BOAR, 12], [Enemy.FLOWER, 5]],
		[[Enemy.BISON, 5], [Enemy.CENTIPEDE, 8], [Enemy.SWARM, 18]],
		[[Enemy.BISON, 5], [Enemy.BOAR, 10], [Enemy.WOLF, 16], [Enemy.CENTIPEDE, 6], [Enemy.FLOWER, 5]],
	],
	# --- 第 4 局：全 8 種，第 12 波鹿王終局 ---
	[
		[[Enemy.WOLF, 10], [Enemy.SWARM, 10]],
		[[Enemy.BISON, 3], [Enemy.SPIDER, 4]],
		[[Enemy.CENTIPEDE, 6], [Enemy.BOAR, 8], [Enemy.VINE, 4]],
		[[Enemy.FLOWER, 4], [Enemy.WOLF, 12], [Enemy.SWARM, 12]],
		[[Enemy.BISON, 5], [Enemy.SPIDER, 6], [Enemy.CENTIPEDE, 6]],
		[
			[Enemy.WOLF, 10], [Enemy.BOAR, 6], [Enemy.SWARM, 12], [Enemy.SPIDER, 4],
			[Enemy.CENTIPEDE, 4], [Enemy.BISON, 2], [Enemy.FLOWER, 2], [Enemy.VINE, 2],
		],
		[[Enemy.BOAR, 12], [Enemy.VINE, 6], [Enemy.FLOWER, 5]],
		[[Enemy.BISON, 6], [Enemy.SWARM, 20]],
		[[Enemy.CENTIPEDE, 10], [Enemy.SPIDER, 8], [Enemy.WOLF, 16]],
		[
			[Enemy.WOLF, 12], [Enemy.BOAR, 8], [Enemy.SWARM, 16], [Enemy.SPIDER, 5],
			[Enemy.CENTIPEDE, 5], [Enemy.BISON, 2], [Enemy.FLOWER, 3], [Enemy.VINE, 3],
		],
		[[Enemy.BISON, 8], [Enemy.BOAR, 14], [Enemy.CENTIPEDE, 10]],
		[
			[Enemy.BISON, 6], [Enemy.BOAR, 12], [Enemy.WOLF, 16],
			[Enemy.CENTIPEDE, 6], [Enemy.FLOWER, 5], [Enemy.SPIDER, 6], [Enemy.BOSS, 1],
		],
	],
]

var run := 0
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


func run_name() -> String:
	return "第 %d 局" % (run + 1)


func total_waves() -> int:
	return CAMPAIGN[run].size()


func has_next() -> bool:
	return current_wave + 1 < total_waves()


func is_last_run() -> bool:
	return run + 1 >= CAMPAIGN.size()


func start_next_wave() -> bool:
	if spawning or alive > 0 or not has_next():
		return false
	current_wave += 1
	act = mini(current_wave / WAVES_PER_ACT, ACT_NAMES.size() - 1)
	spawning = true
	wave_started.emit(current_wave, act, total_waves())
	_spawn_wave(CAMPAIGN[run][current_wave])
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
	var hp_mult := float(RUN_HP_MULT[run]) * (1.0 + 0.08 * float(current_wave))
	for group in groups:
		var kind: int = group[0]
		var count: int = group[1]
		for i in count:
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
	if run == BOSS_AMBUSH_RUN and current_wave == BOSS_AMBUSH_WAVE:
		ambush_requested.emit()
	if not has_next():
		all_cleared.emit()


func edge_position() -> Vector3:
	var angle := _rng.randf() * TAU
	var radius := arena_half - 2.0
	return Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
