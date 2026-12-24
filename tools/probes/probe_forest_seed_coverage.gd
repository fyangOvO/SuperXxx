extends SceneTree
## probe_forest_seed_coverage.gd — 森林 50 seed 覆蓋度探針（S0-13／G-11）
##
## 為什麼還需要它（有了 `probe_forest_seed` 的 5 seed 之後）：
##   `probe_forest_seed` 只是 5 個 seed 的「回歸鎖」。但如果森林生成在**多數 seed 上其實收斂到同一張圖**
##   （例：驗證失敗一律回同一個安全樣板），那 5 個 hash 全綠也證明不了什麼——拆分照樣可能改壞生成。
##   本探針跑 **50 個 seed**（含固定的 5 個黃金 seed），檢查：(1) 50 個 aggregate 互不相同；
##   (2) 沒有一個 seed 落到 `fallback_used`；(3) 有一半以上的 seed 通過 `validation.ok`；
##   (4) 同一個 seed 連跑兩次 hash 相同（確定性自檢）。產出 `tools/probes/forest_seed_coverage.json`。
##
## 跑法：godot --headless --path . -s tools/probes/probe_forest_seed_coverage.gd
## 退出碼：0 = PASS；1 = FAIL。

const OUT_PATH := "res://tools/probes/forest_seed_coverage.json"
const FIELDS := ["terrain", "height", "flags", "zone", "road_mask", "blocked"]
const GOLDEN_SEEDS := [20261223, 1, 7, 42, 999]
const EXTRA_SEEDS := 45           ## 另外 45 個 → 共 50
const FORMAT_VERSION := 1

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var seeds: Array = GOLDEN_SEEDS.duplicate()
	var extra: Array = []
	for i in EXTRA_SEEDS:
		extra.append(1000 + i * 37)
	seeds.append_array(extra)
	_check("覆蓋度 seed 數 == 50（5 黃金 ＋ 45 額外）", seeds.size() == 50, "實際 %d" % seeds.size())

	var aggs := {}
	var records: Array = []
	var fallback: Array = []
	var invalid: Array = []
	for s in seeds:
		var m := ForestMap.new(int(s))
		var combined := HashingContext.new()
		combined.start(HashingContext.HASH_SHA256)
		var total := 0
		for f in FIELDS:
			var arr: PackedByteArray = m.get(f)
			combined.update(arr)
			total += arr.size()
		var agg := combined.finish().hex_encode()
		var ok := bool(m.validation.get("ok", false))
		var fb := bool(m.validation.get("fallback_used", false))
		records.append({
			"seed": int(s),
			"aggregate_sha256": agg,
			"total_bytes": total,
			"ok": ok,
			"fallback_used": fb,
			"buildings": m.buildings.size(),
			"spawns": m.spawn_points.size(),
		})
		if aggs.has(agg):
			print("[COV] seed=%d 與 seed=%s 的 aggregate 相同（%s）" % [int(s), str(aggs[agg]), agg.substr(0, 16)])
			aggs[agg] = "%s,%s" % [str(aggs[agg]), str(int(s))]
		else:
			aggs[agg] = str(int(s))
		if fb:
			fallback.append(int(s))
		if not ok:
			invalid.append(int(s))
		m = null

	_check("50 個 seed 的 aggregate 互不相同（無分支收斂）", aggs.size() == 50,
		"唯一 aggregate %d / 50" % aggs.size())
	_check("沒有任何 seed 落到安全樣板（fallback_used 全為 false）", fallback.is_empty(),
		"fallback 的 seed：%s" % str(fallback.slice(0, 10)))
	_check("全部 seed 的 validation.ok 為 true", invalid.is_empty(),
		"ok=false 的 seed：%s" % str(invalid.slice(0, 10)))

	# 確定性自檢：同一個 seed 再跑一次，hash 必須相同
	var s0: int = int(seeds[0])
	var again := _aggregate(s0)
	var first := ""
	for rec in records:
		if int(rec["seed"]) == s0:
			first = rec["aggregate_sha256"]
			break
	_check("同一 seed 連跑兩次 hash 相同（確定性自檢 seed=%d）" % s0, again == first,
		"first=%s again=%s" % [first.substr(0, 12), again.substr(0, 12)])

	# 黃金 5 seed 必須在覆蓋度清單裡（否則「覆蓋度」與「回歸鎖」是兩批 seed，沒有交叉驗證意義）
	var missing_golden: Array = []
	for gs in GOLDEN_SEEDS:
		var found := false
		for rec in records:
			if int(rec["seed"]) == int(gs):
				found = true
				break
		if not found:
			missing_golden.append(gs)
	_check("5 個黃金 seed 都包含在 50 個裡", missing_golden.is_empty(), str(missing_golden))

	var doc := {
		"format_version": FORMAT_VERSION,
		"note": "50-seed coverage for ForestMap aggregate SHA-256 (G-11). Why: the 5-seed golden locks regression but cannot prove the generator does not collapse to one map.",
		"generated_at": Time.get_datetime_string_from_system(true),
		"fields": FIELDS,
		"seed_count": seeds.size(),
		"unique_aggregates": aggs.size(),
		"fallback_seeds": fallback,
		"invalid_seeds": invalid,
		"records": records,
	}
	var f := FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if f == null:
		_check("可寫入 %s" % OUT_PATH, false)
	else:
		f.store_string(JSON.stringify(doc, "  ", true) + "\n")
		f.close()
		_check("已寫入 %s" % OUT_PATH, true)
		print("[COV] 50 seeds → unique=%d fallback=%d invalid=%d" % [aggs.size(), fallback.size(), invalid.size()])

	print("[COV] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[COV] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _aggregate(s: int) -> String:
	var m := ForestMap.new(s)
	var combined := HashingContext.new()
	combined.start(HashingContext.HASH_SHA256)
	for f in FIELDS:
		combined.update(m.get(f))
	return combined.finish().hex_encode()


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[COV PASS] %s" % label)
	else:
		_fail += 1
		print("[COV FAIL] %s — %s" % [label, detail])
