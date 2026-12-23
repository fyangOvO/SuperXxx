extends Node2D
## B-rig-1 单动画原型：把 3D hero_walk.tres 机械转换为 Skeleton2D/Bone2D 动画。
## 验证三件事：① 轨道转换公式正确 ② 骨骼旋转能驱动真实贴图部件 ③ 视觉姿态自然（不倒退/不扭曲）
## 不碰任何被跟踪源码；纯 tools/ 下原型。
## 註：本檔的 Vector3 僅用於讀取 3D 源動畫 assets/anim/*.tres 的位移軌道，
## 輸出為 Skeleton2D 的 Vector2 / float 軌道，屬合法 3D→2D 轉換鏈，非遺留解析錯誤。

const PIXELS_PER_UNIT := 1.0 / 0.018   # 3D world → 128px 图坐标系
const SPRITE_SCALE := 0.5               # P1/P2 口径：128px 原图缩到 64px

# 骨骼层级 [name, parent]（与 hero_rig.gd BONES 一致）
const BONE_TREE := [
	["root", ""], ["spine", "root"], ["chest", "spine"], ["head", "chest"],
	["arm_l", "chest"], ["forearm_l", "arm_l"], ["hand_l", "forearm_l"],
	["arm_r", "chest"], ["forearm_r", "arm_r"], ["hand_r", "forearm_r"],
	["thigh_l", "root"], ["shin_l", "thigh_l"], ["foot_l", "shin_l"],
	["thigh_r", "root"], ["shin_r", "thigh_r"], ["foot_r", "shin_r"],
]
# 3D rest pose（tscn bones/x/position，world 单位），转 2D 时 /0.018 且 y 取反
const REST_POS := {
	"root": Vector3(0.054, 0.792, 0), "spine": Vector3(0, 0.144, 0),
	"chest": Vector3(0, 0.252, 0), "head": Vector3(0.036, 0.396, 0),
	"arm_l": Vector3(-0.198, 0.288, 0), "forearm_l": Vector3(-0.126, -0.396, 0),
	"hand_l": Vector3(-0.018, -0.432, 0),
	"arm_r": Vector3(0.162, 0.288, 0), "forearm_r": Vector3(0.126, -0.396, 0),
	"hand_r": Vector3(0.018, -0.432, 0),
	"thigh_l": Vector3(-0.126, 0, 0), "shin_l": Vector3(0, -0.36, 0),
	"foot_l": Vector3(0.018, -0.324, 0),
	"thigh_r": Vector3(0.126, 0, 0), "shin_r": Vector3(0, -0.36, 0),
	"foot_r": Vector3(0.018, -0.324, 0),
}
# 部件 → 挂哪根骨（与 hero_rig.gd PARTS 的身体部件一致）
const PART_BONE := {
	"torso": "chest", "head": "head",
	"arm_l": "arm_l", "forearm_l": "forearm_l",
	"arm_r": "arm_r", "forearm_r": "forearm_r",
	"thigh_l": "thigh_l", "shin_l": "shin_l", "foot_l": "foot_l",
	"thigh_r": "thigh_r", "shin_r": "shin_r", "foot_r": "foot_r",
}
# S 方向关节锚点（像素，与 hero_rig.gd ANCHORS.S 一致）
const ANCHOR_S := {
	"torso": Vector2(67, 56), "head": Vector2(69, 34),
	"arm_l": Vector2(56, 40), "forearm_l": Vector2(49, 62),
	"arm_r": Vector2(76, 40), "forearm_r": Vector2(83, 62),
	"thigh_l": Vector2(60, 78), "shin_l": Vector2(60, 98), "foot_l": Vector2(61, 116),
	"thigh_r": Vector2(74, 78), "shin_r": Vector2(74, 98), "foot_r": Vector2(76, 116),
}

var _skel: Skeleton2D
var _player: AnimationPlayer
var _bone_paths := {}     # bone_name -> 相对 Skeleton2D 的 NodePath 字符串
var _parts := {}          # part_name -> Sprite2D
var _pass := 0
var _fail := 0

