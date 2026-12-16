class_name Pickup
extends Node3D
## 地上掉落的裝備：旋轉浮動的方塊 + 品級顏色名稱，英雄靠近自動撿起。

const PICK_RANGE := 1.8

var item := {}
var _hero: Node3D
var _showing := false


func setup(data: Dictionary) -> void:
	item = data
	var color: Color = item["color"]

	var box := BoxMesh.new()
	box.size = Vector3(0.34, 0.34, 0.34)
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 1.8
	box.material = material

	var mesh := MeshInstance3D.new()
	mesh.mesh = box
	mesh.position.y = 0.7
	add_child(mesh)

	var label := Label3D.new()
	label.text = String(item["name"])
	label.modulate = color
	label.font_size = 44
	label.pixel_size = 0.005
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position.y = 1.35
	add_child(label)


func _process(delta: float) -> void:
	rotate_y(delta * 1.8)
	if _hero == null:
		_hero = get_tree().get_first_node_in_group("hero")
		return
	if _hero.global_position.distance_to(global_position) < PICK_RANGE:
		if _hero.has_method("pick_up"):
			_hero.pick_up(item)
		Sfx.play("hit", -4.0)
		var effect_position := global_position + Vector3(0, 0.6, 0)
		if Fx.play_sprite_effect("gem_burst", effect_position, 1.0, item["color"]) == null:
			Fx.impact(effect_position, item["color"], 0.8)
		queue_free()
		return
	_update_tip()


func _update_tip() -> void:
	## 滑鼠移到掉落物附近就顯示完整詞條。
	var camera := get_viewport().get_camera_3d()
	var panel := get_tree().get_first_node_in_group("inventory")
	if camera == null or panel == null:
		return
	var point := global_position + Vector3(0, 0.7, 0)
	if camera.is_position_behind(point):
		return
	var screen := camera.unproject_position(point)
	if get_viewport().get_mouse_position().distance_to(screen) < 80.0:
		panel.show_tip(item)
		_showing = true
	elif _showing:
		panel.hide_tip()
		_showing = false
