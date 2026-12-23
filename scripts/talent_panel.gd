class_name TalentPanel
extends CanvasLayer
## 雙天賦星盤 UI：水晶星盤（HD 像素星圖）與英雄星盤共用外框。
## 分工：TalentTree 資料 / crystal_layout.json 佈局 / TalentChart 繪製與鏡頭 / 本檔負責版面、詳情、導航與操作。

const NAV_W := 232.0
const SIDE_W := 384.0
const TOP_H := 78.0
const BOTTOM_H := 42.0

var current_tree := "crystal"
var show_all := false

var _root: Control
var _chart: TalentChart
var _dim: ColorRect

# 頂欄
var _switch_crystal: Button
var _switch_hero: Button
var _currency_caption: Label
var _currency_label: Label
var _invested_label: Label
var _unlocked_label: Label
var _progress: TalentProgressBar
var _percent_label: Label
var _show_all_btn: Button
var _reset_view_btn: Button
var _reset_btn: Button
var _zoom_label: Label
var _hint_label: Label

# 左側導航
var _nav_box: VBoxContainer
var _nav_items: Dictionary = {}
var _nav_head_lbl: Label
var _legend_toggle: Button
var _legend_body: VBoxContainer
var _legend_open := false
var _legend_rows: Array = []
var _legend_help: Label
var _title_emblem: TextureRect

# 右側詳情
var _detail_scroll: ScrollContainer
var _detail_box: VBoxContainer
var _stats_open := false

# 彈窗 / 提示
var _modal: Control
var _modal_open := false
var _modal_title: Label
var _modal_body: Label
var _modal_confirm: Button
var _modal_cancel: Button
var _toast_box: PanelContainer
var _toast_label: Label
var _toast_time := 0.0

var _last_zoom_shown := -1.0
var _last_hint := ""


func _ready() -> void:
	layer = 35
	add_to_group("talent_panel")
	_build()
	hide()
	set_tree("crystal")


func _process(delta: float) -> void:
	if not visible:
		return
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.45:
			var a := clampf(_toast_time / 0.45, 0.0, 1.0)
			_toast_box.modulate = Color(1, 1, 1, a)
		if _toast_time <= 0.0 and _toast_box.visible:
			_toast_box.visible = false
	if _chart != null:
		var z: float = _chart.cam_zoom
		if absf(z - _last_zoom_shown) > 0.004:
			_last_zoom_shown = z
			_zoom_label.text = "縮放 %d%%" % int(round(z * 100.0))


# ============================================================ 開啟 / 關閉 / 切樹
func open(tree_id: String = "") -> void:
	if tree_id != "" and tree_id != current_tree:
		set_tree(tree_id)
	show()
	_refresh_all()
	call_deferred("_after_open")


func _after_open() -> void:
	if not visible or _chart == null:
		return
	if _chart.size.x < 10.0:
		_chart.call_deferred("fit_view", false, true)
	_zoom_label.text = "縮放 %d%%" % int(round(_chart.cam_zoom * 100.0))
	_last_zoom_shown = _chart.cam_zoom


func close() -> void:
	_close_modal()
	hide()
	_toast_time = 0.0
	if _toast_box != null:
		_toast_box.visible = false
	if _chart != null:
		_chart.hover_id = ""
		_chart._drag_active = false
		_chart.release_focus()


func toggle(tree_id: String = "") -> void:
	if visible:
		close()
	else:
		open(tree_id)


func set_tree(tree_id: String) -> void:
	if not TalentTree.tree_ids().has(tree_id):
		tree_id = "crystal"
	current_tree = tree_id
	show_all = false
	_stats_open = false
	_last_hint = ""
	# 切換星盤時清掉上一個星盤殘留的 Toast（避免水晶升級提示蓋在英雄星盤上）
	_toast_time = 0.0
	if _toast_box != null:
		_toast_box.visible = false
	if _chart != null:
		_chart.set_tree(tree_id)
		_chart.set_show_all(false)
		if _chart.is_connected("selection_changed", Callable(self, "_on_selection_changed")) == false:
			_chart.selection_changed.connect(_on_selection_changed)
			_chart.upgrade_requested.connect(_on_upgrade_requested)
			_chart.upgrade_all_requested.connect(_on_upgrade_all_requested)
			_chart.focus_cleared.connect(_on_focus_cleared)
	if _show_all_btn != null:
		_show_all_btn.text = "全圖"
		_show_all_btn.modulate = Color(1, 1, 1, 1)
	_rebuild_nav()
	_refresh_legend()
	_refresh_all()


# ============================================================ 建構 UI
func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UiTheme.theme()
	add_child(_root)

	_dim = ColorRect.new()
	_dim.color = Color(0.016, 0.026, 0.040, 0.95)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_dim)

	# 中央星盤
	_chart = TalentChart.new()
	_chart.clip_contents = true
	_chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chart.offset_left = NAV_W
	_chart.offset_top = TOP_H
	_chart.offset_right = -SIDE_W
	_chart.offset_bottom = -BOTTOM_H
	_root.add_child(_chart)
	_chart.selection_changed.connect(_on_selection_changed)
	_chart.upgrade_requested.connect(_on_upgrade_requested)
	_chart.upgrade_all_requested.connect(_on_upgrade_all_requested)
	_chart.focus_cleared.connect(_on_focus_cleared)

	_build_top_bar()
	_build_nav()
	_build_side()
	_build_bottom()
	_build_toast()
	_build_modal()


