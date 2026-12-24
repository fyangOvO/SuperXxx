extends SceneTree
## probe_flash.gd — E-10 閃光收斂探針（S0-05／ADR-006 D-7）
##
## 驗四件事：
##   1. 峰值唯一來源 `Fx.flash_scale`：0.0 → 白（＝不閃）、1.0 → Color(2.4,2.4,2.4)、0.5 → 1.7 線性。
##   2. 「閃光關」（flash_scale = 0）時**連 tween 都不建**（ADR-006 D-7 明文）。
##   3. `Fx.flash_node()` 內建 0.33s 同節點最小間隔；舊入口 `Fx.flash()` 與 `HeroRig.flash()` 簽名保留並轉發。
##   4. 三個呼叫端已收斂到單一入口，且 `hero.gd` 的 `hurt` 呼叫端守衛真的生效
##      （hurt 圖集自帶 +78%~+83% 提亮 → 該動作期間不得再閃，否則二次提亮）。
##
## 跑法：godot --headless --path . -s tools/probes/probe_flash.gd
## 退出碼：0 = 全部 PASS；1 = 有 FAIL。

const SCRIPTS_DIR := "res://scripts"
const CALL_SITES := ["hero.gd", "enemy.gd", "guard_soldier.gd"]

var _pass := 0
var _fail := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var fx: Variant = get_root().get_node_or_null("Fx")
	_check("Fx autoload 掛在 root", fx != null)
	if fx == null:
		_finish()
		return

	# ---- 0. 入口存在 ----
	_check("Fx 有 flash_node()", fx.has_method("flash_node"))
	_check("Fx 有 flash_peak()", fx.has_method("flash_peak"))
	_check("Fx 有 reset_flash_throttle()（探針重置節流）", fx.has_method("reset_flash_throttle"))

	fx.flash_scale = 1.0
	_check("flash_scale 預設 1.0", is_equal_approx(float(fx.flash_scale), 1.0), str(fx.flash_scale))

	# ---- 1. 峰值曲線 ----
	fx.flash_scale = 1.0
	var p1: Color = fx.flash_peak()
	_check("flash_scale=1.0 → 峰值 Color(2.4,2.4,2.4)", p1.is_equal_approx(Color(2.4, 2.4, 2.4)), str(p1))
	fx.flash_scale = 0.5
	var p_half: Color = fx.flash_peak()
	_check("flash_scale=0.5 → 峰值 1.7（線性）", p_half.is_equal_approx(Color(1.7, 1.7, 1.7)), str(p_half))
	fx.flash_scale = 0.0
	var p0: Color = fx.flash_peak()
	_check("flash_scale=0.0 → 峰值純白（＝不閃）", p0 == Color.WHITE, str(p0))

	# ---- 2. 閃光關：連 tween 都不建 ----
	var node := Node2D.new()
	get_root().add_child(node)
	fx.flash_scale = 0.0
	fx.reset_flash_throttle()
	fx.flash_node(node)
	_check("閃光關：flash_calls 仍為 0", int(fx.flash_calls) == 0, str(fx.flash_calls))
	_check("閃光關：不建 tween（modulate 恆白、無 _flash_tween meta）",
		node.modulate == Color.WHITE and not node.has_meta("_flash_tween"),
		"modulate=%s has_meta=%s" % [str(node.modulate), str(node.has_meta("_flash_tween"))])
	fx.flash_node(null)
	_check("flash_node(null) 不崩、不計數", int(fx.flash_calls) == 0)

	# ---- 3. 開著時：套用、建 tween、落回白 ----
	fx.flash_scale = 1.0
	fx.reset_flash_throttle()
	fx.flash_node(node)
	_check("開著時：flash_calls == 1", int(fx.flash_calls) == 1, str(fx.flash_calls))
	_check("開著時：建立 _flash_tween meta", node.has_meta("_flash_tween") and node.get_meta("_flash_tween") is Tween)
	await create_timer(0.30).timeout
	_check("tween 跑完後 modulate 落回白", node.modulate == Color.WHITE, str(node.modulate))

	# ---- 4. 0.33s 同節點最小間隔 ----
	fx.reset_flash_throttle()
	fx.flash_node(node)
	fx.flash_node(node)
	_check("0.33s 內第二次呼叫被節流（flash_calls == 1）", int(fx.flash_calls) == 1, str(fx.flash_calls))
	await create_timer(0.36).timeout
	fx.flash_node(node)
	_check("過了 0.33s 可以再閃（flash_calls == 2）", int(fx.flash_calls) == 2, str(fx.flash_calls))

	# ---- 5. 另一個節點有自己的節流（不是全域冷卻） ----
	var node2 := Node2D.new()
	get_root().add_child(node2)
	fx.flash_node(node2)
	_check("節流是「每節點」不是全域（新節點立刻可閃）", int(fx.flash_calls) == 3, str(fx.flash_calls))

	# ---- 6. 舊入口保留並轉發 ----
	fx.reset_flash_throttle()
	var sprite := Sprite2D.new()
	node.add_child(sprite)
	fx.flash(sprite)
	_check("Fx.flash(Sprite2D) 仍保留並轉發到 flash_node（flash_calls == 1）",
		int(fx.flash_calls) == 1, str(fx.flash_calls))

	# ---- 7. 原始碼收斂掃描（只數程式碼行，註釋不算）----
	var raw_hits: int = 0
	var rig_hits: int = 0
	var node_hits: Dictionary = {}
	for file_name in _script_files():
		var text: String = FileAccess.get_file_as_string("%s/%s" % [SCRIPTS_DIR, file_name])
		var code: String = _code_only(text)
		if file_name != "fx.gd":
			raw_hits += _count(code, "Fx.flash(")
			rig_hits += _count(code, "_rig.flash(")
		var n: int = _count(code, "Fx.flash_node(")
		if n > 0:
			node_hits[file_name] = n
	_check("scripts/ 內已無 Fx.flash( 舊呼叫（fx.gd 自身定義除外）", raw_hits == 0, "命中 %d" % raw_hits)
	_check("scripts/ 內已無 _rig.flash( 直接呼叫", rig_hits == 0, "命中 %d" % rig_hits)
	var sites_ok: bool = true
	var sites_detail := ""
	for file_name in CALL_SITES:
		var count: int = int(node_hits.get(file_name, 0))
		if count != 1:
			sites_ok = false
			sites_detail += "%s=%d " % [file_name, count]
	var strays: Array = []
	for file_name in node_hits:
		if file_name != "hero_rig.gd" and not CALL_SITES.has(file_name):
			strays.append("%s=%d" % [file_name, int(node_hits[file_name])])
	if not strays.is_empty():
		sites_ok = false
		sites_detail += str(strays)
	_check("3 個呼叫端各恰 1 處 Fx.flash_node()（hero/enemy/guard_soldier）", sites_ok,
		sites_detail if sites_detail != "" else str(node_hits))
	_check("Fx.flash_node() 在 fx.gd 內只有定義、沒有自我呼叫（呼叫端只能是那 4 個檔案）",
		not node_hits.has("fx.gd"), str(node_hits.get("fx.gd", 0)))
	_check("hero_rig.gd 的薄轉發是唯一第 4 個命中（恰 1 處）",
		int(node_hits.get("hero_rig.gd", 0)) == 1, str(node_hits.get("hero_rig.gd", 0)))

	# ---- 8. HeroRig.flash() 簽名保留（I-22）----
	var rig_script: Script = load("res://scripts/hero_rig.gd") as Script
	var rig: Variant = rig_script.new()
	_check("HeroRig 仍有 flash()（薄轉發，I-22 公開面凍結）", rig != null and rig.has_method("flash"))
	_check("HeroRig.flash() 真的轉發到 Fx.flash_node()",
		rig != null and _rig_flash_forwards(fx, rig))
	if rig != null:
		rig.free()

	# ---- 9. hero 的 hurt 呼叫端守衛（行為驗證）----
	# 這裡**不載入 main.tscn**：那會在 headless 下建 HeroRig 的 Skeleton2D，噴 16 行既有的
	# 「det == 0」ERROR（probe_modal_gate 也有），蓋掉本探針要看的訊號。
	# 改成執行期 load("res://scripts/hero.gd").new()：不靜態繼承（-s 腳本在 autoload 註冊前編譯，
	# 靜態 extends 會「Identifier not found: Balance」），也不進場景樹（不觸發 _ready 的骨架建置）。
	# 受擊量用 0.5（< 1.0）→ 不進 `_play_action("hurt")` 分支（那會碰 _rig；未進樹時為 null）。
	var hero_script: Script = load("res://scripts/hero.gd") as Script
	if hero_script == null:
		_check("載入 res://scripts/hero.gd", false)
		node.queue_free()
		node2.queue_free()
		_finish()
		return
	var hero: Variant = hero_script.new()
	hero.set("hp", 160.0)
	hero.set("alive", true)
	hero.set("_warcry_left", 0.0)
	hero.set("_parry_cd", 999.0)
	fx.flash_scale = 1.0
	fx.reset_flash_throttle()
	hero.set("_action", "hurt")
	hero.call("take_damage", 0.5)
	_check("hero 在 hurt 動作中受擊 → 不呼叫閃光（不二次提亮）",
		int(fx.flash_calls) == 0, str(fx.flash_calls))
	_check("守衛只擋閃光、沒擋傷害（hp 仍扣）", float(hero.get("hp")) < 160.0, str(hero.get("hp")))

	fx.reset_flash_throttle()
	hero.set("_action", "idle")
	hero.call("take_damage", 0.5)
	_check("hero 非 hurt 受擊 → 閃光一次", int(fx.flash_calls) == 1, str(fx.flash_calls))

	fx.flash_scale = 0.0
	fx.reset_flash_throttle()
	hero.set("_action", "idle")
	hero.call("take_damage", 0.5)
	_check("flash_scale=0 時非 hurt 受擊也不閃（開關端到端生效）",
		int(fx.flash_calls) == 0, str(fx.flash_calls))
	fx.flash_scale = 1.0

	# ---- 10. 敵人／守軍呼叫端：受擊走同一入口 ----
	# 敵人由波次生成、守軍由兵營生成，這裡不強求；靜態收斂掃描（第 7 步）已覆蓋
	# enemy.gd / guard_soldier.gd 各恰 1 處 Fx.flash_node()。

	if hero is Node:
		(hero as Node).free()
	node.free()
	node2.free()
	await process_frame
	_finish()


