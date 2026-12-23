class_name CoverInfoPanel
extends CanvasLayer
## 封面子面板：英雄、裝備、水晶樹、設定。
## 全部讀取現有 Meta / CrystalTree / Equipment 資料，不另存玩法狀態。

signal closed
signal open_talents(tree_id: String)

const SETTINGS_PATH := "user://ui.cfg"
const HERO_ART_PATH := "res://assets/ui/hero_portrait_cutout_pixel.png"  ## A 方向半身立繪（含回退鏈）

var _root: Control
var _panel: PanelContainer
var _box: VBoxContainer
var _scroll: ScrollContainer
var _page := ""


func _ready() -> void:
	layer = 42
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.theme()
	add_child(_root)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiTheme.panel())
	_panel.custom_minimum_size = Vector2(880, 620)
	center.add_child(_panel)

	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(_scroll)

	var foot := HBoxContainer.new()
	var close_btn := UiTheme.make_button("返回主選單（Esc）", Vector2(240, 48))
	close_btn.pressed.connect(close)
	foot.add_child(close_btn)
	_box.add_child(foot)

	_root.visible = false


func is_showing() -> bool:
	return _root.visible


func show_page(page: String) -> void:
	_page = page
	for child in _scroll.get_children():
		child.queue_free()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(col)

	match page:
		"hero": _build_hero(col)
		"equip": _build_equip(col)
		"tree": _build_tree(col)
		"settings": _build_settings(col)
	_root.visible = true


func close() -> void:
	_root.visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if _root.visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			close()


func _title(col: VBoxContainer, text: String) -> void:
	col.add_child(UiTheme.make_label(text, 30, UiTheme.COLOR["gold_hi"]))
	var div := TextureRect.new()
	div.texture = UiTheme.texture("divider.png")
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(div)


func _line(col: VBoxContainer, text: String, size := 18, color: Color = UiTheme.COLOR["text"]) -> void:
	var label := UiTheme.make_label(text, size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(label)


func _build_hero(col: VBoxContainer) -> void:
	_title(col, "英雄 · 守晶者")
	var talent_btn := UiTheme.make_button("開啟英雄天賦星盤", Vector2(260, 48), UiTheme.COLOR["gold_hi"])
	talent_btn.add_theme_font_size_override("font_size", 17)
	talent_btn.pressed.connect(func() -> void: open_talents.emit("hero"))
	col.add_child(talent_btn)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	col.add_child(row)

	var half_art := UiTheme.hero_art(true)
	if half_art != null:
		var art := TextureRect.new()
		art.texture = half_art
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.custom_minimum_size = Vector2(230, 320)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(art)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 8)
	row.add_child(info)
	_line(info, "主線英雄：女劍士（8 向等角像素骨架＋可換裝覆蓋層）", 20, UiTheme.COLOR["ice"])
	_line(info, "通關次數：%d　　最佳紀錄：第 %d 波　　水晶精華：%d" % [Meta.wins, Meta.best_wave, Meta.essence])
	_line(info, "已解鎖裝備部位：%d / 9" % Meta.gear_slots().size())
	var slots := ""
	for slot in Meta.gear_slots():
		slots += "　" + String(slot)
	_line(info, slots if slots != "" else "　武器", 17, UiTheme.COLOR["muted"])
	_line(info, "技能：Q 新月劍斬／E 元素彈／R 元素大招，可於波間卡片升級分級。", 17, UiTheme.COLOR["muted"])


