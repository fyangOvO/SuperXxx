extends Node
## 主題 UI 系統驗收探針：素材、九宮格、封面/選單、對話、轉場、演出、主場景冒煙。

var pass_count := 0
var fail_count := 0


func check(name: String, cond: bool, detail := "") -> void:
	if cond:
		pass_count += 1
		print("[UI] PASS ", name)
	else:
		fail_count += 1
		print("[UI] FAIL ", name, " ", detail)


func _ready() -> void:
	call_deferred("run")


func run() -> void:
	await get_tree().process_frame
	_manifest()
	_fonts()
	await _cover()
	await _dialogue()
	await _cinematic()
	await _main_smoke()
	print("[UI] === TOTAL pass=%d fail=%d ===" % [pass_count, fail_count])
	get_tree().quit(0 if fail_count == 0 else 1)


func _manifest() -> void:
	var file := FileAccess.open("res://assets/ui/manifest.json", FileAccess.READ)
	check("manifest exists", file != null)
	var parsed = JSON.parse_string(file.get_as_text())
	var tex: Dictionary = parsed["textures"]
	check("22 textures", tex.size() == 22, "got %d" % tex.size())
	var missing := []
	for name in tex.keys():
		if UiTheme.texture(name) == null:
			missing.append(name)
	check("all textures load", missing.is_empty(), str(missing))
	var m = UiTheme.panel().get_texture_margin(SIDE_LEFT)
	check("panel 9-slice margin", is_equal_approx(m, 28.0), "got %s" % str(m))
	check("button 4 states", UiTheme.button_normal() != null and UiTheme.button_hover() != null
		and UiTheme.button_pressed() != null and UiTheme.button_disabled() != null)
	check("5 bar fills", UiTheme.bar_fill("crystal") != null and UiTheme.bar_fill("hp") != null
		and UiTheme.bar_fill("xp") != null and UiTheme.bar_fill("boss") != null
		and UiTheme.bar_fill("shield") != null)
	check("theme font", UiTheme.theme().default_font != null)


func _fonts() -> void:
	for kind in ["hud", "ui", "body", "title"]:
		check("font layer " + kind, UiTheme.font(kind) != null)
	var hud_font := UiTheme.font("hud")
	if hud_font is FontFile:
		check("pixel font no antialias", hud_font.antialiasing == TextServer.FONT_ANTIALIASING_NONE)
	var label := PixelLabel.new()
	label.text = "水晶倖存者"
	get_tree().root.add_child(label)
	await get_tree().process_frame
	check("pixel atlas loaded", label._atlas != null)
	check("pixel glyph map", label._glyphs.has("水"), "glyphs=%d" % label._glyphs.size())
	label.queue_free()
	var title_label := PixelLabel.new()
	title_label.atlas_variant = "title"
	title_label.text = "第一幕 · 巡獵"
	get_tree().root.add_child(title_label)
	await get_tree().process_frame
	check("title atlas 24px", title_label._atlas != null and title_label._cell == 24,
		"cell=%d" % title_label._cell)
	title_label.queue_free()
	await get_tree().process_frame


func _find_buttons(node: Node, out: Array) -> void:
	for child in node.get_children():
		if child is Button:
			out.append(child)
		_find_buttons(child, out)


func _cover() -> void:
	var packed := load("res://scenes/cover.tscn") as PackedScene
	check("cover scene loads", packed != null)
	var cover := packed.instantiate()
	get_tree().root.add_child(cover)
	await get_tree().process_frame
	var buttons := []
	_find_buttons(cover, buttons)
	check("cover menu buttons >= 6", buttons.size() >= 6, "got %d" % buttons.size())
	var texts := []
	for b in buttons:
		texts.append(b.text)
	check("menu has 開始遊戲", texts.any(func(t): return "開始遊戲" in t), str(texts))
	check("menu has 英雄/裝備/水晶樹/設定", texts.any(func(t): return "英雄" in t)
		and texts.any(func(t): return "裝備" in t)
		and texts.any(func(t): return "水晶樹" in t or "天賦星盤" in t)
		and texts.any(func(t): return "設定" in t), str(texts))
	var info: CoverInfoPanel = null
	var dlg: StoryDialogue = null
	for child in cover.get_children():
		if child is CoverInfoPanel:
			info = child
		elif child is StoryDialogue:
			dlg = child
	check("cover has info panel", info != null)
	check("cover has dialogue", dlg != null)
	for page in ["hero", "equip", "tree", "settings"]:
		info.show_page(page)
		check("info page " + page, info.is_showing())
	info.close()
	check("prologue registered", dlg.has_script("prologue"))
	cover.queue_free()
	await get_tree().process_frame


func _dialogue() -> void:
	var dlg := StoryDialogue.new()
	get_tree().root.add_child(dlg)
	check("dialogue play", dlg.play("prologue"))
	check("dialogue showing", dlg.is_showing())
	await get_tree().create_timer(1.6).timeout
	dlg._advance()
	await get_tree().process_frame
	var choices := []
	_find_buttons(dlg, choices)
	check("prologue choices >= 2", choices.size() >= 2, "got %d" % choices.size())
	var fired := [""]
	dlg.action_selected.connect(func(a: String) -> void: fired[0] = a)
	choices[0].pressed.emit()
	check("dialogue choice emits action", fired[0] == "start_game", "fired='%s'" % fired[0])
	check("dialogue closes", not dlg.is_showing())
	dlg.queue_free()
	await get_tree().process_frame


func _cinematic() -> void:
	var cin := UiCinematic.new()
	get_tree().root.add_child(cin)
	cin.play_victory("測試通關", ["水晶 1000 / 1000", "精華 +4"], ["冰晶徽記"])
	check("victory panel shows", cin.is_victory_showing())
	var buttons := []
	_find_buttons(cin, buttons)
	check("victory has actions", buttons.size() >= 2, "got %d" % buttons.size())
	cin._victory_panel.visible = false
	cin.play_chapter_intro("第一幕 · 巡獵", "現代森林", null)
	check("chapter intro busy", cin.is_busy())
	await get_tree().create_timer(0.2).timeout
	cin.queue_free()
	await get_tree().process_frame


func _main_smoke() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	check("main scene loads", packed != null)
	var main := packed.instantiate()
	get_tree().root.add_child(main)
	for _i in 30:
		await get_tree().process_frame
	check("main hud themed", main.hud != null and main.hud._crystal_bar != null)
	check("main has cinematic", main.cinematic != null)
	check("main has story", main.story != null and main.story.has_script("chapter_1"))
	check("main has UiTrans", UiTrans != null)
	main.queue_free()
	await get_tree().process_frame
