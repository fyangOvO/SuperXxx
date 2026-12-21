extends Node
## 森林狼動作狀態機探針：檢查 attack / hurt / death 的觸發、切表、幀推進與死亡回收。
## 在真實主場景中跑（有水晶當目標，狼會自己走動）。
## 若 assets/sprites/wolf_{attack,hurt,death}.png 不存在，會如實印出 fallback 狀態。

func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	var packed := load("res://scenes/main.tscn") as PackedScene
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var hero = main.get("hero")
	var base_pos: Vector3 = hero.global_position if hero != null else Vector3.ZERO
	var wolf := Enemy.new()
	main.add_child(wolf)
	wolf.global_position = base_pos + Vector3(3.0, 0, 2.5)
	wolf.setup(Enemy.WOLF, 1.0)
	wolf.max_hp = 99999.0
	wolf.hp = 99999.0
	await get_tree().process_frame
	await get_tree().process_frame
	var sp: Sprite3D = wolf.get("_sprite")
	print("[ACT] setup tex=", sp.texture.resource_path, " attack=", wolf.get("_wolf_attack_tex") != null,
		" hurt=", wolf.get("_wolf_hurt_tex") != null, " death=", wolf.get("_wolf_death_tex") != null)

	# --- hurt ---
	wolf.take_damage(10.0)
	await get_tree().create_timer(0.08).timeout
	var hurt_tex: String = sp.texture.resource_path
	var hurt_a := sp.frame
	await get_tree().create_timer(0.12).timeout
	var hurt_b := sp.frame
	var hurt_ok: bool = hurt_tex.ends_with("wolf_hurt.png")
	print("[ACT] hurt: tex=", hurt_tex, " hframes=", sp.hframes, " frames ", hurt_a, "->", hurt_b,
		" ok=", hurt_ok)
	await get_tree().create_timer(0.35).timeout
	if hurt_ok:
		print("[ACT] hurt ended -> tex=", sp.texture.resource_path)

	# --- attack ---
	wolf.call("_wolf_trigger_attack")
	await get_tree().create_timer(0.08).timeout
	var atk_tex: String = sp.texture.resource_path
	var atk_a := sp.frame
	await get_tree().create_timer(0.15).timeout
	var atk_b := sp.frame
	var atk_ok: bool = atk_tex.ends_with("wolf_attack.png")
	print("[ACT] attack: tex=", atk_tex, " hframes=", sp.hframes, " frames ", atk_a, "->", atk_b, " ok=", atk_ok)
	await get_tree().create_timer(0.4).timeout
	if atk_ok:
		print("[ACT] attack ended -> tex=", sp.texture.resource_path, " hframes=", sp.hframes)

	# --- death ---
	var in_group_before := wolf.is_in_group("enemies")
	wolf.take_damage(999999.0)
	await get_tree().create_timer(0.1).timeout
	var alive_after := is_instance_valid(wolf)
	if alive_after:
		var death_tex: String = sp.texture.resource_path
		var df_a := sp.frame
		await get_tree().create_timer(0.2).timeout
		var df_b := sp.frame
		print("[ACT] death: dying=", wolf.get("_dying"), " tex=", death_tex, " hframes=", sp.hframes,
			" frames ", df_a, "->", df_b, " group_before=", in_group_before,
			" still_in_group=", wolf.is_in_group("enemies"),
			" ok=", death_tex.ends_with("wolf_death.png"))
		await get_tree().create_timer(1.0).timeout
		print("[ACT] death freed after timer: ", not is_instance_valid(wolf))
	else:
		print("[ACT] death: freed immediately (fallback path)")
	get_tree().quit()