func _rig_flash_forwards(fx: Variant, rig: Variant) -> bool:
	fx.reset_flash_throttle()
	fx.flash_scale = 1.0
	rig.flash(Color(1.7, 2.0, 2.4), 0.1)
	return int(fx.flash_calls) == 1


func _script_files() -> Array:
	var names: Array = []
	var dir := DirAccess.open(SCRIPTS_DIR)
	if dir == null:
		return names
	for file_name in dir.get_files():
		if file_name.ends_with(".gd"):
			names.append(file_name)
	names.sort()
	return names


## 去掉註釋後再數：整行 `#` 開頭與行尾 `# ...` 都剝掉（本掃描只關心 "Fx.flash_node(" 這種呼叫形狀）。
func _code_only(text: String) -> String:
	var out: String = ""
	for raw_line in text.split("\n"):
		var line: String = raw_line
		var hash_at: int = line.find("#")
		if hash_at >= 0:
			line = line.substr(0, hash_at)
		out += line + "\n"
	return out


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
		print("[FLASH PASS] %s" % label)
	else:
		_fail += 1
		print("[FLASH FAIL] %s — %s" % [label, detail])


func _finish() -> void:
	print("[FLASH] RESULT pass=%d fail=%d" % [_pass, _fail])
	print("[FLASH] %s" % ("PASS" if _fail == 0 else "FAIL"))
	quit(1 if _fail > 0 else 0)
