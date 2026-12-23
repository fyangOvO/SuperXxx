extends Node
## 兵營素材接入驗證（headless 數值/節點檢查）：manifest 註冊、貼圖/錨點、4 幀旗幟、受損換圖、解鎖播放、API 不退化。

var _pass := 0
var _fail := 0


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[BAR] PASS ", name, " :: ", detail)
	else:
		_fail += 1
		print("[BAR] FAIL ", name, " :: ", detail)


func _ready() -> void:
	await get_tree().process_frame

	# 1. manifest 註冊 31 effects + 2 barracks key
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vfx/manifest.json"))
	var effects: Dictionary = man.get("effects", {})
	_check("manifest effects=31", effects.size() == 31, "count=%d" % effects.size())
	for key in ["barracks_banner", "barracks_unlock"]:
		var def: Dictionary = effects.get(key, {})
		var path := str(def.get("path", ""))
		_check("effect " + key, not def.is_empty() and ResourceLoader.exists(path),
			"frames=%s path=%s" % [str(def.get("frame_count", 0)), path])

	# 2. Fx 註冊後可取幀
	var fx := get_node_or_null("/root/Fx")
	_check("Fx autoload", fx != null, str(fx))
	var bframes: SpriteFrames = fx.call("get_effect_frames", "barracks_banner") as SpriteFrames
	var uframes: SpriteFrames = fx.call("get_effect_frames", "barracks_unlock") as SpriteFrames
	_check("banner frames=4", bframes != null and bframes.get_frame_count("effect") == 4,
		"frames=%d" % (bframes.get_frame_count("effect") if bframes else -1))
	_check("unlock frames=4", uframes != null and uframes.get_frame_count("effect") == 4,
		"frames=%d" % (uframes.get_frame_count("effect") if uframes else -1))
	_check("unlock loop", uframes != null and uframes.get_animation_loop("effect"), str(uframes != null and uframes.get_animation_loop("effect")))

	# 3. 兵營本體貼圖 + 錨點
	var bar := Barracks.new()
	add_child(bar)
	bar.set_world_pos(Vector2(3, 3))
	await get_tree().process_frame
	var sprite := bar.get("_sprite") as Sprite2D
	var banner := bar.get("_banner") as AnimatedSprite2D
	_check("body texture", sprite != null and sprite.texture != null,
		"path=%s" % (sprite.texture.resource_path if sprite != null and sprite.texture else "null"))
	_check("body anchor offset", sprite != null and sprite.offset == Vector2(-64, -144),
		str(sprite.offset if sprite else "null"))
	_check("body foot aligns world", sprite != null and
		(sprite.offset + Vector2(64, 144)).is_zero_approx(), "offset+(64,144)=(0,0)")

	# 4. 旗幟 4 幀 + 錨點 offset
	_check("banner anim=4 frames", banner != null and banner.sprite_frames.get_frame_count("banner") == 4,
		"frames=%d anim=%s" % [banner.sprite_frames.get_frame_count("banner") if banner else -1,
			str(banner.animation) if banner else "null"])
	_check("banner animated", banner != null and banner.is_playing(), str(banner != null and banner.is_playing()))
	# -(64,144) + (47,57) - (8,88) = (-25,-175)
	_check("banner anchor offset", banner != null and banner.offset == Vector2(-25, -175),
		str(banner.offset if banner else "null"))

	# 5. 受損換圖 + reset 復原
	var tex_body = sprite.texture if sprite else null
	bar.call("set_damaged", true)
	var tex_dmg = sprite.texture if sprite else null
	_check("set_damaged swaps texture", tex_dmg != null and tex_dmg != tex_body,
		"dmg=%s" % (tex_dmg.resource_path if tex_dmg else "null"))
	bar.call("set_damaged", false)
	_check("set_damaged(false) restores", sprite.texture == tex_body, str(sprite.texture == tex_body))

	# 6. API 不退化：configure + 補兵 + reset
	bar.call("configure", 2, 5.0, true, false, true, false)
	await get_tree().process_frame
	var alive: int = int(bar.call("alive_count"))
	_check("configure + spawn troops", alive >= 1, "alive=%d" % alive)
	bar.call("set_damaged", true)
	bar.call("reset")
	_check("reset restores body", sprite.texture == tex_body, str(sprite.texture == tex_body))

	# 7. 解鎖光環可播放（不依賴 current_scene 時只查 frames，play 在當前場景動物）
	var played = fx.call("play_sprite_effect", "barracks_unlock", Vector2(1, 1), 1.0)
	if played == null:
		await get_tree().process_frame
		played = fx.call("play_sprite_effect", "barracks_unlock", Vector2(1, 1), 1.0)
	_check("unlock effect plays", played != null, str(played))

	print("[BAR] === 結果: PASS=%d FAIL=%d ===" % [_pass, _fail])
