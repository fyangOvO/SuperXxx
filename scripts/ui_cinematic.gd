class_name UiCinematic
extends CanvasLayer
## 演出層（AnimationPlayer + UiTrans 像素轉場）：
## 關卡開場（地圖淡入＋章節名稱＋鏡頭推進）、Boss 登場（暗化＋字幕＋震屏）、
## 通關（戰績面板＋獎勵卡片）。只做表現，不修改任何戰鬥數值。

signal continue_requested
signal restart_requested

const HERO_ART_PATH := "res://assets/ui/hero_promo_cutout_pixel.png"  ## A 方向全身章節立繪（含回退鏈）
const BOSS_ART_PATH := "res://assets/ui/boss_intro_visual.jpg"

var _root: Control
var _scrim: ColorRect
var _art: TextureRect
var _boss_art: TextureRect
var _banner: Control
var _banner_title: PixelLabel
var _banner_sub: Label
var _banner_tag: Label
var _anim: AnimationPlayer
var _victory_panel: PanelContainer
var _victory_box: VBoxContainer
var _busy := false


func _ready() -> void:
	layer = 35
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.theme()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_scrim = ColorRect.new()
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.02, 0.03, 0.05, 0.0)
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_scrim)

	# Boss 登場的全屏 16:9 過場插畫（精緻插畫層，與像素警示標題分層）
	if ResourceLoader.exists(BOSS_ART_PATH):
		_boss_art = TextureRect.new()
		_boss_art.texture = load(BOSS_ART_PATH) as Texture2D
		_boss_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_boss_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_boss_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_boss_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boss_art.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_boss_art.position = Vector2(0, 0)
		_boss_art.size = Vector2(1600, 900)
		_boss_art.modulate.a = 0.0
		_boss_art.visible = false
		_root.add_child(_boss_art)

	# 章節開場／通關的全身立繪（A 方向硬邊限色、最近鄰貼圖；與對話半身立繪區分）
	var full_art := UiTheme.hero_art(false)
	if full_art != null:
		_art = TextureRect.new()
		_art.texture = full_art
		_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_art.position = Vector2(800, 0)
		_art.size = Vector2(680, 900)
		_art.modulate.a = 0.0
		_art.visible = false
		_root.add_child(_art)

	_banner = Control.new()
	_banner.name = "Banner"
	_banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.modulate.a = 0.0
	_banner.visible = false
	_root.add_child(_banner)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_child(center)

	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", UiTheme.panel())
	holder.custom_minimum_size = Vector2(560, 210)
	center.add_child(holder)

	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	holder.add_child(column)

	_banner_tag = UiTheme.make_label("章 節 開 場", 18, UiTheme.COLOR["cyan_hi"])
	_banner_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_banner_tag)

	var div := TextureRect.new()
	div.texture = UiTheme.texture("divider.png")
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(div)

	var title_row := CenterContainer.new()
	column.add_child(title_row)
	_banner_title = PixelLabel.new()
	_banner_title.atlas_variant = "title"
	_banner_title.pixel_scale = 2
	_banner_title.tint = UiTheme.COLOR["gold_hi"]
	_banner_title.glow_color = UiTheme.COLOR["cyan_hi"]
	title_row.add_child(_banner_title)

	_banner_sub = UiTheme.make_label("", 20, UiTheme.COLOR["ice"])
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_banner_sub)

	_anim = AnimationPlayer.new()
	_anim.name = "BannerAnim"
	_root.add_child(_anim)
	_build_animation()

	var victory_center := CenterContainer.new()
	victory_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	victory_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(victory_center)

	_victory_panel = PanelContainer.new()
	_victory_panel.add_theme_stylebox_override("panel", UiTheme.panel())
	_victory_panel.visible = false
	victory_center.add_child(_victory_panel)

	_victory_box = VBoxContainer.new()
	_victory_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_victory_box.add_theme_constant_override("separation", 10)
	_victory_panel.add_child(_victory_box)


func _build_animation() -> void:
	var anim := Animation.new()
	anim.length = 2.8
	var a_track := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(a_track, "Banner:modulate:a")
	anim.track_insert_key(a_track, 0.0, 0.0)
	anim.track_insert_key(a_track, 0.35, 1.0)
	anim.track_insert_key(a_track, 2.15, 1.0)
	anim.track_insert_key(a_track, 2.8, 0.0)

	var lib := AnimationLibrary.new()
	lib.add_animation("banner", anim)
	_anim.add_animation_library("", lib)


func is_busy() -> bool:
	return _busy or _victory_panel.visible


func is_victory_showing() -> bool:
	return _victory_panel.visible


