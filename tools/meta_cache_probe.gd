extends Node
## Meta 快取與存檔遷移無頭探針：由 tools/meta_cache_probe.tscn 啟動，跑完自動 quit。
## 只暫存並還原 user://meta.cfg，不改動玩家既有存檔。

const BACKUP_PATH := "user://meta_cache_probe_backup.cfg"
const SAVE_PATH := "user://meta.cfg"

var _pass := 0
var _fail := 0


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[META PASS] %s" % label)
	else:
		_fail += 1
		print("[META FAIL] %s %s" % [label, detail])


func _ready() -> void:
	var had_save := FileAccess.file_exists(SAVE_PATH)
	if had_save:
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var backup := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
		backup.store_string(f.get_as_text())
		backup.close()
		f.close()
	run(had_save)


func _baseline_effects() -> Dictionary:
	var total := {}
	for tree_id in TalentTree.tree_ids():
		var eff := TalentTree.effect_sum(tree_id, Meta.talent_ranks.get(tree_id, {}))
		for key in eff:
			total[key] = float(total.get(key, 0.0)) + float(eff[key])
	return total


func _baseline_grants() -> Dictionary:
	var flags := {}
	for tree_id in TalentTree.tree_ids():
		for flag in TalentTree.active_grants(tree_id, Meta.talent_ranks.get(tree_id, {})):
			flags[flag] = true
	return flags


func _check_cache_matches(label: String) -> void:
	var eff := _baseline_effects()
	var flags := _baseline_grants()
	var bad := ""
	for key in eff:
		var got := Meta.bonus_flat(String(key).substr(0, String(key).length() - 5)) if String(key).ends_with("_flat") else Meta.bonus_pct(String(key).substr(0, String(key).length() - 4))
		if got != float(eff[key]):
			bad = "%s: got=%.6f exp=%.6f" % [key, got, float(eff[key])]
			break
	if bad == "":
		for flag in flags:
			if not Meta.has_feature(String(flag)):
				bad = "missing grant %s" % flag
				break
	_check(label, bad == "", bad)


func _fill_all_ranks() -> void:
	Meta.talent_ranks = {"crystal": {}, "hero": {}}
	for tree_id in TalentTree.tree_ids():
		for node in TalentTree.nodes(tree_id):
			var id := String(node.get("id", ""))
			var max_rank := maxi(1, int(node.get("max_rank", 1)))
			(Meta.talent_ranks[tree_id] as Dictionary)[id] = max_rank


func _measure(label: String) -> void:
	_fill_all_ranks()
	Meta.invalidate_cache()
	# 預熱快取
	_check_cache_matches(label + " 全圖一致性")

	var reps := 1500
	var keys := ["crystal_hp", "tower_damage", "hero_damage", "cooldown"]
	var t0 := Time.get_ticks_usec()
	for _i in reps:
		var eff := _baseline_effects()
		var flags := _baseline_grants()
		var _a := float(eff.get("crystal_hp_flat", 0.0)) + float(eff.get("tower_damage_pct", 0.0))
		var _b := flags.has("reforge")
	for _i in reps:
		for k in keys:
			var _v := Meta.bonus_flat(k) + Meta.bonus_pct(k)
		var _f := Meta.has_feature("reforge")
	var t1 := Time.get_ticks_usec()
	var uncached_us := t1 - t0

	# 重複量測快取命中（已預熱）
	t0 = Time.get_ticks_usec()
	for _i in reps:
		for k in keys:
			var _v := Meta.bonus_flat(k) + Meta.bonus_pct(k)
		var _f := Meta.has_feature("reforge")
	t1 = Time.get_ticks_usec()
	var cached_us := t1 - t0

	var ratio := float(uncached_us) / maxf(1.0, float(cached_us))
	print("[META BENCH] %s uncached=%d us cached=%d us speedup=%.2fx (%d reps)" % [label, uncached_us, cached_us, ratio, reps])
	_check(label + " 快取命中顯著加速", ratio > 2.0, "ratio=%.2f" % ratio)


func _write_cfg(path: String, version: int, unlocked: Array, ranks: Variant, essence: int, hero_points: int) -> void:
	var cfg := ConfigFile.new()
	if version >= 0:
		cfg.set_value("meta", "save_version", version)
	cfg.set_value("meta", "essence", essence)
	cfg.set_value("meta", "wins", 1)
	cfg.set_value("meta", "best_wave", 3)
	cfg.set_value("meta", "unlocked", unlocked)
	if ranks != null:
		cfg.set_value("talents", "ranks", ranks)
		cfg.set_value("talents", "hero_points", hero_points)
		cfg.set_value("talents", "hero_level", 2)
		cfg.set_value("talents", "hero_xp", 5)
	cfg.save(path)


func _list_corrupt_files() -> Array:
	var dir := DirAccess.open(ProjectSettings.globalize_path("user://"))
	var out := []
	if dir == null:
		return out
	for name in dir.get_files():
		if name.begins_with("meta_corrupt_") and name.ends_with(".cfg"):
			out.append(name)
	out.sort()
	return out