func _build_top_bar() -> void:
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 0
	top.offset_top = 0
	top.offset_right = 0
	top.offset_bottom = TOP_H
	top.add_theme_stylebox_override("panel", TalentStyle.panel())
	_root.add_child(top)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	top.add_child(row)

	# 標題
	var title_box := HBoxContainer.new()
	title_box.add_theme_constant_override("separation", 8)
	row.add_child(title_box)
	var emblem := TextureRect.new()
	emblem.texture = TalentStyle.core_tex("crystal")
	emblem.custom_minimum_size = Vector2(38, 38)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_child(emblem)
	_title_emblem = emblem
	var title_col := VBoxContainer.new()
	title_col.add_theme_constant_override("separation", -2)
	title_box.add_child(title_col)
	var title_lbl := UiTheme.make_label("天賦星盤", 24, TalentStyle.C["gold_pale"], "title")
	title_col.add_child(title_lbl)
	var sub_lbl := UiTheme.make_label("TALENT STAR CHART", 9, TalentStyle.C["muted"])
	title_col.add_child(sub_lbl)

	# 樹切換頁籤
	_switch_crystal = _make_plain_button("水晶星盤", Vector2(112, 40), 17)
	_switch_crystal.pressed.connect(func() -> void: set_tree("crystal"))
	row.add_child(_switch_crystal)
	_switch_hero = _make_plain_button("英雄星盤", Vector2(112, 40), 17)
	_switch_hero.pressed.connect(func() -> void: set_tree("hero"))
	row.add_child(_switch_hero)

	row.add_child(_vsep(34.0))

	# 精華
	var cur_block := VBoxContainer.new()
	cur_block.add_theme_constant_override("separation", 0)
	cur_block.custom_minimum_size.x = 108
	row.add_child(cur_block)
	_currency_caption = UiTheme.make_label("水晶精華", 13, TalentStyle.C["muted_hi"])
	cur_block.add_child(_currency_caption)
	_currency_label = UiTheme.make_label("0", 26, TalentStyle.C["gold_hi"], "ui")
	cur_block.add_child(_currency_label)

	# 已投入
	var inv_block := VBoxContainer.new()
	inv_block.add_theme_constant_override("separation", 0)
	inv_block.custom_minimum_size.x = 82
	row.add_child(inv_block)
	inv_block.add_child(UiTheme.make_label("已投入", 13, TalentStyle.C["muted_hi"]))
	_invested_label = UiTheme.make_label("0", 26, TalentStyle.C["ice_hi"], "ui")
	inv_block.add_child(_invested_label)

	# 已解鎖
	var unl_block := VBoxContainer.new()
	unl_block.add_theme_constant_override("separation", 0)
	unl_block.custom_minimum_size.x = 126
	row.add_child(unl_block)
	unl_block.add_child(UiTheme.make_label("已解鎖節點", 13, TalentStyle.C["muted_hi"]))
	_unlocked_label = UiTheme.make_label("0 / 0", 26, TalentStyle.C["ice_pale"], "ui")
	unl_block.add_child(_unlocked_label)

	# 進度條
	var prog_block := VBoxContainer.new()
	prog_block.add_theme_constant_override("separation", 2)
	prog_block.custom_minimum_size.x = 176
	prog_block.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(prog_block)
	var prog_head := HBoxContainer.new()
	prog_block.add_child(prog_head)
	var prog_cap := UiTheme.make_label("星盤進度", 13, TalentStyle.C["muted_hi"])
	prog_cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_head.add_child(prog_cap)
	_percent_label = UiTheme.make_label("0%", 14, TalentStyle.C["gold_pale"])
	prog_head.add_child(_percent_label)
	_progress = TalentProgressBar.new()
	_progress.cells = 16
	_progress.cell_w = 8.0
	_progress.cell_h = 12.0
	_progress.gap = 2.0
	_progress.color = TalentStyle.C["ice_hi"]
	prog_block.add_child(_progress)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	# 操作按鈕
	_show_all_btn = _make_plain_button("全圖", Vector2(88, 40), 17)
	_show_all_btn.tooltip_text = "顯示全圖：展開所有子組並顯示未解鎖節點（F）"
	_show_all_btn.pressed.connect(_on_show_all_pressed)
	row.add_child(_show_all_btn)

	_reset_view_btn = _make_plain_button("重置視角", Vector2(118, 40), 17)
	_reset_view_btn.tooltip_text = "把鏡頭還原到全圖（R）"
	_reset_view_btn.pressed.connect(_on_reset_view)
	row.add_child(_reset_view_btn)

	_reset_btn = _make_plain_button("重設", Vector2(88, 40), 17, TalentStyle.C["danger_hi"])
	_reset_btn.tooltip_text = "重設整棵星盤並返還已投入的資源（Shift+R）"
	_reset_btn.pressed.connect(_open_reset_modal)
	row.add_child(_reset_btn)

	var close_btn := _make_plain_button("×", Vector2(46, 40), 22)
	close_btn.tooltip_text = "關閉（Esc / T）"
	close_btn.pressed.connect(close)
	row.add_child(close_btn)


func _build_nav() -> void:
	var nav := PanelContainer.new()
	nav.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	nav.offset_left = 0
	nav.offset_top = TOP_H
	nav.offset_right = NAV_W
	nav.offset_bottom = -BOTTOM_H
	nav.add_theme_stylebox_override("panel", TalentStyle.panel())
	_root.add_child(nav)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	nav.add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	margin.add_child(scroll)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(col)

	var head := HBoxContainer.new()
	col.add_child(head)
	_nav_head_lbl = UiTheme.make_label("五大星域", 17, TalentStyle.C["gold_pale"], "title")
	_nav_head_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_nav_head_lbl)
	var head_sub := UiTheme.make_label("SECTORS", 10, TalentStyle.C["muted"])
	head_sub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(head_sub)

	_nav_box = VBoxContainer.new()
	_nav_box.add_theme_constant_override("separation", 6)
	col.add_child(_nav_box)

	# 圖例 / 幫助（可折疊）
	_legend_toggle = _make_plain_button("▸ 圖例與操作", Vector2(200, 34), 14, TalentStyle.C["ice_hi"])
	_legend_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_legend_toggle.pressed.connect(_toggle_legend)
	col.add_child(_legend_toggle)

	_legend_body = VBoxContainer.new()
	_legend_body.add_theme_constant_override("separation", 3)
	_legend_body.visible = false
	col.add_child(_legend_body)
	_build_legend()


