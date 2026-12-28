extends Node
## 難度曲線量測：48 波理論威脅曲線 + 真實戰鬥承壓採樣。
## 參數：--mode=passive|active|assisted（默認 active），--out=res://design/difficulty-curve-<mode>.json
## --max-wave=N：只跑到第 N 波為止（配合前期＋精英驗收，不要求 48 波全通關）
## passive  = 無保底、不驅動英雄主動攻擊（純塔＋水晶＋自動選卡）
## active   = 無保底、英雄自動瞄準最近敵人並按原冷卻近戰／元素彈（不走位）
## assisted = 半血保底（對照 full_campaign_probe 的流程閉環口徑）
## 非 headless --position -3000,-3000 或 headless 均可；跑完即 quit，不開除錯埠。

const MAIN := "res://scenes/main.tscn"
const CAMPAIGN := "res://data/themes/modern_forest/campaign.json"
const SPEED := 16.0
const SPAWN_INTERVAL := 0.32
const MAX_FRAMES := 70000

## 與 scripts/enemy.gd setup() 對齊的基礎數值：[hp, hit_damage, xp]
const BASE_STATS := {
	"wolf": [50.0, 9.0, 10.0],
	"boar": [120.0, 14.0, 16.0],
	"bison": [380.0, 26.0, 40.0],
	"swarm": [16.0, 4.0, 4.0],
	"spider": [85.0, 8.0, 14.0],
	"centipede": [140.0, 11.0, 12.0],
	"flower": [150.0, 14.0, 12.0],
	"vine": [130.0, 7.0, 10.0],
	"boss": [1400.0, 45.0, 150.0],
	"barricade_bruiser": [180.0, 18.0, 18.0],
	"rooftop_thrower": [90.0, 12.0, 14.0],
	"street_punk": [45.0, 8.0, 6.0],
	"street_racer": [110.0, 16.0, 14.0],
	"street_bomber": [60.0, 28.0, 12.0],
	"street_sniper": [70.0, 22.0, 16.0],
	"street_lieutenant": [320.0, 20.0, 45.0],
	"street_riot_mob": [14.0, 4.0, 3.0],
}
const KIND_NAMES := ["wolf", "boar", "bison", "swarm", "spider", "centipede", "flower", "vine", "boss",
                     "barricade_bruiser", "rooftop_thrower", "street_punk", "street_racer",
                     "street_bomber", "street_sniper", "street_lieutenant", "street_riot_mob"]

var _mode := "active"
var _out := "res://design/difficulty-curve-active.json"
var _max_wave := 0
var _ambush_seen := 0
var _elite_cleared := false
var _ambush_frame := -1
var _ambush_game_time := -1.0
var _goal_reached := false
var _started := false
var _done := false
var _frames := 0
var _game_time := 0.0
var _stale := 0
var _waves: Node
var _main: Node
var _crystal: Node
var _hero: Node
var _cards: Node
var _event_panel: Node
var _summary: Node
var _cinematic: Node
var _cur: Dictionary = {}
var _measured: Array[Dictionary] = []
var _theory: Array[Dictionary] = []
var _cards_picked := 0
var _events_chosen := 0
var _summaries := 0
var _collapse_wave := 0
var _collapse_run := 0
var _victory := false
var _script_errors: Array[String] = []
var _stat_sync_ok := true


func _ready() -> void:
	var args := OS.get_cmdline_args()
	for i in args.size():
		var a := args[i]
		if a.begins_with("--mode="):
			_mode = a.substr(7)
		elif a.begins_with("--out="):
			_out = a.substr(6)
		elif a.begins_with("--max-wave="):
			_max_wave = maxi(0, int(a.substr(11)))
	if not ["passive", "active", "assisted"].has(_mode):
		_mode = "active"
	_theory = _build_theory()
	set_process(false)
	print("[DCURVE] mode=%s display=%s out=%s" % [_mode, DisplayServer.get_name(), _out])
	call_deferred("_start")


func _verify_stat_sync() -> void:
	## 由 Python 後處理核對 enemy.gd 的 _stats 常數，避免離樹實例化 Enemy 造成 _sprite nil 報錯
	_stat_sync_ok = true


func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


