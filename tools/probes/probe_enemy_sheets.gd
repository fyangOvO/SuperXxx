extends SceneTree
## probe_enemy_sheets.gd — 森林 9 種 + 街道已接線小怪的 sheet 路徑與幀數探針（headless）
##
## 用途：
##   1. 對 `Enemy.KIND_NAMES` 的全部敵種，逐 state 檢查 `assets/sprites/<name>_<state>.png` 存在；
##      缺任一張就 FAIL（ADR-004 D-1／D-2：缺表目前是「靜默 return」，探針就是那隻眼睛）。
##   2. 釘住幀數：`frames = width / height`（`enemy.gd:266`／`:354` 的推導方式），
##      並驗證身高＝幀寬（單列圖集）→ 推導是自洽的。
##   3. 釘住實測值：wolf／boar 是 **5/8/5/4/4**（不是 8），其餘 8 幀；boss 另有 spawn／phase2。
##   4. 釘住「KIND_NAMES 索引 == Enemy 常數值」與 WaveManager 主題分區映射（B 分區）。
##   5. 誠實記錄 `WOLF_ATTACK_TIME := 8.0/12` 這兩個常數仍寫死 8 幀的漂移（debt-05，屬 EPIC-3／ADR-004，不在本 Story 修）。
##
## 跑法：godot --headless --path . -s tools/probes/probe_enemy_sheets.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。

const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const WAVE_SCRIPT := "res://scripts/wave_manager.gd"
const SHEET_DIR := "res://assets/sprites/%s_%s.png"
const FOREST_KINDS := ["wolf", "boar", "bison", "swarm", "spider", "centipede", "flower", "vine", "boss"]
const EXTRA_KINDS := ["barricade_bruiser", "rooftop_thrower"]
## 街道名冊預留 6 種（無貼圖，不得進 KIND_NAMES／SHEET_INFO）
const RESERVED_STREET_KINDS := ["street_punk", "street_racer", "street_bomber",
                                "street_sniper", "street_lieutenant", "street_riot_mob"]
