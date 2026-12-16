class_name HeroRig
extends Node3D
## 精靈骨架：骨骼旋轉驅動姿態，動作是 AnimationPlayer 資源（assets/anim/*.tres）。
## 每個部件（身體各段、裝備）都是獨立一片，掛在自己的骨頭上；換裝＝換那一片圖。
## 骨骼座標對應 128px 圖的關節像素，改圖時只要關節位置沒跑掉就不用動這裡。

const PIXEL_SIZE := 0.018
const FRAME_PX := 128
const BODY_PARTS := [
	"foot_l", "foot_r", "shin_l", "shin_r", "thigh_l", "thigh_r",
	"torso", "arm_l", "arm_r", "forearm_l", "forearm_r", "head",
]
const GEAR_PARTS := [
	"gear_head", "gear_body", "gear_neck", "gear_hand_l", "gear_hand_r",
	"gear_leg_l", "gear_leg_r", "gear_shin_l", "gear_shin_r",
	"gear_foot_l", "gear_foot_r", "cape",
]

## 骨骼名 → [父骨, 相對父骨的位移]
const BONES := {
	"root": ["", Vector3(0.054, 0.792, 0)],
	"spine": ["root", Vector3(0, 0.144, 0)],
	"chest": ["spine", Vector3(0, 0.252, 0)],
	"head": ["chest", Vector3(0.036, 0.396, 0)],
	"arm_l": ["chest", Vector3(-0.198, 0.288, 0)],
	"forearm_l": ["arm_l", Vector3(-0.126, -0.396, 0)],
	"hand_l": ["forearm_l", Vector3(-0.018, -0.432, 0)],
	"arm_r": ["chest", Vector3(0.162, 0.288, 0)],
	"forearm_r": ["arm_r", Vector3(0.126, -0.396, 0)],
	"hand_r": ["forearm_r", Vector3(0.018, -0.432, 0)],
	"thigh_l": ["root", Vector3(-0.126, 0, 0)],
	"shin_l": ["thigh_l", Vector3(0, -0.36, 0)],
	"foot_l": ["shin_l", Vector3(0.018, -0.324, 0)],
	"thigh_r": ["root", Vector3(0.126, 0, 0)],
	"shin_r": ["thigh_r", Vector3(0, -0.36, 0)],
	"foot_r": ["shin_r", Vector3(0.018, -0.324, 0)],
}

## 部件名 → [掛在哪根骨, 疊圖順序(越大越前面)]
## 順序決定換裝時的遮擋關係：披風在最後面、武器在最前面。
const PARTS := {
	"body": ["root", 5],
	"cape": ["root", 0],
	"foot_l": ["foot_l", 1],
	"foot_r": ["foot_r", 1],
	"shin_l": ["shin_l", 2],
	"shin_r": ["shin_r", 2],
	"thigh_l": ["thigh_l", 3],
	"thigh_r": ["thigh_r", 3],
	"torso": ["chest", 4],
	"arm_l": ["arm_l", 4],
	"arm_r": ["arm_r", 4],
	"forearm_l": ["forearm_l", 5],
	"forearm_r": ["forearm_r", 5],
	"head": ["head", 6],
	"gear_foot_l": ["foot_l", 10],
	"gear_foot_r": ["foot_r", 10],
	"gear_shin_l": ["shin_l", 11],
	"gear_shin_r": ["shin_r", 11],
	"gear_leg_l": ["thigh_l", 12],
	"gear_leg_r": ["thigh_r", 12],
	"gear_body": ["chest", 16],
	"gear_neck": ["chest", 17],
	"gear_hand_l": ["forearm_l", 18],
	"gear_hand_r": ["forearm_r", 18],
	"gear_head": ["head", 20],
	"wield": ["hand_r", 22],
}