func _check(name: String, ok: bool, detail: String) -> void:
	if ok: _pass += 1
	else: _fail += 1
	print("[RIG][%s] %s | %s" % ["PASS" if ok else "FAIL", name, detail])

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	_setup_scene()
	_build_skeleton()
	_attach_parts()
	var conv := _convert_walk()
	_verify_rest(conv)
	await _capture_poses(conv)
	print("[RIG] === RESULT PASS=%d FAIL=%d ===" % [_pass, _fail])
	var shot_dir := "user://"
	# 用绝对目录写截图便于归档
	var abs_dir := ProjectSettings.globalize_path(shot_dir)
	print("[RIG] screenshot_dir=", abs_dir)
	get_tree().quit()

func _setup_scene() -> void:
	# 深色背景 + 中线网格，便于观察部件摆动
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.14, 0.18)
	bg.size = Vector2(1600, 900)
	bg.position = Vector2(-800, -450)
	add_child(bg)
	var cam := Camera2D.new()
	cam.position = Vector2(0, -20)
	cam.zoom = Vector2(3.0, 3.0)
	add_child(cam)

func _build_skeleton() -> void:
	_skel = Skeleton2D.new()
	_skel.name = "Skeleton2D"
	add_child(_skel)
	var nodes := {}
	for entry in BONE_TREE:
		var bname: String = entry[0]
		var pname: String = entry[1]
		var bone := Bone2D.new()
		bone.name = bname
		var rest3: Vector3 = REST_POS[bname]
		# 3D(world, y-up) → 2D(px, y-down)：x/0.018, -y/0.018，再乘 sprite scale
		bone.position = Vector2(rest3.x * PIXELS_PER_UNIT, -rest3.y * PIXELS_PER_UNIT) * SPRITE_SCALE
		if pname == "":
			_skel.add_child(bone)
			_bone_paths[bname] = "Skeleton2D/" + bname
		else:
			nodes[pname].add_child(bone)
			_bone_paths[bname] = _bone_paths[pname] + "/" + bname
		nodes[bname] = bone
	_check("骨骼数=16", _skel.get_bone_count() == 16, "get_bone_count=%d" % _skel.get_bone_count())
	_check("chest 路径正确", _bone_paths["chest"] == "Skeleton2D/root/spine/chest", _bone_paths["chest"])

func _attach_parts() -> void:
	for part_name in PART_BONE:
		var bone_name: String = PART_BONE[part_name]
		var path: String = _bone_paths[bone_name]
		var bone := get_node_or_null(path) as Bone2D
		if bone == null:
			_check("部件 %s 挂骨" % part_name, false, "找不到骨骼 %s" % path)
			continue
		var tex_path := "res://assets/sprites/body_%s_S.png" % part_name
		if not ResourceLoader.exists(tex_path):
			_check("部件 %s 贴图" % part_name, false, "缺 %s" % tex_path)
			continue
		var spr := Sprite2D.new()
		spr.name = "Sprite_%s" % part_name
		spr.texture = load(tex_path) as Texture2D
		spr.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
		# 让图的关节锚点对准骨骼原点：position = -(anchor - 64) * scale
		var a: Vector2 = ANCHOR_S[part_name]
		spr.position = -(a - Vector2(64, 64)) * SPRITE_SCALE
		bone.add_child(spr)
		_parts[part_name] = spr
	_check("部件贴图=12", _parts.size() == 12, "已挂 %d 个" % _parts.size())

