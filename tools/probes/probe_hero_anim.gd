extends SceneTree
## probe_hero_anim.gd — 英雄 48 表路徑／幀數／`_atlas_path` 解析探針（headless）
##
## 用途：
##   1. 釘住 `Hero._atlas_path()` 的 48 條結果（6 動作 × 8 方向），這是 ADR-002／ADR-005 I-21 的硬門：
##      `hero_roster` 落地（S1-03）與 `hero.gd` 拆分之後，這 48 條必須逐條相同。
##   2. 釘住圖集尺寸與幀數：4096×576 → `_frame_count() == 8`（S0-04 E-9 的前提：hframes 留 8，只截可播幀數）。
##   3. 釘住 `ACTION_FPS` / `FACINGS_8` / `IDLE_FPS` / `WALK_FPS` 這幾個常數的形狀。
##   4. 誠實列出重複圖（`attack` ≡ `attack_wave`，R-2 = a 待併回）——**資訊行，不計分不平分**。
##
## 跑法：godot --headless --path . -s tools/probes/probe_hero_anim.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。
##
## 為什麼不把 Hero 加進場景樹：`_atlas_path()` 與 `_has_atlas()` 只讀常數與字串，不需要節點。
## 不進樹就沒有 `_ready()`／`_physics_process()` 的副作用（headless 下也不會碰到 camera / crystal 為 null）。