func _build_legend() -> void:
	_legend_rows.clear()
	_legend_row("lit", "已點亮：分支色 + 點亮刻紋")
	_legend_row("dim", "未解鎖：低飽和暗色 + 小鎖")
	_legend_row("avail", "可升級：冷青框 + 十字閃點")
	_legend_row("max", "滿級：完整金框 + 完成勾")
	_legend_row("incr", "增量樞紐：晶石底座 + 5 格等級刻度")
	_legend_help = Label.new()
	_legend_help.add_theme_font_override("font", UiTheme.font("ui"))
	_legend_help.add_theme_font_size_override("font_size", 12)
	_legend_help.add_theme_color_override("font_color", TalentStyle.C["muted"])
	_legend_help.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_legend_help.add_theme_constant_override("shadow_offset_y", 1)
	_legend_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legend_help.custom_minimum_size.x = 196
	_legend_body.add_child(_legend_help)
	_refresh_legend()


func _legend_row(role: String, text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(30, 30)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(tr)
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", UiTheme.font("ui"))
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", TalentStyle.C["text_dim"])
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lbl)
	_legend_body.add_child(row)
	_legend_rows.append({"role": role, "row": row, "tr": tr})


## 圖例依目前星盤切換：水晶用晶核素材、英雄用四維素材；英雄無增量樞紐故隱藏該列
func _refresh_legend() -> void:
	if _legend_rows.is_empty() or _chart == null:
		return
	var sample := "core"
	if _chart._branch_ids.size() > 0:
		sample = String(_chart._branch_ids[0])
	var has_incr := false
	for rec in _chart._records:
		if String(rec["kind"]) == "increment":
			has_incr = true
			break
	for r_v in _legend_rows:
		var r: Dictionary = r_v
		var role := String(r["role"])
		var tr: TextureRect = r["tr"]
		var row: Control = r["row"]
		if role == "incr":
			row.visible = has_incr
			if has_incr:
				tr.texture = TalentStyle.node_tex("increment", sample, "lit", current_tree)
			continue
		if role == "avail":
			tr.texture = TalentStyle.node_tex("normal", sample, "avail", current_tree)
		else:
			tr.texture = TalentStyle.node_tex("trunk", sample, role, current_tree)
	if _legend_help != null:
		var n_branch := _chart._branch_ids.size()
		_legend_help.text = "拖曳平移 · 滾輪縮放\n雙擊節點聚焦 · 雙擊空白全圖\n方向鍵選取 · Enter 升級一級\nShift+Enter 買到可負擔等級\n1–%d 聚焦分支 · F 全圖 · R 重置視角\nEsc / T 關閉" % n_branch


func _build_side() -> void:
	var side := PanelContainer.new()
	side.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	side.offset_left = -SIDE_W
	side.offset_top = TOP_H
	side.offset_right = 0
	side.offset_bottom = -BOTTOM_H
	side.add_theme_stylebox_override("panel", TalentStyle.panel())
	_root.add_child(side)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	side.add_child(margin)

	_detail_scroll = ScrollContainer.new()
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_detail_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	margin.add_child(_detail_scroll)

	_detail_box = VBoxContainer.new()
	_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_box.add_theme_constant_override("separation", 8)
	_detail_scroll.add_child(_detail_box)


func _build_bottom() -> void:
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 0
	bottom.offset_top = -BOTTOM_H
	bottom.offset_right = 0
	bottom.offset_bottom = 0
	bottom.add_theme_stylebox_override("panel", TalentStyle.panel_inset())
	_root.add_child(bottom)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bottom.add_child(row)
	_hint_label = UiTheme.make_label("", 13, TalentStyle.C["muted_hi"])
	_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_label.clip_text = true
	row.add_child(_hint_label)
	_zoom_label = UiTheme.make_label("縮放 100%", 13, TalentStyle.C["muted"])
	row.add_child(_zoom_label)


func _build_toast() -> void:
	_toast_box = PanelContainer.new()
	_toast_box.add_theme_stylebox_override("panel", TalentStyle.panel_inset())
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.visible = false
	_root.add_child(_toast_box)
	_toast_label = UiTheme.make_label("", 16, TalentStyle.C["gold_pale"])
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_box.add_child(_toast_label)


func _build_modal() -> void:
	_modal = Control.new()
	_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.visible = false
	_root.add_child(_modal)
	var veil := ColorRect.new()
	veil.color = Color(0.01, 0.02, 0.03, 0.78)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal.add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal.add_child(center)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", TalentStyle.panel())
	box.custom_minimum_size = Vector2(560, 0)
	center.add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	box.add_child(col)
	_modal_title = UiTheme.make_label("重設星盤？", 26, TalentStyle.C["gold_pale"], "title")
	_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_modal_title)
	var line := ColorRect.new()
	line.color = Color(0.85, 0.70, 0.42, 0.55)
	line.custom_minimum_size = Vector2(0, 2)
	col.add_child(line)
	_modal_body = UiTheme.make_label("", 16, TalentStyle.C["text"])
	_modal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_body.custom_minimum_size = Vector2(480, 0)
	col.add_child(_modal_body)
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 18)
	col.add_child(btns)
	_modal_cancel = _make_plain_button("取消", Vector2(180, 46), 18)
	_modal_cancel.pressed.connect(_close_modal)
	btns.add_child(_modal_cancel)
	_modal_confirm = _make_plain_button("確認重設", Vector2(180, 46), 18, TalentStyle.C["danger_hi"])
	_modal_confirm.pressed.connect(_do_reset)
	btns.add_child(_modal_confirm)


func _make_plain_button(text: String, min_size: Vector2, font_size: int = 16, font_color: Color = TalentStyle.C["gold_pale"]) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	TalentStyle.apply_button(btn, font_color, font_size, min_size.y)
	return btn


func _vsep(h: float) -> ColorRect:
	var sep := ColorRect.new()
	sep.color = Color(0.30, 0.42, 0.50, 0.45)
	sep.custom_minimum_size = Vector2(1, h)
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return sep


func _hsep() -> ColorRect:
	var sep := ColorRect.new()
	sep.color = Color(0.30, 0.42, 0.50, 0.35)
	sep.custom_minimum_size = Vector2(0, 1)
	return sep


# ============================================================ 左側導航刷新
func _rebuild_nav() -> void:
	if _nav_box == null:
		return
	for ch in _nav_box.get_children():
		ch.queue_free()
	_nav_items.clear()
	for def in TalentTree.visual_branches(current_tree):
		var item := TalentBranchItem.new()
		_nav_box.add_child(item)
		item.configure(def)
		var bid := String(def.get("id", ""))
		_nav_items[bid] = item
		item.pressed.connect(_on_branch_pressed)
	_refresh_nav()


