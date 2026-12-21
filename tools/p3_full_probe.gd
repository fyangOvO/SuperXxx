extends Node2D
## P3 全量回歸：2D HeroRig 實例化 + 8 動畫載入 + 部件掛載 + 動畫驱动骨骼数值自检。

var _pass := 0
var _fail := 0

func _check(name: String, ok: bool, detail: String) -> void:
	if ok: _pass += 1
	else: _fail += 1
	print("[P3F][%s] %s | %s" % ["PASS" if ok else "FAIL", name, detail])

func _ready() -> void:
	call_deferred("run")

func run() -> void:
	var rig: Node2D = load("res://scenes/hero_rig.tscn").instantiate() as Node2D
	add_child(rig)
	await get_tree().process_frame

	_check("rig 是 Node2D", rig is Node2D, str(rig.get_class()))
	var skel: Skeleton2D = rig.get_node_or_null("Skeleton2D") as Skeleton2D
	_check("Skeleton2D 存在", skel != null, "null" if skel == null else "ok")
	_check("骨骼數=16", skel != null and skel.get_bone_count() == 16,
		"count=%d" % (skel.get_bone_count() if skel else -1))
	var anim: AnimationPlayer = rig.get_node_or_null("AnimationPlayer") as AnimationPlayer
	_check("AnimationPlayer 存在", anim != null, "null" if anim == null else "ok")
	var lib := anim.get_animation_library("") if anim != null else null
	var expected := ["idle", "walk", "attack", "attack_melee", "attack_wave", "hurt", "guard", "dead"]
	var loaded := 0
	for a in expected:
		if lib != null and lib.has_animation(a):
			loaded += 1
	_check("8 動畫全部載入", loaded == 8, "loaded=%d/8" % loaded)

	# 部件掛載：part() 應回傳 Sprite2D
	var body := rig.part("body") as Sprite2D
	var torso := rig.part("torso") as Sprite2D
	var wield := rig.part("wield") as Sprite2D
	_check("body 部件", body != null, "null" if body == null else "ok")
	_check("torso 部件", torso != null, "null" if torso == null else "ok")
	_check("wield 部件", wield != null, "null" if wield == null else "ok")

	# 整圖 body 自動縮放：給一張 8 向整圖，檢查 scale < 1 且 offset 生效
	if body != null:
		var tex := load("res://assets/sprites/hero_walk_S.png") as Texture2D
		body.texture = tex
		body.hframes = 8
		rig._apply_flat_body(body, tex)
		_check("整圖 scale<1", body.scale.x < 1.0 and body.scale.x > 0.0, "scale=%s" % str(body.scale))
		_check("整圖 offset 生效", body.offset.y < 0.0, "offset=%s" % str(body.offset))

	# 動畫驱动骨骼：walk seek 到 t=0.165，thigh_l.rotation 應非 0
	if skel != null and lib != null and lib.has_animation("walk"):
		anim.play("walk")
		anim.seek(0.165, true)
		await get_tree().process_frame
		var thigh: Bone2D = rig.get_node_or_null("Skeleton2D/root/thigh_l") as Bone2D
		_check("walk 驱动 thigh_l 旋轉", thigh != null and absf(thigh.rotation) > 0.01,
			"rot=%.4f" % (thigh.rotation if thigh else 999.0))

	print("[P3F] === RESULT PASS=%d FAIL=%d ===" % [_pass, _fail])
	get_tree().quit()