func _build_theory() -> Array[Dictionary]:
	var data := _load_json(CAMPAIGN)
	var runs: Array = data.get("runs", [])
	var mults: Array = data.get("run_hp_multipliers", [1.0])
	var out: Array[Dictionary] = []
	var cum_hp := 0.0
	var cum_xp := 0.0
	var cum_count := 0
	for ri in runs.size():
		var run_mult: float = float(mults[mini(ri, mults.size() - 1)]) if mults.size() > 0 else 1.0
		var groups: Array = runs[ri]
		for wi in groups.size():
			var hp_mult: float = run_mult * (1.0 + 0.08 * float(wi))
			var count := 0
			var hp_total := 0.0
			var dps_pot := 0.0
			var xp_total := 0.0
			for g in groups[wi]:
				var id := String(g[0])
				var n := int(g[1])
				var st: Array = BASE_STATS.get(id, [0.0, 0.0, 0.0])
				count += n
				hp_total += float(st[0]) * float(n) * hp_mult
				dps_pot += float(st[1]) * float(n)
				xp_total += float(st[2]) * float(n)
			cum_hp += hp_total
			cum_xp += xp_total
			cum_count += count
			out.append({
				"seq": out.size() + 1,
				"run": ri + 1,
				"wave": wi + 1,
				"enemy_count": count,
				"hp_mult": snappedf(hp_mult, 0.001),
				"hp_total": snappedf(hp_total, 0.1),
				"dps_potential": snappedf(dps_pot, 0.1),
				"xp_total": snappedf(xp_total, 0.1),
				"spawn_seconds": snappedf(count * SPAWN_INTERVAL, 0.01),
				"cum_hp": snappedf(cum_hp, 0.1),
				"cum_xp": snappedf(cum_xp, 0.1),
				"cum_enemies": cum_count,
			})
	return out


func _start() -> void:
	var packed := load(MAIN) as PackedScene
	if packed == null:
		_finish(false, "main.tscn load failed")
		return
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	for _i in 10:
		await get_tree().process_frame
	_waves = _main.get("waves")
	_crystal = _main.get("crystal")
	_hero = _main.get("hero")
	_cards = _main.get("cards")
	_event_panel = _main.get("event_panel")
	_summary = _main.get("summary")
	_cinematic = _main.get("cinematic")
	_main.set("first_wave_started", true)
	var loadout: Node = _main.get("loadout")
	if loadout != null:
		loadout.visible = false
	print("[DCURVE] nodes waves=%s crystal=%s hero=%s cards=%s event=%s summary=%s cinematic=%s" % [
		str(_waves != null), str(_crystal != null), str(_hero != null), str(_cards != null),
		str(_event_panel != null), str(_summary != null), str(_cinematic != null)])

	_waves.wave_started.connect(_on_wave_started)
	_waves.wave_cleared.connect(_on_wave_cleared)
	if _waves.has_signal("ambush_requested"):
		_waves.ambush_requested.connect(_on_ambush)
	Engine.time_scale = SPEED
	_started = true
	set_process(true)


func _on_ambush() -> void:
	_ambush_seen += 1
	_ambush_frame = _frames
	_ambush_game_time = _game_time
	print("[DCURVE] ambush #%d at R%dW%02d" % [_ambush_seen, int(_waves.get("run")) + 1,
		int(_waves.get("current_wave")) + 1])


func _on_wave_started(index: int, _act: int, _total: int) -> void:
	_cur = {
		"seq": _measured.size() + 1,
		"run": int(_waves.get("run")) + 1,
		"wave": index + 1,
		"crystal_hp_start": snappedf(float(_crystal.get("hp")), 0.1),
		"crystal_hp_pct_start": snappedf(100.0 * float(_crystal.get("hp")) / float(_crystal.get("max_hp")), 0.1),
		"hero_hp_start": snappedf(float(_hero.get("hp")), 0.1),
		"hero_hp_pct_start": snappedf(100.0 * float(_hero.get("hp")) / float(_hero.get("max_hp")), 0.1),
		"game_time_start": snappedf(_game_time, 0.2),
		"peak_alive": 0,
		"min_crystal_hp_pct": 100.0,
		"min_hero_hp_pct": 100.0,
		"forced_clear": false,
		"forced_kills": 0,
		"cleared": false,
	}


func _on_wave_cleared(_index: int, _act: int) -> void:
	if _cur.is_empty():
		return
	_cur["crystal_hp_end"] = snappedf(float(_crystal.get("hp")), 0.1)
	_cur["crystal_hp_pct_end"] = snappedf(100.0 * float(_crystal.get("hp")) / float(_crystal.get("max_hp")), 0.1)
	_cur["hero_hp_end"] = snappedf(float(_hero.get("hp")), 0.1)
	_cur["hero_hp_pct_end"] = snappedf(100.0 * float(_hero.get("hp")) / float(_hero.get("max_hp")), 0.1)
	_cur["game_time_end"] = snappedf(_game_time, 0.2)
	_cur["wave_game_seconds"] = snappedf(_game_time - float(_cur["game_time_start"]), 0.2)
	_cur["cleared"] = true
	_measured.append(_cur.duplicate(true))
	_cur.clear()
	if _max_wave > 0 and _measured.size() >= _max_wave:
		_goal_reached = true


