extends Node2D
## 英雄 8 向整圖接入探針（路線 B 2D 等角）：8 個 Hero 各朝一向，
## 全部走真實 _refresh_parts / _animate / _apply_facing 路徑，檢查貼圖、幀數、
## 2D 縮放與腳底基線、朝向切換與 idle 幀推進。
## 用法：godot --headless --path <proj> res://tools/hero_probe.tscn --quit-after 2
## 需截圖時附加 --probe-shot 參數。

const DIRS := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const VECTORS := {
	"S": Vector2(0, 1), "SE": Vector2(1, 1), "E": Vector2(1, 0), "NE": Vector2(1, -1),
	"N": Vector2(0, -1), "NW": Vector2(-1, -1), "W": Vector2(-1, 0), "SW": Vector2(-1, 1),
}
## HeroRig._apply_flat_body 的 2D 標定（4096×576 表：高 576 > HIRES_MIN_HEIGHT=512，
## 故走 hires 口徑：內容高 456、基線 y=518、目標身高 64px）
const SHEET_HEIGHT := 576.0
const EXPECTED_SCALE := 64.0 / 456.0
const EXPECTED_OFFSET_Y := -(518.0 - SHEET_HEIGHT * 0.5) * EXPECTED_SCALE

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


func _build_stage() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.30, 0.44, 0.28)
	bg.size = Vector2(2400, 1400)
	bg.position = Vector2(-1200, -700)
	add_child(bg)
	var cam := Camera2D.new()
	cam.position = Vector2(0, 0)
	cam.zoom = Vector2(1.6, 1.6)
	add_child(cam)
	cam.make_current()


func run() -> void:
	_build_stage()
	var heroes: Array[Hero] = []
	for i in DIRS.size():
		var hero := Hero.new()
		add_child(hero)
		var col := i % 4
		var row := i / 4
		hero.set_world_pos(Vector2((col - 1.5) * 3.0, -2.0 + row * 4.0))
		hero.set_physics_process(false)
		hero.set("_facing", DIRS[i])
		hero.call("_refresh_parts")
		hero.set("_was_moving", false)
		hero.set("_walk_anim", 0.0)
		for _k in 3:
			hero.call("_animate", 0.08)
		heroes.append(hero)

	await get_tree().process_frame
	await get_tree().process_frame

	for i in DIRS.size():
		var hero: Hero = heroes[i]
		var sp: Sprite2D = (hero.get("_rig") as HeroRig).part("body")
		check(sp != null, "%s body sprite exists" % DIRS[i])
		if sp == null:
			continue
		var ok_tex := sp.texture != null and sp.texture.resource_path.ends_with("hero_idle_%s.png" % DIRS[i])
		check(ok_tex, "%s idle texture (got %s)" % [DIRS[i], sp.texture.resource_path if sp.texture else "null"])
		check(sp.hframes == 8 and sp.vframes == 1, "%s hframes=8 (%d)" % [DIRS[i], sp.hframes])
		check(not sp.flip_h, "%s flip_h=false" % DIRS[i])
		check(absf(sp.scale.x - EXPECTED_SCALE) < 0.0001 and absf(sp.scale.y - EXPECTED_SCALE) < 0.0001,
			"%s scale=%.5f" % [DIRS[i], sp.scale.x])
		check(absf(sp.offset.y - EXPECTED_OFFSET_Y) < 0.05, "%s offset.y=%.2f" % [DIRS[i], sp.offset.y])
		print("[HERO] %s tex=%s hframes=%d frame=%d visible=%s flip=%s scale=%.5f offset=(%.1f,%.1f)" % [
			DIRS[i], sp.texture.resource_path, sp.hframes, sp.frame, str(sp.visible),
			str(sp.flip_h), sp.scale.x, sp.offset.x, sp.offset.y])

	# 8 扇區 facing 判定：Iso.facing 與 _apply_facing 雙重驗證
	var sect: Hero = heroes[0]
	sect.set("_facing", "")
	var ok := true
	for d in DIRS:
		var v: Vector2 = VECTORS[d].normalized()
		var by_iso: String = Iso.facing(v)
		sect.call("_apply_facing", v)
		var got: String = sect.get("_facing")
		print("[FACING] vec=%s -> iso=%s apply=%s" % [str(v), by_iso, got])
		if got != d or by_iso != d:
			ok = false
	check(ok, "8-sector facing all_ok")
	print("[FACING] all_ok=", ok)

	# idle 幀推進（headless 只認真實硬體按鍵，walk 物理輸入分支無法注入；
	# 改由 _refresh_parts 驗證 walk 表、_animate 驗證 idle 表，見 acceptance_probe SKIP 說明）
	var walker: Hero = heroes[2]
	walker.call("_refresh_parts")
	check((walker.get("_rig") as HeroRig).part("body").texture.resource_path.ends_with("hero_walk_E.png"),
		"E refresh -> hero_walk_E.png")
	walker.call("_animate", 0.05)
	var sp_w: Sprite2D = (walker.get("_rig") as HeroRig).part("body")
	check(sp_w.texture.resource_path.ends_with("hero_idle_E.png"), "idle switch -> hero_idle_E.png")
	var f0 := sp_w.frame
	walker.call("_animate", 0.20)
	var f1 := sp_w.frame
	walker.call("_animate", 0.20)
	var f2 := sp_w.frame
	check(f2 != f0, "idle frame advanced %d->%d->%d" % [f0, f1, f2])
	print("[ANIM] idle frames %d->%d->%d (walk input SKIP: headless 無硬體按鍵)" % [f0, f1, f2])

	if OS.get_cmdline_args().has("--probe-shot"):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var out_path := ProjectSettings.globalize_path("res://design/reference/hero_8dir_walk/ingecheck_8dir.png")
		var err := img.save_png(out_path)
		print("[PROBE] screenshot -> %s err=%d" % [out_path, err])
	else:
		print("[PROBE] screenshot SKIP (add --probe-shot to capture)")

	print("[PROBE] PASS=%d FAIL=%d" % [_pass, _fail])
	get_tree().quit(1 if _fail > 0 else 0)
