extends Node
## 飛行劍氣 sword_wave 對接驗證（headless 數據/節點檢查，不做實機操作）。
## 檢查：manifest 註冊、幀數/loop、無元素英雄彈用 4 幀劍氣貼圖、螢幕方向旋轉、
##       有元素優先 {element}_shot、無 visual_effect 回落菱形不變、英雄 _wave 實際傳參。

var _pass := 0
var _fail := 0

func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[WAVE] PASS ", name, " :: ", detail)
	else:
		_fail += 1
		print("[WAVE] FAIL ", name, " :: ", detail)


func _ready() -> void:
	await get_tree().process_frame
	var fx := get_node_or_null("/root/Fx")
	_check("Fx autoload", fx != null, str(fx))

	# 1. manifest 註冊
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vfx/manifest.json"))
	var effects: Dictionary = man.get("effects", {})
	_check("manifest 32 effects", effects.size() == 32, "count=%d" % effects.size())
	var def: Dictionary = effects.get("sword_wave", {})
	_check("manifest sword_wave", not def.is_empty(), str(def.get("path", "MISSING")))
	_check("path exists", ResourceLoader.exists(str(def.get("path", ""))), str(def.get("path", "")))
	var fs: Array = def.get("frame_size", [])
	_check("frame_size 64x32", fs.size() == 2 and int(fs[0]) == 64 and int(fs[1]) == 32, str(fs))
	_check("frame_count 4", int(def.get("frame_count", 0)) == 4, str(def.get("frame_count", 0)))
	_check("loop true", bool(def.get("loop", false)), str(def.get("loop", false)))

	# 2. Fx 取出 4 幀且 loop
	var frames: SpriteFrames = fx.call("get_effect_frames", "sword_wave") as SpriteFrames
	var cnt := frames.get_frame_count("effect") if frames != null else -1
	_check("Fx frames sword_wave", cnt == 4, "frames=%d" % cnt)
	var looping := frames.get_animation_loop("effect") if frames != null else false
	_check("Fx animation loop", looping, str(looping))

	# 3. 無元素 + visual_effect=sword_wave → 4 幀劍氣貼圖 + 螢幕方向旋轉
	var dir := Vector2(1, -1).normalized()
	var shot := Projectile.new()
	add_child(shot)
	shot.call("launch", Vector2(0, 0), dir, 42.0, 12.0, true, null, "", 0, false, "sword_wave")
	await get_tree().process_frame
	var anim := shot.get("_anim") as AnimatedSprite2D
	_check("sword shot anim 4 frames", anim != null and anim.sprite_frames.get_frame_count("effect") == 4,
		"frames=%d" % (anim.sprite_frames.get_frame_count("effect") if anim != null else -1))
	_check("sword shot no polygon fallback", shot.get("_sprite") == null, "sprite=%s" % str(shot.get("_sprite")))
	var expect := Iso.to_screen(dir).angle()
	var rot := anim.rotation if anim != null else 999.0
	_check("sword shot rotation", anim != null and absf(angle_diff(rot, expect)) < 0.05,
		"rot=%.3f expect=%.3f" % [rot, expect])
	shot.queue_free()

	# 4. 元素優先：有元素 + visual_effect 時仍用 6 幀 {element}_shot
	var elemental := Projectile.new()
	add_child(elemental)
	elemental.call("launch", Vector2(0, 0), dir, 42.0, 12.0, true, null, "火", 0, false, "sword_wave")
	await get_tree().process_frame
	var eanim := elemental.get("_anim") as AnimatedSprite2D
	_check("element shot wins over sword_wave", eanim != null and eanim.sprite_frames.get_frame_count("effect") == 6,
		"frames=%d" % (eanim.sprite_frames.get_frame_count("effect") if eanim != null else -1))
	elemental.queue_free()

	# 5. 無 visual_effect → 程序菱形回落不變
	var plain := Projectile.new()
	add_child(plain)
	plain.call("launch", Vector2(0, 0), dir, 42.0, 12.0, true, null, "", 0, false)
	await get_tree().process_frame
	_check("plain fallback intact", plain.get("_anim") == null and plain.get("_sprite") != null,
		"anim=%s sprite=%s" % [str(plain.get("_anim")), str(plain.get("_sprite"))])
	plain.queue_free()

	# 6. 英雄 _wave 實際傳參：誤導一個 Hero，攔截它建立的 Projectile
	var hero := Hero.new()
	add_child(hero)
	hero.world_pos = Vector2(0, 0)
	hero.set("_aim", Vector2(1, 0))
	hero.call("_wave")
	await get_tree().process_frame
	var hero_shots: Array[Node] = []
	for child in get_children():
		if child is Projectile:
			hero_shots.append(child)
	var found := false
	var detail := "shots=%d" % hero_shots.size()
	for s in hero_shots:
		var ha := s.get("_anim") as AnimatedSprite2D
		var hframes := ha.sprite_frames.get_frame_count("effect") if ha != null else -1
		detail += " [ve=%s elem=%s frames=%d]" % [str(s.get("visual_effect")), str(s.get("element")), hframes]
		## 英雄無元素時 element=Elements.NONE("無")；关键在于走 4 帧劍氣貼圖。
		if str(s.get("visual_effect")) == "sword_wave" and hframes == 4:
			found = true
	_check("hero _wave passes sword_wave", found, detail)

	print("[WAVE] === 結果: PASS=%d FAIL=%d ===" % [_pass, _fail])


static func angle_diff(a: float, b: float) -> float:
	var d := fmod(a - b + PI, TAU)
	if d < 0.0:
		d += TAU
	return d - PI
