class_name HeroRig
extends Node2D
## 路線 B 2D 骨架：Skeleton2D + Bone2D 動態搭建，動畫用 assets/anim_iso/（P3 全量轉換）。
## 對外 API 與舊 3D 版完全一致（part/set_part/apply_character_skin/flash/set_direction/play…），
## hero.gd 與 guard_soldier.gd 無需改呼叫方式。
## 整圖 body（hero 用）自動做 2D 縮放與腳底對齊；分件（守軍用）按關節錨點掛骨。

const FRAME_PX := 128
const HIRES_MIN_HEIGHT := 512
const HIRES_BASELINE_Y := 518.0
const HIRES_CONTENT_PX := 456.0
const LO_RES_BASELINE_Y := 122.0
const LO_RES_CONTENT_PX := 122.0
const TARGET_HEIGHT := 64.0          ## 角色显示身高 = 2× tile 高（plan §3.5）

const PIXEL_SIZE := 0.018
const BODY_PARTS := [
	"foot_l", "foot_r", "shin_l", "shin_r", "thigh_l", "thigh_r",
	"torso", "arm_l", "arm_r", "forearm_l", "forearm_r", "head",
]
const GEAR_PARTS := [
	"gear_head", "gear_body", "gear_neck", "gear_hand_l", "gear_hand_r",
	"gear_leg_l", "gear_leg_r", "gear_shin_l", "gear_shin_r",
	"gear_foot_l", "gear_foot_r", "cape",
]
## W1 裝扮整圖覆蓋層：8 槽各一張 4096×576×8幀 sprite sheet，與 weapon_overlay 同構。
## 與骨骼 GEAR_PARTS（分件、守軍用）分開：整圖用戶 hero，逐幀與 body 對位。
const GEAR_OVERLAYS := ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]

## 骨骼 [name, parent]，與 P3 轉換器 BONE_TREE 一致
const BONES := {
	"root": ["", Vector2(3.0, -44.0)],
	"spine": ["root", Vector2(0, -8.0)],
	"chest": ["spine", Vector2(0, -14.0)],
	"head": ["chest", Vector2(2.0, -22.0)],
	"arm_l": ["chest", Vector2(-11.0, -16.0)],
	"forearm_l": ["arm_l", Vector2(-7.0, 22.0)],
	"hand_l": ["forearm_l", Vector2(-1.0, 24.0)],
	"arm_r": ["chest", Vector2(9.0, -16.0)],
	"forearm_r": ["arm_r", Vector2(7.0, 22.0)],
	"hand_r": ["forearm_r", Vector2(1.0, 24.0)],
	"thigh_l": ["root", Vector2(-7.0, 0.0)],
	"shin_l": ["thigh_l", Vector2(0, 20.0)],
	"foot_l": ["shin_l", Vector2(1.0, 18.0)],
	"thigh_r": ["root", Vector2(7.0, 0.0)],
	"shin_r": ["thigh_r", Vector2(0, 20.0)],
	"foot_r": ["shin_r", Vector2(1.0, 18.0)],
}

const PARTS := {
	"body": ["root", 5], "cape": ["root", 0],
	"foot_l": ["foot_l", 1], "foot_r": ["foot_r", 1],
	"shin_l": ["shin_l", 2], "shin_r": ["shin_r", 2],
	"thigh_l": ["thigh_l", 3], "thigh_r": ["thigh_r", 3],
	"torso": ["chest", 4], "arm_l": ["arm_l", 4], "arm_r": ["arm_r", 4],
	"forearm_l": ["forearm_l", 5], "forearm_r": ["forearm_r", 5], "head": ["head", 6],
	"gear_foot_l": ["foot_l", 10], "gear_foot_r": ["foot_r", 10],
	"gear_shin_l": ["shin_l", 11], "gear_shin_r": ["shin_r", 11],
	"gear_leg_l": ["thigh_l", 12], "gear_leg_r": ["thigh_r", 12],
	"gear_body": ["chest", 16], "gear_neck": ["chest", 17],
	"gear_hand_l": ["forearm_l", 18], "gear_hand_r": ["forearm_r", 18],
	"gear_head": ["head", 20], "wield": ["hand_r", 22],
}

## 關節錨點（128px 圖），S/N/E 三向缺的斜向靠 flip_h 複用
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

const BONE_PART := {
	"root": "body", "spine": "torso", "chest": "torso", "head": "head",
	"arm_l": "arm_l", "forearm_l": "forearm_l", "arm_r": "arm_r", "forearm_r": "forearm_r",
	"thigh_l": "thigh_l", "shin_l": "shin_l", "foot_l": "foot_l",
	"thigh_r": "thigh_r", "shin_r": "shin_r", "foot_r": "foot_r",
}