## 每個方向的關節釘點（圖上像素座標）；不同方向的關節位置不同，不能共用。
const ANCHORS := {
	"S": {
		"body": Vector2(67, 78), "torso": Vector2(67, 56), "head": Vector2(69, 34),
		"arm_l": Vector2(56, 40), "forearm_l": Vector2(49, 62),
		"arm_r": Vector2(76, 40), "forearm_r": Vector2(83, 62),
		"thigh_l": Vector2(60, 78), "shin_l": Vector2(60, 98), "foot_l": Vector2(61, 116),
		"thigh_r": Vector2(74, 78), "shin_r": Vector2(74, 98), "foot_r": Vector2(76, 116),
		"wield": Vector2(84, 86),
	},
	"N": {
		"body": Vector2(63, 78), "torso": Vector2(63, 56), "head": Vector2(63, 34),
		"arm_l": Vector2(51, 40), "forearm_l": Vector2(47, 62),
		"arm_r": Vector2(75, 40), "forearm_r": Vector2(77, 62),
		"thigh_l": Vector2(57, 78), "shin_l": Vector2(57, 98), "foot_l": Vector2(58, 116),
		"thigh_r": Vector2(70, 78), "shin_r": Vector2(70, 98), "foot_r": Vector2(71, 116),
		"wield": Vector2(72, 86),
	},
	"E": {
		"body": Vector2(64, 78), "torso": Vector2(64, 56), "head": Vector2(63, 34),
		"arm_l": Vector2(62, 40), "forearm_l": Vector2(62, 62),
		"arm_r": Vector2(67, 40), "forearm_r": Vector2(67, 62),
		"thigh_l": Vector2(62, 78), "shin_l": Vector2(63, 98), "foot_l": Vector2(64, 116),
		"thigh_r": Vector2(68, 78), "shin_r": Vector2(69, 98), "foot_r": Vector2(70, 116),
		"wield": Vector2(67, 86),
	},
}

## 骨骼 → 用哪個部件的釘點當它的關節位置
const BONE_PART := {
	"root": "body", "spine": "torso", "chest": "torso", "head": "head",
	"arm_l": "arm_l", "forearm_l": "forearm_l",
	"arm_r": "arm_r", "forearm_r": "forearm_r",
	"thigh_l": "thigh_l", "shin_l": "shin_l", "foot_l": "foot_l",
	"thigh_r": "thigh_r", "shin_r": "shin_r", "foot_r": "foot_r",
}

const ANIMS := ["idle", "walk", "attack_melee", "attack_wave", "hurt", "guard", "dead"]

@onready var _skeleton: Skeleton3D = $Skeleton3D
@onready var _anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	var library: AnimationLibrary
	if _anim.has_animation_library(""):
		library = _anim.get_animation_library("")
	else:
		library = AnimationLibrary.new()
		_anim.add_animation_library("", library)
	for action in ANIMS:
		var path := "res://assets/anim/hero_%s.tres" % action
		if ResourceLoader.exists(path) and not library.has_animation(action):
			library.add_animation(action, load(path))


func _process(_delta: float) -> void:
	_face_camera()


func play(action: String) -> void:
	if not _anim.has_animation(action):
		return
	_anim.stop()
	_anim.play(action)


func part(part_name: String) -> Sprite3D:
	return get_node_or_null("Skeleton3D/Attach_%s/Sprite" % part_name) as Sprite3D


func set_part(part_name: String, texture: Texture2D, hframes := 1) -> Sprite3D:
	## 換某一層的圖（換裝、換方向、換幀都走這裡）。傳 null 就藏起來。
	var sprite := part(part_name)
	if sprite == null:
		return null
	sprite.texture = texture
	sprite.hframes = maxi(hframes, 1)
	sprite.frame = 0
	sprite.visible = texture != null
	return sprite


