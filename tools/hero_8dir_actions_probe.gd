extends Node3D
## 英雄 8 向 × 4 動作整圖表全覆蓋探針：
## 驗證 32 張表存在、各方向 hero.gd 能按 _facing 取到正確表、幀數=8、行走/動作切換不報錯。

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const ACTS := ["idle", "attack", "hurt", "dead"]

var fails := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("[OK] ", label)
	else:
		fails += 1
		print("[FAIL] ", label)


func _ready() -> void:
	var hero := Hero.new()
	add_child(hero)
	hero.set_physics_process(false)
	var sp: Sprite3D = (hero.get("_rig") as HeroRig).part("body")

	# 1) 32 張表全部資源存在且為 4096×576
	var loaded := {}
	for d in DIRS:
		for a in ACTS:
			var path := "res://assets/sprites/hero_%s_%s.png" % [a, d]
			check(ResourceLoader.exists(path), "%s exists" % path)
			if ResourceLoader.exists(path):
				var tex: Texture2D = load(path) as Texture2D
				loaded[a + "_" + d] = tex
				check(tex.get_width() == 4096 and tex.get_height() == 576,
					"%s size 4096x576 (%dx%d)" % [path, tex.get_width(), tex.get_height()])

	# 2) 每方向 _refresh_parts + idle 取表正確、hframes=8
	for d in DIRS:
		hero.set("_facing", d)
		hero.set("velocity", Vector3.ZERO)
		hero.set("_action", "")
		hero.call("_refresh_parts")
		hero.call("_animate", 0.05)
		check(sp.texture != null and sp.texture.resource_path.ends_with("hero_idle_%s.png" % d),
			"%s idle texture -> hero_idle_%s.png" % [d, d])
		check(sp.hframes == 8, "%s idle hframes=8 (%d)" % [d, sp.hframes])

	# 3) 每方向 _play_action 三動作取表正確（attack/hurt/dead）
	for d in DIRS:
		for a in ["attack", "hurt", "dead"]:
			hero.set("_facing", d)
			hero.set("_action", "")
			var ok: bool = bool(hero.call("_play_action", a))
			check(ok, "%s _play_action(%s) returns true" % [d, a])
			check(sp.texture != null and sp.texture.resource_path.ends_with("hero_%s_%s.png" % [a, d]),
				"%s %s texture -> hero_%s_%s.png" % [d, a, a, d])

	# 4) 死亡保持：8 向 dead 播 1.2s 後停在 F7、_action 仍為 dead
	for d in DIRS:
		hero.set("_facing", d)
		hero.set("_action", "")
		hero.set("hp", 0.0)
		hero.call("_play_action", "dead")
		for i in 14:
			hero.call("_tick_dead", 0.1)
		check(hero.get("_action") == "dead", "%s dead action holds" % d)
		check(sp.frame == 7, "%s dead holds at F7 (%d)" % [d, sp.frame])

	# 5) 復活：任意方向 revive 清狀態、回 idle 表
	for d in ["N", "W", "SW"]:
		hero.set("_facing", d)
		hero.call("revive")
		check(hero.get("_action") == "", "%s revive clears action" % d)
		check(sp.texture != null and sp.texture.resource_path.ends_with("hero_idle_%s.png" % d),
			"%s revive -> idle texture" % d)

	print("[8DIR] fails=%d" % fails)
	get_tree().quit(0 if fails == 0 else 1)
