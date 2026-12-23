extends Node
## 塔箭 3 幀發射物對接驗證（headless 數據/節點檢查，不做實機操作）。
## 檢查：manifest 註冊、幀數/loop、無元素塔箭貼圖、元素優先、英雄回落不變、塔實際傳參。

var _pass := 0
var _fail := 0

class DummyEnemy extends Node2D:
	var world_pos := Vector2.ZERO
	var hit_count := 0

	func take_damage(_amount: float, _element: String) -> void:
		hit_count += 1

	func apply_element(_element: String) -> void:
		pass


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[ARROW] PASS ", name, " :: ", detail)
	else:
		_fail += 1
		print("[ARROW] FAIL ", name, " :: ", detail)


func _ready() -> void:
	await get_tree().process_frame
	var fx := get_node_or_null("/root/Fx")
	_check("Fx autoload", fx != null, str(fx))

	# 1. manifest 註冊
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vfx/manifest.json"))
	var effects: Dictionary = man.get("effects", {})
	var def: Dictionary = effects.get("tower_arrow", {})
	_check("manifest tower_arrow", not def.is_empty(), str(def.get("path", "MISSING")))
	_check("path exists", ResourceLoader.exists(str(def.get("path", ""))), str(def.get("path", "")))
	var fs: Array = def.get("frame_size", [])
	_check("frame_size 32x32", fs.size() == 2 and int(fs[0]) == 32 and int(fs[1]) == 32, str(fs))
	_check("frame_count 3", int(def.get("frame_count", 0)) == 3, str(def.get("frame_count", 0)))
	_check("loop true", bool(def.get("loop", false)), str(def.get("loop", false)))

	# 2. Fx 取出 3 幀且 loop
	var frames: SpriteFrames = fx.call("get_effect_frames", "tower_arrow") as SpriteFrames
	var cnt := frames.get_frame_count("effect") if frames != null else -1
	_check("Fx frames tower_arrow", cnt == 3, "frames=%d" % cnt)
	var looping := frames.get_animation_loop("effect") if frames != null else false
	_check("Fx animation loop", looping, str(looping))

	# 3. 無元素 + visual_effect=tower_arrow → 塔箭貼圖 + 螢幕方向旋轉
	var dir := Vector2(1, -1).normalized()
	var shot := Projectile.new()
	add_child(shot)
	shot.call("launch", Vector2(0, 0), dir, 34.0, 11.0, true, null, "", 0, false, "tower_arrow")
	await get_tree().process_frame
	var anim := shot.get("_anim") as AnimatedSprite2D
	_check("tower shot anim", anim != null and anim.sprite_frames.get_frame_count("effect") == 3,
		"frames=%d" % (anim.sprite_frames.get_frame_count("effect") if anim != null else -1))
	var expect := Iso.to_screen(dir).angle()
	var rot := anim.rotation if anim != null else 999.0
	_check("tower shot rotation", anim != null and absf(angle_diff(rot, expect)) < 0.05,
		"rot=%.3f expect=%.3f" % [rot, expect])
	shot.queue_free()

	# 4. 元素優先：有元素 + visual_effect 時仍用 6 幀 {element}_shot
	var elemental := Projectile.new()
	add_child(elemental)
	elemental.call("launch", Vector2(0, 0), dir, 34.0, 11.0, true, null, "火", 0, false, "tower_arrow")
	await get_tree().process_frame
	var eanim := elemental.get("_anim") as AnimatedSprite2D
	_check("element shot wins", eanim != null and eanim.sprite_frames.get_frame_count("effect") == 6,
		"frames=%d" % (eanim.sprite_frames.get_frame_count("effect") if eanim != null else -1))
	elemental.queue_free()

	# 5. 英雄路徑不變：無元素、無 visual_effect → 程序菱形
	var plain := Projectile.new()
	add_child(plain)
	plain.call("launch", Vector2(0, 0), dir, 34.0, 11.0, true, null, "", 0, false)
	await get_tree().process_frame
	_check("hero fallback intact", plain.get("_anim") == null and plain.get("_sprite") != null,
		"anim=%s sprite=%s" % [str(plain.get("_anim")), str(plain.get("_sprite"))])
	plain.queue_free()

	# 6. 塔實際開火：傳入的 visual_effect 能到達 Projectile
	var enemy := DummyEnemy.new()
	enemy.world_pos = Vector2(3, 0)
	enemy.add_to_group("enemies")
	add_child(enemy)
	var tower := ArrowTower.new()
	add_child(tower)
	tower.set_world_pos(Vector2(0, 0))
	for _i in 3:
		await get_tree().physics_frame
	var tower_shots: Array[Node] = []
	for child in get_children():
		if child is Projectile:
			tower_shots.append(child)
	var found := false
	for s in tower_shots:
		if str(s.get("visual_effect")) == "tower_arrow":
			found = true
	_check("tower passes arrow effect", found, "shots=%d" % tower_shots.size())

	print("[ARROW] === 結果: PASS=%d FAIL=%d ===" % [_pass, _fail])


static func angle_diff(a: float, b: float) -> float:
	var d := fmod(a - b + PI, TAU)
	if d < 0.0:
		d += TAU
	return d - PI
