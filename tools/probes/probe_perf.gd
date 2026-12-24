extends SceneTree
## probe_perf.gd — 600 幀效能基線探針（headless）
##
## 用途：在 headless 下實跑 `res://scenes/main.tscn`，量 600 幀的 frame delta 中位數／p90／p99／最大值，
##       並抓一份 `Performance.get_monitor()` 快照，寫進 `tools/probes/probe_perf.json`。
##       它是 ADR-005 I-25「拆檔前後熱路徑預算不退化」的基線：**拆檔前先有數字，拆檔後才有得比**。
##
## 誠實邊界（先寫明，免得有人拿這數字去講「跑得到 120fps」）：
##   - `--headless` 沒有 GPU、沒有 vsync、主循環不受 `Engine.max_fps` 限制 → 這個中位數是
##     **CPU 端主循環＋腳本＋碰撞的單幀成本**，不是玩家看到的 FPS。
##   - 有噪聲（同機同指令碼重跑約 ±10~20%）：所以門檻是「中位數偏離黃金值 > 50% 才 FAIL」，
##     不是 I-25 的 ±5%——5% 要靠同一次開機內「拆前／拆後」連跑兩次比，屬 EPIC-3 的操作。
##
## 跑法：
##   godot --headless --path . -s tools/probes/probe_perf.gd
##   godot --headless --path . -s tools/probes/probe_perf.gd -- --write
## 退出碼：0 = PASS；1 = FAIL（或場景建不起來）。

