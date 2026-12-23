extends Node
## 驗證 SkillFx 目錄與 Fx manifest 是否成功載入、能否實際實例化特效節點。

func _ready() -> void:
	var manifest_count := 0
	var fx := get_node_or_null("/root/Fx")
	if fx != null:
		manifest_count = (fx.get("_sprite_effects") as Dictionary).size()
	var skill_count := SkillFx.ids().size()
	print("PROBE manifest=%d skills=%d" % [manifest_count, skill_count])
	for id in ["skill_slash_crescent", "skill_fireball", "boss_big_explosion", "mob_claw_upgrade", "ui_level_up"]:
		print("PROBE has %s = %s" % [id, SkillFx.has(id)])
	var sprite := SkillFx.play("skill_slash_crescent", Vector2.ZERO, 1.0)
	print("PROBE play = %s" % (sprite != null))
	get_tree().quit(0 if skill_count >= 64 and sprite != null else 1)
