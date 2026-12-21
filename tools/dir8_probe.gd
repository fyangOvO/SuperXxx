extends Node
## 8 向方向邏輯 + 幀寬識別 + 像素標定驗證（headless 離屏）
## 用法：godot --headless --path <proj> tools/dir8_probe.tscn --quit-after 2

const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const FRAME_PX := 128
const FRAME_PX_HIRES := 512
const HIRES_MIN_HEIGHT := 512
const HERO_WORLD_HEIGHT := 2.304

func _ready() -> void:
	print("=== 1. 8 向映射（atan2(x,z) → facing）===")
	var cases := [
		Vector3(0, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, 0), Vector3(1, 0, -1),
		Vector3(0, 0, -1), Vector3(-1, 0, -1), Vector3(-1, 0, 0), Vector3(-1, 0, 1),
	]
	var expect: Array[String] = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
	var passed := 0
	for i in cases.size():
		var dir: Vector3 = cases[i]
		var angle := atan2(dir.x, dir.z)
		var index := int(round((angle / TAU) * 8.0)) % 8
		if index < 0:
			index += 8
		var got: String = FACINGS_8[index]
		var ok: bool = got == expect[i]
		if ok:
			passed += 1
		print("  dir(%s,%s) → %-2s expect %-2s %s" % [dir.x, dir.z, got, expect[i], "OK" if ok else "FAIL"])
	print("  映射 %d/%d" % [passed, cases.size()])

	print("=== 2. 帧宽识别 ===")
	_test_frame("res://assets/sprites/hero_walk_S.png", 8)
	_test_frame("res://assets/sprites/hero_idle_S.png", 4)
	# 新规格 2048×1152 若已在 assets 则验证
	if ResourceLoader.exists("res://assets/sprites/hero_walk_SE.png"):
		_test_frame("res://assets/sprites/hero_walk_SE.png", 4)
	else:
		print("  hero_walk_SE.png 未就位（美术仍在创作），跳过新图帧数实测")

	print("=== 3. hero.gd 脚本解析 ===")
	var s = load("res://scripts/hero.gd")
	print("  hero.gd load: %s" % ("OK" if s != null else "FAIL"))
	if s != null:
		print("  FACINGS_8 = %s" % str(s.get_script_constant_map().get("FACINGS_8", "MISSING")))

	print("=== 4. 像素标定 ===")
	print("  旧图 128 高 → pixel_size %.5f (期望 0.01800)" % (HERO_WORLD_HEIGHT / 128.0))
	print("  新图 1152 高 → pixel_size %.5f (期望 %.5f)" % [HERO_WORLD_HEIGHT / 1152.0, HERO_WORLD_HEIGHT / 1152.0])

	print("=== 5. 整图路径实触发（实例化 Hero 切斜向 SE）===")
	_verify_hero_se()
	print("PROBE_DONE")

func _verify_hero_se() -> void:
	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	# 触发斜向 SE：(1,0,1)
	hero.call("_apply_facing", Vector3(1, 0, 1))
	var facing: String = hero.get("_facing")
	var layered: bool = hero.get("_layered")
	var sprite: Sprite3D = hero.get("_sprite")
	print("  facing=%s layered=%s (斜向期望 layered=false → 整图路径)" % [facing, str(layered)])
	if sprite != null and sprite.texture != null:
		print("  body tex=%dx%d hframes=%d pixel_size=%.5f" % [
			sprite.texture.get_width(), sprite.texture.get_height(), sprite.hframes, sprite.pixel_size])
		var tex_h := sprite.texture.get_height()
		var expect_px := HERO_WORLD_HEIGHT / float(tex_h)
		print("  pixel_size 标定 %s (期望 %.5f)" % [
			"OK" if absf(sprite.pixel_size - expect_px) < 0.00001 else "FAIL", expect_px])
	else:
		print("  body sprite/texture 为 null（SE 图未就位或整图路径未触发）")
	hero.queue_free()

func _test_frame(path: String, expect: int) -> void:
	if not ResourceLoader.exists(path):
		print("  %s MISSING" % path)
		return
	var tex: Texture2D = load(path)
	var frame_px := FRAME_PX_HIRES if tex.get_height() > HIRES_MIN_HEIGHT else FRAME_PX
	var frames := maxi(int(tex.get_width() / frame_px), 1)
	print("  %s %dx%d → 帧宽 %d → %d 帧 (期望 %d) %s" % [
		path.get_file(), tex.get_width(), tex.get_height(), frame_px, frames, expect,
		"OK" if frames == expect else "FAIL"])
