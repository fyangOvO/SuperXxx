extends Node2D
class_name SceneAmbient
## 場景氛圍鋪層：按 ThemeCombat 當前主題，把天候（全屏）與落地氛圍
## （地標/傳送門/符文圈/地面）鋪進場景。素材缺失時自動跳過，不影響戰鬥。
## 只做視覺，不含任何數值或碰撞。

const SLOT_POS := {
	"rune": Vector2(0, 0),        # 水晶基座
	"portal": Vector2(0, 6),      # 出生口
	"landmark": Vector2(-12, -7), # 場地邊緣地標
	"ground": Vector2(4, 3),      # 地面氛圍
}

var _sky_root: CanvasLayer
var _prop_root: Node2D
var _theme_id := ""


func _init() -> void:
	_sky_root = CanvasLayer.new()
	_sky_root.name = "SkyAmbient"
	_sky_root.layer = -10
	add_child(_sky_root)
	_prop_root = Node2D.new()
	_prop_root.name = "PropAmbient"
	_prop_root.z_index = -6
	add_child(_prop_root)


func build(theme_id: String) -> int:
	## 由 main 在開局/切換主題時呼叫。回實際鋪設的層數。
	_theme_id = theme_id
	_clear()
	var placed := 0
	for slot in ThemeCombat.ambient_slots():
		var fx_id := ThemeCombat.ambient_id(theme_id, slot)
		if fx_id.is_empty() or not Fx.has_effect(fx_id):
			continue
		var spec := ThemeCombat.ambient_spec(slot)
		var sprite := _make_sprite(fx_id)
		if sprite == null:
			continue
		if str(spec.get("kind", "")) == "fullscreen":
			_place_sky(sprite, spec)
		else:
			_place_prop(sprite, slot, fx_id)
		placed += 1
	return placed


func refresh_current() -> int:
	return build(ThemeCombat.current_theme_id)


func _clear() -> void:
	for child in _sky_root.get_children():
		child.queue_free()
	for child in _prop_root.get_children():
		child.queue_free()


func _make_sprite(fx_id: String) -> AnimatedSprite2D:
	var frames := Fx.get_effect_frames(fx_id)
	if frames == null:
		return null
	var sprite := AnimatedSprite2D.new()
	sprite.name = fx_id
	sprite.sprite_frames = frames
	sprite.animation = "effect"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.play()
	return sprite


func _place_sky(sprite: AnimatedSprite2D, spec: Dictionary) -> void:
	## 天候鋪滿視口，低透明度 + add 混合，避免蓋住戰鬥單位。
	_sky_root.add_child(sprite)
	var vp := Vector2(get_viewport_rect().size)
	var frame: Vector2 = Fx.get_effect_frame_size(sprite.name)
	if frame.x <= 0 or frame.y <= 0:
		frame = Vector2(320, 180)
	sprite.centered = true
	sprite.position = vp * 0.5
	sprite.scale = Vector2(vp.x / frame.x, vp.y / frame.y)
	sprite.modulate.a = 0.42
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sprite.material = mat


func _place_prop(sprite: AnimatedSprite2D, slot: String, fx_id: String) -> void:
	_prop_root.add_child(sprite)
	var world: Vector2 = SLOT_POS.get(slot, Vector2.ZERO)
	var anchor := Fx.get_effect_anchor(fx_id)
	var frame: Vector2 = Fx.get_effect_frame_size(sprite.name)
	sprite.centered = false
	sprite.position = Iso.view_pos(world) - (anchor * frame * sprite.scale)
