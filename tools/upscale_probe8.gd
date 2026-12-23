extends Node
## 8 向整圖表接入驗證（路線 B 2D）：8 張 hero_walk_{dir}.png 逐向實例化 Hero 切方向，
## 確認整圖路徑觸發、hframes=8、2D 縮放與腳底基線對齊、顯示高≈64px。
## 用法：godot --headless --path <proj> res://tools/upscale_probe8.tscn --quit-after 2

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const VECS := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(1, -1),
	Vector2(0, -1), Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1)]
const SHEET_HEIGHT := 576.0
const EXPECTED_SCALE := 64.0 / 456.0
const EXPECTED_OFFSET_Y := -(518.0 - SHEET_HEIGHT * 0.5) * EXPECTED_SCALE

func _ready() -> void:
	print("=== 8 向整圖表接入驗證（2D）===")
	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.set_physics_process(false)
	var ok := 0
	for i in DIRS.size():
		var d: String = DIRS[i]
		var path := "res://assets/sprites/hero_walk_%s.png" % d
		if not ResourceLoader.exists(path):
			print("  %s MISSING" % d)
			continue
		hero.call("_apply_facing", VECS[i])
		var facing: String = hero.get("_facing")
		var sprite: Sprite2D = hero.get("_sprite") as Sprite2D
		var layered: bool = hero.get("_layered")
		var t: Texture2D = sprite.texture if sprite != null else null
		var pass_one := false
		if t != null:
			var h := t.get_height()
			var w := t.get_width()
			var content: float = HeroRig.HIRES_CONTENT_PX if h > HeroRig.HIRES_MIN_HEIGHT else HeroRig.LO_RES_CONTENT_PX
			var baseline: float = HeroRig.HIRES_BASELINE_Y if h > HeroRig.HIRES_MIN_HEIGHT else HeroRig.LO_RES_BASELINE_Y
			var expect_scale: float = HeroRig.TARGET_HEIGHT / content
			var expect_offset: float = -(baseline - h * 0.5) * expect_scale
			pass_one = (facing == d and not layered and h == 576 and w == 4096 and
				sprite.hframes == 8 and absf(sprite.scale.x - expect_scale) < 0.0001 and
				absf(sprite.offset.y - expect_offset) < 0.05)
			print("  %-2s facing=%-2s layered=%-5s tex=%dx%d hframes=%d scale=%.5f offset.y=%.2f %s" % [
				d, facing, str(layered), w, h, sprite.hframes, sprite.scale.x, sprite.offset.y,
				"OK" if pass_one else "FAIL"])
		else:
			print("  %-2s texture null" % d)
		if pass_one:
			ok += 1
	hero.queue_free()
	print("  接入 %d/%d OK" % [ok, DIRS.size()])
	print("PROBE_DONE")
	get_tree().quit(0 if ok == DIRS.size() else 1)
