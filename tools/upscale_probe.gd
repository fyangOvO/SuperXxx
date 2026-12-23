extends Node
## 放大管線／整圖接入驗證（路線 B 2D）：以 hero_idle_SE.png 觸發斜向整圖路徑，
## 驗證幀寬識別、hframes、HeroRig._apply_flat_body 的 2D 縮放與腳底基線對齊。
## 用法：godot --headless --path <proj> res://tools/upscale_probe.tscn --quit-after 2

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
	print("=== 放大管線／整圖接入驗證（2D）===")
	var path := "res://assets/sprites/hero_idle_SE.png"
	if not ResourceLoader.exists(path):
		print("  %s MISSING" % path)
		print("PROBE_DONE")
		get_tree().quit(1)
		return
	var tex: Texture2D = load(path)
	var h: int = tex.get_height()
	var w: int = tex.get_width()
	var hires: bool = h > HeroRig.HIRES_MIN_HEIGHT
	var frame_px: int = 512 if hires else 128  ## 與 hero.gd FRAME_PX_HIRES / FRAME_PX 一致
	var frames: int = maxi(int(w / frame_px), 1)
	var content: float = HeroRig.HIRES_CONTENT_PX if hires else HeroRig.LO_RES_CONTENT_PX
	var baseline: float = HeroRig.HIRES_BASELINE_Y if hires else HeroRig.LO_RES_BASELINE_Y
	var expect_scale: float = HeroRig.TARGET_HEIGHT / content
	var expect_offset: float = -(baseline - h * 0.5) * expect_scale
	print("  texture = %dx%d  hires=%s" % [w, h, str(hires)])
	print("  幀寬 %d → %d 幀 (期望 512→8) %s" % [frame_px, frames, "OK" if frame_px == 512 and frames == 8 else "FAIL"])
	check(frame_px == 512 and frames == 8, "幀寬 512 / 8 幀")
	print("  2D scale 期望 %.5f；offset.y 期望 %.2f；角色顯示高=%.1fpx" % [
		expect_scale, expect_offset, content * expect_scale])

	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.set_physics_process(false)
	hero.call("_apply_facing", Vector2(1, 1))
	var sprite: Sprite2D = hero.get("_sprite") as Sprite2D
	var layered: bool = hero.get("_layered")
	check(not layered, "layered=false → 整圖路徑")
	check(sprite != null and sprite.texture != null, "Sprite2D texture loaded")
	print("  facing=SE layered=%s" % str(layered))
	if sprite != null and sprite.texture != null:
		var t: Texture2D = sprite.texture
		var t_hires: bool = t.get_height() > HeroRig.HIRES_MIN_HEIGHT
		var t_content: float = HeroRig.HIRES_CONTENT_PX if t_hires else HeroRig.LO_RES_CONTENT_PX
		var t_baseline: float = HeroRig.HIRES_BASELINE_Y if t_hires else HeroRig.LO_RES_BASELINE_Y
		var t_scale: float = HeroRig.TARGET_HEIGHT / t_content
		var t_offset: float = -(t_baseline - t.get_height() * 0.5) * t_scale
		print("  body tex=%dx%d hframes=%d scale=%.5f offset=(%.1f,%.1f)" % [
			t.get_width(), t.get_height(), sprite.hframes, sprite.scale.x, sprite.offset.x, sprite.offset.y])
		check(sprite.hframes == 8, "hframes=8")
		check(absf(sprite.scale.x - t_scale) < 0.0001 and absf(sprite.scale.y - t_scale) < 0.0001,
			"2D scale 標定 %s" % str(t_scale))
		check(absf(sprite.offset.y - t_offset) < 0.05, "2D offset 標定 %s" % str(t_offset))
		check(absf(t_content * sprite.scale.y - HeroRig.TARGET_HEIGHT) < 0.1, "角色顯示高≈64px")
	hero.queue_free()
	print("  PASS=%d FAIL=%d" % [_pass, _fail])
	print("PROBE_DONE")
	get_tree().quit(1 if _fail > 0 else 0)
