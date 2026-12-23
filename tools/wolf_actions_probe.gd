extends Node
## 森林狼動作狀態機探針：在真實主場景下檢查 idle / walk / attack / hurt / death 五態切換、
## 8 幀 hframes、基線偏移與死亡後 queue_free。只測接入與狀態機，不改戰鬥數值。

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
	wolf.set_world_pos(base_pos + Vector2(3.0, 2.5))
	wolf.setup(Enemy.WOLF, 1.0)
	wolf.max_hp = 99999.0
	wolf.hp = 99999.0
	# 隔離主場景箭塔／守衛自動選敵；關閉自動物理以手動確定性推進五態
	# 死亡 timer 由 SceneTree 獨立驅動
	wolf.remove_from_group("enemies")
	wolf.set_physics_process(false)
	await get_tree().process_frame

	var sp: Sprite2D = wolf.get("_sprite") as Sprite2D
	check(sp != null and sp is Sprite2D, "sprite is Sprite2D")
	check(absf(sp.scale.x - Enemy.WOLF_SCALE) < 0.0001, "WOLF_SCALE=0.22")
	check(absf(sp.offset.y - Enemy.WOLF_OFFSET_Y) < 0.001, "WOLF_OFFSET_Y=-55 baseline offset")
	check(wolf.get("_wolf_attack_tex") != null and wolf.get("_wolf_hurt_tex") != null
		and wolf.get("_wolf_death_tex") != null, "three state sheets loaded")
	print("[ACT] setup tex=", sp.texture.resource_path, " hframes=", sp.hframes,
		" scale=", sp.scale, " offset=", sp.offset,
		" attack=", wolf.get("_wolf_attack_tex") != null,
		" hurt=", wolf.get("_wolf_hurt_tex") != null,
		" death=", wolf.get("_wolf_death_tex") != null)

	# --- idle / walk ---
	check(sp.texture.resource_path.ends_with("wolf_idle.png"), "idle initial texture")
	check(wolf._wolf_anim == Enemy.WOLF_ANIM_IDLE and sp.hframes == 8, "idle anim + hframes=8")
	wolf._velocity = Vector2(4.0, 0.0)
	wolf._animate_wolf(0.1)
	var w_a := sp.frame
	wolf._animate_wolf(0.1)
	var w_b := sp.frame
	check(sp.texture.resource_path.ends_with("wolf_walk.png"), "walk -> wolf_walk.png")
	check(wolf._wolf_anim == Enemy.WOLF_ANIM_WALK and sp.hframes == 8, "walk anim + hframes=8")
	check(w_a != w_b, "walk frame advanced %d->%d" % [w_a, w_b])
	wolf._velocity = Vector2.ZERO
	wolf._animate_wolf(0.05)
	check(sp.texture.resource_path.ends_with("wolf_idle.png"), "idle restored")

	# --- attack ---
	wolf._wolf_trigger_attack()
	check(wolf._attack_left > 0.0, "attack triggered")
	wolf._animate_wolf(0.08)
	var atk_tex: String = sp.texture.resource_path
	var atk_a := sp.frame
	wolf._animate_wolf(0.15)
	var atk_b := sp.frame
	check(atk_tex.ends_with("wolf_attack.png"), "attack -> wolf_attack.png")
	check(wolf._wolf_anim == Enemy.WOLF_ANIM_ATTACK and sp.hframes == 8, "attack anim + hframes=8")
	check(atk_a != atk_b, "attack frame advanced %d->%d" % [atk_a, atk_b])
	print("[ACT] attack: tex=", atk_tex, " hframes=", sp.hframes, " frames ", atk_a, "->", atk_b)
	# 完整播放 0.667s 後回到 idle（計時歸零當幀仍播 attack，需再推進一幀）
	wolf._animate_wolf(0.5)
	wolf._animate_wolf(0.05)
	check(sp.texture.resource_path.ends_with("wolf_idle.png"), "attack ended -> idle")
	check(sp.hframes == 8, "idle hframes=8 after attack")

	# --- hurt ---
	wolf.take_damage(10.0)
	check(wolf.hp > 0.0 and wolf._hurt_left > 0.0, "hurt triggered")
	wolf._animate_wolf(0.08)
	var hurt_tex: String = sp.texture.resource_path
	var hurt_a := sp.frame
	wolf._animate_wolf(0.12)
	var hurt_b := sp.frame
	check(hurt_tex.ends_with("wolf_hurt.png"), "hurt -> wolf_hurt.png")
	check(wolf._wolf_anim == Enemy.WOLF_ANIM_HURT and sp.hframes == 8, "hurt anim + hframes=8")
	check(hurt_a != hurt_b, "hurt frame advanced %d->%d" % [hurt_a, hurt_b])
	print("[ACT] hurt: tex=", hurt_tex, " hframes=", sp.hframes, " frames ", hurt_a, "->", hurt_b)
	wolf._animate_wolf(0.5)
	wolf._animate_wolf(0.05)
	check(sp.texture.resource_path.ends_with("wolf_idle.png"), "hurt ended -> idle")

	# --- death ---
	wolf.add_to_group("enemies")
	var in_group_before := wolf.is_in_group("enemies")
	check(in_group_before, "in enemies group before death")
	wolf.take_damage(999999.0)
	check(wolf._dying, "dying flag set")
	check(not wolf.is_in_group("enemies"), "removed from enemies group")
	wolf._animate_wolf(0.08)
	var death_tex: String = sp.texture.resource_path
	var df_a := sp.frame
	wolf._animate_wolf(0.2)
	var df_b := sp.frame
	check(death_tex.ends_with("wolf_death.png"), "death -> wolf_death.png")
	check(wolf._wolf_anim == Enemy.WOLF_ANIM_DEATH and sp.hframes == 8, "death anim + hframes=8")
	check(df_a != df_b, "death frame advanced %d->%d" % [df_a, df_b])
	print("[ACT] death: dying=", wolf._dying, " tex=", death_tex, " hframes=", sp.hframes,
		" frames ", df_a, "->", df_b, " group_before=", in_group_before,
		" still_in_group=", wolf.is_in_group("enemies"))
	# 8 幀 / 10fps + 0.15s buffer = 0.95s，留 0.4s 裕量確認 queue_free
	await get_tree().create_timer(1.35).timeout
	check(not is_instance_valid(wolf), "wolf freed after death timer")

	print("RESULT PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(0 if _fail == 0 else 1)
