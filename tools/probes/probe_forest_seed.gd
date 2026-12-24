extends SceneTree
## probe_forest_seed.gd — 森林地圖「確定性生成」黃金 hash 探針（headless）
##
## 用途：對 5 個固定 seed 各生成一次 `ForestMap`，把 6 張關鍵陣列的 SHA-256 記成黃金值
##       （`tools/probes/forest_golden.json`），之後每次重跑都比對。
##       這是 ADR-005 I-21「拆分零行為變更」的硬門，也是 ADR-005 §4 步 7／步 8 的回退判據：
##       `forest_map.gd` 拆成 gen/flow/validate 三檔後，**這 6 張陣列的 hash 必須逐位元相等**，
##       不相等就直接回退（不看原因）。
##
## 跑法：
##   godot --headless --path . -s tools/probes/probe_forest_seed.gd            # 有黃金檔 → 比對
##   godot --headless --path . -s tools/probes/probe_forest_seed.gd -- --write # 重錄黃金檔
##   （黃金檔不存在時自動進入 write 模式，並在輸出標明）
## 退出碼：0 = 全部相符（或剛寫入）；1 = 有 seed／欄位不符，或黃金檔壞掉。

const SEEDS := [20261223, 1, 7, 42, 999]
const GOLDEN_PATH := "res://tools/probes/forest_golden.json"
const FIELDS := ["terrain", "height", "flags", "zone", "road_mask", "blocked"]
const FORMAT_VERSION := 1

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var user_args := OS.get_cmdline_user_args()
	var force_write: bool = ("--write" in user_args)
	var exists := FileAccess.file_exists(GOLDEN_PATH)
	var write_mode: bool = force_write or not exists
	if not exists:
		print("[SEED] 黃金檔不存在 → 自動進入 write 模式（第一次錄值）")
	elif force_write:
		print("[SEED] --write 指定 → 重錄黃金檔")

	var golden := {} if write_mode else _load_golden()
	if not write_mode and golden.is_empty():
		print("[SEED FAIL] 黃金檔讀取失敗或格式不符：%s" % GOLDEN_PATH)
		quit(1)
		return

	var recorded_seeds: Array = []
	if not write_mode:
		## JSON 來回會把整數讀成 float（Godot 的 JSON 只有 number 一種型）→ 這裡轉回 int 再比，
		## 否則 `[20261223.0, …] != [20261223, …]` 會誤報不符（第一次跑就踩到，留註解以免再犯）。
		for v in golden.get("seeds", []):
			recorded_seeds.append(int(v))
	if not write_mode and recorded_seeds != SEEDS:
		print("[SEED WARN] 黃金檔的 seed 清單與本檔不一致：golden=%s probe=%s（視為不符）" % [
			str(recorded_seeds), str(SEEDS)])
		_fail += 1

	var out_maps := {}
	for s in SEEDS:
		var m := ForestMap.new(s)
		var sha := {}
		var sizes := {}
		var combined := HashingContext.new()
		combined.start(HashingContext.HASH_SHA256)
		var total_bytes := 0
		for f in FIELDS:
			var arr: PackedByteArray = m.get(f)
			sizes[f] = arr.size()
			sha[f] = _sha256(arr)
			combined.update(arr)
			total_bytes += arr.size()
		var agg := combined.finish().hex_encode()
		var rec := {
			"seed": s,
			"cells": m.n * m.n,
			"bytes": sizes,
			"total_bytes": total_bytes,
			"aggregate_sha256": agg,
			"sha256": sha,
			"args": _args_digest(m.spawn_points, m.tower_slots, m.barracks_slots, m.start_pos),
			"validation": {
				"ok": bool(m.validation.get("ok", false)),
				"fallback_used": bool(m.validation.get("fallback_used", false)),
				"buildings": m.buildings.size(),
				"spawns": m.spawn_points.size(),
			},
		}
		out_maps[str(s)] = rec

		if write_mode:
			print("[SEED] seed=%d cells=%d total_bytes=%d aggregate=%s ok=%s fallback=%s buildings=%d spawns=%d" % [
				s, rec["cells"], total_bytes, agg, str(rec["validation"]["ok"]),
				str(rec["validation"]["fallback_used"]), rec["validation"]["buildings"],
				rec["validation"]["spawns"]])
		else:
			_compare_seed(s, rec, golden)

	if write_mode:
		var payload := {
			"format_version": FORMAT_VERSION,
			"note": "SHA-256 of ForestMap generated arrays; ADR-005 I-21 hard gate. Re-record with: godot --headless --path . -s tools/probes/probe_forest_seed.gd -- --write",
			"generated_at": Time.get_datetime_string_from_system(true),
			"algo": "sha256",
			"fields": FIELDS,
			"seeds": SEEDS,
			"maps": out_maps,
		}
		var f := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		if f == null:
			print("[SEED FAIL] 無法寫入 %s" % GOLDEN_PATH)
			quit(1)
			return
		f.store_string(JSON.stringify(payload, "  ", true) + "\n")
		f.close()
		print("[SEED WRITE] 已寫入 %s（%d seeds × %d 欄位）" % [GOLDEN_PATH, SEEDS.size(), FIELDS.size()])
		print("[SEED] RESULT pass=%d fail=%d" % [_pass, _fail])
		print("[SEED] WRITTEN")
		quit(0)
		return

	print("[SEED] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[SEED] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _compare_seed(s: int, rec: Dictionary, golden: Dictionary) -> void:
	var key := str(s)
	var maps: Dictionary = golden.get("maps", {})
	if not maps.has(key):
		_fail += 1
		print("[SEED FAIL] seed=%d 不在黃金檔中" % s)
		return
	var gold: Dictionary = maps[key]
	var bad: Array = []
	for f in FIELDS:
		var got: String = str(rec["sha256"].get(f, ""))
		var want: String = str((gold.get("sha256", {}) as Dictionary).get(f, ""))
		if got != want:
			bad.append("%s(got=%s want=%s)" % [f, got.substr(0, 12), want.substr(0, 12)])
	var agg_ok: bool = str(gold.get("aggregate_sha256", "")) == str(rec["aggregate_sha256"])
	var args_ok: bool = str(gold.get("args", "")) == str(rec["args"])
	if bad.is_empty() and agg_ok and args_ok:
		_pass += 1
		print("[SEED PASS] seed=%d aggregate=%s bytes=%d" % [s, str(rec["aggregate_sha256"]).substr(0, 16), rec["total_bytes"]])
	else:
		_fail += 1
		print("[SEED FAIL] seed=%d aggregate=%s args_ok=%s 不符欄位=%s" % [
			s, str(rec["aggregate_sha256"]).substr(0, 16), str(args_ok), str(bad)])


func _load_golden() -> Dictionary:
	var f := FileAccess.open(GOLDEN_PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var d: Dictionary = parsed
	if int(d.get("format_version", 0)) != FORMAT_VERSION:
		print("[SEED WARN] 黃金檔 format_version=%s，本探針要 %d" % [str(d.get("format_version", "?")), FORMAT_VERSION])
		return {}
	if not d.has("maps") or typeof(d["maps"]) != TYPE_DICTIONARY:
		return {}
	return d


func _sha256(arr: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(arr)
	return ctx.finish().hex_encode()


func _args_digest(spawns: Array[Vector2], towers: Array[Vector2], barracks: Array[Vector2], start: Vector2) -> String:
	## 生成結果的「附帶產物」一起釘住：出生點／塔位／兵營位／起始點（座標清單）。
	## 這些不是 PackedByteArray，所以另外做一份文字化摘要；拆檔時它們同樣不能變。
	var parts: PackedStringArray = []
	for p in spawns:
		parts.append("s%.4f,%.4f" % [p.x, p.y])
	for p in towers:
		parts.append("t%.4f,%.4f" % [p.x, p.y])
	for p in barracks:
		parts.append("b%.4f,%.4f" % [p.x, p.y])
	parts.append("start%.4f,%.4f" % [start.x, start.y])
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update("|".join(parts).to_utf8_buffer())
	return ctx.finish().hex_encode()
