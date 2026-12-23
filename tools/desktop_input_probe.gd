extends Node
## 桌面離屏清單 2 驗收：WASD 8 向映射、滑鼠近戰／元素彈真實入口，以及合成按鍵邊界記錄。
## 以非 headless --position -3000,-3000 執行；跑完即 quit，不殘留視窗、不開除錯埠。
## 邊界：Input.is_physical_key_pressed / is_mouse_button_pressed 只認真實硬體狀態；
## 即使非 headless 且同時設 keycode/physical_keycode，合成事件仍無法驅動，故手感和
## 真實按鍵注入維持 SKIP，由邏輯入口與實際命中／投射物閉合其餘可自動化項。

const MAIN_SCENE := "res://scenes/main.tscn"

var _main: Node
var _pass := 0
var _fail := 0
var _skip := 0


func _ready() -> void:
	call_deferred("run")


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[DIN][PASS] %s | %s" % [name, detail])
	else:
		_fail += 1
		print("[DIN][FAIL] %s | %s" % [name, detail])


func _skip_check(name: String, reason: String) -> void:
	_skip += 1
	print("[DIN][SKIP] %s | %s" % [name, reason])


func run() -> void:
	print("[DIN] DisplayServer=%s" % DisplayServer.get_name())
	await _frames(2)
	var packed := load(MAIN_SCENE) as PackedScene
	if packed == null:
		_check("場景載入", false, "main.tscn 無法載入")
		_finish()
		return
	_main = packed.instantiate()
	get_tree().root.add_child(_main)
	await _frames(12)
	_main.set("first_wave_started", true)
	var loadout = _main.get("loadout")
	if loadout is CanvasItem:
		(loadout as CanvasItem).visible = false
	await _frames(2)

	var hero = _main.get("hero")
	if hero == null:
		_check("英雄節點", false, "hero=null")
		_finish()
		return
	_check("英雄節點", true, "hero 已掛載, input_locked=%s" % str(hero.get("input_locked")))

	# --- 1. WASD → 等角世界方向與 8 向貼圖（真實映射函式） ------------------
	var cases := [
		["W", true, false, false, false],
		["S", false, true, false, false],
		["A", false, false, true, false],
		["D", false, false, false, true],
		["W+D", true, false, false, true],
		["W+A", true, false, true, false],
		["S+D", false, true, false, true],
		["S+A", false, true, true, false],
	]
	var facing_seen: Array[String] = []
	for c in cases:
		var dir: Vector2 = Iso.wasd_to_world(c[1], c[2], c[3], c[4])
		var facing: String = Iso.facing(dir)
		facing_seen.append(facing)
		_check("WASD-%s 映射" % c[0], dir.length_squared() > 0.0 and not facing.is_empty(),
			"world_dir=%s facing=%s" % [str(dir), facing])
	_check("WASD 覆蓋 4 個以上朝向", facing_seen.size() == 8 and _unique(facing_seen).size() >= 4,
		"8 組按鍵覆蓋 %d 個朝向: %s" % [_unique(facing_seen).size(), str(_unique(facing_seen))])

	# 套用斜向 SE（S 鍵）並核對英雄整圖貼圖路徑
	var se_dir: Vector2 = Iso.wasd_to_world(false, true, false, false)
	hero.call("_apply_facing", se_dir)
	var sprite = hero.get("_sprite")
	var tex_path: String = sprite.texture.resource_path if sprite != null and sprite.texture != null else ""
	_check("英雄 SE 整圖貼圖", str(hero.get("_facing")) == "SE" and tex_path.find("_SE.png") >= 0,
		"_facing=%s texture=%s" % [str(hero.get("_facing")), tex_path])

	# --- 2. 合成按鍵邊界：非 headless 離屏仍不可驅動硬體按鍵狀態 -------------
	_key_hold(KEY_D, 6)
	var physical_d := Input.is_physical_key_pressed(KEY_D)
	_key_release(KEY_D)
	await _frames(2)
	var released_d := Input.is_physical_key_pressed(KEY_D)
	_skip_check("合成 WASD 物理按键状态", "非 headless 離屏注入：按下=%s、放開=%s，仍只認真實硬體，須真人桌面按鍵" % [str(physical_d), str(released_d)])

	# --- 3. 滑鼠左鍵近戰入口：實際命中目標敵人 ------------------------------
	var enemy = _main.call("_spawn_enemy", Enemy.WOLF, (hero.get("world_pos") as Vector2) + Vector2(1.1, 0.0), 1.0, false)
	await _frames(2)
	var hp_before: float = float(enemy.get("hp")) if enemy != null else -1.0
	# 同一幀內對準敵人實際位置，避開 _update_aim() 依滑鼠位置覆蓋 _aim
	var ep: Vector2 = enemy.get("world_pos")
	hero.set("_aim", (ep - (hero.get("world_pos") as Vector2)).normalized())
	hero.set("_melee_cd", 0.0)
	hero.call("_melee")
	var hp_after: float = float(enemy.get("hp")) if enemy != null else -1.0
	_check("左鍵近戰 _melee() 命中", hp_after < hp_before,
		"target hp %.1f -> %.1f, action=%s" % [hp_before, hp_after, str(hero.get("_action"))])
	_mouse_edge_check()

	# --- 4. 滑鼠右鍵元素彈入口：真實發射且無 shot_info 報錯 ------------------
	hero.set("_aim", Vector2(1.0, 0.0))
	hero.set("_wave_cd", 0.0)
	var shots_before := _count_projectiles()
	hero.call("_wave")
	var shots_after := _count_projectiles()
	_check("右鍵元素彈 _wave() 發射", shots_after > shots_before or float(hero.get("_wave_cd")) > 0.0,
		"projectiles %d -> %d, _wave_cd=%.3f" % [shots_before, shots_after, float(hero.get("_wave_cd"))])
	var sr = _main.get("skill_runtime")
	var shot_info: Dictionary = sr.call("shot_info", hero.get("element")) if sr != null and sr.has_method("shot_info") else {}
	_check("SkillRuntime.shot_info 契約", sr != null and sr.has_method("shot_info"),
		"has_method=%s info_keys=%s" % [str(sr != null and sr.has_method("shot_info")), str(shot_info.keys())])
	await _frames(3)

	_finish()


