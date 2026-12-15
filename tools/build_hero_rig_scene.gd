extends SceneTree
## 一次性工具：產生 scenes/hero_rig.tscn（骨架＋部件掛點＋AnimationPlayer）。
## 想改骨骼位置或部件釘點，改 HeroRig.BONES / HeroRig.PARTS 後重跑這支即可。

const OUT := "res://scenes/hero_rig.tscn"


func _init() -> void:
	var rig := Node3D.new()
	rig.name = "HeroRig"
	rig.set_script(load("res://scripts/hero_rig.gd"))

	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	rig.add_child(skeleton)
	skeleton.owner = rig
	for bone_name in HeroRig.BONES:
		var data: Array = HeroRig.BONES[bone_name]
		var index := skeleton.add_bone(bone_name)
		skeleton.set_bone_rest(index, Transform3D(Basis(), data[1]))
		if data[0] != "":
			skeleton.set_bone_parent(index, skeleton.find_bone(data[0]))
	skeleton.reset_bone_poses()
	_build_parts(skeleton, rig)

	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	rig.add_child(player)
	player.owner = rig

	var packed := PackedScene.new()
	print("pack -> ", error_string(packed.pack(rig)))
	print("save -> ", error_string(ResourceSaver.save(packed, OUT)))
	quit()


func _build_parts(skeleton: Skeleton3D, rig: Node3D) -> void:
	for part_name in HeroRig.PARTS:
		var data: Array = HeroRig.PARTS[part_name]
		var attach := BoneAttachment3D.new()
		attach.name = "Attach_" + part_name
		attach.bone_name = data[0]
		skeleton.add_child(attach)
		attach.owner = rig

		var anchor: Vector2 = HeroRig.ANCHORS["S"].get(
			part_name, HeroRig.ANCHORS["S"].get(HeroRig.BONE_PART.get(data[0], ""), Vector2(64, 122))
		)
		var sprite := Sprite3D.new()
		sprite.name = "Sprite"
		sprite.pixel_size = HeroRig.PIXEL_SIZE
		sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		sprite.render_priority = data[1]
		sprite.visible = false
		sprite.position = -Vector3(
			(anchor.x - HeroRig.FRAME_PX * 0.5) * HeroRig.PIXEL_SIZE,
			(HeroRig.FRAME_PX * 0.5 - anchor.y) * HeroRig.PIXEL_SIZE,
			0.0
		)
		attach.add_child(sprite)
		sprite.owner = rig
