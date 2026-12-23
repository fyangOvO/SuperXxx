extends Node2D
## 遊戲啟動封面＋主選單：全屏 16:9 高張力森林主視覺（精緻插畫）＋左側叠層像素 UI。
## 無主視覺時降級為右側全身立繪，再降級為像素英雄＋發光水晶。
## 選單：開始遊戲、英雄、裝備、水晶樹、設定（另附劇情回顧）。

const MAIN_SCENE := "res://scenes/main.tscn"
const SETTINGS_PATH := "user://ui.cfg"
const COVER_KEY_ART_PATH := "res://assets/ui/cover_key_visual.jpg"
const HERO_ART_PATH := "res://assets/ui/hero_promo.jpg"

var _hero: Sprite2D
var _crystal: Sprite2D
var _art: TextureRect
var _pixel_bg: TextureRect
var _dialogue_veil: ColorRect
var _menu: CanvasLayer
var _info: CoverInfoPanel
var _talents: TalentPanel
var _dialogue: StoryDialogue
var _frame := 0
var _frame_acc := 0.0
var _going_to_game := false


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	AudioServer.set_bus_mute(0, bool(cfg.get_value("audio", "muted", false)))

	_build_visuals()
	_build_dialogue_backdrop()
	_build_menu()

	_info = CoverInfoPanel.new()
	add_child(_info)
	_info.open_talents.connect(_show_talents)
	_talents = TalentPanel.new()
	add_child(_talents)
	_dialogue = StoryDialogue.new()
	add_child(_dialogue)
	_dialogue.action_selected.connect(_on_dialogue_action)
	_dialogue.finished.connect(func(_id: String) -> void:
		_set_dialogue_backdrop(false)
		if _going_to_game:
			_enter_game()
	)

	# 首次啟動自動播放序幕（可跳過），已看過則直接停在封面
	if not bool(cfg.get_value("story", "prologue_seen", false)):
		cfg.set_value("story", "prologue_seen", true)
		cfg.save(SETTINGS_PATH)
		await get_tree().create_timer(0.55).timeout
		_play_dialogue("prologue")


func _build_dialogue_backdrop() -> void:
	# 對話時才顯示的乾淨像素森林底，覆蓋在封面主視覺之上，避免人物重複
	_pixel_bg = TextureRect.new()
	_pixel_bg.texture = UiTheme.texture("cover_bg.png")
	_pixel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pixel_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_pixel_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pixel_bg.visible = false
	add_child(_pixel_bg)

	_dialogue_veil = ColorRect.new()
	_dialogue_veil.color = Color(0.03, 0.05, 0.08, 0.48)
	_dialogue_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialogue_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_veil.visible = false
	add_child(_dialogue_veil)


func _play_dialogue(script_id: String) -> void:
	# 對話時切到乾淨像素森林背景，避免封面主視覺英雄與對話立繪人物重複
	_set_dialogue_backdrop(true)
	_dialogue.play(script_id)


func _set_dialogue_backdrop(active: bool) -> void:
	if _art != null:
		_art.visible = not active
	if _pixel_bg != null:
		_pixel_bg.visible = active
	if _dialogue_veil != null:
		_dialogue_veil.visible = active
	if _menu != null:
		_menu.visible = not active


func _build_visuals() -> void:
	# 首選：16:9 全屏封面主視覺（森林＋英雄前衝＋水晶尖塔），左側多段壓暗讓叠層 UI 可讀
	if ResourceLoader.exists(COVER_KEY_ART_PATH):
		_art = TextureRect.new()
		_art.texture = load(COVER_KEY_ART_PATH) as Texture2D
		_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_art.position = Vector2(0, 0)
		_art.size = Vector2(1600, 900)
		add_child(_art)

		for i in 5:
			var band := ColorRect.new()
			band.color = Color(0.02, 0.04, 0.07, 0.66 - i * 0.13)
			band.set_anchors_preset(Control.PRESET_TOP_LEFT)
			band.position = Vector2(i * 84, 0)
			band.size = Vector2(84, 900)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(band)

		var art_pulse := create_tween().set_loops()
		art_pulse.tween_property(_art, "modulate", Color(1.0, 1.0, 1.0, 0.94), 2.4)
		art_pulse.tween_property(_art, "modulate", Color(1.0, 1.0, 1.0, 1.0), 2.4)
		return

	var bg := TextureRect.new()
	bg.texture = UiTheme.texture("cover_bg.png")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# 左側壓暗，讓選單文字清楚，右側保留發光水晶主視覺
	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.05, 0.08, 0.42)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	# 降級：高張力英雄全身立繪（精緻插畫，不做像素化）
	if ResourceLoader.exists(HERO_ART_PATH):
		_art = TextureRect.new()
		_art.texture = load(HERO_ART_PATH) as Texture2D
		_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.set_anchors_preset(Control.PRESET_FULL_RECT)
		_art.offset_left = 880
		_art.offset_top = 0
		_art.offset_right = 0
		_art.offset_bottom = 0
		_art.size = Vector2(720, 900)
		add_child(_art)

		# 立繪左緣壓暗帶：與森林背景銜接，不讓插畫邊界太生硬
		for i in 3:
			var seam := ColorRect.new()
			seam.color = Color(0.04, 0.07, 0.10, 0.34 - i * 0.09)
			seam.set_anchors_preset(Control.PRESET_FULL_RECT)
			seam.offset_left = 860 + i * 14
			seam.offset_top = 0
			seam.offset_right = 660 - i * 14
			seam.offset_bottom = 0
			seam.size = Vector2(54, 900)
			seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(seam)

		var art_pulse := create_tween().set_loops()
		art_pulse.tween_property(_art, "modulate", Color(1.0, 1.0, 1.0, 0.94), 2.4)
		art_pulse.tween_property(_art, "modulate", Color(1.0, 1.0, 1.0, 1.0), 2.4)
		return

	# 降級：未提供立繪時沿用原本的像素英雄＋發光水晶
	# Sprite2D.position 是貼圖中心；依 alpha 邊界換算，讓腳底落在 y≈760–780 的地面上
	_hero = Sprite2D.new()
	_hero.texture = load("res://assets/sprites/hero_idle_SE.png") as Texture2D
	_hero.hframes = 8
	_hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero.position = Vector2(952, 549)
	add_child(_hero)

	_crystal = Sprite2D.new()
	_crystal.texture = load("res://assets/crystal/crystal_idle.png") as Texture2D
	_crystal.scale = Vector2(2, 2)
	_crystal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crystal.position = Vector2(1161, 592)
	add_child(_crystal)

	var pulse := create_tween().set_loops()
	pulse.tween_property(_crystal, "modulate", Color(1.0, 1.0, 1.0, 0.78), 1.1)
	pulse.tween_property(_crystal, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.1)