const MAIN_SCENE := "res://scenes/main.tscn"
const GOLDEN_PATH := "res://tools/probes/probe_perf.json"
const WARMUP_FRAMES := 120
const MEASURE_FRAMES := 600
const DRIFT_FAIL_RATIO := 0.5   ## 中位數偏離黃金值超過 50% 視為退化（見檔頭「誠實邊界」）
const FORMAT_VERSION := 1

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var user_args := OS.get_cmdline_user_args()
	var force_write: bool = ("--write" in user_args)

	var packed: PackedScene = load(MAIN_SCENE)
	if packed == null:
		print("[PERF FAIL] 無法載入 %s" % MAIN_SCENE)
		quit(1)
		return
	var main: Node = packed.instantiate()
	get_root().add_child(main)
	_check("main.tscn 已實例化並掛到 root", main != null)

	# 暖機：讓森林生成、首幀資源載入、Tween 啟動都跑完，不計入統計
	for i in WARMUP_FRAMES:
		await process_frame

	# 進入戰鬥（第 1 波），量的是「有敵人有塔有 HUD」的幀，不是空場
	if main.has_method("_start_next_wave"):
		main.call("_start_next_wave")
		_check("已呼叫 _start_next_wave()（量測期間有戰鬥）", true)
	else:
		_check("main 有 _start_next_wave()", false, "探針找不到入口，量到的會是空場幀")

	var samples: Array[float] = []
	for i in MEASURE_FRAMES:
		var t0 := Time.get_ticks_usec()
		await process_frame
		samples.append(float(Time.get_ticks_usec() - t0) / 1000.0)

	_check("採到 %d 個樣本" % MEASURE_FRAMES, samples.size() == MEASURE_FRAMES, "實際 %d" % samples.size())
	var sorted: Array = samples.duplicate()
	sorted.sort()
	var median: float = float(sorted[int(sorted.size() * 0.5)])
	var p90: float = float(sorted[int(sorted.size() * 0.9)])
	var p99: float = float(sorted[int(sorted.size() * 0.99)])
	var vmax: float = float(sorted[sorted.size() - 1])
	var mean := 0.0
	for v in samples:
		mean += v
	mean /= float(samples.size())

	var monitors := _monitors()
	print("[PERF] frames=%d median=%.2fms mean=%.2fms p90=%.2fms p99=%.2fms max=%.2fms" % [
		MEASURE_FRAMES, median, mean, p90, p99, vmax])
	print("[PERF] monitors=%s" % str(monitors))

	var now := {
		"format_version": FORMAT_VERSION,
		"engine": str(Engine.get_version_info().get("string", "?")),
		"renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "?")),
		"display": DisplayServer.get_name(),
		"frames": MEASURE_FRAMES,
		"warmup_frames": WARMUP_FRAMES,
		"median_ms": snappedf(median, 0.01),
		"mean_ms": snappedf(mean, 0.01),
		"p90_ms": snappedf(p90, 0.01),
		"p99_ms": snappedf(p99, 0.01),
		"max_ms": snappedf(vmax, 0.01),
		"monitors": monitors,
	}

	if force_write or not FileAccess.file_exists(GOLDEN_PATH):
		var f := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		if f == null:
			print("[PERF FAIL] 無法寫入 %s" % GOLDEN_PATH)
			quit(1)
			return
		f.store_string(JSON.stringify(now, "  ", true) + "\n")
		f.close()
		print("[PERF] 已寫入黃金基線 %s" % GOLDEN_PATH)
	else:
		var golden = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN_PATH))
		if typeof(golden) != TYPE_DICTIONARY:
			_check("黃金檔格式正確", false, GOLDEN_PATH)
		else:
			var base := float(golden.get("median_ms", 0.0))
			_check("黃金檔有 median_ms", base > 0.0, str(golden.get("median_ms", "缺")))
			if base > 0.0:
				var drift := absf(median - base) / base
				_check("中位數偏離黃金值 < %.0f%%（golden=%.2fms now=%.2fms，偏離 %.1f%%）" % [
					DRIFT_FAIL_RATIO * 100.0, base, median, drift * 100.0],
					drift < DRIFT_FAIL_RATIO, "偏離 %.1f%%" % (drift * 100.0))
			_check("黃金檔的 engine/renderer 與現況一致（跨環境比較不成立）",
				String(golden.get("engine", "")) == now["engine"] and String(golden.get("renderer", "")) == now["renderer"],
				"golden=%s/%s now=%s/%s" % [str(golden.get("engine", "?")), str(golden.get("renderer", "?")), now["engine"], now["renderer"]])

	main.queue_free()
	print("[PERF] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[PERF] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _monitors() -> Dictionary:
	var out := {}
	var pairs := [
		["TIME_FPS", Performance.TIME_FPS],
		["TIME_PROCESS", Performance.TIME_PROCESS],
		["TIME_PHYSICS_PROCESS", Performance.TIME_PHYSICS_PROCESS],
		["MEMORY_STATIC", Performance.MEMORY_STATIC],
		["MEMORY_STATIC_MAX", Performance.MEMORY_STATIC_MAX],
		["OBJECT_COUNT", Performance.OBJECT_COUNT],
		["OBJECT_NODE_COUNT", Performance.OBJECT_NODE_COUNT],
		["OBJECT_RESOURCE_COUNT", Performance.OBJECT_RESOURCE_COUNT],
		["OBJECT_ORPHAN_NODE_COUNT", Performance.OBJECT_ORPHAN_NODE_COUNT],
		["PHYSICS_2D_ACTIVE_OBJECTS", Performance.PHYSICS_2D_ACTIVE_OBJECTS],
		["PHYSICS_2D_COLLISION_PAIRS", Performance.PHYSICS_2D_COLLISION_PAIRS],
		["RENDER_TOTAL_OBJECTS_IN_FRAME", Performance.RENDER_TOTAL_OBJECTS_IN_FRAME],
		["RENDER_TOTAL_DRAW_CALLS_IN_FRAME", Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME],
		["RENDER_TEXTURE_MEM_USED", Performance.RENDER_TEXTURE_MEM_USED],
		["RENDER_BUFFER_MEM_USED", Performance.RENDER_BUFFER_MEM_USED],
		["RENDER_VIDEO_MEM_USED", Performance.RENDER_VIDEO_MEM_USED],
	]
	for p in pairs:
		out[p[0]] = snappedf(float(Performance.get_monitor(p[1])), 0.001)
	return out


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[PERF PASS] %s" % label)
	else:
		_fail += 1
		print("[PERF FAIL] %s — %s" % [label, detail])
