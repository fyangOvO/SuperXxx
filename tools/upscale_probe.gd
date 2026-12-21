extends Node
## 放大管线接入验证：把管线A输出的 512x1152 idle 临时放成 hero_idle_SE.png，
## 验证 hero.gd 帧宽识别=512、帧数=1、pixel_size=0.002、整图路径触发。
## 用法：godot --headless --path <proj> tools/upscale_probe.tscn --quit-after 2

const HERO_WORLD_HEIGHT := 2.304

func _ready() -> void:
	print("=== 放大管线接入验证 ===")
	var path := "res://assets/sprites/hero_idle_SE.png"
	if not ResourceLoader.exists(path):
		print("  %s MISSING（临时图未放置）" % path)
		print("PROBE_DONE")
		return
	var tex: Texture2D = load(path)
	var h: int = tex.get_height(); var w: int = tex.get_width()
	var hires: bool = h > 512
	var frame_px: int = 512 if hires else 128
	var frames: int = maxi(int(w / frame_px), 1)
	var expect_px: float = HERO_WORLD_HEIGHT / float(h)
	print("  texture = %dx%d  hires=%s" % [w, h, str(hires)])
	print("  帧宽 %d → %d 帧 (期望 512→1) %s" % [frame_px, frames, "OK" if frame_px == 512 and frames == 1 else "FAIL"])
	print("  pixel_size 期望 %.5f (2.304/%d)" % [expect_px, h])

	# 实例化 Hero，强制斜向 SE，确认整图路径加载这张图
	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.call("_apply_facing", Vector3(1, 0, 1))
	var sprite: Sprite3D = hero.get("_sprite")
	var layered: bool = hero.get("_layered")
	print("  facing=SE layered=%s (期望 false→整图)" % str(layered))
	if sprite != null and sprite.texture != null:
		var t: Texture2D = sprite.texture
		print("  body tex=%dx%d hframes=%d pixel_size=%.5f" % [
			t.get_width(), t.get_height(), sprite.hframes, sprite.pixel_size])
		var ok_px: bool = absf(sprite.pixel_size - HERO_WORLD_HEIGHT / float(t.get_height())) < 0.00001
		var world_h: float = t.get_height() * sprite.pixel_size
		print("  pixel_size 标定 %s；角色世界高=%.3f (期望 2.304)" % [
			"OK" if ok_px else "FAIL", world_h])
	else:
		print("  body sprite/texture 为 null")
	hero.queue_free()
	print("PROBE_DONE")
