extends Node
## Godot Performance 監視器量測：離屏真實渲染（--position -3000,-3000），採樣 0/20/60/120 敵人與真實末波。
## 輸出 res://design/profiler-report.json；跑完即 quit，不開除錯埠、不推預覽。
## 同時支援 --headless 做無渲染對照（--out 可指定輸出路徑）。

const MAIN := "res://scenes/main.tscn"
const OUT_DEFAULT := "res://design/profiler-report.json"
const WARMUP := 30
const SAMPLES := 90
const STRESS_LEVELS := [20, 60, 120]
const KIND_POOL := [0, 0, 1, 1, 2, 3, 3, 4, 5, 6, 7]  # 依第四局後期波次分佈混合
const MONITOR_KEYS := {
	"process_ms": Performance.TIME_PROCESS,
	"physics_ms": Performance.TIME_PHYSICS_PROCESS,
	"draw_calls": Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME,
	"render_objects": Performance.RENDER_TOTAL_OBJECTS_IN_FRAME,
	"render_primitives": Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME,
	"video_mem_mb": Performance.RENDER_VIDEO_MEM_USED,
	"static_mem_mb": Performance.MEMORY_STATIC,
	"object_count": Performance.OBJECT_COUNT,
	"physics_2d_active": Performance.PHYSICS_2D_ACTIVE_OBJECTS,
	"physics_2d_pairs": Performance.PHYSICS_2D_COLLISION_PAIRS,
}

var _out := OUT_DEFAULT
var _started := false
var _done := false
var _main: Node
var _waves: Node
var _crystal: Node
var _hero: Node
var _cinematic: Node
var _ui_trans: Node
var _stage := 0
var _stage_busy := false
var _frame_in_stage := 0
var _stage_name := ""
var _samples: Array[Dictionary] = []
var _stages: Array[Dictionary] = []
var _prev_usec := 0
var _script_errors: Array[String] = []
var _stage_enemies: Array[Node] = []
var _rng := RandomNumberGenerator.new()
var _real_wave_wait := 0
var _real_spawned_total := 0
var _real_alive_at_sample := 0
var _stage_enemy_count := 0
var _last_stage_nodes := 0


func _ready() -> void:
	for a in OS.get_cmdline_args():
		if a.begins_with("--out="):
			_out = a.substr(6)
	_rng.seed = 20261223
	print("[PROF] display=%s out=%s" % [DisplayServer.get_name(), _out])
	set_process(false)
	call_deferred("_start")


func _start() -> void:
	var packed := load(MAIN) as PackedScene
	if packed == null:
		print("[PROF] FAIL main.tscn")
		_finish(false)
		return
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	for _i in 12:
		await get_tree().process_frame
	_waves = _main.get("waves")
	_crystal = _main.get("crystal")
	_hero = _main.get("hero")
	_cinematic = _main.get("cinematic")
	_ui_trans = get_node_or_null("/root/UiTrans")
	_main.set("first_wave_started", true)
	var loadout: Node = _main.get("loadout")
	if loadout != null:
		loadout.visible = false
	# 等章節開場演出收起，避免量到一次性轉場成本
	var guard := 0
	while guard < 400:
		await get_tree().process_frame
		guard += 1
		if not bool(_cinematic.call("is_busy")) and (_ui_trans == null or not bool(_ui_trans.call("is_busy"))):
			break
	# 水晶／英雄不死，純量測更新與渲染成本
	_crystal.set("hp", 1.0e9)
	_crystal.set("max_hp", 1.0e9)
	_hero.set("hp", 1.0e9)
	_hero.set("max_hp", 1.0e9)
	_prev_usec = Time.get_ticks_usec()
	_started = true
	set_process(true)
	_enter_stage("prep_0_enemies", 0)
	print("[PROF] ready node_count=%d" % _count_nodes())


func _count_nodes() -> int:
	var stack: Array[Node] = [get_tree().root]
	var total := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		total += 1
		for c in n.get_children():
			stack.append(c)
	return total


