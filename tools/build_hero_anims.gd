extends SceneTree
## 一次性工具：產生 3D 源動畫 assets/anim/*.tres（TYPE_POSITION_3D / TYPE_ROTATION_3D）。
## 屬離線工具鏈輸入：執行時不讀取，由 tools/rig_converter.gd 轉成 2D assets/anim_iso/*.tres 供 HeroRig 使用。
## 此處 Vector3 / Quaternion 為 3D Animation 資源的真實資料型別，非 3D→2D 遷移遺留的解析錯誤；
## 依工程基準保留工具鏈源資料，不改為 Vector2。

const OUT := "res://assets/anim/"


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	_save("idle", _idle())
	_save("walk", _walk())
	_save("attack_melee", _attack_melee())
	_save("attack_wave", _attack_wave())
	_save("hurt", _hurt())
	_save("guard", _guard())
	_save("dead", _dead())
	quit()


func _idle() -> Animation:
	## 呼吸：胸口與手腕微動，兩秒一循環。
	var anim := _looped(2.0)
	_rot(anim, "chest", [0.0, 1.0, 2.0], [0.0, 0.035, 0.0])
	_rot(anim, "head", [0.0, 1.0, 2.0], [0.0, -0.025, 0.0])
	_rot(anim, "arm_r", [0.0, 1.0, 2.0], [0.0, -0.04, 0.0])
	_rot(anim, "arm_l", [0.0, 1.0, 2.0], [0.0, 0.04, 0.0])
	_pos(anim, "root", [0.0, 1.0, 2.0], [Vector3.ZERO, Vector3(0, 0.015, 0), Vector3.ZERO])
	return anim


func _walk() -> Animation:
	## 俯視走路：重心上下彈 + 左右腿交替 + 手臂前後小擺，四段一循環。
	var anim := _looped(0.66)
	var bob: Array = [0.0, 0.08, 0.165, 0.25, 0.33, 0.415, 0.5, 0.58, 0.66]
	var up: Array = [0.0, 0.03, 0.06, 0.04, 0.0, 0.03, 0.06, 0.04, 0.0]
	_pos(anim, "root", bob, _offsets(up))
	_rot(anim, "thigh_l", bob, [0.0, -0.16, -0.28, -0.18, 0.0, 0.16, 0.26, 0.16, 0.0])
	_rot(anim, "thigh_r", bob, [0.0, 0.16, 0.26, 0.16, 0.0, -0.16, -0.28, -0.18, 0.0])
	_rot(anim, "shin_l", bob, [0.10, 0.22, 0.34, 0.24, 0.10, 0.04, 0.02, 0.04, 0.10])
	_rot(anim, "shin_r", bob, [0.10, 0.04, 0.02, 0.04, 0.10, 0.22, 0.34, 0.24, 0.10])
	_rot(anim, "arm_l", bob, [0.0, 0.22, 0.34, 0.22, 0.0, -0.22, -0.34, -0.22, 0.0])
	_rot(anim, "arm_r", bob, [0.0, -0.22, -0.34, -0.22, 0.0, 0.22, 0.34, 0.22, 0.0])
	_rot(anim, "chest", bob, [0.0, -0.04, -0.07, -0.04, 0.0, 0.04, 0.07, 0.04, 0.0])
	return anim


func _attack_melee() -> Animation:
	## 近戰：起手拉後 → 大幅揮出 → 收勢。
	var anim := Animation.new()
	anim.length = 0.42
	_rot(anim, "root", [0.0, 0.10, 0.20, 0.42], [0.0, -0.10, 0.16, 0.0])
	_rot(anim, "chest", [0.0, 0.10, 0.20, 0.42], [0.0, -0.26, 0.34, 0.0])
	_rot(anim, "head", [0.0, 0.10, 0.20, 0.42], [0.0, 0.14, -0.16, 0.0])
	_rot(anim, "arm_r", [0.0, 0.10, 0.20, 0.42], [-0.85, -1.55, 0.95, 0.0])
	_rot(anim, "forearm_r", [0.0, 0.10, 0.20, 0.42], [-0.55, -0.80, 0.35, 0.0])
	_rot(anim, "arm_l", [0.0, 0.10, 0.20, 0.42], [0.0, 0.30, -0.35, 0.0])
	return anim