func apply_character_skin(direction: String, tint := Color.WHITE, show_weapon := true) -> bool:
	## 共用人形骨架素材載入：玩家與守軍使用同一組關節、分件命名和方向規格。
	set_direction(direction)
	for part_name in BODY_PARTS:
		if not ResourceLoader.exists(_body_part_path(part_name, direction)):
			hide_character_parts()
			return false
	for part_name in BODY_PARTS:
		set_part(part_name, load(_body_part_path(part_name, direction)))
	set_part("body", null)
	var weapon_path := "res://assets/sprites/weapon_r_%s.png" % direction
	set_part("wield", load(weapon_path) if show_weapon and ResourceLoader.exists(weapon_path) else null)
	for part_name in GEAR_PARTS:
		var path := "res://assets/sprites/%s_%s.png" % [part_name, direction]
		set_part(part_name, load(path) if ResourceLoader.exists(path) else null)
	set_character_tint(tint)
	return true


func hide_character_parts() -> void:
	for part_name in BODY_PARTS:
		set_part(part_name, null)
	for part_name in GEAR_PARTS:
		set_part(part_name, null)
	set_part("wield", null)


func set_character_tint(tint: Color) -> void:
	for child in _skeleton.get_children():
		if child is BoneAttachment3D:
			var sprite := child.get_node_or_null("Sprite") as Sprite3D
			if sprite != null:
				sprite.modulate = tint


func _body_part_path(part_name: String, direction: String) -> String:
	return "res://assets/sprites/body_%s_%s.png" % [part_name, direction]


func set_flip(flip: bool) -> void:
	for child in _skeleton.get_children():
		if child is BoneAttachment3D:
			var sprite := child.get_node_or_null("Sprite") as Sprite3D
			if sprite != null:
				sprite.flip_h = flip


func flash(peak := Color(2.4, 2.4, 2.4), duration := 0.16) -> void:
	## 受擊閃白：所有圖層一起閃，不然只有軀幹發亮會很怪。
	for child in _skeleton.get_children():
		if child is BoneAttachment3D:
			var sprite := child.get_node_or_null("Sprite") as Sprite3D
			if sprite == null:
				continue
			var tween := create_tween()
			tween.tween_property(sprite, "modulate", peak, duration * 0.25)
			tween.tween_property(sprite, "modulate", Color.WHITE, duration * 0.75)


func set_direction(direction: String) -> void:
	## 切方向時把「骨骼」本身移到該方向的關節，再把各部件的圖釘上去，
	## 這樣每個方向的圖都會落在它原本畫好的位置上，旋轉軸也對。
	var table: Dictionary = ANCHORS.get(direction, ANCHORS["S"])
	for part_name in PARTS:
		var sprite := part(part_name)
		if sprite == null:
			continue
		var anchor := anchor_of(direction, part_name)
		sprite.position = -Vector3(
			(anchor.x - FRAME_PX * 0.5) * PIXEL_SIZE,
			(FRAME_PX * 0.5 - anchor.y) * PIXEL_SIZE,
			0.0
		)

	var placed := {}
	for bone_name in BONES:
		var part_name: String = BONE_PART.get(bone_name, "")
		if part_name == "":
			continue
		var index := _skeleton.find_bone(bone_name)
		if index < 0:
			continue
		var point := _pixel_to_world(table[part_name])
		var parent := _skeleton.get_bone_parent(index)
		var base := Vector3.ZERO
		if parent >= 0 and placed.has(parent):
			base = placed[parent]
		_skeleton.set_bone_pose_position(index, point - base)
		placed[index] = point


func anchor_of(direction: String, part_name: String) -> Vector2:
	## 裝備部件沒有自己的釘點，直接沿用它所掛骨頭對應的身體部件釘點。
	var table: Dictionary = ANCHORS.get(direction, ANCHORS["S"])
	if table.has(part_name):
		return table[part_name]
	var bone: String = PARTS.get(part_name, ["", 0])[0]
	return table.get(BONE_PART.get(bone, ""), Vector2(FRAME_PX * 0.5, 122.0))


func _pixel_to_world(point: Vector2) -> Vector3:
	return Vector3((point.x - FRAME_PX * 0.5) * PIXEL_SIZE, (122.0 - point.y) * PIXEL_SIZE, 0.0)


func _face_camera() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var away := (global_position - camera.global_position).normalized()
	if away.length() < 0.01:
		return
	global_transform.basis = Basis.looking_at(away, Vector3.UP)