const ANIMS := ["idle", "walk", "attack", "attack_melee", "attack_wave", "hurt", "guard", "dead"]

var _skeleton: Skeleton2D
var _anim: AnimationPlayer
var _bone_nodes := {}   # bone_name → Bone2D
var _parts := {}        # part_name → Sprite2D
var _flat_body := false ## body 是否為整圖模式（hero），整圖不隨骨骼動畫抖動


func _ready() -> void:
	_build_skeleton()
	_build_parts()
	_build_animation_player()


func _build_skeleton() -> void:
	_skeleton = Skeleton2D.new()
	_skeleton.name = "Skeleton2D"
	var order := ["root", "spine", "chest", "head", "arm_l", "forearm_l", "hand_l",
		"arm_r", "forearm_r", "hand_r", "thigh_l", "shin_l", "foot_l",
		"thigh_r", "shin_r", "foot_r"]
	## 末端骨（沒有 Bone2D 子骨）無法自動推導長度，明確給 1px 長度與角度。
	var parents: Dictionary = {}
	for bname in order:
		parents[String(BONES[bname][0])] = true
	for bname in order:
		var entry: Array = BONES[bname]
		var bone := Bone2D.new()
		bone.name = bname
		bone.position = entry[1]
		## DEBT-det0：Bone2D.rest 的預設值是**零矩陣**，Godot 不會從 transform 自動推導
		## （只有編輯器存檔才寫 rest）。Skeleton2D::_update_bone_setup() 會對
		## get_skeleton_rest() 求 affine_inverse()，rest 為零矩陣就每根骨各報一次
		## `Condition "det == 0" is true`（16 根骨 = 16 條）。這裡把 rest 明寫成該骨
		## 相對父骨的本地 rest（只有位移，det = 1），與編輯器建骨同義。
		bone.set_rest(Transform2D(0.0, bone.position))
		if not parents.has(bname):
			bone.set_autocalculate_length_and_angle(false)
			bone.length = 1.0
		var parent: String = entry[0]
		if parent == "":
			_skeleton.add_child(bone)
		else:
			_bone_nodes[parent].add_child(bone)
		_bone_nodes[bname] = bone
	## DEBT-det0／W2：整棵骨架先離樹建好、最後才掛上 rig。邊建邊入樹時，每根骨在
	## NOTIFICATION_READY 當下還看不到自己的 Bone2D 子骨 → calculate_length_and_rotation()
	## 印 `No Bone2D children of node …`（11 行 W2）；整棵一起入樹就有子骨可算，警告歸零。
	add_child(_skeleton)


func _build_parts() -> void:
	## body 整圖 sprite 挂在 rig 根，不掛骨（避免骨骼動畫扭動整圖）。
	var body := Sprite2D.new()
	body.name = "Sprite_body"
	body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(body)
	_parts["body"] = body
	## 武器整圖覆蓋層：與 body 同級掛 rig 根，不使用骨骼/ANCHORS 體系。
	## 貼圖與無劍底板同尺寸（4096×576、8 幀、baseline 518），
	## 用 _apply_flat_body 對齊後 scale/offset 與 body 完全一致，逐幀可直接疊合。
	var weapon_layer := Sprite2D.new()
	weapon_layer.name = "Sprite_weapon_overlay"
	weapon_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	weapon_layer.z_index = 6   ## 高於 body(5)，武器蓋在整圖身體之上
	weapon_layer.visible = false
	add_child(weapon_layer)
	_parts["weapon_overlay"] = weapon_layer
	## W1 裝扮整圖覆蓋層（8 槽）：與 body 同級掛 rig 根，逐幀與 body 對位。
	## z_index=5 與 body 同層但要蓋在 body 上（同層按添加順序，後加者在上），
	## 且低於 weapon_overlay(6)，讓武器永遠在最前。
	for slot_name in GEAR_OVERLAYS:
		var gear_layer := Sprite2D.new()
		gear_layer.name = "Sprite_gear_" + slot_name
		gear_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		gear_layer.z_index = 5
		gear_layer.visible = false
		add_child(gear_layer)
		## 前綴 flat_ 避免與骨骼分件 GEAR_PARTS 的 gear_head/gear_body/... 鍵名衝突
		_parts["flat_" + slot_name] = gear_layer
	## 其餘部件掛對應骨骼
	for part_name in PARTS:
		if part_name == "body":
			continue
		var bone_name: String = PARTS[part_name][0]
		var bone: Bone2D = _bone_nodes.get(bone_name)
		if bone == null:
			continue
		var spr := Sprite2D.new()
		spr.name = "Sprite_" + part_name
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.centered = true
		spr.scale = Vector2(0.5, 0.5)
		var anchor: Vector2 = ANCHORS["S"].get(part_name, Vector2(64, 64))
		spr.position = -(anchor - Vector2(64, 64)) * 0.5
		bone.add_child(spr)
		_parts[part_name] = spr
	## z_index 處理遮擋：披風最後、武器最前
	for part_name in PARTS:
		var spr: Sprite2D = _parts.get(part_name)
		if spr != null:
			spr.z_index = int(PARTS[part_name][1])