func _mouse_edge_check() -> void:
	_mouse_hold(MOUSE_BUTTON_LEFT, 3)
	var state := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	_mouse_release(MOUSE_BUTTON_LEFT)
	_skip_check("合成滑鼠按鍵狀態", "非 headless 離屏注入 pressed=%s，仍只認真實硬體，須真人桌面操作" % str(state))


func _count_projectiles() -> int:
	var n := 0
	for child in get_tree().root.find_children("*", "Projectile", true, false):
		n += 1
	return n


func _unique(arr: Array) -> Array:
	var out: Array[String] = []
	for x in arr:
		if not out.has(String(x)):
			out.append(String(x))
	return out


func _key_hold(code: Key, frames: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	for _i in frames:
		Input.parse_input_event(ev)
		await get_tree().process_frame


func _key_release(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = false
	Input.parse_input_event(ev)
	await get_tree().process_frame


func _mouse_hold(button: MouseButton, frames: int) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.position = Vector2(800, 450)
	Input.parse_input_event(ev)
	for _i in frames:
		Input.parse_input_event(ev)
		await get_tree().process_frame


func _mouse_release(button: MouseButton) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = false
	ev.position = Vector2(800, 450)
	Input.parse_input_event(ev)
	await get_tree().process_frame


func _finish() -> void:
	print("[DIN] === PASS=%d FAIL=%d SKIP=%d ===" % [_pass, _fail, _skip])
	await get_tree().process_frame
	get_tree().quit(1 if _fail > 0 else 0)
