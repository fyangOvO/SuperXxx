extends Node
## 动画序列接入验证：临时放 hero_walk_SE.png（8帧横排 4096x1152），
## 强制斜向触发整图路径，验证 hframes=8、pixel_size=2.304/1152=0.002、不撑爆场景。
## 只放斜向新增文件，不碰工程已追踪的正向 S/E/N/W（见 2026-12-16 误删事故）。
## 用法：godot --headless --path <proj> tools/anim_probe.tscn --quit-after 2

const HERO_WORLD_HEIGHT := 2.304

func _ready() -> void:
	print("=== 动画序列接入验证 ===")
	var path := "res://assets/sprites/hero_walk_SE.png"
	if not ResourceLoader.exists(path):
		print("  %s MISSING（临时图未放置）" % path)
		print("PROBE_DONE")
		return
	var tex: Texture2D = load(path)
	var w: int = tex.get_width(); var h: int = tex.get_height()
	var frame_px: int = 512 if h > 512 else 128
	var frames: int = maxi(int(w / frame_px), 1)
	print("  texture=%dx%d 帧宽=%d 帧数=%d (期望 4096x1152→8帧) %s" % [
		w, h, frame_px, frames, "OK" if w == 4096 and h == 1152 and frames == 8 else "FAIL"])

	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.call("_apply_facing", Vector3(1, 0, 1))  # SE 斜向 → 整图路径
	var sprite: Sprite3D = hero.get("_sprite")
	var layered: bool = hero.get("_layered")
	print("  facing=SE layered=%s (期望 false→整图)" % str(layered))
	if sprite != null and sprite.texture != null:
		var t: Texture2D = sprite.texture
		var world_h: float = t.get_height() * sprite.pixel_size
		print("  body tex=%dx%d hframes=%d pixel_size=%.5f 世界高=%.3f" % [
			t.get_width(), t.get_height(), sprite.hframes, sprite.pixel_size, world_h])
		var ok_frames: bool = sprite.hframes == 8
		var ok_world: bool = absf(world_h - HERO_WORLD_HEIGHT) < 0.01
		print("  帧数 %s / 世界高 %s" % ["OK" if ok_frames else "FAIL", "OK" if ok_world else "FAIL"])
	else:
		print("  body sprite/texture 为 null（可能走了骨架路径）")
	hero.queue_free()
	print("PROBE_DONE")
