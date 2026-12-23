extends Node
## 在主場景裡實際施放 Q/E/R，確認分級技能不會產生執行期錯誤。
## 不使用 await，避免主場景的面板/主題選擇流程阻塞探針。

func _ready() -> void:
	var scene := load("res://scenes/main.tscn") as PackedScene
	if scene == null:
		print("CASTPROBE scene=null")
		get_tree().quit(0)
		return
	var main := scene.instantiate()
	add_child(main)
	var rt = main.get("skill_runtime")
	var hero = main.get("hero")
	if rt == null or hero == null:
		print("CASTPROBE refs null rt=%s hero=%s" % [rt, hero])
		get_tree().quit(1)
		return
	rt.charges = 3
	var q: bool = bool(rt.cast("Q", hero))
	rt.charges = 3
	var e: bool = bool(rt.cast("E", hero))
	rt.charges = 3
	var r: bool = bool(rt.cast("R", hero))
	print("CASTPROBE q=%s e=%s r=%s hud=%s" % [q, e, r, str(rt.hud_text(hero)).substr(0, 60)])
	get_tree().quit(0 if q and e and r else 1)
