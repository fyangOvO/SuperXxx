extends Node2D
## 英雄 SE 向四動作（idle/attack/hurt/dead）整圖狀態機探針（路線 B 2D）：
## 驗證貼圖切換、幀數、2D 標定、播放時長、優先級、轉向回落、死亡保持、復活重置。
## 用法：godot --headless --path <proj> res://tools/hero_actions_probe.tscn --quit-after 2

## HeroRig._apply_flat_body 的 2D 標定（4096×576 表：內容高 456、基線 y=518、目標身高 64px）
const SHEET_HEIGHT := 576.0
const EXPECTED_SCALE := 64.0 / 456.0
const EXPECTED_OFFSET_Y := -(518.0 - SHEET_HEIGHT * 0.5) * EXPECTED_SCALE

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

	var sp: Sprite2D = (hero.get("_rig") as HeroRig).part("body")
	check(sp != null, "body sprite is Sprite2D")

	# 1) idle：SE 有 idle 表，站著應走 hero_idle_SE.png（8 幀，6fps）
	hero.set("_facing", "SE")
	hero.set("_was_moving", false)
	hero.call("_refresh_parts")
	hero.call("_animate", 0.05)
	check(sp.texture.resource_path.ends_with("hero_idle_SE.png"), "SE idle -> hero_idle_SE.png (%s)" % sp.texture.resource_path)
	check(sp.hframes == 8, "idle hframes=8 (%d)" % sp.hframes)
	check(absf(sp.scale.x - EXPECTED_SCALE) < 0.0001 and absf(sp.scale.y - EXPECTED_SCALE) < 0.0001,
		"idle scale=%.5f (%.5f)" % [sp.scale.x, EXPECTED_SCALE])
	check(absf(sp.offset.y - EXPECTED_OFFSET_Y) < 0.05, "idle offset.y=%.2f (%.2f)" % [sp.offset.y, EXPECTED_OFFSET_Y])
	var idle_seen := {}
	for _i in 20:
		hero.call("_animate", 0.05)
		idle_seen[sp.frame] = true
	check(idle_seen.size() >= 5, "idle loops multiple frames (%s)" % str(idle_seen.keys()))

	# 2) walk 表覆蓋：headless 只認真實硬體按鍵，_animate 的 moving 分支無法注入；
	#    改驗證 _refresh_parts 的 walk 取表與 _animate 的停→idle 回落。
	hero.call("_refresh_parts")
	check(sp.texture.resource_path.ends_with("hero_walk_SE.png"), "refresh -> hero_walk_SE.png")
	hero.call("_animate", 0.05)
	check(sp.texture.resource_path.ends_with("hero_idle_SE.png"), "stop -> hero_idle_SE.png")
	print("[SKIP] moving -> hero_walk_SE.png: headless 無硬體按鍵（見 acceptance_probe 清單2）")

	# 3) attack：8 幀 @18fps ≈ 0.44s，命中幀 F4 播完自動回 idle
	var handled: bool = hero.call("_play_action", "attack")
	check(handled, "_play_action(attack) handled")
	check(sp.texture.resource_path.ends_with("hero_attack_SE.png"), "attack -> hero_attack_SE.png (%s)" % sp.texture.resource_path)
	check(sp.hframes == 8, "attack hframes=8 (%d)" % sp.hframes)
	var seq: Array = [sp.frame]
	for _i in 6:
		hero.call("_animate", 0.05)
		seq.append(sp.frame)
	check(seq[0] == 0 and seq.has(4) and seq[-1] > seq[0], "attack frames advance through F4 (%s)" % str(seq))
	check(hero.get("_action") == "attack", "attack still active at 0.35s")
	check(hero.call("_play_action", "attack"), "attack re-trigger allowed mid-swing")
	for _i in 10:
		hero.call("_animate", 0.05)
	check(hero.get("_action") == "", "attack auto-clears after ~0.44s")
	check(sp.texture.resource_path.ends_with("hero_idle_SE.png"), "after attack -> idle_SE")

	# 4) hurt：8 幀 @12fps ≈ 0.67s
	hero.set("hp", 100.0)
	hero.call("take_damage", 5.0)
	check(hero.get("_action") == "hurt", "take_damage(5) -> hurt")
	check(sp.texture.resource_path.ends_with("hero_hurt_SE.png"), "hurt -> hero_hurt_SE.png")
	check(sp.hframes == 8, "hurt hframes=8 (%d)" % sp.hframes)
	hero.call("_animate", 0.1)
	check(sp.frame == 1, "hurt frame F1 at 0.10s (%d)" % sp.frame)

	# 5) 優先級：hurt 打斷 attack；hurt 中 attack 不覆蓋；小額 DOT 不觸發 hurt
	var h2 := Hero.new()
	add_child(h2)
	h2.set_physics_process(false)
	var sp2: Sprite2D = (h2.get("_rig") as HeroRig).part("body")
	h2.set("_facing", "SE")
	h2.call("_refresh_parts")
	h2.call("_play_action", "attack")
	h2.call("take_damage", 3.0)
	check(h2.get("_action") == "hurt", "hurt interrupts attack")
	check(sp2.texture.resource_path.ends_with("hero_hurt_SE.png"), "interrupt shows hurt sheet")
	h2.call("_play_action", "attack")
	check(h2.get("_action") == "hurt", "attack cannot override hurt")
	for _i in 16:
		h2.call("_animate", 0.05)
	check(h2.get("_action") == "", "hurt clears after ~0.67s")
	var hp_before: float = h2.get("hp")
	h2.call("take_damage", 0.2)
	check(h2.get("_action") == "" and float(h2.get("hp")) < hp_before, "tiny DOT (0.2) does not trigger hurt")

	# 6) dead：8 幀 @10fps，末幀 F7 保持；revive 回 idle
	hero.set("hp", 5.0)
	hero.call("take_damage", 99.0)
	check(hero.get("alive") == false, "lethal damage -> alive=false")
	check(hero.get("_action") == "dead", "lethal damage -> dead action")
	check(sp.texture.resource_path.ends_with("hero_dead_SE.png"), "dead -> hero_dead_SE.png")
	check(sp.hframes == 8, "dead hframes=8 (%d)" % sp.hframes)
	for _i in 30:
		hero.call("_tick_dead", 0.05)
	check(sp.frame == 7, "dead holds last frame F7 after 1.5s (%d)" % sp.frame)
	for _i in 10:
		hero.call("_tick_dead", 0.05)
	check(sp.frame == 7 and sp.texture.resource_path.ends_with("hero_dead_SE.png"), "dead stays on F7, no reset")
	hero.call("revive")
	check(hero.get("alive") == true and hero.get("_action") == "", "revive resets alive/action")
	check(sp.texture.resource_path.ends_with("hero_idle_SE.png") and sp.frame == 0, "revive -> idle_SE F0 (%s f%d)" % [sp.texture.resource_path, sp.frame])

	# 7) 轉向：8 向動作表已齊全 —— 攻擊中換方向保留動作並切到該方向動作表；待機切到新方向 idle 表。
	hero.set("_facing", "SE")
	hero.call("_play_action", "attack")
	hero.set("_facing", "E")
	hero.call("_refresh_parts")
	check(hero.get("_action") == "attack" and sp.texture.resource_path.ends_with("hero_attack_E.png"), "facing change mid-attack keeps action -> hero_attack_E.png")
	hero.set("_action", "")
	hero.call("_refresh_parts")
	check(sp.texture.resource_path.ends_with("hero_walk_E.png"), "E refresh no action -> walk_E (static refresh uses walk; _animate switches to idle)")
	check(bool(hero.call("_play_action", "attack")), "attack_E exists -> returns true")

	print("[PROBE] fails=", fails)
	get_tree().quit(1 if fails > 0 else 0)
