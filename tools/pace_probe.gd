extends Node
## 節奏調校驗收：英雄移速／初始攻速／等級攻速曲線／近戰與元素彈冷卻／全怪種移速。
## 以 --headless 執行即可；跑完即 quit，不開除錯埠。

const MAIN_SCENE := "res://scenes/main.tscn"
const SPEED_SCALE := 0.68
const EXPECTED_ENEMY_SPEED := {
	Enemy.WOLF: 4.4, Enemy.BOAR: 2.9, Enemy.BISON: 1.9, Enemy.SWARM: 5.6,
	Enemy.SPIDER: 3.0, Enemy.CENTIPEDE: 2.6, Enemy.FLOWER: 0.0,
	Enemy.VINE: 0.0, Enemy.BOSS: 2.1,
}

var _pass := 0
var _fail := 0
var _main: Node


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[PACE][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[PACE][FAIL] %s | %s" % [name, detail])


func _approx(a: float, b: float, eps := 0.005) -> bool:
	return absf(a - b) <= eps


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await _frames(2)
	var packed := load(MAIN_SCENE) as PackedScene
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	await _frames(12)
	_main.set("first_wave_started", true)
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	await _frames(2)

	var hero = _main.get("hero")
	_check("英雄節點就緒", hero != null, "hero=%s" % str(hero))
	if hero == null:
		_finish()
		return

	## 1. 初始移動與攻擊節奏
	_check("英雄初始移速 5.4", _approx(float(hero.get("speed")), 5.4), "speed=%.3f" % float(hero.get("speed")))
	_check("Balance 初始移速一致", _approx(Balance.value("hero_speed"), 5.4), "value=%.3f" % Balance.value("hero_speed"))
	_check("英雄初始攻速 3.2/s", _approx(float(hero.get("fire_rate")), 3.2), "fire_rate=%.3f" % float(hero.get("fire_rate")))
	_check("Balance 初始攻速一致", _approx(Balance.value("hero_fire_rate"), 3.2), "value=%.3f" % Balance.value("hero_fire_rate"))
	_check("英雄初始傷害 22.0（補償低頻）", _approx(float(hero.get("base_damage")), 22.0), "base_damage=%.3f" % float(hero.get("base_damage")))

	hero.set("_aim", Vector2(1.0, 0.0))
	hero.call("_wave")
	var wave_cd := float(hero.get("_wave_cd"))
	_check("元素彈初始冷卻 0.313s", _approx(wave_cd, 1.0 / 3.2), "_wave_cd=%.3f" % wave_cd)
	hero.set("_melee_cd", 0.0)
	hero.call("_melee")
	var melee_cd := float(hero.get("_melee_cd"))
	_check("近戰初始冷卻 0.425s", _approx(melee_cd, 1.0 / 3.2 * 1.36), "_melee_cd=%.3f" % melee_cd)

	## 2. 等級攻速曲線：3.2 + 0.30*(lv-1)，封頂 6.0
	var curve := {1: 3.2, 5: 4.4, 10: 5.9, 11: 6.0, 20: 6.0, 60: 6.0}
	var prev := 0.0
	for lv in [1, 5, 10, 11, 20, 60]:
		hero.set("level", int(lv))
		hero.call("refresh_stats")
		var rate := float(hero.get("fire_rate"))
		var expected := float(curve[int(lv)])
		_check("Lv%d 攻速 %.2f/s" % [int(lv), expected], _approx(rate, expected) and rate >= prev,
			"fire_rate=%.3f, Balance=%.3f" % [rate, Balance.value("hero_fire_rate")])
		prev = rate
	_check("等級不影響移速", _approx(float(hero.get("speed")), 5.4), "speed=%.3f" % float(hero.get("speed")))

	## 3. 真實升級入口同步刷新攻速
	hero.set("level", 1)
	hero.set("xp", 0.0)
	hero.set("xp_need", 10.0)
	hero.call("add_xp", 10.0)
	_check("add_xp 升級即刷新攻速", int(hero.get("level")) == 2 and _approx(float(hero.get("fire_rate")), 3.5),
		"level=%d fire_rate=%.3f" % [int(hero.get("level")), float(hero.get("fire_rate"))])

	## 4. 卡片／天賦百分比仍疊在等級基底上
	Balance.run_bonus["hero_fire_rate"] = 0.2
	hero.call("refresh_stats")
	_check("百分比加成疊加等級基底", _approx(float(hero.get("fire_rate")), 3.5 * 1.2),
		"fire_rate=%.3f (3.5*1.2=4.200)" % float(hero.get("fire_rate")))
	Balance.run_bonus.clear()
	hero.call("refresh_stats")

	## 5. 全怪種移速統一 0.68×，保留相對快慢
	for kind in EXPECTED_ENEMY_SPEED:
		var e := Enemy.new()
		get_tree().root.add_child(e)
		e.setup(int(kind), 1.0)
		var expected_speed := float(EXPECTED_ENEMY_SPEED[int(kind)]) * SPEED_SCALE
		_check("怪種 %d 移速 %.3f" % [int(kind), expected_speed], _approx(e.speed, expected_speed),
			"speed=%.3f" % e.speed)
		e.free()

	var ewolf := Enemy.new()
	get_tree().root.add_child(ewolf)
	ewolf.setup(Enemy.WOLF, 1.0)
	var eswarm := Enemy.new()
	get_tree().root.add_child(eswarm)
	eswarm.setup(Enemy.SWARM, 1.0)
	_check("英雄 > 蜂群 > 狼 的相對速度", 5.4 > eswarm.speed and eswarm.speed > ewolf.speed,
		"hero=5.400 swarm=%.3f wolf=%.3f" % [eswarm.speed, ewolf.speed])
	ewolf.free()
	eswarm.free()

	_finish()


func _finish() -> void:
	print("[PACE][SUMMARY] PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(0 if _fail == 0 else 1)