## 關卡開場：像素溶解進場 → 地圖淡入＋章節文字＋鏡頭推進 → 揭幕。
func play_chapter_intro(title: String, subtitle: String, cam_rig: CameraRig) -> void:
	if _busy:
		return
	_busy = true
	_banner_tag.text = "章 節 開 場"
	_banner_tag.add_theme_color_override("font_color", UiTheme.COLOR["cyan_hi"])
	_banner_title.text = title
	_banner_sub.text = subtitle
	_banner.visible = true
	_scrim.color = Color(0.02, 0.03, 0.05, 0.0)
	if _boss_art != null:
		_boss_art.visible = false
		_boss_art.modulate.a = 0.0
	if _art != null:
		_art.visible = true
		_art.modulate.a = 0.0
	UiTrans.cover("dissolve", 0.34)
	_anim.play("banner")
	await get_tree().create_timer(0.36).timeout
	# 鏡頭由全景推近英雄／水晶
	if cam_rig != null:
		cam_rig.set_overview(false)
	UiTrans.uncover("dissolve", 0.48)
	var tw := create_tween()
	tw.tween_property(_scrim, "color:a", 0.28, 0.45)
	if _art != null:
		tw.parallel().tween_property(_art, "modulate:a", 0.88, 0.45)
	await get_tree().create_timer(1.7).timeout
	tw = create_tween()
	tw.tween_property(_scrim, "color:a", 0.0, 0.45)
	if _art != null:
		tw.parallel().tween_property(_art, "modulate:a", 0.0, 0.45)
	await get_tree().create_timer(0.48).timeout
	_banner.visible = false
	if _art != null:
		_art.visible = false
	_anim.stop()
	_busy = false


## Boss 登場：全屏 Boss 插畫淡入＋警示字幕＋鏡頭震動，不中斷戰鬥。
func play_boss_intro(boss_name: String, subtitle: String, cam_rig: CameraRig) -> void:
	if _busy:
		return
	_busy = true
	_banner_tag.text = "⚠ 首 領 來 襲 ⚠"
	_banner_tag.add_theme_color_override("font_color", UiTheme.COLOR["danger"])
	_banner_title.text = boss_name
	_banner_title.tint = UiTheme.COLOR["danger"]
	_banner_title.glow_color = UiTheme.COLOR["gold"]
	_banner_sub.text = subtitle
	_banner.visible = true
	if _art != null:
		_art.visible = false
	if _boss_art != null:
		_boss_art.visible = true
		_boss_art.modulate.a = 0.0
	if cam_rig != null:
		cam_rig.shake(14.0, 0.55)
	Sfx.play("crystal_break", -12.0)
	_anim.play("banner")
	var tw := create_tween()
	tw.tween_property(_scrim, "color:a", 0.70, 0.30)
	if _boss_art != null:
		tw.parallel().tween_property(_boss_art, "modulate:a", 0.92, 0.30)
	await get_tree().create_timer(1.25).timeout
	tw = create_tween()
	tw.tween_property(_scrim, "color:a", 0.0, 0.55)
	if _boss_art != null:
		tw.parallel().tween_property(_boss_art, "modulate:a", 0.0, 0.55)
	await get_tree().create_timer(0.60).timeout
	_banner.visible = false
	if _boss_art != null:
		_boss_art.visible = false
	_anim.stop()
	_banner_title.tint = UiTheme.COLOR["gold_hi"]
	_banner_title.glow_color = UiTheme.COLOR["cyan_hi"]
	_busy = false


## 通關戰績面板＋獎勵卡片。
func play_victory(title: String, stats: Array, rewards: Array) -> void:
	for child in _victory_box.get_children():
		child.queue_free()
	var head_row := CenterContainer.new()
	_victory_box.add_child(head_row)
	var head := PixelLabel.new()
	head.text = title
	head.atlas_variant = "title"
	head.pixel_scale = 2
	head.tint = UiTheme.COLOR["gold_hi"]
	head.glow_color = UiTheme.COLOR["cyan_hi"]
	head_row.add_child(head)

	var div := TextureRect.new()
	div.texture = UiTheme.texture("divider.png")
	_victory_box.add_child(div)

	for line in stats:
		var lbl := UiTheme.make_label(String(line), 19, UiTheme.COLOR["ice"])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_victory_box.add_child(lbl)

	if not rewards.is_empty():
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 16)
		_victory_box.add_child(row)
		for reward in rewards:
			var text := String(reward)
			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiTheme.card())
			card.custom_minimum_size = Vector2(216, 150)
			var col := VBoxContainer.new()
			col.alignment = BoxContainer.ALIGNMENT_CENTER
			card.add_child(col)
			var emblem := TextureRect.new()
			emblem.texture = UiTheme.texture("emblem_crystal.png")
			emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(emblem)
			var rlabel := UiTheme.make_label(text, 17, UiTheme.COLOR["gold_hi"])
			rlabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rlabel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(rlabel)
			row.add_child(card)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 16)
	_victory_box.add_child(actions)

	var again := UiTheme.make_button("再戰一局（R）", Vector2(240, 52))
	again.pressed.connect(func() -> void:
		_victory_panel.visible = false
		if _art != null:
			_art.visible = false
		restart_requested.emit()
	)
	actions.add_child(again)

	var btn := UiTheme.make_button("返回封面", Vector2(240, 52))
	btn.pressed.connect(func() -> void:
		_victory_panel.visible = false
		if _art != null:
			_art.visible = false
		continue_requested.emit()
	)
	actions.add_child(btn)
	if _art != null:
		_art.visible = true
		_art.modulate.a = 0.36
	_victory_panel.visible = true
	Sfx.play("victory", -6.0)