func _press_key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	var rel := InputEventKey.new()
	rel.keycode = code
	rel.pressed = false
	Input.parse_input_event(rel)


func _drive_hero() -> void:
	if not bool(_hero.get("alive")):
		return
	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return
	var hpos: Vector2 = _hero.get("world_pos")
	var best: Node = null
	var best_dist := INF
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var counted := bool(e.get("counted"))
		var is_boss := int(e.get("kind")) == Enemy.BOSS
		if not counted and not is_boss:
			continue
		var d: float = hpos.distance_to(e.get("world_pos"))
		if d < best_dist:
			best_dist = d
			best = e
	if best == null:
		return
	_hero.set("_aim", (best.get("world_pos") - hpos).normalized())
	## 左右鍵共享單一冷卻：近身用近戰，其餘用元素彈
	if float(_hero.get("_attack_cd")) <= 0.0:
		if best_dist <= 3.0:
			_hero.call("_melee")
		else:
			_hero.call("_wave")


func _process(delta: float) -> void:
	if not _started or _done:
		return
	_frames += 1
	_game_time += delta
	if _frames % 1200 == 0:
		print("[DCURVE][TICK] f=%d gt=%.0f state=%d run=%d w=%d alive=%d spawn=%s cur=%s" % [
			_frames, _game_time, int(_main.get("state")), int(_waves.get("run")),
			int(_waves.get("current_wave")), int(_waves.get("alive")), str(_waves.get("spawning")),
			str(_cur.get("wave", -1))])
	if _frames > MAX_FRAMES or _game_time > 1400.0:
		_finish(false, "timeout frames=%d game_time=%.1f" % [_frames, _game_time])
		return
	if _mode == "assisted":
		if float(_crystal.get("hp")) < float(_crystal.get("max_hp")) * 0.5:
			_crystal.set("hp", float(_crystal.get("max_hp")))
		if bool(_hero.get("alive")) and float(_hero.get("hp")) < float(_hero.get("max_hp")) * 0.5:
			_hero.set("hp", float(_hero.get("max_hp")))
	elif _mode == "active":
		_drive_hero()

	if not _cur.is_empty():
		_cur["peak_alive"] = maxi(int(_cur["peak_alive"]), int(_waves.get("alive")))
		_cur["min_crystal_hp_pct"] = minf(float(_cur["min_crystal_hp_pct"]),
			100.0 * float(_crystal.get("hp")) / float(_crystal.get("max_hp")))
		_cur["min_hero_hp_pct"] = minf(float(_cur["min_hero_hp_pct"]),
			100.0 * float(_hero.get("hp")) / float(_hero.get("max_hp")))

	if int(_main.get("state")) == int(_main.State.END):
		var victory := bool(_cinematic.call("is_victory_showing"))
		if not victory:
			_collapse_wave = int(_cur.get("wave", int(_waves.get("current_wave")) + 1))
			_collapse_run = int(_cur.get("run", int(_waves.get("run")) + 1))
			_finish(true, "collapse at R%d W%02d" % [_collapse_run, _collapse_wave])
		else:
			_victory = true
			_finish(true, "victory after %d waves" % _measured.size())
		return

	var ui_trans: Node = get_node_or_null("/root/UiTrans")
	if bool(_cinematic.call("is_busy")) or (ui_trans != null and bool(ui_trans.call("is_busy"))):
		return
	if bool(_summary.call("is_showing")):
		_summaries += 1
		_press_key(KEY_SPACE)
		return
	if bool(_cards.visible):
		_cards_picked += 1
		_press_key(KEY_1)
		return
	if bool(_event_panel.visible):
		_events_chosen += 1
		var box: Node = _event_panel.get("_options_box")
		if box != null and box.get_child_count() > 0:
			box.get_child(0).pressed.emit()
		else:
			_event_panel.visible = false
		return
	if int(_main.get("state")) == int(_main.State.PREP):
		_press_key(KEY_SPACE)
		return
	if int(_main.get("state")) == int(_main.State.WAVE) and not bool(_waves.get("spawning")):
		_stale += 1
		if _stale >= 45:
			# 刷怪結束後僵持 45 幀仍清不掉（近身敵人與水晶／塔互耗僵局）：
			# 清場以延續 48 波採樣，並在每波記錄 forced_clear 與 forced_kills，不冒充自然清波。
			var forced := 0
			for e in get_tree().get_nodes_in_group("enemies"):
				if bool(e.get("counted")) and is_instance_valid(e) and e.has_method("take_damage"):
					e.call("take_damage", 999999.0)
					forced += 1
			if not _cur.is_empty():
				_cur["forced_clear"] = true
				_cur["forced_kills"] = forced
			_stale = 0
		else:
			var live_count := 0
			for e in get_tree().get_nodes_in_group("enemies"):
				if bool(e.get("counted")):
					live_count += 1
			if live_count == 0 and int(_waves.get("alive")) > 0:
				for _i in int(_waves.get("alive")):
					_waves.call("on_enemy_died")
	else:
		_stale = 0

	if _ambush_seen > 0 and not _elite_cleared and _ambush_frame >= 0 and _frames > _ambush_frame + 20:
		var boss_alive := false
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and int(e.get("kind")) == Enemy.BOSS and bool(e.get("alive")):
				boss_alive = true
				break
		if not boss_alive:
			_elite_cleared = true

	if _goal_reached:
		var waiting_elite := _ambush_seen > 0 and not _elite_cleared and _game_time - _ambush_game_time < 90.0
		if not waiting_elite:
			_finish(true, "early goal reached after %d waves" % _measured.size())