func _build_animation_player() -> void:
	_anim = AnimationPlayer.new()
	_anim.name = "AnimationPlayer"
	add_child(_anim)   # root_node 預設 ".." → 指向 rig 根，與轉換器軌道路徑一致
	var lib := AnimationLibrary.new()
	for action in ANIMS:
		var path := "res://assets/anim_iso/hero_%s.tres" % action
		if ResourceLoader.exists(path):
			var anim := load(path) as Animation
			if anim != null:
				lib.add_animation(action, anim)
	_anim.add_animation_library("", lib)


func play(action: String) -> void:
	if _anim == null or not _anim.has_animation(action):
		return
	if _anim.current_animation == action and _anim.is_playing():
		return
	_anim.play(action)


func part(part_name: String) -> Sprite2D:
	return _parts.get(part_name) as Sprite2D


func set_part(part_name: String, texture: Texture2D, hframes := 1) -> Sprite2D:
	var sprite: Sprite2D = _parts.get(part_name) as Sprite2D
	if sprite == null:
		return null
	sprite.texture = texture
	sprite.hframes = maxi(hframes, 1)
	sprite.frame = 0
	sprite.visible = texture != null
	if part_name == "body" and texture != null:
		_flat_body = true
		_apply_flat_body(sprite, texture)
	return sprite


func set_weapon_overlay(texture: Texture2D, hframes := 1) -> void:
	## 武器整圖覆蓋層：與 body 用同一套 flat 對齊，逐幀坐標完全一致。
	var sprite := _parts.get("weapon_overlay") as Sprite2D
	if sprite == null:
		return
	if texture == null:
		sprite.texture = null
		sprite.visible = false
		return
	sprite.texture = texture
	sprite.hframes = maxi(hframes, 1)
	sprite.frame = 0
	sprite.visible = true
	_apply_flat_body(sprite, texture)


func sync_weapon_frame(frame: int) -> void:
	## 武器層逐幀跟 body 同步（兩者 hframes 相同）。
	var sprite := _parts.get("weapon_overlay") as Sprite2D
	if sprite != null and sprite.visible:
		sprite.frame = clampi(frame, 0, sprite.hframes - 1)


func set_gear_overlay(slot_name: String, texture: Texture2D, hframes := 1) -> void:
	## 裝扮整圖覆蓋層：與 body 用同一套 flat 對齊，逐幀座標完全一致。
	var sprite := _parts.get("flat_" + slot_name) as Sprite2D
	if sprite == null:
		return
	if texture == null:
		sprite.texture = null
		sprite.visible = false
		return
	sprite.texture = texture
	sprite.hframes = maxi(hframes, 1)
	sprite.frame = 0
	sprite.visible = true
	_apply_flat_body(sprite, texture)


func sync_gear_frame(frame: int) -> void:
	## 8 槽裝扮層與 body 同步幀索引。
	for slot_name in GEAR_OVERLAYS:
		var sprite := _parts.get("flat_" + slot_name) as Sprite2D
		if sprite != null and sprite.visible:
			sprite.frame = clampi(frame, 0, sprite.hframes - 1)


func _apply_flat_body(sprite: Sprite2D, texture: Texture2D) -> void:
	## 整圖逐幀：依貼圖高度自動定標，讓角色顯示身高 ≈64px，腳底對齊 rig 原點。
	var hires := texture.get_height() > HIRES_MIN_HEIGHT
	var content := HIRES_CONTENT_PX if hires else LO_RES_CONTENT_PX
	var baseline := HIRES_BASELINE_Y if hires else LO_RES_BASELINE_Y
	var frame_w := float(texture.get_width()) / maxf(float(sprite.hframes), 1.0)
	var frame_h := float(texture.get_height())
	var scale := TARGET_HEIGHT / content
	sprite.scale = Vector2(scale, scale)
	sprite.centered = true
	## centered 原點在幀中心 (frame_w/2, frame_h/2)；讓 baseline 落在 y=0
	sprite.offset = Vector2(0.0, -(baseline - frame_h * 0.5) * scale)


## 8 向擴展：S/N/E 已具備分件，W 由 E 水平鏡像；斜向優先找自身分件，
## 缺少時退回最近的正向並視需要鏡像（例如 NW → N 鏡像、SW → S 鏡像），
## 全部缺失才回傳 false 讓 hero.gd 退回整圖 sprite。
const DIR8_FALLBACK := {
	"S": ["S"], "N": ["N"], "E": ["E"], "W": ["E"],
	"SE": ["E", "S"], "NE": ["E", "N"], "NW": ["N"], "SW": ["S"],
}
const DIR8_FLIP := {"W": true, "NW": true, "SW": true}


