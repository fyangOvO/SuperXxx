extends Node
## 場景氛圍框架探针：验证 7 主题 x 5 槽位 id 查询、素材注册、SceneAmbient 铺设。

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var ids := ThemeCombat.theme_ids()
	var slots := ThemeCombat.ambient_slots()
	var missing: Array[String] = []
	for tid in ids:
		for slot in slots:
			var fx_id := ThemeCombat.ambient_id(tid, slot)
			if fx_id.is_empty() or not Fx.has_effect(fx_id):
				missing.append(fx_id)
	# 实际铺设一个主题的 SceneAmbient
	ThemeCombat.set_current("modern_forest")
	var amb := SceneAmbient.new()
	add_child(amb)
	var placed := amb.build("modern_forest")
	var sky_ok := amb.get_node("SkyAmbient").get_child_count()
	var prop_ok := amb.get_node("PropAmbient").get_child_count()
	print("AMBPROBE themes=%d slots=%d missing=%s placed=%d sky=%d prop=%d" % [
		ids.size(), slots.size(), str(missing), placed, sky_ok, prop_ok])
	amb.queue_free()
	get_tree().quit(0 if missing.is_empty() and placed == 5 else 1)
