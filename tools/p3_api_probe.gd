extends Node2D
## P3 API 探测 v2：找出驱动 Bone2D 的正确方式
var _done := false

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	var holder := Node2D.new()
	holder.name = "Holder"
	add_child(holder)
	var skel := Skeleton2D.new()
	skel.name = "Skel"
	holder.add_child(skel)
	var b0 := Bone2D.new()
	b0.name = "BoneRoot"
	skel.add_child(b0)
	var player := AnimationPlayer.new()
	player.name = "Anim"
	holder.add_child(player)

	print("[API] player root_node=", player.root_node, " resolved=", player.get_node(player.root_node).name if player.root_node != NodePath(".") else ".")

	# 方案 A: VALUE 轨道，从 Holder 算起路径
	var anim := Animation.new()
	anim.length = 1.0
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, "Skel/BoneRoot:rotation")
	anim.track_insert_key(t, 0.0, 0.0)
	anim.track_insert_key(t, 0.5, 0.8)
	anim.track_insert_key(t, 1.0, 0.0)
	var lib := AnimationLibrary.new()
	lib.add_animation("spin", anim)
	player.add_animation_library("", lib)

	# 验证节点路径可解析
	var resolved := get_node_or_null("Holder/" + str(anim.track_get_path(t)))
	print("[API] track path=", anim.track_get_path(t), " resolved_from_self=", resolved)

	# 直接 seek 测试（不 play，避免 play 内部 reset）
	player.play("spin")
	player.seek(0.5, true)
	await get_tree().process_frame
	await get_tree().process_frame
	print("[API] A VALUE seek0.5: b0.rotation=", b0.rotation, " (expect 0.8)")

	# 方案 B：确认 animation 是否真的在跑
	player.seek(0.25, true)
	await get_tree().process_frame
	print("[API] B VALUE seek0.25: b0.rotation=", b0.rotation, " (expect ~0.4)")

	# 方案 C：直接设 b0.rotation 验证骨骼 transform 是否可用
	b0.rotation = 0.8
	await get_tree().process_frame
	print("[API] C manual b0.rotation=0.8 ok=", absf(b0.rotation - 0.8) < 0.01)

	# 方案 D: 用 Skeleton2D 内置 set_bone_pose_rotation? 探 API
	print("[API] Skeleton2D has set_bone_pose_rotation=", "set_bone_pose_rotation" in skel)
	print("[API] Skeleton2D methods containing 'bone':")
	for m in skel.get_method_list():
		if m.name.contains("bone") and (m.name.contains("pose") or m.name.contains("rotation")):
			print("[API]   ", m.name)

	# 方案 E: track 用相对 player 的路径
	var anim2 := Animation.new()
	anim2.length = 1.0
	var t2 := anim2.add_track(Animation.TYPE_VALUE)
	anim2.track_set_path(t2, "../Skel/BoneRoot:rotation")
	anim2.track_insert_key(t2, 0.0, 0.0)
	anim2.track_insert_key(t2, 0.5, 1.2)
	lib.add_animation("spin2", anim2)
	player.seek(0.0, true)
	player.play("spin2")
	player.seek(0.5, true)
	await get_tree().process_frame
	print("[API] E ../ path seek0.5: b0.rotation=", b0.rotation, " (expect 1.2)")

	_done = true
	print("[API] === DONE ===")
	get_tree().quit()
