extends Node2D
## W1 引擎內視覺截圖：把 hero 放在畫面中央，逐武器截圖，
## 驗證引擎實際渲染 = 無劍底板 + 武器層雙層合成，對位正確。
## 用法：godot --headless --path <proj> tools/w1_shot_probe.tscn --quit-after N

const VARIANTS := ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
const OUT_DIR := "C:/Users/11265/AppData/Local/Temp"

var hero: Hero
var idx := 0

func _ready() -> void:
	var cam := Camera2D.new()
	cam.position = Vector2.ZERO
	cam.zoom = Vector2(6.0, 6.0)
	add_child(cam)
	hero = Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	hero.set_world_pos(Vector2.ZERO)
	call_deferred("shoot_next")

func shoot_next() -> void:
	if idx < VARIANTS.size():
		var v: String = String(VARIANTS[idx])
		hero.set("loadout", {"weapon": {"slot": "weapon", "variant": v}})
		hero.call("_load_weapon_variant")
		hero.set("_facing", "S")
		hero.set("_action", "")
		hero.call("_refresh_parts")
		hero.set("_was_moving", false)
		hero.call("_animate", 0.0)
		hero.set("_action", "attack")
		hero.call("_play_action", "attack")
		hero.call("_advance_action")
		for _i in 4:
			await RenderingServer.frame_post_draw
		var tex := get_viewport().get_texture()
		var img := tex.get_image()
		var path := "%s/w1_%s.png" % [OUT_DIR, v]
		img.save_png(path)
		print("[SHOT] %s -> %s" % [v, path])
		idx += 1
		call_deferred("shoot_next")
	else:
		print("[SHOT] DONE %d shots" % VARIANTS.size())
		get_tree().quit(0)
