extends Node2D
## P3 全量：把 assets/anim/*.tres 的 8 個 3D 動畫批量轉成 Skeleton2D VALUE 軌道。
## 轉換公式由 P3 單動畫原型實測鎖定（見 design/route-b-p3-rig-report.md S3）：
##   位移 v2 = Vector2(v3.x, -v3.y) / 0.018 * 0.5
##   旋轉 angle2 = -2*atan2(q.z, q.w)（3D y-up 逆時針+ → 2D y-down 順時針+）
##   軌道路徑 Skeleton3D:bone → Skeleton2D/<嵌套路徑>:position|rotation
## headless 運行，跑完 get_tree().quit()，輸出到 assets/anim_iso/。
## 註：本檔的 Vector3 僅用於讀取 3D 源動畫的位移關鍵幀，輸出全為 2D Vector2 / float 軌道，
## 屬合法 3D→2D 轉換鏈（assets/anim/*.tres 為工具鏈源資料，依工程基準保留），非遺留解析錯誤。

const PIXELS_PER_UNIT := 1.0 / 0.018
const SPRITE_SCALE := 0.5
const SRC_DIR := "res://assets/anim/"
const DST_DIR := "res://assets/anim_iso/"
const ANIMS := ["hero_attack", "hero_attack_melee", "hero_attack_wave", "hero_dead",
	"hero_guard", "hero_hurt", "hero_idle", "hero_walk"]

## 骨骼嵌套路徑 [name, parent]，與 hero_rig.gd BONES 一致
const BONE_TREE := [
	["root", ""], ["spine", "root"], ["chest", "spine"], ["head", "chest"],
	["arm_l", "chest"], ["forearm_l", "arm_l"], ["hand_l", "forearm_l"],
	["arm_r", "chest"], ["forearm_r", "arm_r"], ["hand_r", "forearm_r"],
	["thigh_l", "root"], ["shin_l", "thigh_l"], ["foot_l", "shin_l"],
	["thigh_r", "root"], ["shin_r", "thigh_r"], ["foot_r", "shin_r"],
]

var _bone_paths := {}   # bone_name → "Skeleton2D/root/..."（相對 scene root）
var _pass := 0
var _fail := 0


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	_build_bone_paths()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DST_DIR))
	for action in ANIMS:
		_convert(action)
	print("[CONV] === RESULT PASS=%d FAIL=%d ===" % [_pass, _fail])
	get_tree().quit()


func _build_bone_paths() -> void:
	for entry in BONE_TREE:
		var bname: String = entry[0]
		var pname: String = entry[1]
		if pname == "":
			_bone_paths[bname] = "Skeleton2D/" + bname
		else:
			_bone_paths[bname] = _bone_paths[pname] + "/" + bname


func _convert(action: String) -> void:
	var src_path := SRC_DIR + action + ".tres"
	if not ResourceLoader.exists(src_path):
		print("[CONV][FAIL] 缺源檔 ", src_path)
		_fail += 1
		return
	var src := load(src_path) as Animation
	if src == null:
		print("[CONV][FAIL] 載入失敗 ", src_path)
		_fail += 1
		return

	var out := Animation.new()
	out.length = src.length
	out.loop_mode = src.loop_mode
	var n_pos := 0
	var n_rot := 0
	var conv_values := 0

	for ti in src.get_track_count():
		var p3 := str(src.track_get_path(ti))
		var colon := p3.find(":")
		if colon < 0:
			continue
		var bname := p3.substr(colon + 1)
		## hero_attack 用舊命名 arm/forearm（無左右），別名到右臂。
		if bname == "arm":
			bname = "arm_r"
		elif bname == "forearm":
			bname = "forearm_r"
		if not _bone_paths.has(bname):
			print("[CONV][WARN] 未知骨骼軌道 ", bname, " in ", action)
			continue
		var base: String = _bone_paths[bname]
		var ttype := src.track_get_type(ti)
		var key_count := src.track_get_key_count(ti)

		if ttype == Animation.TYPE_POSITION_3D:
			var t := out.add_track(Animation.TYPE_VALUE)
			out.track_set_path(t, base + ":position")
			out.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
			for k in key_count:
				var v3 := src.track_get_key_value(ti, k) as Vector3
				var v2 := Vector2(v3.x * PIXELS_PER_UNIT, -v3.y * PIXELS_PER_UNIT) * SPRITE_SCALE
				out.track_insert_key(t, src.track_get_key_time(ti, k), v2)
				conv_values += 1
			n_pos += 1

		elif ttype == Animation.TYPE_ROTATION_3D:
			var t := out.add_track(Animation.TYPE_VALUE)
			out.track_set_path(t, base + ":rotation")
			out.value_track_set_update_mode(t, Animation.UPDATE_CONTINUOUS)
			for k in key_count:
				var q := src.track_get_key_value(ti, k) as Quaternion
				var angle2 := -2.0 * atan2(q.z, q.w)
				out.track_insert_key(t, src.track_get_key_time(ti, k), angle2)
				conv_values += 1
			n_rot += 1

	var lib := AnimationLibrary.new()
	lib.add_animation(action, out)
	## 直接存 Animation 資源（與原 assets/anim/*.tres 同型別），供 rig 載入。
	var err := ResourceSaver.save(out, DST_DIR + action + ".tres")
	var ok := err == OK and out.get_track_count() == src.get_track_count() and conv_values > 0
	if ok:
		_pass += 1
	else:
		_fail += 1
	print("[CONV][%s] %-20s 軌道 %d→%d (pos=%d rot=%d) values=%d save=%d" % [
		"PASS" if ok else "FAIL", action, src.get_track_count(), out.get_track_count(),
		n_pos, n_rot, conv_values, err])
