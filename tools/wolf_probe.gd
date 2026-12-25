extends Node
## 森林狼 2D 接入探针：在主场景实战环境下验证
## 1) 属性（真透明精灵表 / hframes=8 / WOLF_SCALE / WOLF_OFFSET_Y / 原色不染色）
## 2) 行为：走动切 wolf_walk、晕眩速度归零切回 wolf_idle、逐帧推进、解除后恢复 walk
## 3) 等角基线对齐与非狼敌人（boar 正式表模式）不受 wolf 分支影响

var _pass := 0
var _fail := 0


func check(ok: bool, label: String) -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		print("[FAIL] ", label)


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var hero: Hero = main.get("hero")
	var base_pos: Vector2 = hero.world_pos if hero != null else Vector2.ZERO

	var wolf := Enemy.new()
	main.add_child(wolf)
	wolf.set_world_pos(base_pos + Vector2(2.4, 1.0))
	wolf.setup(Enemy.WOLF, 1.0)
	# 探针用：加血避免在检查期间被箭塔打死；关闭自动物理以确定性推进动画
	wolf.max_hp = 99999.0
	wolf.hp = 99999.0
	# 隔離主場景箭塔／守衛自動選敵，避免外部 hurt 干擾狀態機斷言
	wolf.remove_from_group("enemies")
	wolf.set_physics_process(false)
	await get_tree().process_frame

	var sp: Sprite2D = wolf.get("_sprite") as Sprite2D
	check(sp != null, "wolf sprite is Sprite2D")
	check(wolf._wolf and not wolf._use_sheet, "wolf uses dedicated 2D branch")
	check(wolf.global_position.is_equal_approx(Iso.view_pos(wolf.world_pos)), "wolf isometric view_pos")
	check(sp.texture != null and sp.texture.resource_path.ends_with("wolf_idle.png"), "initial wolf_idle texture")
	check(sp.hframes == 8 and sp.vframes == 1, "idle hframes=8 vframes=1")
	check(sp.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "nearest texture filter")
	check(absf(sp.scale.x - Enemy.WOLF_SCALE) < 0.0001 and absf(sp.scale.y - Enemy.WOLF_SCALE) < 0.0001,
		"WOLF_SCALE=0.22")
	check(absf(sp.offset.x) < 0.001 and absf(sp.offset.y - Enemy.WOLF_OFFSET_Y) < 0.001,
		"WOLF_OFFSET_Y=-55 baseline offset")
	check(sp.modulate == Color.WHITE, "wolf unmodified colour")
	print("[WOLF] tex=", sp.texture.resource_path, " hframes=", sp.hframes, " vframes=", sp.vframes,
		" scale=", sp.scale, " offset=", sp.offset, " modulate=", sp.modulate,
		" filter=", sp.texture_filter)

	# 三態表存在且尺寸 / 幀數橫排一致（walk 8、attack 5、hurt 4、death 4）
	var expected_frames := {"attack": 5, "hurt": 4, "death": 4}
	for state in ["attack", "hurt", "death"]:
		var tex: Texture2D = wolf.get("_wolf_%s_tex" % state) as Texture2D
		check(tex != null, "wolf_%s.png loaded" % state)
		if tex != null:
			var fw := int(expected_frames[state]) * 768
			check(tex.get_width() == fw and tex.get_height() == 768,
				"wolf_%s.png %dx768" % [state, fw])
	check(Enemy.WOLF_ATTACK_FX == "mob_claw", "wolf attack fx = mob_claw (melee claw)")
	check(absf(Enemy.WOLF_ATTACK_FX_SCALE - 0.55) < 0.001, "wolf attack fx scale = 0.55")

	# 走動 → wolf_walk，幀推進
	wolf._velocity = Vector2(4.0, 0.0)
	wolf._animate_wolf(0.1)
	var walk_tex: String = sp.texture.resource_path
	var f_a := sp.frame
	wolf._animate_wolf(0.1)
	var f_b := sp.frame
	check(walk_tex.ends_with("wolf_walk.png"), "moving -> wolf_walk.png")
	check(sp.hframes == 8, "walk hframes=8")
	check(f_a != f_b, "walk frame advanced %d->%d" % [f_a, f_b])
	print("[WOLF] moving: tex=", walk_tex, " frames ", f_a, "->", f_b)

	# 暈眩 → 速度歸零 → 切回 wolf_idle 並逐幀
	wolf.apply_element("雷")
	check(wolf._stun_left > 0.0, "stun applied")
	wolf._velocity = Vector2.ZERO
	wolf._animate_wolf(0.1)
	var idle_tex: String = sp.texture.resource_path
	var g_a := sp.frame
	wolf._animate_wolf(0.2)
	var g_b := sp.frame
	check(idle_tex.ends_with("wolf_idle.png"), "stunned -> wolf_idle.png")
	check(sp.hframes == 8, "idle hframes=8")
	check(g_a != g_b, "idle frame advanced %d->%d" % [g_a, g_b])
	print("[WOLF] stunned/idle: tex=", idle_tex, " frames ", g_a, "->", g_b)

	# 暈眩結束後恢復走動 → 應切回 wolf_walk
	wolf._tick_status(0.6)
	check(wolf._stun_left <= 0.0, "stun expired")
	wolf._velocity = Vector2(4.0, 0.0)
	wolf._animate_wolf(0.1)
	check(sp.texture.resource_path.ends_with("wolf_walk.png"), "recovered -> wolf_walk.png")
	print("[WOLF] recovered: tex=", sp.texture.resource_path)

	# 非狼敵人（boar 正式表模式）不受 wolf 分支影響
	var boar := Enemy.new()
	main.add_child(boar)
	boar.set_world_pos(base_pos + Vector2(-3.0, 1.4))
	boar.setup(Enemy.BOAR, 1.0)
	boar.remove_from_group("enemies")
	boar.set_physics_process(false)
	var bs: Sprite2D = boar.get("_sprite") as Sprite2D
	check(boar._use_sheet and not boar._wolf, "boar uses sheet mode, wolf branch untouched")
	check(bs.texture != null and bs.texture.resource_path.ends_with("boar_idle.png"), "boar_idle.png")
	check(bs.hframes == 8 and bs.modulate == Color.WHITE, "boar hframes=8 unmodified")
	print("[BOAR] tex=", bs.texture.resource_path, " hframes=", bs.hframes,
		" scale=", bs.scale, " modulate=", bs.modulate)

	print("RESULT PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(0 if _fail == 0 else 1)
