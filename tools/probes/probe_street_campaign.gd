extends Node
## probe_street_campaign.gd — 街道 1.1 戰役 G1 門檻探針（headless 場景）
##
## 驗證：
##   1. WaveManager.reload_campaign(modern_street/campaign.json) 零錯誤（B 分區映射生效）
##   2. 4 局 × 12 波、血量倍率、首領突襲 run=1/wave=5（第 2 局第 6 波）
##   3. 敵種解鎖順序對齊 crystal-tree.md：4 → 6 → 8 → 8+boss
##   4. 還原現代森林戰役後仍正常，不影響既有可玩主題
##
## 跑法：godot --headless --path . res://tools/probes/probe_street_campaign.tscn
## 退出碼：0 = PASS；1 = FAIL。

const STREET := "res://data/themes/modern_street/campaign.json"
const FOREST := "res://data/themes/modern_forest/campaign.json"
const EXPECT_UNLOCK := [
	["barricade_bruiser", "rooftop_thrower", "street_punk", "street_riot_mob"],
	["barricade_bruiser", "rooftop_thrower", "street_punk", "street_riot_mob", "street_racer", "street_bomber"],
	["barricade_bruiser", "rooftop_thrower", "street_punk", "street_riot_mob", "street_racer", "street_bomber",
	 "street_sniper", "street_lieutenant"],
	["barricade_bruiser", "rooftop_thrower", "street_punk", "street_riot_mob", "street_racer", "street_bomber",
	 "street_sniper", "street_lieutenant", "boss"],
]

var _pass := 0
var _fail := 0


func _ready() -> void:
	var wm := WaveManager.new()
	add_child(wm)
	var ok := wm.reload_campaign(STREET)
	_check("WaveManager.reload_campaign(街道) 零錯誤", ok, STREET)
	if ok:
		_check("theme_id == modern_street", wm.theme_id == "modern_street", wm.theme_id)
		_check("boss_ambush_kind == Enemy.BOSS", wm.boss_ambush_kind() == Enemy.BOSS, str(wm.boss_ambush_kind()))
		_check("boss_ambush_label == 黑幫老大", wm.boss_ambush_label() == "黑幫老大", wm.boss_ambush_label())
		var f := FileAccess.open(STREET, FileAccess.READ)
		var data: Dictionary = JSON.parse_string(f.get_as_text())
		f.close()
		var runs: Array = data.get("runs", [])
		_check("4 局 × 12 波", runs.size() == 4 and runs.all(func(r): return r is Array and r.size() == 12), "")
		_check("血量倍率 1.0/1.35/1.7/2.1",
			data.get("run_hp_multipliers", []) == [1.0, 1.35, 1.7, 2.1], str(data.get("run_hp_multipliers", [])))
		_check("首領突襲 run=1 wave=5（第 2 局第 6 波）",
			int(data.get("boss_ambush", {}).get("run", -1)) == 1
			and int(data.get("boss_ambush", {}).get("wave", -1)) == 5, str(data.get("boss_ambush", {})))
		for ri in range(runs.size()):
			var seen := {}
			for wave in runs[ri]:
				for group in wave:
					seen[String(group[0])] = true
			var keys := seen.keys()
			keys.sort()
			var expected: Array = (EXPECT_UNLOCK[ri] as Array).duplicate()
			expected.sort()
			_check("第 %d 局敵種解鎖對齊 crystal-tree（%d 種）" % [ri + 1, expected.size()],
				keys == expected, str(keys))
	_check("還原 modern_forest 戰役成功", wm.reload_campaign(FOREST), FOREST)
	if wm.theme_id == "modern_forest":
		_check("還原後 theme_id == modern_forest 且突襲為巨角鹿王",
			wm.boss_ambush_label() == "巨角鹿王", wm.boss_ambush_label())
	print("[STREET] RESULT pass=%d fail=%d" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[STREET PASS] %s" % label)
	else:
		_fail += 1
		print("[STREET FAIL] %s — %s" % [label, detail])