func _run_corrupt_case(label: String, text: String, before: Array, created: Array) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	Meta.load_save()
	var after := _list_corrupt_files()
	var new_files := []
	for name in after:
		if not before.has(name):
			new_files.append(name)
	for name in new_files:
		created.append(name)
		before.append(name)
	_check(label + "：不崩潰且回預設", Meta.essence == 0 and Meta.rank_of("crystal", "root") == 1 and Meta.rank_of("crystal", "core_hp_1") == 0)
	_check(label + "：壞檔已隔離", new_files.size() == 1, str(new_files))
	_check_cache_matches(label + "：回退後效果一致")


func run(had_save: bool) -> void:
	_check("存檔版本常數", Meta.SAVE_VERSION == 2)
	_check("TalentTree 樹清單", TalentTree.tree_ids().size() == 2)

	# --- 快取一致性：空樹 / 直接改寫 / 解鎖 / 重設 ---
	Meta.talent_ranks = {"crystal": {}, "hero": {}}
	Meta.invalidate_cache()
	_check_cache_matches("空樹一致性")
	Meta.talent_ranks["crystal"] = {"root": 1, "core_hp_1": 1, "aura_heal_1": 1}
	_check_cache_matches("直接改寫 ranks 後自動失效")
	Meta.essence = 200
	Meta.hero_points = 20
	_check("Meta.rank_up 解鎖", Meta.rank_up("crystal", "core_hp_2"))
	_check_cache_matches("解鎖後快取更新")
	Meta.reset_tree("crystal")
	_check_cache_matches("重設後快取更新")

	_measure("全節點等級")

	# --- 存檔遷移：v0（僅 unlocked）→ v2 ---
	_write_cfg(SAVE_PATH, -1, ["root", "core_hp_1", "core_regen_1"], null, 7, 0)
	Meta.load_save()
	_check("v0 遷移：精華保留", Meta.essence == 7 and Meta.wins == 1 and Meta.best_wave == 3)
	_check("v0 遷移：unlocked 轉水晶 rank", Meta.rank_of("crystal", "core_hp_1") == 1 and Meta.rank_of("crystal", "core_regen_1") == 1)
	_check("v0 遷移：起點自動補齊", Meta.rank_of("crystal", "root") == 1 and Meta.rank_of("hero", "hero_root") == 1)
	_check_cache_matches("v0 遷移後效果一致")
	var cfg_after := ConfigFile.new()
	_check("v0 遷移：寫入版本鍵", cfg_after.load(SAVE_PATH) == OK and int(cfg_after.get_value("meta", "save_version", 0)) == 2)
	_check("v0 遷移：保留既有 section/key", cfg_after.has_section_key("meta", "unlocked") and cfg_after.has_section_key("talents", "ranks"))
	Meta.load_save()
	_check("v0 升級後重載冪等", Meta.essence == 7 and Meta.rank_of("crystal", "core_hp_1") == 1)

	# --- 存檔遷移：v1（雙星盤無版本鍵）→ v2 ---
	var v1_ranks := {"crystal": {"root": 1, "core_hp_1": 2, "incr_core_hp": 3}, "hero": {"hero_root": 1, "stat_str_1": 1}}
	_write_cfg(SAVE_PATH, -1, ["root", "core_hp_1"], v1_ranks, 42, 9)
	Meta.load_save()
	_check("v1 遷移：等級與點數保留", Meta.essence == 42 and Meta.hero_points == 9 and Meta.rank_of("crystal", "incr_core_hp") == 3 and Meta.rank_of("hero", "stat_str_1") == 1)
	_check_cache_matches("v1 遷移後效果一致")
	cfg_after = ConfigFile.new()
	_check("v1 遷移：寫入版本鍵", cfg_after.load(SAVE_PATH) == OK and int(cfg_after.get_value("meta", "save_version", 0)) == 2)

	# --- v2 完整往返 ---
	Meta.essence = 64
	Meta.hero_points = 5
	Meta.hero_level = 3
	Meta.hero_xp = 11
	Meta.save_now()
	Meta.talent_ranks = {"crystal": {}, "hero": {}}
	Meta.essence = 0
	Meta.load_save()
	_check("v2 往返：數值與星盤一致", Meta.essence == 64 and Meta.hero_points == 5 and Meta.hero_level == 3 and Meta.hero_xp == 11 and Meta.rank_of("crystal", "core_hp_1") == 2 and Meta.rank_of("hero", "stat_str_1") == 1)
	_check_cache_matches("v2 往返後效果一致")

	# --- 壞檔回退：語法壞檔 / 結構壞檔，隔離後用預設進度 ---
	var corrupt_before := _list_corrupt_files()
	var created := []
	_run_corrupt_case("語法壞檔", "[meta\nessence=1\n", corrupt_before, created)
	_run_corrupt_case("結構壞檔", "[meta]\nsave_version=2\nessence=99\n[talents]\nranks=\"broken\"\n", corrupt_before, created)
	for name in created:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + name))

	# 還原玩家存檔
	if had_save:
		var src := FileAccess.open(BACKUP_PATH, FileAccess.READ)
		var dst := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		dst.store_string(src.get_as_text())
		dst.close()
		src.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

	print("[META RESULT] %d PASS / %d FAIL" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)
