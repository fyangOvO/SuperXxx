extends Node
## 節奏調校驗收：放大視角／英雄略快於最快小怪／移速硬上限（1s 不衝出半屏）／
## 左右鍵共用 2.0s 單一冷卻／等級只給天賦點不給屬性／局內卡片與局外天賦雙通道升速。
## 以 --headless 執行即可；跑完即 quit，不開除錯埠。

const MAIN_SCENE := "res://scenes/main.tscn"
const SPEED_SCALE := 0.68
const FOLLOW_ZOOM := 2.15
const OVERVIEW_ZOOM := 1.45
const HERO_SPEED := 4.0
const HERO_SPEED_MAX := 5.2
const HERO_FIRE_RATE := 0.5
const HERO_FIRE_RATE_MAX := 3.0
const HERO_DAMAGE := 48.0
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
	var rig = _main.get("cam_rig")
	var cam: Camera2D = rig.get("camera") as Camera2D
	_check("開局跟隨縮放 %.2f" % FOLLOW_ZOOM,
		cam != null and _approx(cam.zoom.x, FOLLOW_ZOOM, 0.02), "zoom=%.3f" % (cam.zoom.x if cam != null else -1.0))
	_check("全景縮放 %.2f" % OVERVIEW_ZOOM,
		rig != null and _approx(float(rig.get("overview_zoom")), OVERVIEW_ZOOM),
		"overview=%.3f" % float(rig.get("overview_zoom")))

	## 1. 初始移動與攻擊節奏
	_check("英雄初始移速 %.1f" % HERO_SPEED, _approx(float(hero.get("speed")), HERO_SPEED),
		"speed=%.3f" % float(hero.get("speed")))
	_check("Balance 初始移速一致", _approx(Balance.value("hero_speed"), HERO_SPEED),
		"value=%.3f" % Balance.value("hero_speed"))
	_check("英雄初始攻速 %.1f/s（2 秒一擊）", _approx(float(hero.get("fire_rate")), HERO_FIRE_RATE),
		"fire_rate=%.3f" % float(hero.get("fire_rate")))
	_check("Balance 初始攻速一致", _approx(Balance.value("hero_fire_rate"), HERO_FIRE_RATE),
		"value=%.3f" % Balance.value("hero_fire_rate"))
	_check("英雄初始傷害 %.1f（低頻補償）" % HERO_DAMAGE,
		_approx(float(hero.get("base_damage")), HERO_DAMAGE),
		"base_damage=%.3f" % float(hero.get("base_damage")))

	## 2. 左右鍵共用單一冷卻：按住、連點、左右交替都不能繞過
	hero.set("_aim", Vector2(1.0, 0.0))
	hero.call("_wave")
	var wave_cd := float(hero.get("_wave_cd"))
	_check("右鍵元素彈冷卻 2.000s", _approx(wave_cd, 2.0), "_wave_cd=%.3f" % wave_cd)
	_check("右鍵同步鎖住左鍵近戰", _approx(float(hero.get("_melee_cd")), 2.0)
		and _approx(float(hero.get("_attack_cd")), 2.0),
		"_melee_cd=%.3f _attack_cd=%.3f" % [float(hero.get("_melee_cd")), float(hero.get("_attack_cd"))])
	hero.call("_melee")
	_check("左鍵近戰不受連點加速", _approx(float(hero.get("_attack_cd")), 2.0)
		and _approx(float(hero.get("_wave_cd")), 2.0),
		"_attack_cd=%.3f _wave_cd=%.3f" % [float(hero.get("_attack_cd")), float(hero.get("_wave_cd"))])

	## 3. 等級只給天賦點，不直接給攻速／移速／傷害
	for lv in [1, 5, 10, 20, 60]:
		hero.set("level", int(lv))
		hero.call("refresh_stats")
		_check("Lv%d 不自動加攻速／移速／傷害" % int(lv),
			_approx(float(hero.get("fire_rate")), HERO_FIRE_RATE)
			and _approx(float(hero.get("speed")), HERO_SPEED)
			and _approx(float(hero.get("base_damage")), HERO_DAMAGE),
			"rate=%.3f speed=%.3f dmg=%.1f" % [float(hero.get("fire_rate")),
				float(hero.get("speed")), float(hero.get("base_damage"))])
	hero.set("level", 1)
	hero.set("xp", 0.0)
	hero.set("xp_need", 10.0)
	hero.call("add_xp", 10.0)
	_check("add_xp 升級仍不自動改節奏", int(hero.get("level")) == 2
		and _approx(float(hero.get("fire_rate")), HERO_FIRE_RATE),
		"level=%d fire_rate=%.3f" % [int(hero.get("level")), float(hero.get("fire_rate"))])

	## 4. 局內卡片升移速／攻速，且移速硬上限不破「1s 不衝出半屏」
	Balance.run_bonus["hero_speed"] = 0.10
	Balance.run_bonus["hero_fire_rate"] = 0.20
	hero.call("refresh_stats")
	_check("局內卡片升移速 +10%", _approx(float(hero.get("speed")), HERO_SPEED * 1.10),
		"speed=%.3f" % float(hero.get("speed")))
	_check("局內卡片升攻速 +20%", _approx(float(hero.get("fire_rate")), HERO_FIRE_RATE * 1.20),
		"fire_rate=%.3f" % float(hero.get("fire_rate")))
	Balance.run_bonus["hero_speed"] = 3.0
	Balance.run_bonus["hero_fire_rate"] = 20.0
	hero.call("refresh_stats")
	_check("移速硬上限 %.1f" % HERO_SPEED_MAX, _approx(float(hero.get("speed")), HERO_SPEED_MAX),
		"speed=%.3f" % float(hero.get("speed")))
	_check("攻速硬上限 %.1f/s" % HERO_FIRE_RATE_MAX,
		_approx(float(hero.get("fire_rate")), HERO_FIRE_RATE_MAX),
		"fire_rate=%.3f" % float(hero.get("fire_rate")))
	var px_per_world := absf(Iso.to_screen(Iso.wasd_to_world(false, false, false, true).normalized()).x)
	var half_screen_1024 := 512.0 / FOLLOW_ZOOM
	var half_screen_1280 := 640.0 / FOLLOW_ZOOM
	_check("1s 水平位移不超 1024 視口半屏", HERO_SPEED_MAX * px_per_world < half_screen_1024,
		"move=%.1fpx half(1024)=%.1fpx ratio=%.1f%%" % [HERO_SPEED_MAX * px_per_world,
			half_screen_1024, 100.0 * HERO_SPEED_MAX * px_per_world / half_screen_1024])
	_check("1s 水平位移不超 1280 視口半屏", HERO_SPEED_MAX * px_per_world < half_screen_1280,
		"move=%.1fpx half(1280)=%.1fpx ratio=%.1f%%" % [HERO_SPEED_MAX * px_per_world,
			half_screen_1280, 100.0 * HERO_SPEED_MAX * px_per_world / half_screen_1280])
	Balance.run_bonus.clear()
	hero.call("refresh_stats")

	## 5. 局外天賦樹升移速／攻速
	var saved_ranks: Dictionary = Meta.talent_ranks["hero"].duplicate(true)
	Meta.talent_ranks["hero"]["pass_swift_1"] = 1
	Meta.talent_ranks["hero"]["pass_swift_2"] = 1
	Meta.talent_ranks["hero"]["pass_fury_1"] = 1
	Meta.invalidate_cache()
	hero.call("refresh_stats")
	_check("局外天賦升移速 +12%", _approx(float(hero.get("speed")), HERO_SPEED * 1.12),
		"speed=%.3f" % float(hero.get("speed")))
	_check("局外天賦升攻速 +8%", _approx(float(hero.get("fire_rate")), HERO_FIRE_RATE * 1.08),
		"fire_rate=%.3f" % float(hero.get("fire_rate")))
	Meta.talent_ranks["hero"] = saved_ranks
	Meta.invalidate_cache()
	hero.call("refresh_stats")

	## 6. 卡片池包含局內移速與攻速升級
	var card_ids := []
	for c in Cards.POOL:
		card_ids.append(String(c["id"]))
	_check("局內移速卡 fleet/gale 就緒", card_ids.has("fleet") and card_ids.has("gale"), str(card_ids))
	_check("局內攻速卡 swift/storm 就緒", card_ids.has("swift") and card_ids.has("storm"), str(card_ids))

	## 7. 全怪種移速統一 0.68×，英雄只比最快小怪快一點點
	var fastest_enemy := 0.0
	for kind in EXPECTED_ENEMY_SPEED:
		var e := Enemy.new()
		get_tree().root.add_child(e)
		e.setup(int(kind), 1.0)
		var expected_speed := float(EXPECTED_ENEMY_SPEED[int(kind)]) * SPEED_SCALE
		_check("怪種 %d 移速 %.3f" % [int(kind), expected_speed], _approx(e.speed, expected_speed),
			"speed=%.3f" % e.speed)
		fastest_enemy = maxf(fastest_enemy, e.speed)
		e.free()
	var ewolf := Enemy.new()
	get_tree().root.add_child(ewolf)
	ewolf.setup(Enemy.WOLF, 1.0)
	var eswarm := Enemy.new()
	get_tree().root.add_child(eswarm)
	eswarm.setup(Enemy.SWARM, 1.0)
	_check("英雄略快於最快小怪（5%~10%）",
		HERO_SPEED > fastest_enemy and HERO_SPEED / fastest_enemy - 1.0 <= 0.10,
		"hero=%.3f fastest=%.3f diff=+%.1f%%" % [HERO_SPEED, fastest_enemy,
			100.0 * (HERO_SPEED / fastest_enemy - 1.0)])
	_check("蜂群 > 狼 的相對速度", eswarm.speed > ewolf.speed,
		"swarm=%.3f wolf=%.3f" % [eswarm.speed, ewolf.speed])
	ewolf.free()
	eswarm.free()

	_finish()


func _finish() -> void:
	print("[PACE][SUMMARY] PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(0 if _fail == 0 else 1)