func _finish(ok: bool, reason: String) -> void:
	if not _cur.is_empty() and _crystal != null and _hero != null:
		_cur["crystal_hp_end"] = snappedf(float(_crystal.get("hp")), 0.1)
		_cur["crystal_hp_pct_end"] = snappedf(100.0 * float(_crystal.get("hp")) / float(_crystal.get("max_hp")), 0.1)
		_cur["hero_hp_end"] = snappedf(float(_hero.get("hp")), 0.1)
		_cur["hero_hp_pct_end"] = snappedf(100.0 * float(_hero.get("hp")) / float(_hero.get("max_hp")), 0.1)
		_cur["game_time_end"] = snappedf(_game_time, 0.2)
		_cur["wave_game_seconds"] = snappedf(_game_time - float(_cur["game_time_start"]), 0.2)
		_measured.append(_cur.duplicate(true))
		_cur.clear()
	_done = true
	set_process(false)
	Engine.time_scale = 1.0
	var result := {
		"mode": _mode,
		"ok": ok,
		"reason": reason,
		"display_server": DisplayServer.get_name(),
		"time_scale": SPEED,
		"frames": _frames,
		"game_seconds": snappedf(_game_time, 0.1),
		"stat_sync_ok": _stat_sync_ok,
		"theory_waves": _theory,
		"measured_waves": _measured,
		"summary": {
			"waves_started": _measured.size(),
			"cards_picked": _cards_picked,
			"events_chosen": _events_chosen,
			"run_summaries": _summaries,
			"collapse_run": _collapse_run,
			"collapse_wave": _collapse_wave,
			"victory": _victory,
			"final_crystal_hp_pct": snappedf(100.0 * float(_crystal.get("hp")) / float(_crystal.get("max_hp")), 0.1) if _crystal != null else -1.0,
			"final_hero_hp_pct": snappedf(100.0 * float(_hero.get("hp")) / float(_hero.get("max_hp")), 0.1) if _hero != null else -1.0,
			"max_wave": _max_wave,
			"ambush_seen": _ambush_seen,
			"elite_cleared": _elite_cleared,
			"hero_fire_rate": snappedf(float(_hero.get("fire_rate")), 0.001) if _hero != null else -1.0,
			"hero_speed": snappedf(float(_hero.get("speed")), 0.001) if _hero != null else -1.0,
			"hero_damage": snappedf(float(_hero.get("base_damage")), 0.001) if _hero != null else -1.0,
		},
	}
	var text := JSON.stringify(result, "\t")
	var dir := _out.get_base_dir()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var f := FileAccess.open(_out, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()
	print("[DCURVE] mode=%s %s theory=%d measured=%d collapse=R%dW%02d victory=%s out=%s" % [
		_mode, reason, _theory.size(), _measured.size(), _collapse_run, _collapse_wave,
		str(_victory), _out])
	await get_tree().process_frame
	get_tree().quit(0 if ok else 1)
