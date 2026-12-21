extends Node
## 8 向放大图接入验证：8 张 512×1152 临时放 assets/sprites/hero_walk_{dir}.png，
## 逐向实例化 Hero 切方向，确认整图路径触发、帧宽512/1帧、pixel_size=0.002、世界高2.304。
## 用法：godot --headless --path <proj> tools/upscale_probe8.tscn --quit-after 2

const HERO_WORLD_HEIGHT := 2.304
const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const VECS := [Vector3(0,0,1), Vector3(1,0,1), Vector3(1,0,0), Vector3(1,0,-1),
               Vector3(0,0,-1), Vector3(-1,0,-1), Vector3(-1,0,0), Vector3(-1,0,1)]

func _ready() -> void:
	print("=== 8 向放大图接入验证 ===")
	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	var ok := 0
	for i in DIRS.size():
		var d: String = DIRS[i]
		var path := "res://assets/sprites/hero_walk_%s.png" % d
		if not ResourceLoader.exists(path):
			print("  %s MISSING" % d)
			continue
		hero.call("_apply_facing", VECS[i])
		var facing: String = hero.get("_facing")
		var sprite: Sprite3D = hero.get("_sprite")
		var layered: bool = hero.get("_layered")
		var t: Texture2D = sprite.texture if sprite != null else null
		var pass_one := false
		if t != null:
			var h := t.get_height(); var w := t.get_width()
			var expect_px := HERO_WORLD_HEIGHT / float(h)
			pass_one = (facing == d and not layered and h == 1152 and
				sprite.hframes == 1 and absf(sprite.pixel_size - expect_px) < 0.00001)
			print("  %-2s facing=%-2s layered=%-5s tex=%dx%d hframes=%d px=%.5f %s" % [
				d, facing, str(layered), w, h, sprite.hframes, sprite.pixel_size,
				"OK" if pass_one else "FAIL"])
		else:
			print("  %-2s texture null" % d)
		if pass_one: ok += 1
	hero.queue_free()
	print("  接入 %d/%d OK" % [ok, DIRS.size()])
	print("PROBE_DONE")