func _build_menu() -> void:
	_menu = CanvasLayer.new()
	_menu.layer = 20
	add_child(_menu)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.theme()
	_menu.add_child(root)

	# 左上標題列：徽記＋點陣像素奇幻字樣＋副標；不遮擋中右英雄主體
	var head := HBoxContainer.new()
	head.set_anchors_preset(Control.PRESET_TOP_LEFT)
	head.position = Vector2(56, 40)
	head.add_theme_constant_override("separation", 12)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(head)
	var emblem := TextureRect.new()
	emblem.texture = UiTheme.texture("emblem_crystal.png")
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size = Vector2(64, 64)
	emblem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(emblem)

	var title_col := VBoxContainer.new()
	title_col.add_theme_constant_override("separation", 2)
	head.add_child(title_col)
	var title := PixelLabel.new()
	title.text = "水晶倖存者"
	title.atlas_variant = "title"
	title.pixel_scale = 2
	title.tint = UiTheme.COLOR["gold_hi"]
	title.glow_color = UiTheme.COLOR["cyan_hi"]
	title.glow_strength = 0.5
	title_col.add_child(title)
	title_col.add_child(UiTheme.make_label("CRYSTAL SURVIVORS · 塔防 × 倖存者", 15, UiTheme.COLOR["ice"]))

	var div := TextureRect.new()
	div.texture = UiTheme.texture("divider.png")
	div.set_anchors_preset(Control.PRESET_TOP_LEFT)
	div.position = Vector2(56, 140)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(div)

	# 左下浮動按鈕列：置於暗幕內，保留中右大面積主視覺
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_TOP_LEFT)
	column.position = Vector2(56, 452)
	column.add_theme_constant_override("separation", 5)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(column)

	column.add_child(_menu_button("icon_play.png", "開始遊戲", _on_start))
	column.add_child(_menu_button("icon_hero.png", "英雄", func() -> void: _info.show_page("hero")))
	column.add_child(_menu_button("icon_equip.png", "裝備", func() -> void: _info.show_page("equip")))
	column.add_child(_menu_button("icon_tree.png", "天賦星盤", func() -> void: _show_talents("crystal")))
	column.add_child(_menu_button("icon_settings.png", "設定", func() -> void: _info.show_page("settings")))

	var story_btn := UiTheme.make_button("劇情回顧 · 序幕", Vector2(280, 55), UiTheme.COLOR["ice"])
	story_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	story_btn.add_theme_font_size_override("font_size", 15)
	story_btn.pressed.connect(func() -> void:
		Sfx.play("ui_click", -8.0)
		_play_dialogue("prologue")
	)
	column.add_child(story_btn)

	var footer := UiTheme.make_label("精華 %d　·　通關 %d　·　最佳第 %d 波" % [Meta.essence, Meta.wins, Meta.best_wave],
		14, UiTheme.COLOR["muted"])
	column.add_child(footer)


func _menu_button(icon_name: String, text: String, callback: Callable) -> Button:
	var button := UiTheme.make_button("    " + text, Vector2(280, 62))
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.add_theme_font_size_override("font_size", 20)
	var icon := TextureRect.new()
	icon.texture = UiTheme.texture(icon_name)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(44, 44)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_anchors_preset(Control.PRESET_TOP_LEFT)
	icon.position = Vector2(12, 9)
	icon.size = Vector2(44, 44)
	button.add_child(icon)
	button.pressed.connect(func() -> void:
		Sfx.play("ui_click", -6.0)
		callback.call()
	)
	return button


func _process(delta: float) -> void:
	# 不論由何處呼叫對話，都保證封面主視覺讓位，避免人物重複
	_set_dialogue_backdrop(_dialogue != null and _dialogue.is_showing())
	_frame_acc += delta
	if _frame_acc >= 0.13:
		_frame_acc = 0.0
		_frame = (_frame + 1) % 8
		if _hero != null:
			_hero.frame = _frame


func _on_start() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	if not bool(cfg.get_value("story", "prologue_seen", false)):
		cfg.set_value("story", "prologue_seen", true)
		cfg.save(SETTINGS_PATH)
		_going_to_game = true
		_play_dialogue("prologue")
	else:
		_enter_game()


func _on_dialogue_action(action: String) -> void:
	if action == "start_game":
		_going_to_game = true
		_enter_game()


func _show_talents(tree_id: String) -> void:
	_info.close()
	_talents.open(tree_id)


func _enter_game() -> void:
	if UiTrans.is_busy():
		return
	_going_to_game = false
	UiTrans.transition_to(MAIN_SCENE, "dissolve")
