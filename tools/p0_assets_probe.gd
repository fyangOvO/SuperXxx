extends Node
## P0 素材接入验证：清单注册、水晶/塔贴图节点、特效播放。headless 数值验证。

var _pass := 0
var _fail := 0


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_pass += 1
		print("[P0] PASS ", name, " :: ", detail)
	else:
		_fail += 1
		print("[P0] FAIL ", name, " :: ", detail)


func _ready() -> void:
	# 1. VFX 清单注册数量与关键 key
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vfx/manifest.json"))
	var effects: Dictionary = man.get("effects", {})
	_check("manifest has P0 effects (>=14)", effects.size() >= 14, "count=%d" % effects.size())
	for key in ["slash", "hit", "explosion", "shatter", "gem_burst",
			"mob_claw", "mob_charge", "mob_web", "mob_spit", "mob_root", "mob_stomp",
			"critical_hit", "big_explosion", "muzzle_flash"]:
		_check("effect " + key, effects.has(key), str(effects.get(key, {}).get("path", "MISSING")))

	# 2. Fx 注册后应能播放
	await get_tree().process_frame
	var fx := get_node_or_null("/root/Fx")

	# 3. 水晶贴图节点
	var crystal := Crystal.new()
	add_child(crystal)
	crystal.set_world_pos(Vector2.ZERO)
	await get_tree().process_frame
	var anim := crystal.get("_crystal") as AnimatedSprite2D
	var base := crystal.get("_base") as Sprite2D
	var ring := crystal.get("_ring") as Sprite2D
	_check("crystal anim frames=4", anim != null and anim.sprite_frames.get_frame_count("effect") == 4,
		"frames=%d" % (anim.sprite_frames.get_frame_count("effect") if anim else -1))
	_check("crystal base texture", base != null and base.texture != null, "ok")
	_check("crystal ring texture", ring != null and ring.texture != null, "ok")
	crystal.take_damage(99999)
	_check("crystal broken frames=8", anim != null and anim.sprite_frames.get_frame_count("effect") == 8,
		"frames=%d" % (anim.sprite_frames.get_frame_count("effect") if anim else -1))
	_check("crystal ring visible when broken", ring != null and ring.visible, str(ring.visible if ring else false))

	# 4. 箭塔贴图节点 + 4 向层
	var tower := ArrowTower.new()
	add_child(tower)
	tower.set_world_pos(Vector2(3, 0))
	await get_tree().process_frame
	var tsprite := tower.get("_sprite") as Sprite2D
	var top := tower.get("_top") as AnimatedSprite2D
	_check("tower body texture", tsprite != null and tsprite.texture != null, "ok")
	_check("tower top 4 dir", top != null and top.sprite_frames.get_frame_count("dir") == 4,
		"frames=%d" % (top.sprite_frames.get_frame_count("dir") if top else -1))
	tower.take_damage(99999)
	_check("tower disabled hides top", top != null and not top.visible, "ok")

	# 5. 特效播放（注册后应返回节点）
	var sp = fx.call("play_sprite_effect", "slash", Vector2(1, 1), 1.0)
	_check("slash effect plays", sp != null, str(sp))
	var mp = fx.call("play_sprite_effect", "mob_claw", Vector2(1, 1), 1.0)
	_check("mob_claw effect plays", mp != null, str(mp))

	print("[P0] === 結果: PASS=%d FAIL=%d ===" % [_pass, _fail])
