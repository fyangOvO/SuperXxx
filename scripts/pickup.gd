class_name Pickup
extends Node2D
## 地上掉落的裝備：菱形寶石 + 品級顏色名稱，英雄靠近自動撿起。
## 路線 B：world_pos 邏輯座標，滑鼠提示用 iso 轉螢幕比距離。

const PICK_RANGE := 1.8

var item := {}
var world_pos := Vector2.ZERO
var _hero: Node2D
var _showing := false
var _gem: Polygon2D


func setup(data: Dictionary) -> void:
	item = data
	var color: Color = item["color"]
	global_position = Iso.to_screen(world_pos)

	_gem = Polygon2D.new()
	_gem.polygon = PackedVector2Array([
		Vector2(0, -10), Vector2(8, -3), Vector2(0, 10), Vector2(-8, -3),
	])
	_gem.color = color
	_gem.z_index = 15
	add_child(_gem)

	var label := Label.new()
	label.text = String(item["name"])
	label.modulate = color
	label.position = Vector2(-40, -28)
	label.add_theme_font_size_override("font_size", 15)
	label.z_index = 16
	add_child(label)


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.to_screen(p)


func _process(delta: float) -> void:
	## 輕微浮動闪爍
	if _gem != null:
		_gem.position.y = sin(Time.get_ticks_msec() * 0.004) * 2.0
	if _hero == null:
		_hero = get_tree().get_first_node_in_group("hero") as Node2D
		return
	if _hero.world_pos.distance_to(world_pos) < PICK_RANGE:
		if _hero.has_method("pick_up"):
			_hero.pick_up(item)
		Sfx.play("hit", -4.0)
		if Fx.play_sprite_effect("gem_burst", world_pos, 1.0, item["color"]) == null:
			Fx.impact(world_pos, item["color"], 0.8)
		queue_free()
		return
	_update_tip()


func _update_tip() -> void:
	var panel := get_tree().get_first_node_in_group("inventory")
	if panel == null:
		return
	var screen := Iso.to_screen(world_pos)
	if get_viewport().get_mouse_position().distance_to(screen) < 80.0:
		panel.show_tip(item)
		_showing = true
	elif _showing:
		panel.hide_tip()
		_showing = false
