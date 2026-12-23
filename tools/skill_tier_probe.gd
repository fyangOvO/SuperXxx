extends Node
## 驗證技能分級：13 條線 × 3 級的數量/體積/傷害遞增、素材註冊、升級卡與播放。

func _ready() -> void:
	var rt := SkillRuntime.new()
	var lines: Array = rt.lines()
	var ok := lines.size() == 13
	var missing: Array = []
	for line in lines:
		var prev_count := 0
		var prev_scale := 0.0
		var prev_dmg := 0.0
		for tier in [1, 2, 3]:
			var info: Dictionary = rt.tier_info(String(line), tier)
			if info.is_empty():
				ok = false
				continue
			var count := int(info.get("count", 1))
			var scale := float(info.get("scale", 1.0))
			var dmg := float(info.get("damage", 1.0))
			if tier > 1 and (count < prev_count or scale <= prev_scale or dmg <= prev_dmg):
				ok = false
			prev_count = count
			prev_scale = scale
			prev_dmg = dmg
			var id := str(info.get("id", ""))
			if not Fx.has_effect(id) or not SkillFx.has(id):
				missing.append(id)
				ok = false

	var before := rt.level("fire")
	rt.upgrade("fire")
	rt.upgrade("fire")
	rt.upgrade("fire")
	if before != 1 or rt.level("fire") != 3 or not rt.maxed("fire"):
		ok = false

	var rng := RandomNumberGenerator.new()
	var offers: Array = Cards.draw(3, rng, 4, rt)
	var has_upgrade := false
	for card in offers:
		if (card as Dictionary).has("upgrade"):
			has_upgrade = true
	if not has_upgrade:
		ok = false

	var sprite := SkillFx.play("tier_fire_3", Vector2.ZERO, 1.0)
	if sprite == null:
		ok = false
	print("PROBE lines=%d missing=%s upgrade_card=%s play=%s ok=%s" % [
		lines.size(), str(missing), has_upgrade, sprite != null, ok
	])
	get_tree().quit(0 if ok else 1)