const ACTIONS := ["idle", "walk", "attack", "attack_wave", "hurt", "dead"]
const FACINGS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const HERO_SCRIPT := "res://scripts/hero.gd"
const EXPECT_TEMPLATE := "res://assets/sprites/hero_%s_%s.png"
const EXPECT_W := 4096
const EXPECT_H = 576
const EXPECT_FRAMES := 8

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var hero: Object = load(HERO_SCRIPT).new()
	if hero == null:
		print("[HERO FAIL] 無法載入 %s" % HERO_SCRIPT)
		quit(1)
		return

	# --- 常數形狀 ---
	var facings: Array = hero.get("FACINGS_8") if hero.get("FACINGS_8") != null else []
	_check("FACINGS_8 有 8 向且與探針清單一致", facings == FACINGS, "hero=%s" % str(facings))
	var action_fps: Dictionary = hero.get("ACTION_FPS") if hero.get("ACTION_FPS") != null else {}
	_check("ACTION_FPS 有 4 個鍵（attack/attack_wave/hurt/dead）",
		action_fps.size() == 4 and action_fps.has("attack") and action_fps.has("attack_wave") \
		and action_fps.has("hurt") and action_fps.has("dead"),
		"keys=%s" % str(action_fps.keys()))
	_check("ACTION_FPS[\"dead\"] == 10.0（E-9 的前提：不改 FPS）",
		is_equal_approx(float(action_fps.get("dead", -1.0)), 10.0),
		"值=%s" % str(action_fps.get("dead", "缺")))
	_check("IDLE_FPS > 0 且 WALK_FPS > 0",
		float(hero.get("IDLE_FPS")) > 0.0 and float(hero.get("WALK_FPS")) > 0.0,
		"IDLE_FPS=%s WALK_FPS=%s" % [str(hero.get("IDLE_FPS")), str(hero.get("WALK_FPS"))])

	# --- 48 條路徑 ---
	var paths := {}
	var missing: Array = []
	var wrong_template: Array = []
	for action in ACTIONS:
		for facing in FACINGS:
			var p: String = hero._atlas_path(action, facing)
			paths["%s_%s" % [action, facing]] = p
			if p != EXPECT_TEMPLATE % [action, facing]:
				wrong_template.append("%s_%s → %s" % [action, facing, p])
			if not ResourceLoader.exists(p):
				missing.append(p)
	_check("48 條 _atlas_path 結果全為 res://assets/sprites/hero_<action>_<DIR>.png",
		wrong_template.is_empty(),
		"%d 條不符合：%s" % [wrong_template.size(), str(wrong_template.slice(0, 4))])
	_check("48 條圖集檔案全部存在於磁碟", missing.is_empty(),
		"缺 %d 張：%s" % [missing.size(), str(missing.slice(0, 4))])
	_check("48 條路徑互不重複（6×8 無摺疊）", paths.size() == 48, "unique=%d" % paths.size())

	# --- 每動作的 _has_atlas ---
	var no_atlas: Array = []
	for action in ACTIONS:
		if not hero._has_atlas(action):
			no_atlas.append(action)
	_check("_has_atlas() 對 6 個動作全為 true（以 _facing 預設 S 查）", no_atlas.is_empty(),
		"false 的動作：%s" % str(no_atlas))

	# --- 尺寸／幀數：只讀 PNG 的 IHDR（24 bytes），不做整張解碼 ---
	var dim_bad: Array = []
	for key in paths:
		var p: String = paths[key]
		var dim := _png_size(p)
		if dim.x != EXPECT_W or dim.y != EXPECT_H:
			dim_bad.append("%s=%dx%d" % [p, dim.x, dim.y])
	_check("48 張圖集全為 %dx%d" % [EXPECT_W, EXPECT_H], dim_bad.is_empty(),
		"%d 張不符：%s" % [dim_bad.size(), str(dim_bad.slice(0, 4))])

	# 幀數用真的 Texture2D 驗一次（_frame_count 讀 texture.get_height()/get_width()）
	var sample: Texture2D = load(paths["idle_S"]) if ResourceLoader.exists(paths["idle_S"]) else null
	if sample == null:
		_check("idle_S 可載入為 Texture2D", false, paths["idle_S"])
	else:
		_check("idle_S 可載入為 Texture2D", true)
		_check("_frame_count(idle_S) == %d（hframes 留 8）" % EXPECT_FRAMES,
			hero._frame_count(sample) == EXPECT_FRAMES,
			"實得 %d" % hero._frame_count(sample))
		_check("sample 尺寸與 IHDR 一致（%dx%d）" % [EXPECT_W, EXPECT_H],
			sample.get_width() == EXPECT_W and sample.get_height() == EXPECT_H,
			"%dx%d" % [sample.get_width(), sample.get_height()])

	# --- 誠實資訊：重複圖 ---
	# art-director 04-asset-spec §3.5 實測：attack 與 attack_wave 8 向逐位元組相同；R-2 裁定 = a（併回一套，待做）。
	# 這裡「只報不判」：併回前後都不該讓探針紅，但數字要能被復現。
	var dup := 0
	for facing in FACINGS:
		var a: String = paths.get("attack_%s" % facing, "")
		var b: String = paths.get("attack_wave_%s" % facing, "")
		if a != "" and b != "" and _md5(a) == _md5(b):
			dup += 1
	print("[HERO] INFO duplicate_sheets: %d / 8 向（attack ≡ attack_wave；R-2 = a 併回前為 8）" % dup)

	# --- E-9（S0-04）：可播幀數 = 4，hframes 仍是 8 ---
	var play: Variant = hero.get("ACTION_PLAY_FRAMES")
	_check("ACTION_PLAY_FRAMES 存在且 dead == 4",
		play != null and typeof(play) == TYPE_DICTIONARY and int((play as Dictionary).get("dead", -1)) == 4,
		str(play))
	var probe_sprite := Sprite2D.new()
	probe_sprite.hframes = EXPECT_FRAMES
	hero.set("_sprite", probe_sprite)
	_check("_play_frames(\"dead\") == 4（hframes 仍 8）", hero._play_frames("dead") == 4,
		"實得 %d" % hero._play_frames("dead"))
	_check("_play_frames(\"idle\") == 8（沒登記的動作播滿 hframes）", hero._play_frames("idle") == 8,
		"實得 %d" % hero._play_frames("idle"))
	_check("死亡總時長 = 4 幀 / 10 fps = 0.4 s（±1 幀）",
		is_equal_approx(4.0 / float(action_fps.get("dead", 1.0)), 0.4),
		"實得 %.3f s" % (4.0 / float(action_fps.get("dead", 1.0))))
	probe_sprite.free()

	# --- S1-03（BLK-2 2/3、3/3）：_atlas_path 走 ThemeCatalog 的 hero_id；H1 缺表回落 H0 別名 ---
	# H0（modern_forest）走別名：上面 48 條已驗。這裡把目錄切到 H1（modern_street，素材尚未入庫）：
	# 48 條必須全部回落別名（不得靜默覆蓋 hero_*.png），且缺表警告每個 hero_id 只記一次。
	var tc: Variant = get_root().get_node_or_null("ThemeCatalog")
	_check("ThemeCatalog autoload 可用，current_hero_id() == h0_forest_monkey（H0）",
		tc != null and String(tc.call("current_hero_id")) == "h0_forest_monkey",
		str(tc.call("current_hero_id")) if tc != null else "no ThemeCatalog")
	if tc != null:
		var saved_theme: String = String(tc.get("selected_theme_id"))
		tc.set("selected_theme_id", "modern_street")
		_check("切到 modern_street 後 current_hero_id() == h1_street_block_patrol",
			String(tc.call("current_hero_id")) == "h1_street_block_patrol",
			str(tc.call("current_hero_id")))
		var h1_bad: Array = []
		for action in ACTIONS:
			for facing in FACINGS:
				var p: String = hero._atlas_path(action, facing)
				if p != EXPECT_TEMPLATE % [action, facing]:
					h1_bad.append("%s_%s → %s" % [action, facing, p])
		_check("H1 缺表時 48 條全回落 H0 相容別名（hero_<action>_<DIR>.png，不覆蓋 H0 檔）",
			h1_bad.is_empty(), "%d 條不符：%s" % [h1_bad.size(), str(h1_bad.slice(0, 3))])
		var warned: Dictionary = hero.get("_roster_warned")
		_check("H1 缺表警告只記一次（_roster_warned 恰一鍵 h1_street_block_patrol）",
			warned.size() == 1 and warned.has("h1_street_block_patrol"), str(warned.keys()))
		var roster_cache: Dictionary = hero.get("_roster_path_cache")
		_check("H1 的 48 個存在性查詢都進了 _roster_path_cache（不重敲 exists）",
			roster_cache.size() == 48, str(roster_cache.size()))
		tc.set("selected_theme_id", saved_theme)
		_check("還原主題後 _atlas_path 仍走 H0 別名（不殘留 H1 狀態）",
			String(hero._atlas_path("idle", "S")) == EXPECT_TEMPLATE % ["idle", "S"],
			String(hero._atlas_path("idle", "S")))

	hero.free()
	print("[HERO] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[HERO] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)


func _check(label: String, ok: bool, detail: String = "") -> void:
	if ok:
		_pass += 1
		print("[HERO PASS] %s" % label)
	else:
		_fail += 1
		print("[HERO FAIL] %s — %s" % [label, detail])


func _png_size(path: String) -> Vector2i:
	## PNG 前 24 bytes：8 簽名 + 4 長度 + "IHDR" + 4 寬 + 4 高（big-endian）。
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


func _md5(path: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	ctx.update(FileAccess.get_file_as_bytes(path))
	return ctx.finish().hex_encode()