func _clear_stage_enemies() -> void:
	for e in _stage_enemies:
		if is_instance_valid(e):
			e.queue_free()
	_stage_enemies.clear()


func _spawn_stress_enemies(count: int) -> void:
	_clear_stage_enemies()
	var points: Array[Vector2] = _waves.get("spawn_points")
	for i in count:
		var kind: int = KIND_POOL[_rng.randi_range(0, KIND_POOL.size() - 1)]
		var pos := Vector2.ZERO
		if not points.is_empty():
			pos = points[_rng.randi_range(0, points.size() - 1)] + Vector2(
				_rng.randf_range(-2.0, 2.0), _rng.randf_range(-2.0, 2.0))
		else:
			var ang := _rng.randf() * TAU
			pos = Vector2(cos(ang), sin(ang)) * 18.0
		var e: Node = _main.call("_spawn_enemy", kind, pos, 3.0, false)
		e.set("hp", 1.0e9)
		e.set("max_hp", 1.0e9)
		e.set("damage", 0.0)
		_stage_enemies.append(e)


func _enter_stage(name: String, enemies: int) -> void:
	_stage_busy = false
	_stage_name = name
	_frame_in_stage = 0
	_samples.clear()
	_clear_stage_enemies()
	_spawn_stress_enemies(enemies)
	_stage_enemy_count = _stage_enemies.size()
	_last_stage_nodes = _count_nodes()
	print("[PROF][STAGE] %s target_enemies=%d actual=%d nodes=%d" % [name, enemies, _stage_enemy_count, _last_stage_nodes])


func _finish_stage() -> void:
	_stage_busy = true
	_clear_stage_enemies()
	for _i in 2:
		await get_tree().process_frame
	var vals := _stat(_samples, "wall_ms")
	var fps := _stat(_samples, "engine_fps")
	var proc := _stat(_samples, "process_ms")
	var phys := _stat(_samples, "physics_ms")
	var draws := _stat(_samples, "draw_calls")
	var objs := _stat(_samples, "render_objects")
	var prims := _stat(_samples, "render_primitives")
	var vmem := _stat(_samples, "video_mem_mb")
	var smem := _stat(_samples, "static_mem_mb")
	var ocnt := _stat(_samples, "object_count")
	var p2a := _stat(_samples, "physics_2d_active")
	var p2p := _stat(_samples, "physics_2d_pairs")
	var rec := {
		"stage": _stage_name,
		"samples": _samples.size(),
		"enemies": _stage_enemy_count if _stage != STRESS_LEVELS.size() + 1 else _real_alive_at_sample,
		"spawned_total": _real_spawned_total if _stage == STRESS_LEVELS.size() + 1 else _stage_enemy_count,
		"node_count": _last_stage_nodes,
		"wall_ms": vals,
		"engine_fps": fps,
		"process_ms": proc,
		"physics_ms": phys,
		"draw_calls": draws,
		"render_objects": objs,
		"render_primitives": prims,
		"video_mem_mb": vmem,
		"static_mem_mb": smem,
		"object_count": ocnt,
		"physics_2d_active": p2a,
		"physics_2d_pairs": p2p,
	}
	_stages.append(rec)
	print("[PROF][RESULT] %s n=%d enemies=%d fps_p50=%.1f wall_p50=%.2fms wall_p95=%.2fms draws_p50=%.0f nodes=%d" % [
		_stage_name, _samples.size(), rec["enemies"], fps["p50"], vals["p50"], vals["p95"], draws["p50"], _last_stage_nodes])
	_stage += 1
	_next_stage()


func _stat(arr: Array[Dictionary], key: String) -> Dictionary:
	var xs: Array[float] = []
	for s in arr:
		xs.append(float(s.get(key, 0.0)))
	if xs.is_empty():
		return {"avg": 0.0, "min": 0.0, "p50": 0.0, "p95": 0.0, "max": 0.0}
	xs.sort()
	var sum := 0.0
	for x in xs:
		sum += x
	var n := xs.size()
	return {
		"avg": snappedf(sum / float(n), 0.001),
		"min": snappedf(xs[0], 0.001),
		"p50": snappedf(xs[clampi(int(0.50 * (n - 1)), 0, n - 1)], 0.001),
		"p95": snappedf(xs[clampi(int(0.95 * (n - 1)), 0, n - 1)], 0.001),
		"max": snappedf(xs[n - 1], 0.001),
	}