func _refresh_nav() -> void:
	if _nav_box == null:
		return
	if _nav_head_lbl != null and _chart != null:
		var n_sectors := _chart._branch_ids.size()
		_nav_head_lbl.text = "五大星域" if n_sectors == 5 else "四大星域"
	var ranks: Dictionary = Meta.talent_ranks.get(current_tree, {})
	var totals := {}
	for rec in _chart._records:
		var b := String(rec["branch"])
		if b != "":
			totals[b] = int(totals.get(b, 0)) + 1
	var unlocked := {}
	for node in TalentTree.nodes(current_tree):
		var id := String(node.get("id", ""))
		if int(ranks.get(id, 0)) > 0:
			var b := String(node.get("visual_branch", node.get("branch", "")))
			unlocked[b] = int(unlocked.get(b, 0)) + 1
	var active_branch := _chart.focus_branch
	if active_branch == "" and _chart.selected_id != "":
		active_branch = TalentTree.visual_branch(current_tree, _chart.selected_id)
	for bid in _nav_items:
		var item: TalentBranchItem = _nav_items[bid]
		item.set_progress(int(unlocked.get(bid, 0)), int(totals.get(bid, 0)))
		item.set_active(bid == active_branch)


func _on_branch_pressed(branch_id: String) -> void:
	if _chart.focus_branch == branch_id:
		_chart.fit_view(true, true)
	else:
		_chart.focus_branch_view(branch_id)
		# 若目前選取不在此分支，選取此分支第一個主幹
		var sel := _chart.selected_id
		if sel == "" or TalentTree.visual_branch(current_tree, sel) != branch_id:
			for rec in _chart._records:
				if String(rec["branch"]) == branch_id and bool(rec["is_trunk"]) and String(rec["kind"]) != "increment":
					_chart.select_node(String(rec["id"]))
					break
	Sfx.play("ui_click", -10.0)
	_refresh_nav()
	_refresh_hint()


func _on_focus_cleared() -> void:
	_refresh_nav()


func _toggle_legend() -> void:
	_legend_open = not _legend_open
	_legend_body.visible = _legend_open
	_legend_toggle.text = ("▾" if _legend_open else "▸") + " 圖例與操作"
	Sfx.play("ui_click", -12.0)


# ============================================================ 頂欄刷新
func _refresh_top() -> void:
	if _switch_crystal == null:
		return
	var is_crystal := current_tree == "crystal"
	_switch_crystal.modulate = Color(1, 1, 1, 1) if is_crystal else Color(0.62, 0.70, 0.78, 1)
	_switch_hero.modulate = Color(1, 1, 1, 1) if not is_crystal else Color(0.62, 0.70, 0.78, 1)
	var pts := Meta.talent_points(current_tree)
	if _title_emblem != null:
		_title_emblem.texture = TalentStyle.core_tex(current_tree)
	_currency_caption.text = "水晶精華" if is_crystal else "英雄天賦點"
	_currency_label.text = str(pts)
	_currency_label.add_theme_color_override("font_color", TalentStyle.C["gold_hi"] if is_crystal else TalentStyle.C["ice_hi"])
	_invested_label.text = str(Meta.total_invested(current_tree))
	var total_nodes := TalentTree.nodes(current_tree).size()
	var unlocked := Meta.unlock_count(current_tree)
	_unlocked_label.text = "%d / %d" % [unlocked, total_nodes]
	var ratio := 0.0 if total_nodes <= 0 else clampf(float(unlocked) / float(total_nodes), 0.0, 1.0)
	_progress.set_values(unlocked, total_nodes)
	_progress.color = TalentStyle.C["ice_hi"] if is_crystal else TalentStyle.C["gold_hi"]
	_percent_label.text = "%d%%" % int(round(ratio * 100.0))
	_reset_btn.disabled = Meta.reset_refund(current_tree) <= 0
	_reset_btn.modulate = Color(0.65, 0.68, 0.72, 1) if _reset_btn.disabled else Color(1, 1, 1, 1)


func _refresh_all() -> void:
	if _switch_crystal == null:
		return
	_refresh_top()
	_refresh_nav()
	_refresh_detail()
	_refresh_hint()
	if _chart != null:
		_chart.queue_redraw()


func _refresh_hint() -> void:
	if _hint_label == null:
		return
	var id := _chart.selected_id if _chart != null else ""
	var node := TalentTree.node_data(current_tree, id)
	var text := ""
	if node.is_empty() or id == TalentTree.root_id(current_tree):
		text = "左鍵選取 / 雙擊聚焦 · 拖曳平移 · 滾輪縮放 · 方向鍵切換節點 · Enter 升級 · Shift+Enter 買到可負擔 · F 全圖 · R 重置視角"
	else:
		var name := String(node.get("name", id))
		var rank := Meta.rank_of(current_tree, id)
		var max_rank := int(node.get("max_rank", 1))
		var st_text := ""
		if rank >= max_rank:
			st_text = "已滿級 %d/%d" % [rank, max_rank]
		elif max_rank > 1:
			st_text = "%d/%d 級" % [rank, max_rank]
		else:
			st_text = "已點亮" if rank > 0 else "未點亮"
		text = "已選：%s · %s 　·　 Enter 升級一級 · Shift+Enter 買到可負擔 · 雙擊聚焦" % [name, st_text]
	if text != _last_hint:
		_last_hint = text
		_hint_label.text = text


# ============================================================ 右側詳情
func _clear_detail() -> void:
	for ch in _detail_box.get_children():
		ch.queue_free()


func _dl(text: String, size: int, color: Color, wrap: bool = false, font_kind: String = "ui") -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", UiTheme.font(font_kind))
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return lbl