func _attack_wave() -> Animation:
	## 劍氣：小幅前刺後推，把劍尖對準目標方向。
	var anim := Animation.new()
	anim.length = 0.30
	_rot(anim, "root", [0.0, 0.08, 0.16, 0.30], [0.0, -0.06, 0.10, 0.0])
	_rot(anim, "chest", [0.0, 0.08, 0.16, 0.30], [0.0, -0.12, 0.16, 0.0])
	_rot(anim, "arm_r", [0.0, 0.08, 0.16, 0.30], [-0.35, -0.55, 0.20, 0.0])
	_rot(anim, "forearm_r", [0.0, 0.08, 0.16, 0.30], [-0.20, -0.30, 0.10, 0.0])
	return anim


func _hurt() -> Animation:
	var anim := Animation.new()
	anim.length = 0.34
	_rot(anim, "root", [0.0, 0.05, 0.14, 0.34], [0.0, 0.22, -0.07, 0.0])
	_rot(anim, "spine", [0.0, 0.05, 0.14, 0.34], [0.0, 0.40, -0.12, 0.0])
	_rot(anim, "chest", [0.0, 0.05, 0.14, 0.34], [0.0, 0.26, -0.08, 0.0])
	_rot(anim, "head", [0.0, 0.05, 0.14, 0.34], [0.0, 0.45, -0.14, 0.0])
	return anim


func _guard() -> Animation:
	## 預留防禦姿勢：半蹲、側身、兩臂內收。等防禦機制做實再拉長成持續狀態。
	var anim := _looped(2.0)
	_pos(anim, "root", [0.0, 2.0], [Vector3(0, -0.07, 0), Vector3(0, -0.07, 0)])
	_rot(anim, "chest", [0.0, 2.0], [0.22, 0.22])
	_rot(anim, "head", [0.0, 2.0], [-0.12, -0.12])
	_rot(anim, "arm_r", [0.0, 2.0], [-0.95, -0.90])
	_rot(anim, "forearm_r", [0.0, 2.0], [-1.10, -1.05])
	_rot(anim, "arm_l", [0.0, 2.0], [0.95, 0.90])
	_rot(anim, "forearm_l", [0.0, 2.0], [1.10, 1.05])
	return anim


func _dead() -> Animation:
	var anim := Animation.new()
	anim.length = 0.55
	_rot(anim, "root", [0.0, 0.30, 0.55], [0.0, 0.90, 1.35])
	_pos(anim, "root", [0.0, 0.30, 0.55], [Vector3.ZERO, Vector3(0, -0.18, 0), Vector3(0, -0.38, 0)])
	_rot(anim, "chest", [0.0, 0.30, 0.55], [0.0, -0.20, -0.30])
	_rot(anim, "head", [0.0, 0.30, 0.55], [0.0, -0.15, -0.25])
	return anim


func _looped(length: float) -> Animation:
	var anim := Animation.new()
	anim.length = length
	anim.loop_mode = Animation.LOOP_LINEAR
	return anim


func _offsets(heights: Array) -> Array:
	var out: Array = []
	for height in heights:
		out.append(Vector3(0, height, 0))
	return out


func _rot(anim: Animation, bone: String, times: Array, angles: Array) -> void:
	var track := anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(track, NodePath("Skeleton3D:" + bone))
	for i in times.size():
		anim.rotation_track_insert_key(track, times[i], Quaternion(Vector3(0, 0, 1), angles[i]))


func _pos(anim: Animation, bone: String, times: Array, offsets: Array) -> void:
	## 姿態的位置軌道是「絕對值」，所以要把該骨的 rest 原點加回去，否則骨頭會掉回原點。
	var track := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(track, NodePath("Skeleton3D:" + bone))
	var rest := _rest_origin(bone)
	for i in times.size():
		anim.position_track_insert_key(track, times[i], rest + offsets[i])


func _rest_origin(bone: String) -> Vector3:
	var origin := Vector3.ZERO
	var current := bone
	while current != "":
		var data: Array = HeroRig.BONES[current]
		origin += data[1]
		current = data[0]
	return origin


func _save(name: String, anim: Animation) -> void:
	var path := OUT + "hero_" + name + ".tres"
	var error := ResourceSaver.save(anim, path)
	print("%s -> %s" % [path, "OK" if error == OK else str(error)])
