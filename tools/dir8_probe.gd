extends Node
## 8 向方向邏輯 + 幀寬識別 + 2D 標定驗證（headless 離屏）
## 用法：godot --headless --path <proj> res://tools/dir8_probe.tscn --quit-after 2

const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const FRAME_PX := 128
const FRAME_PX_HIRES := 512
const HIRES_MIN_HEIGHT := 512
const SHEET_HEIGHT := 576.0
const EXPECTED_SCALE := 64.0 / 456.0
const EXPECTED_OFFSET_Y := -(518.0 - SHEET_HEIGHT * 0.5) * EXPECTED_SCALE

var _pass := 0
var _fail := 0


func check(ok: bool, label: String) -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		print("[FAIL] ", label)


func _ready() -> void:
	print("=== 1. 8 向映射（Iso.facing / atan2(x,y) → facing）===")
	var cases := [
		Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(1, -1),
		Vector2(0, -1), Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1),
	]
	var expect: Array[String] = ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
	for i in cases.size():
		var dir: Vector2 = cases[i]
		var angle := atan2(dir.x, dir.y)
		var index := int(round((angle / TAU) * 8.0)) % 8
		if index < 0:
			index += 8
		var got: String = FACINGS_8[index]
		var ok: bool = got == expect[i] and Iso.facing(dir) == expect[i]
		check(ok, "dir(%s,%s) → %-2s expect %-2s" % [dir.x, dir.y, got, expect[i]])
		print("  dir(%s,%s) → %-2s expect %-2s %s" % [dir.x, dir.y, got, expect[i], "OK" if ok else "FAIL"])

	print("=== 2. 幀寬與幀數識別 ===")
	_test_frame("res://assets/sprites/hero_walk_S.png", 8)
	_test_frame("res://assets/sprites/hero_idle_S.png", 8)
	_test_frame("res://assets/sprites/hero_walk_SE.png", 8)

	print("=== 3. hero.gd 腳本解析 ===")
	var s = load("res://scripts/hero.gd")
	check(s != null, "hero.gd load")
	if s != null:
		var map: Dictionary = s.get_script_constant_map()
		check(str(map.get("FACINGS_8", "")) == str(FACINGS_8), "hero.gd FACINGS_8 與 Iso 一致")
		print("  FACINGS_8 = %s" % str(map.get("FACINGS_8", "MISSING")))

	print("=== 4. 2D 標定（4096×576 表）===")
	print("  縮放 = 64/456 = %.5f；offset.y = -(518 - 288) × scale = %.2f" % [EXPECTED_SCALE, EXPECTED_OFFSET_Y])

	print("=== 5. 整圖路徑實觸發（實例化 Hero 切斜向 SE）===")
	_verify_hero_se()
	print("  PASS=%d FAIL=%d" % [_pass, _fail])
	print("PROBE_DONE")
	get_tree().quit(1 if _fail > 0 else 0)

func _verify_hero_se() -> void:
	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.set_physics_process(false)
	hero.call("_apply_facing", Vector2(1, 1))
	var facing: String = hero.get("_facing")
	var layered: bool = hero.get("_layered")
	var sprite: Sprite2D = hero.get("_sprite") as Sprite2D
	check(facing == "SE", "facing=SE")
	check(not layered, "layered=false → 整圖路徑")
	check(sprite != null and sprite.texture != null, "Sprite2D texture loaded")
	print("  facing=%s layered=%s" % [facing, str(layered)])
	if sprite != null and sprite.texture != null:
		var t: Texture2D = sprite.texture
		var content: float = 456.0 if t.get_height() > 512 else 122.0
		var baseline: float = 518.0 if t.get_height() > 512 else 122.0
		var expect_scale: float = 64.0 / content
		var expect_offset: float = -(baseline - t.get_height() * 0.5) * expect_scale
		print("  body tex=%dx%d hframes=%d scale=%.5f offset=(%.1f,%.1f)" % [
			t.get_width(), t.get_height(), sprite.hframes, sprite.scale.x, sprite.offset.x, sprite.offset.y])
		check(sprite.hframes == 8, "hframes=8")
		check(absf(sprite.scale.x - expect_scale) < 0.0001, "2D scale 標定 OK")
		check(absf(sprite.offset.y - expect_offset) < 0.05, "2D offset 標定 OK")
	hero.queue_free()

func _test_frame(path: String, expect: int) -> void:
	if not ResourceLoader.exists(path):
		check(false, "%s MISSING" % path)
		return
	var tex: Texture2D = load(path)
	var frame_px := FRAME_PX_HIRES if tex.get_height() > HIRES_MIN_HEIGHT else FRAME_PX
	var frames := maxi(int(tex.get_width() / frame_px), 1)
	check(frames == expect, "%s %dx%d → 幀寬 %d → %d 幀 (期望 %d)" % [
		path.get_file(), tex.get_width(), tex.get_height(), frame_px, frames, expect])
	print("  %s %dx%d → 幀寬 %d → %d 幀 (期望 %d) %s" % [
		path.get_file(), tex.get_width(), tex.get_height(), frame_px, frames, expect,
		"OK" if frames == expect else "FAIL"])
