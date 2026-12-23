extends Node
## P1 元素 VFX 接入验证：manifest 注册、14 key 播放、弹道动画旋转、holy 地面锚点。
## headless 数值验证（无渲染目标，只检查节点/数据）。

var _pass := 0
var _fail := 0

const ELS := ["wind", "fire", "ice", "lightning", "poison", "holy", "dark"]
const ZH := {"wind": "風", "fire": "火", "ice": "冰", "lightning": "雷",
             "poison": "毒", "holy": "光", "dark": "暗"}


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[P1] PASS ", name, " :: ", detail)
	else:
		_fail += 1
		print("[P1] FAIL ", name, " :: ", detail)


func _ready() -> void:
	await get_tree().process_frame
	var fx := get_node_or_null("/root/Fx")
	_check("Fx autoload", fx != null, str(fx))

	# 1. manifest 注册数量与 14 个 P1 key
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vfx/manifest.json"))
	var effects: Dictionary = man.get("effects", {})
	_check("manifest >=28 effects (7元素×2 + 新增不退化)", effects.size() >= 28, "count=%d" % effects.size())
	for el in ELS:
		for suffix in ["_shot", "_impact"]:
			var key: String = str(el) + str(suffix)
			_check("manifest " + key, effects.has(key), str(effects.get(key, {}).get("path", "MISSING")))

	# 2. Fx 已注册 14 个 P1 key（get_effect_frames 非空）
	for el in ELS:
		for suffix in ["_shot", "_impact"]:
			var key: String = str(el) + str(suffix)
			var frames: SpriteFrames = fx.call("get_effect_frames", key) as SpriteFrames
			var cnt := frames.get_frame_count("effect") if frames != null else -1
			_check("frames " + key, cnt == 6, "frames=%d" % cnt)

	# 3. 14 个 key 都能播放（返回节点）
	for el in ELS:
		for suffix in ["_shot", "_impact"]:
			var key: String = str(el) + str(suffix)
			var sp = fx.call("play_sprite_effect", key, Vector2(2, 2), 1.0)
			_check("play " + key, sp != null, str(sp))

	# 4. 弹道接入：每种元素 launch 一枚，检查 AnimatedSprite2D 建立 + 屏幕方向旋转
	for el in ELS:
		var proj := Projectile.new()
		add_child(proj)
		var zh: String = ZH[el]
		var dir := Vector2(1, -1).normalized()   # world 方向 → 螢幕右
		proj.call("launch", Vector2(0, 0), dir, 42.0, 10.0, true, null, zh)
		await get_tree().process_frame
		var anim := proj.get("_anim") as AnimatedSprite2D
		var ok_anim := anim != null and anim.sprite_frames.get_frame_count("effect") == 6
		# 螢幕方向角 = Iso.to_screen(dir).angle()；dir=(1,-1) → (32,0)*... → (64,0) → 0 rad
		var expect := Iso.to_screen(dir).angle()
		var rot := anim.rotation if anim != null else 999.0
		var rot_ok := anim != null and absf(angle_diff(rot, expect)) < 0.05
		_check("shot anim " + el, ok_anim, "frames=%d" % (anim.sprite_frames.get_frame_count("effect") if anim else -1))
		_check("shot rotate " + el, rot_ok, "rot=%.3f expect=%.3f" % [rot, expect])
		proj.queue_free()

	# 5. holy 地面锚点补偿：模拟命中播放，节点 global_position 应比中心对齐上移
	var world := Vector2(1, 1)
	var center_sp = fx.call("play_sprite_effect", "holy_impact", world, 1.0, Color.WHITE, 0.0, Vector2(0.5, 0.5))
	var ground_sp = fx.call("play_sprite_effect", "holy_impact", world, 1.0, Color.WHITE, 0.0, Vector2(0.5, 0.86))
	await get_tree().process_frame
	if center_sp != null and ground_sp != null:
		var dy: float = (center_sp as Node2D).global_position.y - (ground_sp as Node2D).global_position.y
		_check("holy ground anchor shift", absf(dy - 0.36 * 96.0) < 1.0, "dy=%.1f expect=34.6" % dy)
	else:
		_check("holy ground anchor shift", false, "spawn failed")

	print("[P1] === 結果: PASS=%d FAIL=%d ===" % [_pass, _fail])


static func angle_diff(a: float, b: float) -> float:
	var d := fmod(a - b + PI, TAU)
	if d < 0.0:
		d += TAU
	return d - PI