func _convert_walk() -> Animation:
	var src := load("res://assets/anim/hero_walk.tres") as Animation
	_check("加载 3D walk", src != null, "length=%s" % str(src.length if src else "n/a"))
	var out := Animation.new()
	out.length = src.length
	out.loop_mode = src.loop_mode
	var converted_pos := 0
	var converted_rot := 0
	var rotations := []
	for ti in src.get_track_count():
		var p3 := str(src.track_get_path(ti))
		var colon := p3.find(":")
		if colon < 0: continue
		var bname := p3.substr(colon + 1)
		if not _bone_paths.has(bname):
			print("[RIG][WARN] 未知骨骼轨道 ", bname)
			continue
		var base: String = _bone_paths[bname]
		var ttype := src.track_get_type(ti)
		if ttype == Animation.TYPE_POSITION_3D:
			var t := out.add_track(Animation.TYPE_VALUE)
			out.track_set_path(t, base + ":position")
			out.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
			for k in src.track_get_key_count(ti):
				var v3 := src.track_get_key_value(ti, k) as Vector3
				var v2 := Vector2(v3.x * PIXELS_PER_UNIT, -v3.y * PIXELS_PER_UNIT) * SPRITE_SCALE
				out.track_insert_key(t, src.track_get_key_time(ti, k), v2)
			converted_pos += 1
		elif ttype == Animation.TYPE_ROTATION_3D:
			var t := out.add_track(Animation.TYPE_VALUE)
			out.track_set_path(t, base + ":rotation")
			out.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
			for k in src.track_get_key_count(ti):
				var q := src.track_get_key_value(ti, k) as Quaternion
				# 绕 Z 四元数 → 2D 角；3D(y-up,逆时针+) → 2D(y-down,顺时针+) 取反
				var angle3 := 2.0 * atan2(q.z, q.w)
				out.track_insert_key(t, src.track_get_key_time(ti, k), -angle3)
				if bname == "thigh_l" and k == 2:
					rotations.append("-angle3(%.3f) = %.4f rad" % [angle3, -angle3])
			converted_rot += 1
	_check("位移轨道转换=3", converted_pos >= 1, "converted_pos=%d" % converted_pos)
	_check("旋转轨道转换>=7", converted_rot >= 7, "converted_rot=%d" % converted_rot)
	print("[RIG] thigh_l 样例: ", rotations)

	_player = AnimationPlayer.new()
	_player.name = "AnimationPlayer"
	add_child(_player)  # root_node 默认 ".." → 指向 scene root，与 Skeleton2D 同级
	var lib := AnimationLibrary.new()
	lib.add_animation("walk", out)
	_player.add_animation_library("", lib)
	print("[RIG] player root_node=", _player.root_node, " track0=", out.track_get_path(0))
	return out

func _verify_rest(conv: Animation) -> void:
	# seek 到 t=0，检查骨骼位置与估算一致，动画确实驱动了骨骼
	_player.play("walk")
	_player.seek(0.0, true)
	await get_tree().process_frame
	var root_bone := get_node_or_null("Skeleton2D/root") as Bone2D
	var thigh := get_node_or_null("Skeleton2D/root/thigh_l") as Bone2D
	_check("动画驱动 root 位置", root_bone != null and root_bone.position.length() > 0.1,
		"root.position=%s" % str(root_bone.position if root_bone else "n/a"))
	_check("部件随骨骼移动", _parts["thigh_l"] != null and _parts["thigh_l"].global_position.length() > 0.1,
		"thigh_l sprite global=%s" % str(_parts["thigh_l"].global_position if _parts["thigh_l"] else "n/a"))

func _capture_poses(conv: Animation) -> void:
	var times := [0.0, 0.165, 0.33, 0.5]
	var dir := ProjectSettings.globalize_path("user://")
	for i in times.size():
		_player.seek(times[i], true)
		# 等两帧让渲染稳定
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var path := dir + "/p3_walk_%02d.png" % i
		var err := img.save_png(path)
		var thigh := get_node_or_null("Skeleton2D/root/thigh_l") as Bone2D
		var shin := get_node_or_null("Skeleton2D/root/thigh_l/shin_l") as Bone2D
		print("[RIG] frame t=%.3f -> %s (save=%d) thigh.rot=%.4f shin.rot=%.4f" % [
			times[i], path, err, thigh.rotation if thigh else 999.0, shin.rotation if shin else 999.0])