func _section(text: String, color: Color = TalentStyle.C["gold_hi"], size: int = 14) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var bar := ColorRect.new()
	bar.color = color
	bar.custom_minimum_size = Vector2(3, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(bar)
	box.add_child(_dl(text, size, color))
	return box


func _inset_panel() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", TalentStyle.panel_inset())
	return pc


func _effect_rows(effects: Dictionary, value_color: Color, sign: bool = true, size: int = 14) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	for key_v in effects:
		var key := String(key_v)
		var amount := float(effects[key_v])
		if absf(amount) < 0.000001:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var name_lbl := _dl(TalentTree.effect_label(key), size, TalentStyle.C["text_dim"])
		row.add_child(name_lbl)
		var val_lbl := _dl(TalentTree.format_effect_amount(key, amount, sign), size, value_color)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
		row.add_child(val_lbl)
		box.add_child(row)
	return box


func _next_node_texture(id: String, node: Dictionary, owned: bool, maxed: bool, available: bool) -> Texture2D:
	var kind := TalentTree.kind_of(current_tree, id)
	var branch := TalentTree.visual_branch(current_tree, id)
	if kind == "core":
		return TalentStyle.node_tex("core", branch, "lit", current_tree)
	if maxed:
		return TalentStyle.node_tex(kind, branch, "max", current_tree)
	if owned or available:
		return TalentStyle.node_tex(kind, branch, "lit", current_tree)
	return TalentStyle.node_tex(kind, branch, "dim", current_tree)


func _refresh_detail() -> void:
	if _detail_box == null:
		return
	_clear_detail()
	var id := _chart.selected_id if _chart != null else ""
	var ranks: Dictionary = Meta.talent_ranks.get(current_tree, {})
	var node := TalentTree.node_data(current_tree, id)
	if node.is_empty():
		_detail_box.add_child(_dl("點選星盤上的節點查看詳情", 16, TalentStyle.C["muted"], true))
		return
	var kind := TalentTree.kind_of(current_tree, id)
	var branch := TalentTree.visual_branch(current_tree, id)
	var def := TalentTree.branch_def(current_tree, branch)
	var color := Color(String(def.get("color", "#8FD8F2")))
	var bright := Color(String(def.get("bright", "#E6FAFF")))
	var rank := int(ranks.get(id, 0))
	var max_rank := int(node.get("max_rank", 1))
	var cost := TalentTree.cost_of(node, rank)
	var currency := Meta.talent_points(current_tree)
	var unit := "精華" if TalentTree.currency_of(current_tree, node) == "essence" else "天賦點"
	var implemented := bool(node.get("implemented", true))
	var reqs_ok := TalentTree.requirements_met(current_tree, id, ranks)
	var maxed := rank >= max_rank
	var owned := rank > 0
	var can_buy := implemented and reqs_ok and not maxed and currency >= cost
	var reason := TalentTree.block_reason(current_tree, id, ranks, currency)

	# ---- 頭部
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	_detail_box.add_child(head)
	var icon_frame := _inset_panel()
	icon_frame.custom_minimum_size = Vector2(88, 88)
	head.add_child(icon_frame)
	var icon := TextureRect.new()
	icon.texture = _next_node_texture(id, node, owned, maxed, can_buy)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(70, 70)
	if kind == "normal":
		icon.custom_minimum_size = Vector2(64, 64)
	icon_frame.add_child(icon)

	var head_col := VBoxContainer.new()
	head_col.add_theme_constant_override("separation", 2)
	head_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(head_col)
	var name_lbl := _dl(String(node.get("name", id)), 22, bright if (owned or can_buy) else TalentStyle.C["text"], true, "title")
	head_col.add_child(name_lbl)
	var cat_text := "%s · %s" % [String(def.get("name", branch)), TalentStyle.kind_name(kind, current_tree)] if not def.is_empty() else TalentStyle.kind_name(kind, current_tree)
	head_col.add_child(_dl(cat_text, 13, color))
	var rank_row := HBoxContainer.new()
	rank_row.add_theme_constant_override("separation", 8)
	head_col.add_child(rank_row)
	if max_rank > 1:
		var ticks := TalentRankTicks.new()
		rank_row.add_child(ticks)
		ticks.setup(max_rank, rank, color, kind == "increment")
		rank_row.add_child(_dl("%d / %d 級" % [rank, max_rank], 13, TalentStyle.C["gold_pale"] if maxed else TalentStyle.C["muted_hi"]))
	else:
		var status_text := "已點亮" if owned else ("可點亮" if can_buy else "未點亮")
		var status_col := TalentStyle.C["gold_pale"] if owned else (TalentStyle.C["cyan_pale"] if can_buy else TalentStyle.C["muted"])
		rank_row.add_child(_dl(status_text, 14, status_col))

	# ---- 描述
	var desc := _dl(String(node.get("desc", "")), 15, TalentStyle.C["text"], true)
	_detail_box.add_child(desc)
	_detail_box.add_child(_hsep())

	# ---- 收益：每級 / 當前累計 / 下一級
	var once: Dictionary = node.get("effects", {})
	var per_rank: Dictionary = node.get("effects_per_rank", {})
	if not once.is_empty() or not per_rank.is_empty():
		if not per_rank.is_empty():
			_detail_box.add_child(_section("每級收益"))
			_detail_box.add_child(_effect_rows(per_rank, TalentStyle.C["ice"]))
		if not once.is_empty():
			_detail_box.add_child(_section("點亮效果" if not per_rank.is_empty() else "效果"))
			_detail_box.add_child(_effect_rows(once, TalentStyle.C["ice_hi"]))
		# 當前累計
		var current_total := {}
		if owned:
			for k in once:
				current_total[k] = float(current_total.get(k, 0.0)) + float(once[k])
			for k in per_rank:
				current_total[k] = float(current_total.get(k, 0.0)) + float(per_rank[k]) * float(rank)
		_detail_box.add_child(_section("當前累計"))
		if owned and not current_total.is_empty():
			var inset_cur := _inset_panel()
			inset_cur.add_child(_effect_rows(current_total, TalentStyle.C["ice_pale"]))
			_detail_box.add_child(inset_cur)
		else:
			_detail_box.add_child(_dl("尚未點亮（0）", 13, TalentStyle.C["muted"]))
		# 下一級
		_detail_box.add_child(_section("下一級收益"))
		if not maxed:
			var next_total := {}
			if rank == 0:
				for k in once:
					next_total[k] = float(next_total.get(k, 0.0)) + float(once[k])
			for k in per_rank:
				next_total[k] = float(next_total.get(k, 0.0)) + float(per_rank[k])
			if not next_total.is_empty():
				var inset_next := _inset_panel()
				inset_next.add_child(_effect_rows(next_total, TalentStyle.C["gold_pale"]))
				_detail_box.add_child(inset_next)
		else:
			_detail_box.add_child(_dl("已達最高等級", 13, TalentStyle.C["gold_hi"]))
		# 增量樞紐額外顯示成本階梯
		if max_rank > 1 and int(node.get("cost_step", 0)) != 0:
			var steps := PackedStringArray()
			for r in max_rank:
				if r < rank:
					steps.append("✓")
				elif r == rank:
					steps.append("[%d]" % TalentTree.cost_of(node, r))
				else:
					steps.append(str(TalentTree.cost_of(node, r)))
			_detail_box.add_child(_dl("成本階梯　" + " → ".join(steps), 12, TalentStyle.C["muted"], true))

	# ---- 前置條件
	var reqs: Array = node.get("requires", [])
	if not reqs.is_empty():
		_detail_box.add_child(_hsep())
		_detail_box.add_child(_section("前置條件"))
		var req_box := VBoxContainer.new()
		req_box.add_theme_constant_override("separation", 4)
		_detail_box.add_child(req_box)
		for req_v in reqs:
			var rid := String(req_v)
			var rnode := TalentTree.node_data(current_tree, rid)
			var rrank := int(ranks.get(rid, 0))
			var rmax := int(rnode.get("max_rank", 1))
			var ok := rrank > 0
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			row.add_child(_dl("✓" if ok else "✗", 14, TalentStyle.C["success"] if ok else TalentStyle.C["danger"]))
			var req_btn := _make_plain_button("%s　%d/%d" % [String(rnode.get("name", rid)), rrank, rmax], Vector2(0, 32), 13,
				TalentStyle.C["ice_pale"] if ok else TalentStyle.C["danger_hi"])
			req_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			req_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			req_btn.pressed.connect(_on_req_pressed.bind(rid))
			row.add_child(req_btn)
			req_box.add_child(row)

	# ---- 消耗與原因
	if not maxed:
		_detail_box.add_child(_hsep())
		var cost_row := HBoxContainer.new()
		cost_row.add_theme_constant_override("separation", 6)
		_detail_box.add_child(cost_row)
		cost_row.add_child(_dl("下一級消耗", 13, TalentStyle.C["muted"]))
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cost_row.add_child(sp)
		if TalentTree.currency_of(current_tree, node) == "essence":
			var ess := TextureRect.new()
			ess.texture = TalentStyle.tex("icon_essence.png")
			ess.custom_minimum_size = Vector2(20, 20)
			ess.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ess.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cost_row.add_child(ess)
		var cost_lbl := _dl("%d %s" % [cost, unit], 17, TalentStyle.C["gold_pale"] if can_buy else TalentStyle.C["danger_hi"])
		cost_lbl.size_flags_horizontal = Control.SIZE_SHRINK_END
		cost_row.add_child(cost_lbl)

	if not implemented:
		var p_ni := _inset_panel()
		p_ni.add_child(_dl("尚未實裝，暫不可點亮", 14, TalentStyle.C["muted"], true))
		_detail_box.add_child(p_ni)
	elif maxed:
		var p_max := _inset_panel()
		var max_row := HBoxContainer.new()
		max_row.add_theme_constant_override("separation", 8)
		var ck := ColorRect.new()
		ck.color = TalentStyle.C["gold_hi"]
		ck.custom_minimum_size = Vector2(12, 12)
		ck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		max_row.add_child(ck)
		max_row.add_child(_dl("已達最高等級 · 完成", 15, TalentStyle.C["gold_pale"]))
		p_max.add_child(max_row)
		_detail_box.add_child(p_max)
	elif not reqs_ok or not can_buy:
		var p_reason := _inset_panel()
		var reason_lbl := _dl(reason if reason != "" else "暫不可購買", 14, TalentStyle.C["danger_hi"], true)
		reason_lbl.name = "ReasonLabel"
		p_reason.add_child(reason_lbl)
		_detail_box.add_child(p_reason)

	# ---- 操作按鈕
	if implemented and not maxed:
		var btn_color := TalentStyle.C["gold_pale"] if can_buy else TalentStyle.C["danger_hi"]
		var btn_text := ("升級一級　·　%d %s" % [cost, unit]) if rank > 0 else ("點亮　·　%d %s" % [cost, unit])
		var up_btn := _make_plain_button(btn_text, Vector2(0, 48), 17, btn_color)
		up_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		up_btn.tooltip_text = "Enter"
		up_btn.pressed.connect(_on_upgrade_requested.bind(id))
		_detail_box.add_child(up_btn)
		if max_rank > 1:
			var n := TalentTree.affordable_ranks(current_tree, id, ranks, currency)
			var total_cost := TalentTree.cost_to_rank(node, rank, rank + n)
			var many_text := ""
			if n >= 1:
				many_text = "購買可負擔等級　+%d 級　·　%d %s" % [n, total_cost, unit]
			else:
				many_text = "買到可負擔等級　·　餘額不足"
			var many_btn := _make_plain_button(many_text, Vector2(0, 42), 15,
				TalentStyle.C["cyan_pale"] if n >= 1 else TalentStyle.C["muted"])
			many_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			many_btn.disabled = n <= 0
			many_btn.tooltip_text = "Shift+Enter：一次買到目前能負擔的最高等級"
			many_btn.pressed.connect(_on_upgrade_all_requested.bind(id))
			_detail_box.add_child(many_btn)

	# ---- 叢集控制
	var cid := String(node.get("cluster", id))
	var cdata := TalentTree.cluster_data(current_tree, cid)
	if bool(cdata.get("expandable", false)):
		var crow := HBoxContainer.new()
		crow.add_theme_constant_override("separation", 8)
		_detail_box.add_child(crow)
		if current_tree != "hero":
			var open := _chart.is_cluster_open(cid)
			var cbtn := _make_plain_button(("收起此組" if open else "展開此組（%d）" % int(cdata.get("size", 0))), Vector2(0, 34), 14, TalentStyle.C["cyan_pale"])
			cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cbtn.pressed.connect(_on_toggle_cluster.bind(cid))
			crow.add_child(cbtn)
		var fbtn := _make_plain_button("聚焦此組", Vector2(0, 34), 14, TalentStyle.C["ice_hi"])
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fbtn.pressed.connect(_on_focus_cluster.bind(cid))
		crow.add_child(fbtn)

	# ---- 屬性總覽（可折疊）
	_detail_box.add_child(_hsep())
	var eff := TalentTree.effect_sum(current_tree, ranks)
	var eff_keys: Array = []
	for k in eff:
		if absf(float(eff[k])) > 0.000001:
			eff_keys.append(String(k))
	eff_keys.sort_custom(func(a: String, b: String) -> bool:
		return TalentTree.effect_label(a) < TalentTree.effect_label(b))
	var head_text := ("▾ 目前累計加成（%d 項）" % eff_keys.size()) if _stats_open else ("▸ 目前累計加成（%d 項）" % eff_keys.size())
	var stat_toggle := _make_plain_button(head_text, Vector2(0, 34), 14, TalentStyle.C["gold_hi"])
	stat_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
	stat_toggle.pressed.connect(func() -> void:
		_stats_open = not _stats_open
		Sfx.play("ui_click", -12.0)
		_refresh_detail())
	_detail_box.add_child(stat_toggle)
	if _stats_open:
		var inset := _inset_panel()
		if eff_keys.is_empty():
			inset.add_child(_dl("尚未有生效的加成", 13, TalentStyle.C["muted"]))
		else:
			var box := VBoxContainer.new()
			box.add_theme_constant_override("separation", 2)
			for k in eff_keys:
				var row := HBoxContainer.new()
				row.add_child(_dl(TalentTree.effect_label(k), 13, TalentStyle.C["text_dim"]))
				var val := _dl(TalentTree.format_effect_amount(k, float(eff[k]), true), 13, TalentStyle.C["ice"])
				val.size_flags_horizontal = Control.SIZE_SHRINK_END
				val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				row.add_child(val)
				box.add_child(row)
			inset.add_child(box)
		_detail_box.add_child(inset)


# ============================================================ 操作
func _on_selection_changed(_id: String) -> void:
	_refresh_detail()
	_refresh_hint()
	_refresh_nav()


func _on_req_pressed(id: String) -> void:
	_chart.select_and_focus(id)
	Sfx.play("ui_click", -10.0)


func _on_toggle_cluster(cid: String) -> void:
	_chart.toggle_cluster(cid)
	Sfx.play("ui_click", -10.0)
	_refresh_detail()


func _on_focus_cluster(cid: String) -> void:
	var cdata := TalentTree.cluster_data(current_tree, cid)
	var trunk := String(cdata.get("trunk", ""))
	if trunk == "":
		return
	_chart.open_cluster(cid)
	_chart.select_and_focus(trunk)
	_chart.focus_node(trunk, 1.0)
	Sfx.play("ui_click", -10.0)


func _on_upgrade_requested(id: String) -> void:
	_do_upgrade(id, false)


func _on_upgrade_all_requested(id: String) -> void:
	_do_upgrade(id, true)


func _do_upgrade(id: String, all_affordable: bool) -> void:
	var ranks: Dictionary = Meta.talent_ranks.get(current_tree, {})
	var node := TalentTree.node_data(current_tree, id)
	if node.is_empty():
		return
	var rank := int(ranks.get(id, 0))
	var max_rank := int(node.get("max_rank", 1))
	if rank >= max_rank:
		return
	var reason := TalentTree.block_reason(current_tree, id, ranks, Meta.talent_points(current_tree))
	if reason != "":
		_toast(reason, "error")
		_chart.play_error_fx(id)
		Sfx.play("ui_click", -10.0, 0.72)
		_refresh_detail()
		return
	var bought := 0
	if all_affordable:
		bought = Meta.buy_affordable(current_tree, id)
	else:
		bought = 1 if Meta.rank_up(current_tree, id) else 0
	if bought <= 0:
		_toast("無法升級", "error")
		_chart.play_error_fx(id)
		return
	Sfx.play("ui_click", -4.0)
	_chart.play_upgrade_fx(id)
	_chart.select_node(id, false)
	var new_rank := Meta.rank_of(current_tree, id)
	var new_max := int(node.get("max_rank", 1))
	var nm := String(node.get("name", id))
	if new_rank >= new_max:
		_toast("滿級完成：%s　%d / %d" % [nm, new_rank, new_max], "gold")
	elif bought > 1:
		_toast("%s　+%d 級 → %d / %d" % [nm, bought, new_rank, new_max], "ok")
	else:
		_toast("%s　→　%d / %d" % [nm, new_rank, new_max], "ok")
	_refresh_all()


func _on_show_all_pressed() -> void:
	show_all = not show_all
	_chart.set_show_all(show_all)
	if show_all:
		# 全圖：清掉分支聚焦與手動收合，鏡頭回到整棵星盤
		_chart.manual_closed.clear()
		_chart.fit_view(true, true)
	_show_all_btn.text = "收起" if show_all else "全圖"
	_show_all_btn.modulate = Color(1.0, 0.92, 0.72, 1) if show_all else Color(1, 1, 1, 1)
	Sfx.play("ui_click", -10.0)
	_refresh_all()


func _on_reset_view() -> void:
	_chart.reset_view()
	_chart.selected_id = TalentTree.root_id(current_tree)
	_chart.hover_id = ""
	Sfx.play("ui_click", -10.0)
	_refresh_all()


# ============================================================ 重設確認框
func _open_reset_modal() -> void:
	if _modal_open:
		return
	var refund := Meta.reset_refund(current_tree)
	var ranks: Dictionary = Meta.talent_ranks.get(current_tree, {})
	var rid := TalentTree.root_id(current_tree)
	var count := 0
	for id in ranks:
		if String(id) != rid and int(ranks[id]) > 0:
			count += 1
	if refund <= 0:
		_toast("尚無已投入的資源可返還", "error")
		return
	var tree_name := "水晶星盤" if current_tree == "crystal" else "英雄星盤"
	var unit := "精華" if current_tree == "crystal" else "天賦點"
	_modal_title.text = "重設%s？" % tree_name
	_modal_body.text = "將返還 %d %s（已投入 %d，共 %d 個已點亮節點）。\n星盤上所有已點亮節點將熄滅，只保留核心；此操作無法復原。" % [
		refund, unit, Meta.total_invested(current_tree), count]
	_modal.visible = true
	_modal_open = true
	_modal_cancel.grab_focus()


func _close_modal() -> void:
	if not _modal_open:
		return
	_modal.visible = false
	_modal_open = false


func _do_reset() -> void:
	if not _modal_open:
		return
	_close_modal()
	var refund := Meta.reset_tree(current_tree)
	_chart.expanded.clear()
	_chart.manual_closed.clear()
	show_all = false
	_chart.set_show_all(false)
	_show_all_btn.text = "全圖"
	_show_all_btn.modulate = Color(1, 1, 1, 1)
	_stats_open = false
	_chart.select_node(TalentTree.root_id(current_tree), false)
	_chart.fit_view(true, true)
	Sfx.play("ui_click", -6.0)
	var unit := "精華" if current_tree == "crystal" else "天賦點"
	_toast("已重設星盤，返還 %d %s" % [refund, unit], "ok")
	_refresh_all()


# ============================================================ 提示條
func _toast(text: String, kind: String = "ok") -> void:
	if _toast_box == null:
		return
	_toast_label.text = text
	var col := TalentStyle.C["gold_pale"]
	if kind == "error":
		col = TalentStyle.C["danger_hi"]
	elif kind == "ok":
		col = TalentStyle.C["ice_pale"]
	_toast_label.add_theme_color_override("font_color", col)
	_toast_box.visible = true
	_toast_box.modulate = Color(1, 1, 1, 1)
	_toast_box.reset_size()
	var r := _chart.get_global_rect() if _chart != null else Rect2(NAV_W, TOP_H, 1600.0 - NAV_W - SIDE_W, 900.0 - TOP_H - BOTTOM_H)
	var sz := _toast_box.size
	if sz.x < 40.0:
		sz = _toast_box.get_combined_minimum_size()
	_toast_box.position = Vector2(round(r.position.x + (r.size.x - sz.x) * 0.5), round(r.position.y + r.size.y - sz.y - 16.0))
	_toast_time = 1.9


# ============================================================ 全域鍵盤
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if _modal_open:
		if key.keycode == KEY_ESCAPE:
			_close_modal()
			get_viewport().set_input_as_handled()
		return
	match key.keycode:
		KEY_ESCAPE, KEY_T:
			close()
			get_viewport().set_input_as_handled()
		KEY_F:
			_on_show_all_pressed()
			get_viewport().set_input_as_handled()
		KEY_R:
			if key.shift_pressed:
				_open_reset_modal()
			else:
				_on_reset_view()
			get_viewport().set_input_as_handled()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			var idx: int = key.keycode - KEY_1
			var defs := TalentTree.visual_branches(current_tree)
			if idx >= 0 and idx < defs.size():
				_on_branch_pressed(String(defs[idx].get("id", "")))
				get_viewport().set_input_as_handled()
		KEY_HOME, KEY_0:
			_on_reset_view()
			get_viewport().set_input_as_handled()
		KEY_EQUAL, KEY_KP_ADD:
			_chart.zoom_step(1)
			get_viewport().set_input_as_handled()
		KEY_MINUS, KEY_KP_SUBTRACT:
			_chart.zoom_step(-1)
			get_viewport().set_input_as_handled()


# ============================================================ 測試 / 除錯接口
func debug_select(id: String) -> void:
	if _chart._by_id.has(id):
		_chart.select_node(id)


func debug_upgrade(id: String) -> void:
	_do_upgrade(id, false)


func debug_buy_affordable(id: String) -> void:
	_do_upgrade(id, true)


func debug_refresh() -> void:
	_refresh_all()


func debug_set_show_all(v: bool) -> void:
	if show_all != v:
		_on_show_all_pressed()


func debug_reset_confirm() -> void:
	_open_reset_modal()


func debug_is_modal_open() -> bool:
	return _modal_open


func debug_confirm_reset() -> void:
	_do_reset()


func debug_close_modal() -> void:
	_close_modal()


func debug_clear_selection() -> void:
	if _chart == null:
		return
	_chart.hover_id = ""
	_chart.selected_id = ""
	_chart.queue_redraw()
	_refresh_all()


func debug_focus_node(id: String, p_zoom: float = 1.0, instant: bool = true) -> void:
	if not _chart._by_id.has(id):
		return
	_chart.open_cluster(String(_chart._by_id[id]["cluster"]))
	_chart.select_node(id, false)
	_refresh_detail()
	_chart.target_center = _chart._by_id[id]["pos"]
	_chart.target_zoom = p_zoom
	if instant and _chart.size.x > 10.0:
		_chart.cam_center = _chart._clamp_center(_chart.target_center, _chart.target_zoom)
		_chart.cam_zoom = _chart.target_zoom
		_chart._cam_moving = false
		_chart.queue_redraw()
	else:
		_chart._cam_moving = true
	_refresh_nav()


func debug_focus_branch(branch_id: String) -> void:
	_chart.focus_branch_view(branch_id)


func debug_fit(instant: bool = true) -> void:
	if instant and _chart.size.x > 10.0:
		_chart.cam_center = Vector2.ZERO
		_chart.cam_zoom = _chart._fit_zoom()
		_chart.target_center = _chart.cam_center
		_chart.target_zoom = _chart.cam_zoom
		_chart._cam_moving = false
		_chart._fit_pending = false
		_chart.focus_branch = ""
		_chart.queue_redraw()
	else:
		_chart.fit_view(false, true)
	_refresh_nav()


func debug_chart() -> TalentChart:
	return _chart


func debug_label_rects() -> Array:
	return _chart.debug_label_rects()


func debug_visible_rects() -> Array:
	return _chart.debug_visible_rects()