func _next_stage() -> void:
	if _stage >= 1 and _stage <= STRESS_LEVELS.size():
		var target: int = STRESS_LEVELS[_stage - 1]
		_enter_stage("stress_%d_enemies" % target, target)
		return
	if _stage == STRESS_LEVELS.size() + 1:
		# 真實第四局第 12 波（52 隻含 Boss），以 4x 時間加速刷完後再 1x 採樣
		_clear_stage_enemies()
		_waves.set("run", 3)
		_waves.set("current_wave", 10)
		_waves.set("alive", 0)
		_waves.set("spawning", false)
		Engine.time_scale = 4.0
		_waves.call("start_next_wave")
		_real_wave_wait = 0
		_real_spawned_total = 52
		_enter_stage("real_run4_wave12", -1)
		return
	_stage_busy = false
	_finish(true)


func _process(_delta: float) -> void:
	if not _started or _done or _stage_busy:
		return
	if _stage == STRESS_LEVELS.size() + 1 and _stage_name == "real_run4_wave12":
		# 等真實波次刷怪完成（0.32s × 52 ≈ 16.6s 遊戲時間）
		if bool(_waves.get("spawning")) and _real_wave_wait < 2000:
			_real_wave_wait += 1
			return
		if Engine.time_scale != 1.0:
			Engine.time_scale = 1.0
			_frame_in_stage = 0
			_samples.clear()
			_prev_usec = Time.get_ticks_usec()
			_last_stage_nodes = _count_nodes()
			_real_alive_at_sample = int(_waves.get("alive"))
			print("[PROF][STAGE] real_run4_wave12 spawned_total=%d alive_at_sample=%d nodes=%d" % [
				_real_spawned_total, _real_alive_at_sample, _last_stage_nodes])
	_frame_in_stage += 1
	var now := Time.get_ticks_usec()
	var wall_ms := float(now - _prev_usec) / 1000.0
	_prev_usec = now
	if _frame_in_stage > WARMUP:
		var s: Dictionary = {"wall_ms": wall_ms, "engine_fps": float(Engine.get_frames_per_second())}
		for k in MONITOR_KEYS.keys():
			var v: float = float(Performance.get_monitor(int(MONITOR_KEYS[k])))
			if k == "process_ms" or k == "physics_ms":
				v *= 1000.0
			elif k == "video_mem_mb" or k == "static_mem_mb":
				v /= 1048576.0
			s[k] = v
		_samples.append(s)
	if _frame_in_stage >= WARMUP + SAMPLES:
		_finish_stage()


func _finish(ok: bool) -> void:
	_done = true
	set_process(false)
	Engine.time_scale = 1.0
	_clear_stage_enemies()
	var result := {
		"ok": ok,
		"display_server": DisplayServer.get_name(),
		"viewport": "%dx%d" % [ProjectSettings.get_setting("display/window/size/viewport_width", 0),
			ProjectSettings.get_setting("display/window/size/viewport_height", 0)],
		"godot_version": Engine.get_version_info()["string"],
		"renderer": ProjectSettings.get_setting("rendering/renderer/rendering_method", ""),
		"warmup_frames": WARMUP,
		"sample_frames": SAMPLES,
		"monitors": MONITOR_KEYS.keys(),
		"stages": _stages,
		"script_errors": _script_errors,
	}
	var f := FileAccess.open(_out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(result, "\t"))
		f.close()
	print("[PROF] === ok=%s stages=%d errors=%d out=%s ===" % [str(ok), _stages.size(), _script_errors.size(), _out])
	await get_tree().process_frame
	get_tree().quit(0 if ok and _script_errors.is_empty() else 1)
