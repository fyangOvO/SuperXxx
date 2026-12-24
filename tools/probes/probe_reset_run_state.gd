extends SceneTree
## probe_reset_run_state.gd — S0-03（ADR-006 D-02）：新局重置收成 `_reset_run_state()`
##
## 驗五件事：
##   1. `main_campaign.gd` 有 `func _reset_run_state()`，且 `begin_run()` 與 `on_theme_chosen()`
##      都只呼叫它——兩者體內不得再各自重置一遍（否則遲早漏一邊）。
##   2. 行為：`begin_run()` 真的把髒掉的局內狀態歸零（state / run_gold / hero.level / xp /
##      first_wave_started / _paused / run_bonus / hp）。
##   3. 行為：`Balance.apply_equipment(hero.loadout)` 真的被呼叫（塞一把武器進裝載 → 重置後
##      `equipment_flat`/`equipment_pct` 有值；沒跑的話 reset_run 會把它清成空）。
##   4. 行為：`on_theme_chosen()` 也走同一個入口（先弄髒，再切主題 → 一樣被歸零）。
##   5. M7／M9 兩條具名鉤子是**註釋**，不是呼叫——`_reset_run_state()` 的程式碼部分不得提到
##      `crystal_active` 或 `run_boost`（它們現在還不存在，呼叫就會炸）。
##
## 跑法：godot --headless --path . -s tools/probes/probe_reset_run_state.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。
##
## 注：本探針載入 main.tscn；headless 建 HeroRig 的 Skeleton2D 會有 16 行既有 `det == 0` ERROR
## （probe_modal_gate 同樣有），與本重置邏輯無關。

