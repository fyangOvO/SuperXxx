extends Node
## 動畫序列接入驗證（路線 B 2D）：以 hero_walk_SE.png（8 幀橫排）觸發斜向整圖路徑，
## 驗證 hframes=8、HeroRig._apply_flat_body 的 2D 縮放／腳底基線對齊、_layered=false。
## 用法：godot --headless --path <proj> res://tools/anim_probe.tscn --quit-after 2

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
	print("=== 動畫序列接入驗證（2D）===")
	var path := "res://assets/sprites/hero_walk_SE.png"
	if not ResourceLoader.exists(path):
		print("  %s MISSING" % path)
		print("PROBE_DONE")
		get_tree().quit(1)
		return
	var tex: Texture2D = load(path)
	var w: int = tex.get_width()
	var h: int = tex.get_height()
	var frame_px: int = 512 if h > 512 else 128
	var frames: int = maxi(int(w / frame_px), 1)
	print("  texture=%dx%d 幀寬=%d 幀數=%d (期望 4096x576→8幀)" % [w, h, frame_px, frames])
	check(w == 4096 and h == 576 and frames == 8, "hero_walk_SE.png 4096x576 / 8 frames")

	var hero = load("res://scripts/hero.gd").new()
	add_child(hero)
	hero.set_physics_process(false)
	hero.call("_apply_facing", Vector2(1, 1))  # SE 斜向 → 整圖路徑
	check(hero.get("_facing") == "SE", "facing=SE")
	var layered: bool = hero.get("_layered")
	check(not layered, "layered=false → 整圖路徑")
	var sprite: Sprite2D = hero.get("_sprite") as Sprite2D
	check(sprite != null, "sprite is Sprite2D")
	if sprite != null and sprite.texture != null:
		var t: Texture2D = sprite.texture
		var content: float = 456.0 if t.get_height() > 512 else 122.0
		var display_h: float = t.get_height() * sprite.scale.y
		var world_display: float = content * sprite.scale.y
		print("  body tex=%dx%d hframes=%d scale=%.5f offset=(%.1f,%.1f) 畫布高=%.1f 角色顯示高=%.1f" % [
			t.get_width(), t.get_height(), sprite.hframes, sprite.scale.x,
			sprite.offset.x, sprite.offset.y, display_h, world_display])
		check(sprite.hframes == 8, "hframes=8")
		check(absf(sprite.scale.x - EXPECTED_SCALE) < 0.0001 and absf(sprite.scale.y - EXPECTED_SCALE) < 0.0001,
			"2D scale=%.5f" % EXPECTED_SCALE)
		check(absf(sprite.offset.y - EXPECTED_OFFSET_Y) < 0.05, "2D offset.y=%.2f" % EXPECTED_OFFSET_Y)
		check(absf(world_display - 64.0) < 0.1, "角色顯示高≈64px")
	else:
		check(false, "body sprite/texture 為 null")
	hero.queue_free()
	print("  PASS=%d FAIL=%d" % [_pass, _fail])
	print("PROBE_DONE")
	get_tree().quit(1 if _fail > 0 else 0)