func _has_body_parts(direction: String) -> bool:
	for part_name in BODY_PARTS:
		if not ResourceLoader.exists(_body_part_path(part_name, direction)):
			return false
	return true


func resolve_direction(direction: String) -> Dictionary:
	if _has_body_parts(direction):
		return {"dir": direction, "flip": bool(DIR8_FLIP.get(direction, false))}
	var chain: Array = DIR8_FALLBACK.get(direction, ["S"])
	for candidate in chain:
		if _has_body_parts(String(candidate)):
			return {"dir": String(candidate), "flip": bool(DIR8_FLIP.get(direction, false))}
	return {"dir": "S", "flip": false}


func apply_character_skin(direction: String, tint := Color.WHITE, show_weapon := true) -> bool:
	var resolved := resolve_direction(direction)
	var real_dir := String(resolved["dir"])
	if not _has_body_parts(real_dir):
		hide_character_parts()
		return false
	set_direction(real_dir)
	set_flip(bool(resolved["flip"]))
	for part_name in BODY_PARTS:
		set_part(part_name, load(_body_part_path(part_name, real_dir)))
	_flat_body = false
	var body_sprite: Sprite2D = _parts.get("body") as Sprite2D
	if body_sprite != null:
		body_sprite.visible = false
	var weapon_path := "res://assets/sprites/weapon_r_%s.png" % real_dir
	set_part("wield", load(weapon_path) if show_weapon and ResourceLoader.exists(weapon_path) else null)
	for part_name in GEAR_PARTS:
		var path := "res://assets/sprites/%s_%s.png" % [part_name, real_dir]
		set_part(part_name, load(path) if ResourceLoader.exists(path) else null)
	set_character_tint(tint)
	return true


func hide_character_parts() -> void:
	for part_name in BODY_PARTS:
		set_part(part_name, null)
	for part_name in GEAR_PARTS:
		set_part(part_name, null)
	set_part("wield", null)
	set_weapon_overlay(null)
	for slot_name in GEAR_OVERLAYS:
		set_gear_overlay(slot_name, null)


func set_character_tint(tint: Color) -> void:
	for part_name in _parts:
		var spr: Sprite2D = _parts[part_name]
		if spr != null:
			spr.modulate = tint


func _body_part_path(part_name: String, direction: String) -> String:
	return "res://assets/sprites/body_%s_%s.png" % [part_name, direction]


func set_flip(flip: bool) -> void:
	for part_name in _parts:
		var spr: Sprite2D = _parts[part_name]
		if spr != null:
			spr.flip_h = flip


## E-10（ADR-006 D-7）：簽名保留（I-22 公開面凍結），實作改薄轉發到 Fx.flash_node()。
## `peak` 參數自此不再生效——峰值唯一來源是 `Fx.flash_scale`；留著是為了不讓舊呼叫端斷。
@warning_ignore("unused_parameter")
func flash(peak := Color(2.4, 2.4, 2.4), duration := 0.16) -> void:
	Fx.flash_node(self, duration)


func set_direction(direction: String) -> void:
	var table: Dictionary = ANCHORS.get(direction, ANCHORS["S"])
	for part_name in PARTS:
		var spr: Sprite2D = _parts.get(part_name) as Sprite2D
		if spr == null:
			continue
		var anchor := anchor_of(direction, part_name)
		spr.position = -(anchor - Vector2(FRAME_PX * 0.5, FRAME_PX * 0.5)) * 0.5
	for bone_name in BONES:
		var bone: Bone2D = _bone_nodes.get(bone_name)
		if bone == null:
			continue
		var part_name: String = BONE_PART.get(bone_name, "")
		if part_name == "" or not table.has(part_name):
			continue
		## 動畫會覆蓋 position，這裡只在非整圖模式下設 rest pose
		if not _flat_body:
			bone.position = _pixel_to_rest(table[part_name], bone_name)


func _pixel_to_rest(point: Vector2, bone_name: String) -> Vector2:
	var entry: Array = BONES[bone_name]
	var rest: Vector2 = entry[1]
	## 保持關節相對關係：rest 是 BAD，這裡直接用 rest（動畫軌道會覆蓋）
	return rest


func anchor_of(direction: String, part_name: String) -> Vector2:
	var table: Dictionary = ANCHORS.get(direction, ANCHORS["S"])
	if table.has(part_name):
		return table[part_name]
	var bone: String = PARTS.get(part_name, ["", 0])[0]
	return table.get(BONE_PART.get(bone, ""), Vector2(FRAME_PX * 0.5, 122.0))
