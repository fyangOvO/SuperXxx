extends Node
## P2 技能执行层探针：充能/冷却/恢复、Q 实际命中扣血、E 生成弹体、技能目录 id。
## 用法：godot --headless --path <proj> res://tools/skill_runtime_probe.tscn --quit-after 300

const DummyEnemy = preload("res://tools/skill_runtime_dummy_enemy.gd")

var fails := 0
var total := 0


func check(cond: bool, label: String) -> void:
	total += 1
	if cond:
		print("[OK] ", label)
	else:
		fails += 1
		print("[FAIL] ", label)


func count_projectiles() -> int:
	var n := 0
	for child in get_children():
		if child is Projectile:
			n += 1
	return n


func _ready() -> void:
	var rt := SkillRuntime.new()
	add_child(rt)
	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)

	check(rt.charges == SkillRuntime.MAX_CHARGES, "initial charges = max")
	check(rt.Q_COST == 1 and rt.E_COST == 2, "skill costs 1/2")
	check(rt.e_id(hero) == "skill_fireball", "no-element E falls back to fireball")
	hero.element = "雷"
	check(rt.e_id(hero) == "skill_lightning_bolt", "E follows current element")
	check(SkillFx.has(rt.Q_ID) and SkillFx.has(rt.e_id(hero)), "Q/E ids registered in catalog")

	var dummy := DummyEnemy.new()
	add_child(dummy)
	dummy.add_to_group("enemies")
	dummy.world_pos = hero.world_pos + Vector2(0.0, -1.0)  ## 默认 _aim 朝北，落在 Q 扇形内
	var hp_before := dummy.hp
	check(rt.cast("Q", hero), "Q cast succeeds")
	check(dummy.hit_calls == 1 and dummy.hp < hp_before, "Q damages enemy in arc")
	check(dummy.element_calls == 1 and dummy.knockback_calls == 1, "Q applies element + knockback")
	check(rt.charges == SkillRuntime.MAX_CHARGES - 1 and rt.cd_q > 0.0, "Q spends charge and starts cooldown")
	check(not rt.cast("Q", hero), "Q blocked while冷却中")
	rt.tick(rt.Q_CD + 0.01)
	check(rt.cd_q <= 0.0, "Q cooldown expires")
	check(rt.cast("Q", hero), "Q recast after cooldown")
	## Q_CD=5s 期间会自然回复 1 格充能：3 →(Q)2 →(tick 5s)+1=3 →(Q)2
	check(rt.charges == 2, "charges after two Q casts with regen = 2")

	rt.charges = 0
	check(not rt.cast("Q", hero) and not rt.cast("E", hero), "both skills blocked at 0 charge")
	rt.tick(rt.REGEN_SECONDS + 0.01)
	check(rt.charges == 1, "charge regenerates +1")

	rt.charges = SkillRuntime.MAX_CHARGES
	rt.cd_e = 0.0
	var shots_before := count_projectiles()
	check(rt.cast("E", hero), "E cast succeeds")
	check(count_projectiles() == shots_before + 1, "E spawns one projectile")
	check(rt.charges == 1 and rt.cd_e > 0.0, "E spends 2 charges and starts cooldown")
	check(not rt.cast("E", hero), "E blocked while冷却中")

	hero.alive = false
	rt.charges = SkillRuntime.MAX_CHARGES
	rt.cd_e = 0.0
	check(not rt.cast("E", hero), "dead hero cannot cast")

	print("=== SKILL RUNTIME PROBE: PASS=%d FAIL=%d TOTAL=%d ===" % [total - fails, fails, total])
