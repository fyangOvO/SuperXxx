extends Node
## probe_street_theme_pack.gd — 街道 1.1 ThemePack 契約 / G3 / G4 / G6 / G7 探針（headless 場景）
##
## 核對 docs/studio/gdd/theme-pack-contract.md §3.2／§3.4：
##   - 必填欄位、hero_roster 單鍵鏡像、enemy_ids／boss_ids 對齊 ENEMY_KIND_BY_THEME、wave_data 對齊 campaign.json
##   - G3 skill_pool ≥3、ID 唯一、mastery／cooldown／vfx_slot 完備
##   - G4 equipment_pool 6–8 件、usable_theme_ids 隔離
##   - G6 11 槽特效全註冊
##   - G7 event_pool 不撞通用 8 則事件
##   - 合約守門：modern_street 在 index.json 仍 enabled=false
##
## 跑法：godot --headless --path . res://tools/probes/probe_street_theme_pack.tscn
## 退出碼：0 = PASS；1 = FAIL。

const PACK_PATH := "res://data/themes/modern_street/theme_pack.json"
const CAMPAIGN_PATH := "res://data/themes/modern_street/campaign.json"
const INDEX_PATH := "res://data/themes/index.json"
const REQUIRED_FIELDS := [
	"theme_id", "version", "display_name", "unlock_id", "hero_roster", "palette",
	"background", "music", "crystal_scene", "barracks_scene", "map_ids", "campaign_path",
	"enemy_ids", "boss_ids", "wave_data", "skill_pool", "equipment_pool", "event_pool",
	"tower_modules", "vfx_palette", "asset_manifest", "seed",
]
const GENERIC_EVENTS := ["shrine", "merchant", "supply", "storm", "gambler", "rift", "soldier", "calm"]

var _pass := 0
var _fail := 0


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}


func _ready() -> void:
	var pack := _read_json(PACK_PATH)
	var campaign := _read_json(CAMPAIGN_PATH)
	var index := _read_json(INDEX_PATH)
	var wave_consts: Dictionary = (load("res://scripts/wave_manager.gd") as Script).get_script_constant_map()
	var street_map: Dictionary = (wave_consts.get("ENEMY_KIND_BY_THEME", {}) as Dictionary).get("modern_street", {})

	var missing_fields: Array = []
	for key in REQUIRED_FIELDS:
		if not pack.has(key):
			missing_fields.append(key)
	_check("ThemePack 必填欄位齊全（22 項）", missing_fields.is_empty(), str(missing_fields))
	_check("theme_id == modern_street", String(pack.get("theme_id", "")) == "modern_street", "")
	_check("hero_roster 單鍵且與 index.json 一致",
		(pack.get("hero_roster", {}) as Dictionary).size() == 1
		and String((pack.get("hero_roster", {}) as Dictionary).get("modern_street", "")) == ThemeCatalog.hero_id_for("modern_street"),
		str(pack.get("hero_roster", {})))
	_check("campaign_path 指向街道戰役",
		String(pack.get("campaign_path", "")) == CAMPAIGN_PATH, str(pack.get("campaign_path", "")))
	_check("wave_data 與 campaign.json 逐字一致", pack.get("wave_data", {}) == campaign, "")

	var enemy_ids: Array = pack.get("enemy_ids", [])
	var boss_ids: Array = pack.get("boss_ids", [])
	var unique_enemies := _unique_count(enemy_ids)
	_check("enemy_ids 8 種唯一且對齊 B 分區映射",
		enemy_ids.size() == 8 and unique_enemies == 8 and _all_keys_in(enemy_ids, street_map), str(enemy_ids))
	_check("boss_ids 對齊 B 分區映射",
		boss_ids.size() == 1 and String(boss_ids[0]) == "boss" and street_map.has("boss"), str(boss_ids))

	## G3
	var skills: Array = pack.get("skill_pool", [])
	var skill_ok := skills.size() >= 3 and _unique_count(skills) == skills.size()
	for s in skills:
		if not (s is Dictionary):
			skill_ok = false
			continue
		if String(s.get("theme_id", "")) != "modern_street" or String(s.get("mastery", "")).is_empty() \
			or float(s.get("cooldown_s", 0.0)) <= 0.0 \
			or ThemeCombat.fx_id("modern_street", String(s.get("vfx_slot", ""))).is_empty():
			skill_ok = false
	_check("G3 skill_pool ≥3、ID 唯一、mastery／cooldown／vfx_slot 完備", skill_ok, "count=%d" % skills.size())

	## G4
	var equips: Array = pack.get("equipment_pool", [])
	var equip_ok := equips.size() >= 6 and equips.size() <= 8 and _unique_count(equips) == equips.size()
	for e in equips:
		if not (e is Dictionary):
			equip_ok = false
			continue
		if String(e.get("theme_id", "")) != "modern_street" or e.get("usable_theme_ids", []) != ["modern_street"]:
			equip_ok = false
	_check("G4 equipment_pool 6–8 件、usable_theme_ids 隔離", equip_ok, "count=%d" % equips.size())

	## G6
	var slots: Array = ThemeCombat._slot_specs.keys()
	var missing_fx: Array = []
	for slot in slots:
		if not ThemeCombat.fx_registered("modern_street", String(slot)):
			missing_fx.append(String(slot))
	_check("G6 modern_street 11 槽特效全註冊", missing_fx.is_empty(), str(missing_fx))

	## G7
	var events: Array = pack.get("event_pool", [])
	var event_ok := not events.is_empty() and _unique_count(events) == events.size()
	for ev in events:
		if not (ev is Dictionary):
			event_ok = false
			continue
		var eid := String(ev.get("id", ""))
		if String(ev.get("theme_id", "")) != "modern_street" or eid in GENERIC_EVENTS or (ev.get("choices", []) as Array).is_empty():
			event_ok = false
	_check("G7 event_pool 非空且不撞通用 8 則事件", event_ok, "count=%d" % events.size())

	var towers: Array = pack.get("tower_modules", [])
	_check("tower_modules 非空且 vfx_slot 有效",
		not towers.is_empty() and towers.all(func(t): return t is Dictionary and ThemeCombat.fx_id("modern_street", String(t.get("vfx_slot", ""))) != ""), "")

	## 合約守門
	var themes: Array = index.get("themes", [])
	var street_enabled := false
	for t in themes:
		if t is Dictionary and String(t.get("id", "")) == "modern_street":
			street_enabled = bool(t.get("enabled", false))
	_check("合約守門：index.json 中 modern_street 仍 enabled=false", not street_enabled, "")

	print("[PACK] RESULT pass=%d fail=%d" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)


func _unique_count(arr: Array) -> int:
	var seen := {}
	for item in arr:
		if item is Dictionary:
			seen[String(item.get("id", ""))] = true
		else:
			seen[String(item)] = true
	return seen.size()


func _all_keys_in(ids: Array, mapping: Dictionary) -> bool:
	for id in ids:
		if not mapping.has(String(id)):
			return false
	return true


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[PACK PASS] %s" % label)
	else:
		_fail += 1
		print("[PACK FAIL] %s — %s" % [label, detail])