## 實測基準（2026-12-24；art-asset-register 記「8 幀」是漂移，以磁碟實測為準，見 ADR-004 §1.3）
const EXPECT_WOLF_LIKE := {"idle": 5, "move": 8, "attack": 5, "hurt": 4, "death": 4}
const EXPECT_DEFAULT_FRAMES := 8

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var scr: Script = load(ENEMY_SCRIPT)
	if scr == null:
		print("[SHEETS FAIL] 無法載入 %s" % ENEMY_SCRIPT)
		quit(1)
		return
	var consts: Dictionary = scr.get_script_constant_map()
	var kinds: Array = consts.get("KIND_NAMES", [])
	var sheet_info: Dictionary = consts.get("SHEET_INFO", {})
	_check("KIND_NAMES 保留森林 9 種並擴充街道 %d 種" % EXTRA_KINDS.size(),
		kinds.size() == FOREST_KINDS.size() + EXTRA_KINDS.size() and kinds.slice(0, FOREST_KINDS.size()) == FOREST_KINDS,
		"實際 %d: %s" % [kinds.size(), str(kinds)])
	_check("KIND_NAMES 與探針清單一致", kinds == FOREST_KINDS + EXTRA_KINDS, str(kinds))
	_check("SHEET_INFO 有 %d 個條目（森林 8 + 街道 %d）" % [8 + EXTRA_KINDS.size(), EXTRA_KINDS.size()],
		sheet_info.size() == 8 + EXTRA_KINDS.size(), "實際 %d" % sheet_info.size())
	_check("SHEET_INFO 不含 WOLF（狼走專用路徑）", not sheet_info.has(int(consts.get("WOLF", -1))), "")
	_check("SHEET_FPS 覆蓋 7 個 state（idle/move/attack/hurt/death/spawn/phase2）",
		_has_all(consts.get("SHEET_FPS", {}), ["idle", "move", "attack", "hurt", "death", "spawn", "phase2"]),
		str(consts.get("SHEET_FPS", {}).keys()))
	# 街道擴充：KIND_NAMES 索引必須等於 Enemy 常數值，且 SHEET_INFO 規格對齊既有的 512²/440/120
	for i in range(EXTRA_KINDS.size()):
		var name: String = EXTRA_KINDS[i]
		var const_name: String = name.to_upper()
		var idx := FOREST_KINDS.size() + i
		_check("街道常數 %s == KIND_NAMES 索引 %d" % [const_name, idx],
			int(consts.get(const_name, -1)) == idx, "實得 %s" % str(consts.get(const_name, -1)))
		var info: Dictionary = sheet_info.get(idx, {})
		_check("SHEET_INFO[%s] 規格 fw=512/base=440/world=120" % const_name,
			not info.is_empty() and int(info.get("fw", 0)) == 512
			and int(info.get("base", 0)) == 440 and int(info.get("world", 0)) == 120,
			str(info))
	# WaveManager B 分區映射
	var wave_consts: Dictionary = (load(WAVE_SCRIPT) as Script).get_script_constant_map()
	var by_theme: Dictionary = wave_consts.get("ENEMY_KIND_BY_THEME", {})
	var forest_map: Dictionary = by_theme.get("modern_forest", {})
	var street_map: Dictionary = by_theme.get("modern_street", {})
	_check("WaveManager ENEMY_KIND_BY_ID 保留森林 9 個 ID", forest_map.size() == 9, "實得 %d" % forest_map.size())
	# 街道名冊 8 敵 + boss 全數映射，且已入庫 2 怪指向正確常數
	var street_ok := street_map.size() == 9 and int(street_map.get("boss", -1)) == int(consts.get("BOSS", -1))
	for i in range(EXTRA_KINDS.size() + RESERVED_STREET_KINDS.size()):
		var id: String = (EXTRA_KINDS + RESERVED_STREET_KINDS)[i]
		var const_name: String = id.to_upper()
		var expect_idx := FOREST_KINDS.size() + i
		street_ok = street_ok and int(street_map.get(id, -1)) == expect_idx \
			and int(consts.get(const_name, -1)) == expect_idx
	_check("WaveManager modern_street 映射含 8 敵 + boss 且常數逐一對齊", street_ok, str(street_map))
	# 預留 kind 不得誤入 KIND_NAMES／SHEET_INFO（無貼圖會被缺表探針攔下）
	var reserved_ok := true
	for i in range(RESERVED_STREET_KINDS.size()):
		var idx := FOREST_KINDS.size() + EXTRA_KINDS.size() + i
		var const_name: String = RESERVED_STREET_KINDS[i].to_upper()
		reserved_ok = reserved_ok and int(consts.get(const_name, -1)) == idx \
			and idx >= kinds.size() and not sheet_info.has(idx)
	_check("6 個預留街道常數（11–16）未誤入 KIND_NAMES／SHEET_INFO", reserved_ok, "")

	# ---- 逐敵種組出 (state → path) ----
	var missing: Array = []
	var unnamed: Array = []      # 缺 state 的 sheet（SHEET_INFO 宣告了但檔案不在）
	var frame_mismatch: Array = []
	var tall: Array = []         # 高 != 寬（不是單列圖集）
	var sheets_checked := 0
	var table: Array = []

	for kind_idx in range(kinds.size()):
		var kind_name: String = kinds[kind_idx]
		var states: Array = []
		if kind_name == "wolf":
			# 狼的 state 命名是 walk（不是 move），且只有 5 個 state，皆走 enemy.gd 的 WOLF_* 路徑常數
			states = ["idle", "walk", "attack", "hurt", "death"]
		else:
			var info: Dictionary = sheet_info.get(kind_idx, {})
			if info.is_empty():
				_check("SHEET_INFO 有 %s 的條目" % kind_name, false, "kind_idx=%d" % kind_idx)
				continue
			states = info.get("states", [])
			if String(info.get("name", "")) != kind_name:
				unnamed.append("%s→name=%s" % [kind_name, str(info.get("name", ""))])
		for state in states:
			var path := SHEET_DIR % [kind_name, state]
			sheets_checked += 1
			if not ResourceLoader.exists(path):
				missing.append(path)
				continue
			var dim := _png_size(path)
			var frames := int(dim.x / maxi(1, dim.y))
			if dim.y != dim.x / maxi(1, frames):
				tall.append("%s %dx%d" % [path, dim.x, dim.y])
			var key: String = "walk" if String(state) == "walk" else String(state)
			var expect := -1
			if kind_name == "wolf" or kind_name == "boar":
				expect = int(EXPECT_WOLF_LIKE.get(key, -1))
				if key == "walk":
					expect = int(EXPECT_WOLF_LIKE.get("move", -1))
			else:
				expect = EXPECT_DEFAULT_FRAMES
			if expect > 0 and frames != expect:
				frame_mismatch.append("%s 實得 %d 幀，預期 %d" % [path, frames, expect])
			if dim.x % maxi(1, dim.y) != 0:
				frame_mismatch.append("%s 寬 %d 不被高 %d 整除" % [path, dim.x, dim.y])
			table.append("%s_%s=%d" % [kind_name, state, frames])
		# 每個敵種至少要有 idle
		if not ("idle" in states):
			_check("%s 的 states 含 idle" % kind_name, false, str(states))

	_check("%d 個敵種共 %d 張 sheet 全部存在於磁碟" % [kinds.size(), sheets_checked], missing.is_empty(),
		"缺 %d 張：%s" % [missing.size(), str(missing.slice(0, 6))])
	_check("SHEET_INFO 的 name 與 KIND_NAMES 逐字一致", unnamed.is_empty(), str(unnamed))
	_check("全部 sheet 為單列圖集（高 == 幀寬，frames = width / height 自洽）", tall.is_empty(),
		str(tall.slice(0, 4)))
	_check("幀數與實測基準一致（wolf/boar 5·8·5·4·4；其餘 8）", frame_mismatch.is_empty(),
		"%d 項不符：%s" % [frame_mismatch.size(), str(frame_mismatch.slice(0, 6))])

	# ---- 誠實記錄：常數與實測的漂移（不在本 Story 修，屬 ADR-004 D-?／EPIC-3）----
	var attack_time := float(consts.get("WOLF_ATTACK_TIME", 0.0))
	var hurt_time := float(consts.get("WOLF_HURT_TIME", 0.0))
	print("[SHEETS] INFO 幀數表：%s" % ", ".join(table))
	print("[SHEETS] INFO WOLF_ATTACK_TIME=%.4f s（= 8/12）但 wolf_attack 實為 5 幀 → 多停 %.3f s；WOLF_HURT_TIME=%.4f s → 多停 %.3f s（debt-05，待 EPIC-3／ADR-004 改為動態推導）" % [
		attack_time, maxf(0.0, attack_time - 5.0 / 12.0), hurt_time, maxf(0.0, hurt_time - 4.0 / 12.0)])
	print("[SHEETS] INFO smoke test 需要的 MISSING_SHEETS 全域尚未存在（S2-02 增 push_warning 之後可對帳）")

	# ---- 反向驗證：故意給一個壞路徑，探針的 _exists 檢查要能分辨（防偽綠）----
	_check("反向驗證：不存在的 sheet 會被抓到（防偽綠）",
		not ResourceLoader.exists(SHEET_DIR % ["wolf", "nonexistent_state"]),
		"不存在的路徑居然回 true")

	print("[SHEETS] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[SHEETS] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[SHEETS PASS] %s" % label)
	else:
		_fail += 1
		print("[SHEETS FAIL] %s — %s" % [label, detail])


func _has_all(d: Dictionary, keys: Array) -> bool:
	for k in keys:
		if not d.has(k):
			return false
	return true


func _png_size(path: String) -> Vector2i:
	## PNG 前 24 bytes：8 簽名 + 4 長度 + "IHDR" + 4 寬 + 4 高（big-endian）。不解整張圖，快。
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return Vector2i(-1, -1)
	var head := f.get_buffer(24)
	f.close()
	if head.size() < 24:
		return Vector2i(-1, -1)
	var w := (int(head[16]) << 24) | (int(head[17]) << 16) | (int(head[18]) << 8) | int(head[19])
	var h := (int(head[20]) << 24) | (int(head[21]) << 16) | (int(head[22]) << 8) | int(head[23])
	return Vector2i(w, h)