const MAIN_SCENE := "res://scenes/main.tscn"
const CAMPAIGN_SCRIPT := "res://scripts/main_campaign.gd"

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# ---- 1. 原始碼結構 ----
	var text: String = FileAccess.get_file_as_string(CAMPAIGN_SCRIPT)
	_check("main_campaign.gd 有 func _reset_run_state()", text.find("func _reset_run_state(") >= 0)
	var reset_body: String = _func_body(text, "_reset_run_state")
	var begin_body: String = _func_body(text, "begin_run")
	var theme_body: String = _func_body(text, "on_theme_chosen")
	_check("_reset_run_state() 本體非空（真的搬了東西進來）", reset_body.strip_edges() != "")
	_check("begin_run() 呼叫 _reset_run_state()", begin_body.find("_reset_run_state()") >= 0)
	_check("on_theme_chosen() 呼叫 _reset_run_state()", theme_body.find("_reset_run_state()") >= 0)
	var begin_code: String = _code_only(begin_body)
	var theme_code: String = _code_only(theme_body)
	_check("begin_run() 體內不再自行重置（沒有 host.run_gold = / host.hero.level =）",
		begin_code.find("host.run_gold =") < 0 and begin_code.find("host.hero.level =") < 0)
	_check("begin_run() 體內不再自行 host.state =（狀態重置只在 _reset_run_state 裡）",
		begin_code.find("host.state =") < 0)
	_check("on_theme_chosen() 體內不再自行 Balance.reset_run()",
		theme_code.find("Balance.reset_run(") < 0)
	_check("全檔只有一處 host.state = host.State.PREP",
		_count(text, "host.state = host.State.PREP") == 1, str(_count(text, "host.state = host.State.PREP")))

	# 重置內容物：Balance 兩行順序（先 reset 再 apply_equipment）
	var reset_code: String = _code_only(reset_body)
	var at_reset: int = reset_code.find("Balance.reset_run()")
	var at_apply: int = reset_code.find("Balance.apply_equipment(")
	_check("_reset_run_state() 內含 Balance.reset_run() 與 Balance.apply_equipment()",
		at_reset >= 0 and at_apply >= 0, "reset=%d apply=%d" % [at_reset, at_apply])
	_check("順序：先 Balance.reset_run() 再 Balance.apply_equipment()", at_reset >= 0 and at_apply > at_reset)

	# ---- 5. TODO 鉤子（註釋、不是呼叫）----
	var has_m7: bool = _has_comment_hook(text, "TODO(S4-02)")
	var has_m9: bool = _has_comment_hook(text, "TODO(S5-04)")
	_check("M7 鉤子註釋存在（## TODO(S4-02) … crystal_active）", has_m7)
	_check("M9 鉤子註釋存在（## TODO(S5-04) … run_boost）", has_m9)
	_check("REST 程式碼不含 crystal_active（M7 尚未落地，不能真的呼叫）",
		reset_code.find("crystal_active") < 0)
	_check("REST 程式碼不含 run_boost（M9 尚未落地，不能真的呼叫）",
		reset_code.find("run_boost") < 0)

	# ---- 行為：用真的 main.tscn ----
	# autoload 的識別字（Balance / ThemeCatalog）在 `-s` 腳本裡不能靜態引用
	# （探針在 autoload 註冊前編譯 → Identifier not found），一律走 root 取節點。
	var balance: Variant = get_root().get_node_or_null("Balance")
	var theme_catalog: Variant = get_root().get_node_or_null("ThemeCatalog")
	_check("Balance / ThemeCatalog autoload 在 root", balance != null and theme_catalog != null)
	if balance == null or theme_catalog == null:
		_finish()
		return

	var packed: PackedScene = load(MAIN_SCENE) as PackedScene
	if packed == null:
		_check("載入 %s" % MAIN_SCENE, false)
		_finish()
		return
	var main: Node = packed.instantiate()
	get_root().add_child(main)
	await process_frame
	await process_frame

	var campaign: Variant = main.get("_campaign")
	var hero: Variant = main.get("hero")
	_check("main 有 _campaign 與 hero", campaign != null and hero != null)
	if campaign == null or hero == null:
		_finish()
		return
	_check("campaign 執行期有 _reset_run_state()", campaign.has_method("_reset_run_state"))

	var gold_start: int = int(campaign.call("start_gold"))

	# ---- 2. begin_run() 歸零髒狀態 ----
	main.set("state", 1)                      # State.WAVE（髒）
	main.set("first_wave_started", true)
	main.set("_paused", true)
	main.set("run_gold", 9999)
	hero.set("level", 9)
	hero.set("xp", 55.0)
	hero.set("hp", 1.0)
	(balance.get("run_bonus") as Dictionary)["probe_dirty"] = 3.0
	campaign.call("begin_run", 0)
	await process_frame

	_check("begin_run：state 回到 PREP(0)", int(main.get("state")) == 0, str(main.get("state")))
	_check("begin_run：run_gold == start_gold（不是 0，是開局金幣）",
		int(main.get("run_gold")) == gold_start, "run_gold=%d start_gold=%d" % [int(main.get("run_gold")), gold_start])
	_check("begin_run：hero.level 回 1", int(hero.get("level")) == 1, str(hero.get("level")))
	_check("begin_run：hero.xp 回 0", is_zero_approx(float(hero.get("xp"))), str(hero.get("xp")))
	_check("begin_run：hero.hp 回滿", is_equal_approx(float(hero.get("hp")), float(hero.get("max_hp"))),
		"%s / %s" % [str(hero.get("hp")), str(hero.get("max_hp"))])
	_check("begin_run：first_wave_started 回 false", bool(main.get("first_wave_started")) == false)
	_check("begin_run：_paused 回 false", bool(main.get("_paused")) == false)
	_check("begin_run：Balance.run_bonus 被清空（reset_run 真的跑了）",
		not (balance.get("run_bonus") as Dictionary).has("probe_dirty"))

	# ---- 3. apply_equipment 真的被呼叫 ----
	# 塞一把武器進裝載 → begin_run → equipment_flat / equipment_pct 應有值
	# （reset_run 會把兩張表清空；只有 apply_equipment 才會重新填）
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261224
	var equip_script: Variant = load("res://scripts/equipment.gd")
	var item: Dictionary = equip_script.call("roll", "weapon", 1, rng)
	_check("Equipment.roll(\"weapon\", …) 產出武器", not item.is_empty() and String(item.get("slot", "")) == "weapon")
	var loadout: Dictionary = hero.get("loadout")
	loadout["weapon"] = item
	campaign.call("begin_run", 0)
	await process_frame
	var flat: Dictionary = balance.get("equipment_flat")
	var pct: Dictionary = balance.get("equipment_pct")
	_check("begin_run：Balance.apply_equipment 真的重算（equipment_flat / pct 不為空）",
		not flat.is_empty() or not pct.is_empty(), "flat=%s pct=%s" % [str(flat), str(pct)])

	# ---- 4. on_theme_chosen() 也走同一入口 ----
	var ids: Array = theme_catalog.call("available_theme_ids")
	_check("ThemeCatalog 有可用主題", ids.size() >= 1, str(ids))
	if ids.size() >= 1:
		# on_theme_chosen 內 `reload_campaign(path)` 在「path == 目前戰役路徑」時會直接 return false
		# （同主題不算切換）。這裡把 campaign_path 先弄成一個不存在的舊值，讓它真的走完整條路。
		var waves: Variant = main.get("waves")
		waves.set("campaign_path", "res://data/themes/__probe_stale__.json")
		main.set("state", 1)
		main.set("first_wave_started", false)   # 允許切換
		main.set("run_gold", 4321)
		hero.set("level", 6)
		hero.set("xp", 33.0)
		(balance.get("run_bonus") as Dictionary)["probe_dirty2"] = 1.0
		campaign.call("on_theme_chosen", String(ids[0]))
		await process_frame
		await process_frame
		_check("on_theme_chosen：hero.level 回 1（走了 _reset_run_state）",
			int(hero.get("level")) == 1, str(hero.get("level")))
		_check("on_theme_chosen：run_gold 回 start_gold",
			int(main.get("run_gold")) == gold_start, "run_gold=%d" % int(main.get("run_gold")))
		_check("on_theme_chosen：state 回 PREP(0)", int(main.get("state")) == 0, str(main.get("state")))
		_check("on_theme_chosen：Balance.run_bonus 被清空",
			not (balance.get("run_bonus") as Dictionary).has("probe_dirty2"))

	main.queue_free()
	await process_frame
	_finish()


## 取某個函式的本體（到下一個頂層 `func ` 為止）。
func _func_body(text: String, func_name: String) -> String:
	var head: String = "func %s(" % func_name
	var at: int = text.find(head)
	if at < 0:
		return ""
	var rest: String = text.substr(at + head.length())
	var next: int = rest.find("\nfunc ")
	if next < 0:
		return rest
	return rest.substr(0, next)


func _code_only(text: String) -> String:
	var out: String = ""
	for raw_line in text.split("\n"):
		var line: String = raw_line
		var hash_at: int = line.find("#")
		if hash_at >= 0:
			line = line.substr(0, hash_at)
		out += line + "\n"
	return out


func _has_comment_hook(text: String, tag: String) -> bool:
	for raw_line in text.split("\n"):
		var line: String = raw_line.strip_edges()
		if line.begins_with("#") and line.find(tag) >= 0:
			return true
	return false


func _count(text: String, needle: String) -> int:
	var total: int = 0
	var at: int = text.find(needle)
	while at >= 0:
		total += 1
		at = text.find(needle, at + needle.length())
	return total


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[RESET PASS] %s" % label)
	else:
		_fail += 1
		print("[RESET FAIL] %s — %s" % [label, detail])


func _finish() -> void:
	print("[RESET] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[RESET] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)