func _build_equip(col: VBoxContainer) -> void:
	_title(col, "裝備 · 軍械庫")
	_line(col, "品級上限：%s　·　詞條強化係數：%.0f%%" % [
		Equipment.GRADE_NAMES[mini(Meta.grade_cap(), Equipment.GRADE_NAMES.size() - 1)],
		Meta.affix_scale() * 100.0], 20, UiTheme.COLOR["ice"])
	_line(col, "重鑄次數：%d　·　詞條鎖定：%s" % [Meta.reforge_count(), "已解鎖" if Meta.can_lock_affix() else "未解鎖"])
	_line(col, "武器外型（與數值品級獨立）：短劍／太刀／細劍／戰斧／釘錘／彎刀")
	for slot in Equipment.BASES.keys():
		var bases: Array = Equipment.BASES[slot]
		var unlocked := Meta.has_gear_slot(String(slot))
		var label := "%s：%s" % [slot, ", ".join(PackedStringArray(bases))]
		_line(col, ("✓ " if unlocked else "✕ ") + label, 16,
			UiTheme.COLOR["text"] if unlocked else UiTheme.COLOR["slate_hi"])
	_line(col, "其餘裝備槽於水晶樹「軍械庫」主幹解鎖。", 16, UiTheme.COLOR["muted"])


func _build_tree(col: VBoxContainer) -> void:
	_title(col, "水晶星盤 · 局外成長")
	var crystal_btn := UiTheme.make_button("開啟水晶天賦星盤", Vector2(280, 52), UiTheme.COLOR["cyan_hi"])
	crystal_btn.add_theme_font_size_override("font_size", 18)
	crystal_btn.pressed.connect(func() -> void: open_talents.emit("crystal"))
	col.add_child(crystal_btn)
	_line(col, "水晶精華：%d　·　英雄天賦點：%d　·　英雄等級：%d" % [
		Meta.essence, Meta.hero_points, Meta.hero_level], 19, UiTheme.COLOR["ice"])
	_line(col, "水晶星盤已點 %d / %d 節點　·　英雄星盤已點 %d / %d 節點" % [
		Meta.unlock_count("crystal"), TalentTree.nodes("crystal").size(),
		Meta.unlock_count("hero"), TalentTree.nodes("hero").size()], 17, UiTheme.COLOR["muted"])
	_line(col, "裝備槽位：%d / 9　·　品級上限：%s　·　詞條強度 %+d%%" % [
		Meta.gear_slots().size(),
		Equipment.GRADE_NAMES[mini(Meta.grade_cap(), Equipment.GRADE_NAMES.size() - 1)],
		int(round((Meta.affix_scale() - 1.0) * 100.0))], 17, UiTheme.COLOR["muted"])
	_line(col, "增量樞紐：30 組可疊加星金節點（每組 5 級），逐級提高水晶生命、箭塔火力、光環與精華收益。",
		16, UiTheme.COLOR["gold_hi"])
	_line(col, "星盤內可拖曳平移、滾輪縮放、點節點逐級點亮；T / Esc 關閉。", 16, UiTheme.COLOR["muted"])


func _build_settings(col: VBoxContainer) -> void:
	_title(col, "設定 · 操作與音效")
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	var muted := bool(cfg.get_value("audio", "muted", false))
	var mute_btn := UiTheme.make_button("音效／音樂：%s" % ("靜音" if muted else "開啟"), Vector2(360, 52))
	mute_btn.pressed.connect(func() -> void:
		muted = not muted
		AudioServer.set_bus_mute(0, muted)
		cfg.set_value("audio", "muted", muted)
		cfg.save(SETTINGS_PATH)
		mute_btn.text = "音效／音樂：%s" % ("靜音" if muted else "開啟")
		Sfx.play("ui_click", -8.0)
	)
	col.add_child(mute_btn)
	_line(col, "WASD 移動　·　左鍵近戰　·　右鍵元素技　·　Q/E/R 技能", 18)
	_line(col, "1–7 切換元素　·　空白鍵開波／繼續　·　I 背包　·　K 水晶樹　·　Esc 暫停", 18)
	_line(col, "水晶碎裂時站進金色修復圈即可修復；英雄倒下後會自動重生。", 17, UiTheme.COLOR["muted"])
	_line(col, "主題像素 UI：深藍灰／冷青綠／舊金，碎裂像素簇與特效同族。", 16, UiTheme.COLOR["muted"])
