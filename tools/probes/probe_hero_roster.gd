extends SceneTree
## probe_hero_roster.gd — S1-01（BLK-2 判据 1/3）：`hero_roster[theme_id] → hero_id`
##
## 驗的是「資料 + 介面」兩件事（ADR-002 D-11／01-design-baseline §3.4.1）：
##   1. `data/themes/index.json` 升 `format_version: 2`，頂層有 `hero_roster`，十對逐字正確；
##   2. `ThemeCatalog.hero_roster()` 回 10 鍵、JSON 與內建表一致、且回傳的是**副本**；
##   3. `ThemeCatalog.hero_id_for(theme_id)` 十個主題各回對的值，未知／空主題回落 `h0_forest_monkey`；
##   4. `ThemeCatalog.current_hero_id()` == `hero_id_for(selected_theme_id)`（Hero 的唯一入口，D-2）；
##   5. 舊解析不被新鍵嚇到：目錄仍載得起來（`theme_count() >= 1`）。
##
## 跑法：godot --headless --path . -s tools/probes/probe_hero_roster.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。

const INDEX_PATH := "res://data/themes/index.json"
const EXPECT_ROSTER := {
	"modern_forest": "h0_forest_monkey",
	"modern_street": "h1_street_block_patrol",
	"modern_corp": "h2_corp_data_reaper",
	"ancient": "h3_ancient_halberdier",
	"xuanhuan": "h4_xuanhuan_sect_disciple",
	"magic": "h5_magic_arcane_magus",
	"tech": "h6_tech_mech_tech",
	"demon": "h7_demon_abyss_warlock",
	"divine": "h8_divine_celestial_paladin",
	"chaos": "h9_chaos_rift_chimera",
}
const FALLBACK_ID := "h0_forest_monkey"

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# ---- 1. index.json 本身 ----
	var raw_text: String = FileAccess.get_file_as_string(INDEX_PATH)
	var parsed: Variant = JSON.parse_string(raw_text)
	_check("index.json 可解析為物件", parsed is Dictionary)
	if not (parsed is Dictionary):
		_finish()
		return
	var catalog: Dictionary = parsed
	_check("format_version == 2", int(catalog.get("format_version", 0)) == 2,
		str(catalog.get("format_version", "缺")))
	var raw_roster: Variant = catalog.get("hero_roster", null)
	_check("index.json 頂層有 hero_roster 且為物件", raw_roster is Dictionary)
	if not (raw_roster is Dictionary):
		_finish()
		return
	var roster: Dictionary = raw_roster
	_check("index.json 的 hero_roster 恰 10 鍵", roster.size() == 10, str(roster.size()))
	var json_bad: Array = []
	for theme_id in EXPECT_ROSTER:
		if not roster.has(theme_id) or String(roster[theme_id]) != String(EXPECT_ROSTER[theme_id]):
			json_bad.append("%s→%s" % [theme_id, str(roster.get(theme_id, "缺"))])
	_check("index.json 的 10 對與 01-design-baseline §3.4.1 逐字一致", json_bad.is_empty(), str(json_bad))

	# ---- 2. ThemeCatalog（autoload）----
	var tc: Variant = get_root().get_node_or_null("ThemeCatalog")
	_check("ThemeCatalog autoload 在 root", tc != null)
	if tc == null:
		_finish()
		return
	_check("ThemeCatalog 仍載得起目錄（舊解析不被新鍵嚇到，theme_count >= 1）",
		int(tc.call("theme_count")) >= 1, str(tc.call("theme_count")))
	_check("ThemeCatalog 有 hero_roster()", tc.has_method("hero_roster"))
	_check("ThemeCatalog 有 hero_id_for()", tc.has_method("hero_id_for"))
	_check("ThemeCatalog 有 current_hero_id()", tc.has_method("current_hero_id"))

	var consts: Dictionary = (tc.get_script() as Script).get_script_constant_map()
	var builtin: Dictionary = consts.get("DEFAULT_HERO_ROSTER", {})
	_check("DEFAULT_HERO_ROSTER 內建 10 鍵", builtin.size() == 10, str(builtin.size()))
	var builtin_bad: Array = []
	for theme_id in EXPECT_ROSTER:
		if String(builtin.get(theme_id, "")) != String(EXPECT_ROSTER[theme_id]):
			builtin_bad.append(str(theme_id))
	_check("DEFAULT_HERO_ROSTER 與 expectation 逐字一致（舊檔缺鍵回落結果相同）",
		builtin_bad.is_empty(), str(builtin_bad))

	var effective: Dictionary = tc.call("hero_roster")
	_check("hero_roster() 回 10 鍵", effective.size() == 10, str(effective.size()))
	var effective_bad: Array = []
	for theme_id in EXPECT_ROSTER:
		if String(effective.get(theme_id, "")) != String(EXPECT_ROSTER[theme_id]):
			effective_bad.append(str(theme_id))
	_check("hero_roster() 十對逐字正確", effective_bad.is_empty(), str(effective_bad))

	# 副本語義：改回傳值不該影響目錄
	effective["modern_forest"] = "PROBE_MUTATED"
	_check("hero_roster() 回的是副本（改它不影響 hero_id_for）",
		String(tc.call("hero_id_for", "modern_forest")) == "h0_forest_monkey",
		str(tc.call("hero_id_for", "modern_forest")))

	# ---- 3. hero_id_for 十個主題 ----
	var unresolved: Array = []
	for theme_id in EXPECT_ROSTER:
		var got: String = String(tc.call("hero_id_for", theme_id))
		if got != String(EXPECT_ROSTER[theme_id]):
			unresolved.append("%s→%s" % [theme_id, got])
	_check("hero_id_for() 對 10 個 theme_id 全部解析出正確 hero_id", unresolved.is_empty(), str(unresolved))

	# ---- 4. 未知主題回落 ----
	_check("hero_id_for(\"no_such_theme\") 回落 h0_forest_monkey",
		String(tc.call("hero_id_for", "no_such_theme")) == FALLBACK_ID,
		str(tc.call("hero_id_for", "no_such_theme")))
	_check("hero_id_for(\"\") 回落 h0_forest_monkey",
		String(tc.call("hero_id_for", "")) == FALLBACK_ID, str(tc.call("hero_id_for", "")))

	# ---- 5. current_hero_id 與 selected_theme_id 一致 ----
	var selected: String = String(tc.get("selected_theme_id"))
	var current: String = String(tc.call("current_hero_id"))
	_check("current_hero_id() == hero_id_for(selected_theme_id)",
		current == String(tc.call("hero_id_for", selected)),
		"selected=%s current=%s" % [selected, current])
	_check("當前主題（%s）的 hero_id 是 h0_forest_monkey" % selected, current == FALLBACK_ID, current)

	_finish()


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[ROSTER PASS] %s" % label)
	else:
		_fail += 1
		print("[ROSTER FAIL] %s — %s" % [label, detail])


func _finish() -> void:
	print("[ROSTER] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[ROSTER] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)
