class_name TalentChart
extends Control
## 水晶星盤畫布：自繪放射狀星圖（星塵、刻度環、扇區、像素連線、節點多狀態、標籤、提示、特效）。
## 只負責「畫」與「操作鏡頭/選取」；數值與存檔由 Meta 管理，右側詳情與頂欄由 TalentPanel 管理。
## 座標：世界座標以星盤中心為原點；節點座標靜態來自 layout，不在購買後重排。

signal selection_changed(id: String)
signal focus_cleared
signal upgrade_requested(id: String)
signal upgrade_all_requested(id: String)

const MIN_ZOOM := 0.20
const MAX_ZOOM := 1.85
const FIT_PAD := 0.945
const AUTO_EXPAND_ZOOM := 0.72
const FAR_LOD_ZOOM := 0.52      # 低於此縮放：節點改用精簡像素星石標記
const BADGE_ZOOM := 0.60        # 低於此縮放：不畫 +N 展開徽章
const LABEL_ZOOM := 0.56
const HUB_LABEL_ZOOM := 0.50
const NORMAL_LABEL_ZOOM := 0.80
const PIVOT_PAD := 14.0

var tree_id := "crystal"
var show_all := false
var selected_id := ""
var hover_id := ""
var focus_branch := ""
## 手動展開 / 手動收起（僅在自動展開縮放閾值附近有意義）
var expanded: Dictionary = {}
var manual_closed: Dictionary = {}

var cam_center := Vector2.ZERO
var cam_zoom := 0.4
var target_center := Vector2.ZERO
var target_zoom := 0.4

var _cam_moving := false
var _fit_pending := false
var _records: Array[Dictionary] = []
var _by_id: Dictionary = {}
var _children: Dictionary = {}
var _node_index: Dictionary = {}
var _branch_defs: Dictionary = {}
var _branch_ids: Array[String] = []
var _canvas_size := Vector2(2000.0, 1600.0)
var _ring_base := 300.0
var _ring_step := 68.0
var _rings: PackedFloat32Array = PackedFloat32Array()
var _incr_radius := 900.0
var _max_radius := 1000.0
var _stars: Array = []
var _dust: Array = []
var _fx: Array = []
var _anim_time := 0.0
var _drag_active := false
var _drag_button := 0
var _drag_origin := Vector2.ZERO
var _drag_cam := Vector2.ZERO
var _press_node := false
var _press_pos := Vector2.ZERO
var _press_moved := false
var _mouse_pos := Vector2.ZERO
var _label_rects: Array = []
var _last_visible_count := 0
var _last_draw_ms := 0.0


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_ARROW


func _ready() -> void:
	mouse_exited.connect(_on_mouse_exited)
	resized.connect(_on_resized)
	set_process(true)


# ============================================================ 載入星盤
func set_tree(p_tree: String) -> void:
	tree_id = p_tree
	_load_tree()
	selected_id = TalentTree.root_id(tree_id)
	hover_id = ""
	focus_branch = ""
	expanded.clear()
	manual_closed.clear()
	_fx.clear()
	fit_view(false, true)
	selection_changed.emit(selected_id)


func _load_tree() -> void:
	TalentTree.ensure_loaded()
	_records.clear()
	_by_id.clear()
	_children.clear()
	_branch_defs.clear()
	_branch_ids.clear()
	_canvas_size = TalentTree.canvas_size(tree_id)
	var layout := TalentTree.layout(tree_id)
	_ring_base = float(layout.get("ring_base", 300.0))
	_ring_step = float(layout.get("ring_step", 68.0))
	_incr_radius = float(layout.get("incr_radius", 900.0))
	_max_radius = _incr_radius + 72.0
	_rings = PackedFloat32Array()
	var ring_count := 0
	if layout.has("ring_step"):
		ring_count = int(layout.get("ring_count", 9))
	else:
		ring_count = 5
	for i in ring_count:
		_rings.append(_ring_base + float(i) * _ring_step)
	for b in TalentTree.visual_branches(tree_id):
		var bid := String(b.get("id", ""))
		_branch_defs[bid] = b
		_branch_ids.append(bid)
	var center := TalentTree.center_of(tree_id)
	for node in TalentTree.nodes(tree_id):
		var id := String(node.get("id", ""))
		var pos := TalentTree.position_of(tree_id, id) - center
		var kind := TalentTree.kind_of(tree_id, id)
		var branch := TalentTree.visual_branch(tree_id, id)
		if kind == "core":
			branch = ""
		var parents: Array = node.get("requires", [])
		var radius := float(node.get("radius", pos.length()))
		var angle := float(node.get("angle", rad_to_deg(atan2(pos.y, pos.x))))
		var rec := {
			"id": id, "node": node, "pos": pos, "radius": radius, "angle": angle,
			"kind": kind, "branch": branch, "cluster": String(node.get("cluster", id)),
			"is_trunk": bool(node.get("is_trunk", true)), "max_rank": int(node.get("max_rank", 1)),
			"size": TalentStyle.node_size(kind), "parents": parents,
		}
		_records.append(rec)
		_by_id[id] = rec
		_children[id] = []
		_node_index[id] = rec
	# 子節點表
	for rec in _records:
		for p_v in rec["parents"]:
			var pid := String(p_v)
			if _children.has(pid):
				(_children[pid] as Array).append(String(rec["id"]))
	_build_decor()


func _build_decor() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261223
	_stars.clear()
	for i in 190:
		var p := Vector2(rng.randf_range(-_canvas_size.x * 0.5, _canvas_size.x * 0.5),
			rng.randf_range(-_canvas_size.y * 0.5, _canvas_size.y * 0.5))
		var gold := rng.randf() < (0.55 if tree_id == "hero" else 0.22)
		var cool := Color("#86C2EA") if tree_id == "hero" else TalentStyle.C["ice_hi"]
		_stars.append({
			"p": p, "s": 2.0 if rng.randf() < 0.28 else 1.0,
			"c": TalentStyle.C["gold_hi"] if gold else cool,
			"a": rng.randf_range(0.07, 0.26), "cross": rng.randf() < 0.10,
		})
	_dust.clear()
	for bid in _branch_ids:
		var sector: Array = _branch_defs[bid].get("sector", [0.0, 360.0])
		var a0 := float(sector[0]) + 2.0
		var a1 := float(sector[1]) - 2.0
		var r := 130.0
		while r < _max_radius:
			var a := a0
			while a <= a1:
				if rng.randf() < 0.42:
					var jr := r + rng.randf_range(-9.0, 9.0)
					var ja := a + rng.randf_range(-1.2, 1.2)
					var rad := deg_to_rad(ja)
					_dust.append({
						"p": Vector2(cos(rad), sin(rad)) * jr, "b": bid,
						"a": rng.randf_range(0.06, 0.17), "s": 2.0 if rng.randf() < 0.2 else 1.0,
					})
				a += 4.0
			r += 30.0


# ============================================================ 相機
func _fit_zoom() -> float:
	if size.x < 10.0 or size.y < 10.0:
		return cam_zoom
	var z := minf(size.x / _canvas_size.x, size.y / _canvas_size.y) * FIT_PAD
	return clampf(z, MIN_ZOOM, MAX_ZOOM)


func fit_view(animate: bool = true, clear_focus: bool = true) -> void:
	if clear_focus:
		focus_branch = ""
		manual_closed.clear()
	target_center = Vector2.ZERO
	target_zoom = _fit_zoom()
	if animate:
		_cam_moving = true
	else:
		cam_center = target_center
		cam_zoom = target_zoom
		_cam_moving = false
		if size.x < 10.0:
			_fit_pending = true
	queue_redraw()


func reset_view() -> void:
	fit_view(true, true)
	queue_redraw()


func focus_node(id: String, p_zoom: float = -1.0, open_cluster: bool = true) -> void:
	var rec: Dictionary = _by_id.get(id, {})
	if rec.is_empty():
		return
	if open_cluster:
		var cid := String(rec["cluster"])
		var cdata := TalentTree.cluster_data(tree_id, cid)
		if bool(cdata.get("expandable", false)):
			expanded[cid] = true
			manual_closed.erase(cid)
	target_center = rec["pos"]
	var z := p_zoom if p_zoom > 0.0 else maxf(cam_zoom, 0.92)
	target_zoom = clampf(z, MIN_ZOOM, MAX_ZOOM)
	target_center = _clamp_center(target_center, target_zoom)
	_cam_moving = true
	queue_redraw()


func focus_branch_view(branch_id: String) -> void:
	if not _branch_defs.has(branch_id):
		return
	focus_branch = branch_id
	var min_v := Vector2(INF, INF)
	var max_v := Vector2(-INF, -INF)
	for rec in _records:
		var b := String(rec["branch"])
		if b == branch_id:
			var p: Vector2 = rec["pos"]
			min_v.x = minf(min_v.x, p.x)
			min_v.y = minf(min_v.y, p.y)
			max_v.x = maxf(max_v.x, p.x)
			max_v.y = maxf(max_v.y, p.y)
	var center := (min_v + max_v) * 0.5
	var bw := (max_v.x - min_v.x) + 260.0
	var bh := (max_v.y - min_v.y) + 260.0
	var z := minf(size.x / bw, size.y / bh) if size.x > 10.0 else 0.55
	target_center = center
	target_zoom = clampf(z, 0.46, 0.86)
	target_center = _clamp_center(target_center, target_zoom)
	_cam_moving = true
	queue_redraw()


func zoom_step(dir: int) -> void:
	var factor := 1.18 if dir > 0 else 1.0 / 1.18
	_zoom_at_screen(size * 0.5, cam_zoom * factor)


func _zoom_at_screen(pivot: Vector2, new_zoom: float) -> void:
	var nz := clampf(new_zoom, MIN_ZOOM, MAX_ZOOM)
	var world_before := _screen_to_world(pivot)
	target_zoom = nz
	target_center = _clamp_center(world_before - (pivot - size * 0.5) / nz, nz)
	_cam_moving = true
	queue_redraw()


func _clamp_center(c: Vector2, z: float) -> Vector2:
	var hw := size.x * 0.5 / maxf(z, 0.01)
	var hh := size.y * 0.5 / maxf(z, 0.01)
	var lim_x := maxf(0.0, _canvas_size.x * 0.5 + 80.0 - hw)
	var lim_y := maxf(0.0, _canvas_size.y * 0.5 + 80.0 - hh)
	return Vector2(clampf(c.x, -lim_x, lim_x), clampf(c.y, -lim_y, lim_y))


func _screen(p: Vector2) -> Vector2:
	return size * 0.5 + (p - cam_center) * cam_zoom


func _screen_to_world(s: Vector2) -> Vector2:
	return cam_center + (s - size * 0.5) / cam_zoom


func _node_factor() -> float:
	return clampf(cam_zoom / 0.55, 0.80, 1.0)


func _node_draw_size(rec: Dictionary) -> float:
	var kind := String(rec["kind"])
	var factor := _node_factor()
	if kind == "core":
		factor = clampf(cam_zoom / 0.42, 0.82, 1.0)
	return float(rec["size"]) * factor * cam_zoom


func _on_resized() -> void:
	if _fit_pending and size.x > 10.0:
		_fit_pending = false
		fit_view(false, true)
	else:
		_clamp_camera_now()
	queue_redraw()


func _clamp_camera_now() -> void:
	if size.x < 10.0:
		return
	var clamped := _clamp_center(target_center, target_zoom)
	if clamped != target_center:
		target_center = clamped
		if not _cam_moving:
			cam_center = clamped
	var clamped_cam := _clamp_center(cam_center, cam_zoom)
	if clamped_cam != cam_center:
		cam_center = clamped_cam


# ============================================================ 選取 / 展開
func select_node(id: String, emit: bool = true) -> void:
	if selected_id == id:
		queue_redraw()
		return
	selected_id = id
	if emit:
		selection_changed.emit(id)
	queue_redraw()


func select_and_focus(id: String) -> void:
	select_node(id)
	focus_node(id, maxf(cam_zoom, 0.9))


func _cluster_open(cid: String) -> bool:
	# 英雄星盤的節點皆直接依賴核心（非增量鏈），不收起子組，全數常駐可見
	if show_all or expanded.has(cid) or tree_id == "hero":
		return true
	if cam_zoom >= AUTO_EXPAND_ZOOM and not manual_closed.has(cid):
		return true
	return false


## 英雄星盤節點較少、間距大：不做遠景星石降級，全圖即顯示完整像素節點
func _far_lod_zoom() -> float:
	return 0.0 if tree_id == "hero" else FAR_LOD_ZOOM


func _label_zoom_for(kind: String) -> float:
	if tree_id == "hero":
		# 英雄星盤全圖適配約 0.38 倍：關鍵/主幹名稱此時即顯示，普通節點放大後才出現
		if kind == "increment":
			return 0.34
		if kind == "trunk" or kind == "key":
			return 0.36
		return 0.52
	if kind == "increment":
		return HUB_LABEL_ZOOM
	if kind == "trunk" or kind == "key":
		return LABEL_ZOOM
	return NORMAL_LABEL_ZOOM


func is_cluster_open(cid: String) -> bool:
	return _cluster_open(cid)


func toggle_cluster(cid: String) -> void:
	if _cluster_open(cid):
		manual_closed[cid] = true
		expanded.erase(cid)
	else:
		expanded[cid] = true
		manual_closed.erase(cid)
	queue_redraw()


func open_cluster(cid: String) -> void:
	expanded[cid] = true
	manual_closed.erase(cid)
	queue_redraw()


func set_show_all(v: bool) -> void:
	show_all = v
	queue_redraw()


func set_selected_external(id: String) -> void:
	selected_id = id
	queue_redraw()


func visible_records() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	for rec in _records:
		if _is_visible(rec, ranks):
			out.append(rec)
	return out


func _is_visible(rec: Dictionary, ranks: Dictionary) -> bool:
	var id := String(rec["id"])
	if id == TalentTree.root_id(tree_id):
		return true
	var fog := TalentTree.is_visible(tree_id, id, ranks, show_all)
	if not fog:
		return false
	if String(rec["kind"]) == "increment":
		return true
	if bool(rec["is_trunk"]) or show_all:
		return true
	if int(ranks.get(id, 0)) > 0:
		return true
	return _cluster_open(String(rec["cluster"]))


func ensure_visible_on_screen(rec: Dictionary) -> void:
	if size.x < 10.0:
		return
	var sp := _screen(rec["pos"])
	var safe := Rect2(size * 0.18, size * 0.64)
	if not safe.has_point(sp):
		target_center = rec["pos"]
		target_center = _clamp_center(target_center, target_zoom)
		_cam_moving = true


## 方向鍵選取：在可見節點中挑方向最接近、距離最短的下一個
func move_selection(dir: Vector2i) -> void:
	var cur: Dictionary = _by_id.get(selected_id, {})
	if cur.is_empty():
		var root_rec: Dictionary = _by_id.get(TalentTree.root_id(tree_id), {})
		if not root_rec.is_empty():
			select_node(String(root_rec["id"]))
		return
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	var from: Vector2 = cur["pos"]
	var best := ""
	var best_score := INF
	for rec in _records:
		if String(rec["id"]) == selected_id:
			continue
		if not _is_visible(rec, ranks):
			continue
		var d: Vector2 = rec["pos"] - from
		var along := d.x * float(dir.x) + d.y * float(dir.y)
		if along <= 8.0:
			continue
		var perp := absf(d.x * float(dir.y) - d.y * float(dir.x))
		if perp > along * 1.6 + 30.0:
			continue
		var score := along + perp * 1.9
		if score < best_score:
			best_score = score
			best = String(rec["id"])
	if best != "":
		select_node(best)
		ensure_visible_on_screen(_by_id[best])
		queue_redraw()


func _hit_node(pos: Vector2, include_hidden: bool = false) -> String:
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	var best := ""
	var best_d := INF
	for rec in _records:
		if not include_hidden and not _is_visible(rec, ranks):
			continue
		var c := _screen(rec["pos"])
		var r := _node_draw_size(rec) * 0.46 + 4.0
		if rec["kind"] == "increment":
			r = maxf(r, _pip_total_width() * 0.5 + 3.0)
		var d := pos.distance_to(c)
		if d <= r and d < best_d:
			best_d = d
			best = String(rec["id"])
	return best


func _expand_badge_rect(rec: Dictionary) -> Rect2:
	var c := _screen(rec["pos"])
	var half := _node_draw_size(rec) * 0.5
	var w := 26.0
	var h := 18.0
	return Rect2(c.x + half - 6.0, c.y + half - 10.0, w, h)


func _expand_badge_at(pos: Vector2) -> String:
	if cam_zoom < BADGE_ZOOM or tree_id == "hero":
		return ""
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	for rec in _records:
		if not _is_visible(rec, ranks):
			continue
		if String(rec["kind"]) == "increment" or not bool(rec["is_trunk"]):
			continue
		var cdata := TalentTree.cluster_data(tree_id, String(rec["cluster"]))
		if not bool(cdata.get("expandable", false)):
			continue
		if _cluster_open(String(rec["cluster"])):
			continue
		if _expand_badge_rect(rec).grow(4.0).has_point(pos):
			return String(rec["id"])
	return ""


# ============================================================ 特效
func play_upgrade_fx(id: String) -> void:
	var rec: Dictionary = _by_id.get(id, {})
	if rec.is_empty():
		return
	var maxed := int(Meta.rank_of(tree_id, id)) >= int(rec["max_rank"])
	_fx.append({"type": "max" if maxed else "upgrade", "id": id, "pos": rec["pos"], "t": 0.0,
		"dur": 0.62 if maxed else 0.42, "branch": String(rec["branch"])})
	queue_redraw()


func play_error_fx(id: String) -> void:
	var rec: Dictionary = _by_id.get(id, {})
	if rec.is_empty():
		return
	_fx.append({"type": "error", "id": id, "pos": rec["pos"], "t": 0.0, "dur": 0.45, "branch": String(rec["branch"])})
	queue_redraw()


# ============================================================ 每幀更新（僅動畫時重繪）
func _process(delta: float) -> void:
	if not visible:
		return
	_anim_time += delta
	var dirty := false
	if _cam_moving:
		var k := 1.0 - exp(-delta * 11.0)
		cam_zoom = lerpf(cam_zoom, target_zoom, k)
		cam_center = cam_center.lerp(target_center, k)
		if absf(cam_zoom - target_zoom) < 0.0006 and cam_center.distance_to(target_center) < 0.4:
			cam_zoom = target_zoom
			cam_center = target_center
			_cam_moving = false
		dirty = true
	if not _fx.is_empty():
		var kept: Array = []
		for fx_v in _fx:
			var fx: Dictionary = fx_v
			fx["t"] = float(fx["t"]) + delta
			if float(fx["t"]) < float(fx["dur"]):
				kept.append(fx)
		_fx = kept
		dirty = true
	if dirty:
		queue_redraw()


# ============================================================ 輸入
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)
	elif event is InputEventKey:
		_handle_key(event as InputEventKey)


func _handle_mouse_button(mb: InputEventMouseButton) -> void:
	_mouse_pos = mb.position
	if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		if mb.pressed:
			var factor := 1.14 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.14
			_zoom_at_screen(mb.position, target_zoom * factor)
		accept_event()
		return
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		grab_focus()
		# 先檢查展開徽章
		var badge_id := _expand_badge_at(mb.position)
		if badge_id != "":
			var rec_b: Dictionary = _by_id[badge_id]
			toggle_cluster(String(rec_b["cluster"]))
			select_node(badge_id)
			accept_event()
			return
		var hit := _hit_node(mb.position)
		if hit != "":
			if mb.double_click:
				select_node(hit)
				focus_node(hit, maxf(cam_zoom, 0.96))
			else:
				select_node(hit)
				_press_node = true
				_press_pos = mb.position
				_press_moved = false
			accept_event()
			return
		if mb.double_click:
			fit_view(true, true)
			focus_cleared.emit()
			accept_event()
			return
		# 空白處：拖曳平移
		_press_node = false
		_start_drag(mb)
		accept_event()
		return
	if (mb.button_index == MOUSE_BUTTON_MIDDLE or mb.button_index == MOUSE_BUTTON_RIGHT) and mb.pressed:
		grab_focus()
		_start_drag(mb)
		accept_event()
		return
	if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT] and not mb.pressed:
		if _drag_active and mb.button_index == _drag_button:
			_drag_active = false
			if mb.button_index == MOUSE_BUTTON_LEFT and not _press_moved and not _press_node:
				if focus_branch != "":
					focus_branch = ""
					focus_cleared.emit()
					queue_redraw()
		_press_node = false
		_press_moved = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		accept_event()


func _start_drag(mb: InputEventMouseButton) -> void:
	_drag_active = true
	_drag_button = mb.button_index
	_drag_origin = mb.position
	_drag_cam = cam_center
	_press_moved = false


func _handle_mouse_motion(mm: InputEventMouseMotion) -> void:
	_mouse_pos = mm.position
	if _drag_active:
		var delta := mm.position - _drag_origin
		if delta.length() > 4.0:
			_press_moved = true
		var nc := _drag_cam - delta / cam_zoom
		cam_center = _clamp_center(nc, cam_zoom)
		target_center = cam_center
		target_zoom = cam_zoom
		_cam_moving = false
		mouse_default_cursor_shape = Control.CURSOR_DRAG
		queue_redraw()
		accept_event()
		return
	var badge_hit := _expand_badge_at(mm.position)
	var new_hover := "" if badge_hit != "" else _hit_node(mm.position)
	var changed := new_hover != hover_id
	hover_id = new_hover
	if changed or new_hover != "" or badge_hit != "":
		queue_redraw()
	if new_hover != "" or badge_hit != "":
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else:
		mouse_default_cursor_shape = Control.CURSOR_ARROW


func _handle_key(key: InputEventKey) -> void:
	if not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_LEFT:
			move_selection(Vector2i(-1, 0)); accept_event()
		KEY_RIGHT:
			move_selection(Vector2i(1, 0)); accept_event()
		KEY_UP:
			move_selection(Vector2i(0, -1)); accept_event()
		KEY_DOWN:
			move_selection(Vector2i(0, 1)); accept_event()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if selected_id != "":
				if key.shift_pressed:
					upgrade_all_requested.emit(selected_id)
				else:
					upgrade_requested.emit(selected_id)
			accept_event()


func _on_mouse_exited() -> void:
	if hover_id != "" and not _drag_active:
		hover_id = ""
		queue_redraw()


# ============================================================ 繪製：背景層
func _draw() -> void:
	if size.x < 10.0 or size.y < 10.0:
		return
	var t0 := Time.get_ticks_usec()
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	var currency: int = Meta.talent_points(tree_id)
	draw_rect(Rect2(Vector2.ZERO, size), TalentStyle.C["void"], true)

	var ctx := _build_context(ranks, currency)
	_draw_backdrop_bands()
	_draw_sector_wedges(ctx)
	_draw_dust(ctx)
	_draw_rings(ctx)
	_draw_stars(ctx)
	_draw_core_halo()
	_draw_branch_titles(ctx)
	_draw_links(ctx)
	_draw_nodes(ctx)
	_draw_labels(ctx)
	_draw_tooltip(ctx)
	_draw_fx(ctx)
	# 邊緣暗角（像素階梯，不用平滑漸層）
	_draw_edge_shade()
	_last_draw_ms = float(Time.get_ticks_usec() - t0) / 1000.0


func _draw_backdrop_bands() -> void:
	# 低對比棋盤掃紋：只在上下邊緣各 26px，中央保持乾淨
	var w := size.x
	for y in range(0, 18, 2):
		draw_rect(Rect2(0, y, w, 1), Color(0.32, 0.45, 0.52, 0.030))
	for y in range(int(size.y) - 18, int(size.y), 2):
		draw_rect(Rect2(0, y, w, 1), Color(0.32, 0.45, 0.52, 0.025))


func _draw_edge_shade() -> void:
	var w := size.x
	var h := size.y
	# 上下邊緣各 18px 的階梯暗帶（有限色階）
	for i in 4:
		var a := 0.055 - float(i) * 0.013
		draw_rect(Rect2(0, i * 4, w, 4), Color(0.0, 0.0, 0.0, a), true)
		draw_rect(Rect2(0, h - (i + 1) * 4, w, 4), Color(0.0, 0.0, 0.0, a), true)
	# 左右邊緣各 12px 的青灰暗角
	for i in 3:
		draw_rect(Rect2(i * 4, 0, 4, h), Color(0.02, 0.04, 0.06, 0.05 - float(i) * 0.013), true)
		draw_rect(Rect2(w - (i + 1) * 4, 0, 4, h), Color(0.02, 0.04, 0.06, 0.05 - float(i) * 0.013), true)


# ============================================================ 繪製：上下文
func _build_context(ranks: Dictionary, currency: int) -> Dictionary:
	var vis := {}
	var states := {}
	for rec in _records:
		var id := String(rec["id"])
		if not _is_visible(rec, ranks):
			continue
		vis[id] = true
		var node: Dictionary = rec["node"]
		var rank := int(ranks.get(id, 0))
		var max_rank := int(rec["max_rank"])
		var implemented := bool(node.get("implemented", true))
		var reqs_ok := TalentTree.requirements_met(tree_id, id, ranks)
		var cost := TalentTree.cost_of(node, rank)
		var maxed := rank >= max_rank
		var can_buy := implemented and reqs_ok and not maxed and currency >= cost
		states[id] = {
			"rank": rank, "max_rank": max_rank, "owned": rank > 0, "maxed": maxed,
			"implemented": implemented, "reqs_ok": reqs_ok, "cost": cost,
			"can_buy": can_buy, "affordable_count": TalentTree.affordable_ranks(tree_id, id, ranks, currency) if not maxed else 0,
			"locked": (not implemented) or (not reqs_ok),
			"block_reason": TalentTree.block_reason(tree_id, id, ranks, currency),
		}
	# 焦點路徑（懸停優先）
	var focus_id := hover_id if hover_id != "" and vis.has(hover_id) else selected_id
	var path_nodes := {}
	var branch_nodes := {}
	var path_edges := {}
	var has_focus := false
	if focus_id != "" and vis.has(focus_id) and String(focus_id) != TalentTree.root_id(tree_id):
		has_focus = true
		_collect_ancestors(focus_id, path_nodes, path_edges)
		_collect_descendants(focus_id, branch_nodes, path_edges)
		for id in branch_nodes:
			for p_v in (_by_id[id] as Dictionary)["parents"]:
				if String(p_v) == focus_id:
					path_edges[id + "<" + String(p_v)] = true
	_last_visible_count = vis.size()
	return {
		"ranks": ranks, "currency": currency, "vis": vis, "states": states,
		"focus_id": focus_id, "path_nodes": path_nodes, "branch_nodes": branch_nodes,
		"path_edges": path_edges, "has_focus": has_focus, "z": cam_zoom,
	}


func _collect_ancestors(id: String, out_nodes: Dictionary, out_edges: Dictionary) -> void:
	out_nodes[id] = true
	var guard := 0
	var stack: Array[String] = [id]
	while not stack.is_empty() and guard < 400:
		guard += 1
		var cur: String = stack.pop_back()
		var rec: Dictionary = _by_id.get(cur, {})
		if rec.is_empty():
			continue
		for p_v in rec["parents"]:
			var pid := String(p_v)
			if pid == TalentTree.root_id(tree_id):
				continue
			out_edges[cur + "<" + pid] = true
			if not out_nodes.has(pid):
				out_nodes[pid] = true
				stack.append(pid)


func _collect_descendants(id: String, out_nodes: Dictionary, out_edges: Dictionary) -> void:
	out_nodes[id] = true
	var guard := 0
	var stack: Array[String] = [id]
	while not stack.is_empty() and guard < 400:
		guard += 1
		var cur: String = stack.pop_back()
		for ch_v in _children.get(cur, []):
			var cid := String(ch_v)
			out_edges[cid + "<" + cur] = true
			if not out_nodes.has(cid):
				out_nodes[cid] = true
				stack.append(cid)


# ============================================================ 繪製：星空裝飾
func _polar(angle_deg: float, radius: float) -> Vector2:
	var a := deg_to_rad(angle_deg)
	return Vector2(cos(a), sin(a)) * radius


func _draw_sector_wedges(ctx: Dictionary) -> void:
	var z: float = ctx["z"]
	for bid in _branch_ids:
		var def: Dictionary = _branch_defs[bid]
		var sector: Array = def.get("sector", [0.0, 360.0])
		var color := Color(String(def.get("color", "#8FD8F2")))
		var active := focus_branch == bid
		var muted := focus_branch != "" and not active
		var alpha := 0.075 if active else (0.018 if muted else 0.034)
		var pts := PackedVector2Array()
		pts.append(_screen(Vector2.ZERO))
		var a := float(sector[0])
		while a <= float(sector[1]) + 0.01:
			var world := _polar(a, _max_radius)
			pts.append(_screen(world))
			a += 3.0
		pts.append(_screen(_polar(float(sector[1]), _max_radius)))
		if pts.size() >= 3:
			draw_colored_polygon(pts, Color(color.r, color.g, color.b, alpha))
		# 扇區邊界：像素點列
		var step := 14.0 / maxf(z, 0.2)
		for edge_i in 2:
			var ang := float(sector[edge_i])
			var r := 150.0
			while r < _max_radius:
				var sp := _screen(_polar(ang, r))
				if sp.x > -4 and sp.x < size.x + 4 and sp.y > -4 and sp.y < size.y + 4:
					var ea := 0.34 if active else (0.10 if muted else 0.20)
					draw_rect(Rect2(round(sp.x), round(sp.y), 2, 2), Color(color.r, color.g, color.b, ea))
				r += step
		# 扇區中軸虛線
		if active:
			var mid := (float(sector[0]) + float(sector[1])) * 0.5
			var r2 := 150.0
			while r2 < _max_radius:
				var sp2 := _screen(_polar(mid, r2))
				if (int(r2) / 14) % 2 == 0:
					draw_rect(Rect2(round(sp2.x), round(sp2.y), 2, 2), Color(color.r, color.g, color.b, 0.24))
				r2 += 14.0 / maxf(z, 0.2)


func _draw_dust(ctx: Dictionary) -> void:
	for d_v in _dust:
		var d: Dictionary = d_v
		var sp := _screen(d["p"])
		if sp.x < 0 or sp.x > size.x or sp.y < 0 or sp.y > size.y:
			continue
		var bid := String(d["b"])
		if focus_branch != "" and bid != focus_branch:
			continue
		var def: Dictionary = _branch_defs.get(bid, {})
		var col := Color(String(def.get("bright", "#A5D7D8")))
		var a := float(d["a"])
		var s := float(d["s"])
		draw_rect(Rect2(round(sp.x), round(sp.y), s, s), Color(col.r, col.g, col.b, a))


func _draw_rings(ctx: Dictionary) -> void:
	var z: float = ctx["z"]
	var active_ids := {}
	if focus_branch != "":
		active_ids[focus_branch] = true
	# 主刻度環
	for ri in _rings.size():
		var radius := _rings[ri]
		if z < 0.28 and ri % 2 == 1:
			continue
		var is_major := ri == 0 or ri == _rings.size() - 1
		var col := Color(0.38, 0.56, 0.66) if not is_major else Color(0.55, 0.72, 0.80)
		var alpha := 0.20 if is_major else (0.13 if ri % 2 == 0 else 0.08)
		_draw_pixel_circle(radius, col, alpha, _circle_steps(radius), 3 if is_major else 2, ri)
	# 增量外環（舊金）
	_draw_pixel_circle(_incr_radius, Color("#D9B36C"), 0.34, _circle_steps(_incr_radius), 5, 1)
	_draw_pixel_circle(_incr_radius + 30.0, Color("#D9B36C"), 0.16, _circle_steps(_incr_radius + 30.0), 2, 0)
	# 角度刻度（外圈刻度環）
	var tick_r := _max_radius + 6.0
	var deg := 0
	while deg < 360:
		var major := deg % 15 == 0
		var r0 := tick_r - (11.0 if major else 5.0)
		var p0 := _screen(_polar(float(deg), r0))
		var p1 := _screen(_polar(float(deg), tick_r))
		if _seg_in_view(p0, p1, 16.0):
			var a := 0.42 if major else 0.20
			draw_line(p0, p1, Color(0.52, 0.68, 0.76, a), 2.0 if major else 1.0, false)
		deg += 5
	# 分支扇區外弧（各分支色，低對比）
	for bid in _branch_ids:
		var sector: Array = _branch_defs[bid].get("sector", [0.0, 360.0])
		var col := Color(String(_branch_defs[bid].get("color", "#8FD8F2")))
		var active := focus_branch == bid
		var a0 := float(sector[0])
		var a1 := float(sector[1])
		var a := a0
		while a <= a1:
			if not active and focus_branch != "":
				break
			var p := _screen(_polar(a, _incr_radius - 26.0))
			if p.x > -4 and p.x < size.x + 4 and p.y > -4 and p.y < size.y + 4:
				draw_rect(Rect2(round(p.x), round(p.y), 3, 3), Color(col.r, col.g, col.b, 0.55))
			a += 1.6
		# 扇區端點小菱
		for ang in [a0, a1]:
			var tip := _screen(_polar(float(ang), _incr_radius))
			draw_rect(Rect2(round(tip.x) - 2, round(tip.y) - 2, 5, 5), Color(col.r, col.g, col.b, 0.55))
			draw_rect(Rect2(round(tip.x) - 1, round(tip.y) - 1, 3, 3), Color(0.95, 0.90, 0.72, 0.55))


func _circle_steps(radius: float) -> int:
	return clampi(int(radius * TAU * cam_zoom / 9.0), 36, 200)


func _draw_pixel_circle(radius: float, col: Color, alpha: float, steps: int, dash_period: int, phase: int) -> void:
	for i in steps:
		if dash_period > 0 and (i + phase) % dash_period == dash_period - 1:
			continue
		var ang := TAU * float(i) / float(steps)
		var world := Vector2(cos(ang), sin(ang)) * radius
		var sp := _screen(world)
		if sp.x < -2 or sp.x > size.x + 2 or sp.y < -2 or sp.y > size.y + 2:
			continue
		draw_rect(Rect2(round(sp.x), round(sp.y), 2, 2), Color(col.r, col.g, col.b, alpha))


func _draw_stars(ctx: Dictionary) -> void:
	for s_v in _stars:
		var s: Dictionary = s_v
		var sp := _screen(s["p"])
		if sp.x < 0 or sp.x > size.x or sp.y < 0 or sp.y > size.y:
			continue
		var col: Color = s["c"]
		var a := float(s["a"])
		var sz := float(s["s"])
		if bool(s["cross"]):
			var ln := 2.0 if sz <= 1.0 else 3.0
			draw_rect(Rect2(round(sp.x) - ln, round(sp.y), ln * 2 + 1, 1), Color(col.r, col.g, col.b, a * 1.25))
			draw_rect(Rect2(round(sp.x), round(sp.y) - ln, 1, ln * 2 + 1), Color(col.r, col.g, col.b, a * 1.25))
			draw_rect(Rect2(round(sp.x), round(sp.y), 1, 1), Color(col.r, col.g, col.b, minf(a * 2.4, 0.8)))
		else:
			draw_rect(Rect2(round(sp.x), round(sp.y), sz, sz), Color(col.r, col.g, col.b, a))


func _draw_core_halo() -> void:
	var c := _screen(Vector2.ZERO)
	var z := cam_zoom
	var is_hero := tree_id == "hero"
	# 核心背後的階梯光量（有限色階，不用平滑光暈）：水晶＝冰藍、英雄＝舊金
	var glow_col := TalentStyle.C["gold_hi"] if is_hero else TalentStyle.C["ice_hi"]
	var ray_col := Color(0.88, 0.74, 0.46, 0.24) if is_hero else Color(0.62, 0.82, 0.88, 0.22)
	var spark_a := Color(0.70, 0.86, 0.96, 0.38) if is_hero else Color(0.85, 0.72, 0.45, 0.35)
	var spark_b := Color(0.88, 0.96, 1.0, 0.55) if is_hero else Color(0.95, 0.90, 0.72, 0.5)
	for i in 4:
		var rad := (172.0 - float(i) * 26.0) * z
		var a := 0.028 + float(i) * 0.022
		_draw_pixel_circle(rad, glow_col, a, 64, 0, 0)
	# 中心八芒刻度
	for k in 8:
		var ang := float(k) * 45.0
		var outer := (210.0 if k % 2 == 0 else 176.0) * z
		var inner := 128.0 * z
		var p0 := c + Vector2(cos(deg_to_rad(ang)), sin(deg_to_rad(ang))) * inner
		var p1 := c + Vector2(cos(deg_to_rad(ang)), sin(deg_to_rad(ang))) * outer
		if (k % 2 == 0):
			draw_line(p0, p1, ray_col, 2.0, false)
	# 四個方位星芒
	for k in 4:
		var ang2 := 45.0 + float(k) * 90.0
		var p := c + Vector2(cos(deg_to_rad(ang2)), sin(deg_to_rad(ang2))) * 200.0 * z
		draw_rect(Rect2(round(p.x) - 3, round(p.y) - 3, 6, 6), spark_a)
		draw_rect(Rect2(round(p.x) - 1, round(p.y) - 1, 3, 3), spark_b)


func _draw_branch_titles(ctx: Dictionary) -> void:
	var font := UiTheme.font("ui")
	var title_r := _max_radius + 64.0
	for bid in _branch_ids:
		var def: Dictionary = _branch_defs[bid]
		var sector: Array = def.get("sector", [0.0, 360.0])
		var mid := (float(sector[0]) + float(sector[1])) * 0.5
		var sp := _screen(_polar(mid, title_r))
		if sp.x < -80 or sp.x > size.x + 80 or sp.y < -40 or sp.y > size.y + 60:
			continue
		# 標題貼邊時收回可視區內（避免被頂欄/底欄或畫布邊緣裁掉）
		sp.x = clampf(sp.x, 76.0, size.x - 76.0)
		sp.y = clampf(sp.y, 70.0, size.y - 46.0)
		var col := Color(String(def.get("color", "#8FD8F2")))
		var bright := Color(String(def.get("bright", "#E6FAFF")))
		var active := focus_branch == bid
		var muted := focus_branch != "" and not active
		var alpha := 0.35 if muted else 1.0
		var icon := TalentStyle.tex(String(def.get("icon", "badge_core.png")))
		var isz := 40.0 if active else 34.0
		if icon != null:
			draw_texture_rect(icon, Rect2(round(sp.x - isz * 0.5), round(sp.y - isz - 22), isz, isz), false, Color(1, 1, 1, alpha))
		var name := String(def.get("name", bid))
		var nw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		draw_string(font, Vector2(sp.x - nw * 0.5 + 1, sp.y + 10), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(0.02, 0.03, 0.05, alpha * 0.9))
		draw_string(font, Vector2(sp.x - nw * 0.5, sp.y + 9), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 21,
			Color(bright.r, bright.g, bright.b, alpha) if active else Color(col.r, col.g, col.b, alpha))
		var tag := String(def.get("tagline", ""))
		var tw := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font, Vector2(sp.x - tw * 0.5, sp.y + 26), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
			Color(0.62, 0.70, 0.77, alpha * 0.9))


# ============================================================ 繪製：連線
func _node_radius_world(rec: Dictionary) -> float:
	return _node_draw_size(rec) * 0.34 / maxf(cam_zoom, 0.05)


func _edge_path(rec: Dictionary, parent: Dictionary) -> PackedVector2Array:
	var from := _screen(parent["pos"])
	var to := _screen(rec["pos"])
	var r0 := _node_draw_size(parent) * 0.36
	var r1 := _node_draw_size(rec) * 0.42
	var pts := PackedVector2Array()
	var same_cluster := String(rec["cluster"]) == String(parent["cluster"])
	var has_polar := float(parent["radius"]) > 1.0 and float(rec["radius"]) > 1.0
	if same_cluster or not has_polar:
		pts = _trim_line(from, to, r0, r1)
		return pts
	# 放射－圓弧－放射折線：先由前置逕向外出，再沿中段弧線轉向，最後進入子節點
	var rp := float(parent["radius"])
	var rc := float(rec["radius"])
	var ap := float(parent["angle"])
	var ac := float(rec["angle"])
	var rmid := minf(rc - 34.0, rp + (rc - rp) * 0.55)
	if rmid < rp + 12.0:
		rmid = (rp + rc) * 0.5
	var out_dir := Vector2(cos(deg_to_rad(ap)), sin(deg_to_rad(ap)))
	var p_out: Vector2 = parent["pos"] + out_dir * (rmid - rp)
	var p_arc := _polar(ac, rmid)
	pts.append(from)
	pts.append(_screen(p_out))
	# 弧線中點（以角度差決定是否多取幾點）
	var da := ac - ap
	while da > 180.0:
		da -= 360.0
	while da < -180.0:
		da += 360.0
	if absf(da) > 16.0:
		pts.append(_screen(polar_mid(ap, ac, rmid)))
	pts.append(_screen(p_arc))
	pts.append(to)
	return _trim_path(pts, r0, r1)


func polar_mid(a0: float, a1: float, r: float) -> Vector2:
	var mid_a := (a0 + a1) * 0.5
	var da := a1 - a0
	while da > 180.0:
		da -= 360.0
	while da < -180.0:
		da += 360.0
	mid_a = a0 + da * 0.5
	return _polar(mid_a, r)


func _trim_line(a: Vector2, b: Vector2, r0: float, r1: float) -> PackedVector2Array:
	var d := b - a
	var len := d.length()
	if len <= r0 + r1 + 2.0:
		return PackedVector2Array()
	var dir := d / len
	return PackedVector2Array([a + dir * r0, b - dir * r1])


func _trim_path(pts: PackedVector2Array, r0: float, r1: float) -> PackedVector2Array:
	if pts.size() < 2:
		return pts
	var out := PackedVector2Array()
	var trimmed := PackedVector2Array()
	for p in pts:
		trimmed.append(p)
	# 起點內縮
	var d0 := trimmed[1] - trimmed[0]
	if d0.length() > r0 + 1.0:
		trimmed[0] = trimmed[0] + d0.normalized() * r0
	else:
		trimmed.remove_at(0)
	# 終點內縮
	var n := trimmed.size()
	if n >= 2:
		var d1 := trimmed[n - 2] - trimmed[n - 1]
		if d1.length() > r1 + 1.0:
			trimmed[n - 1] = trimmed[n - 1] + d1.normalized() * r1
		else:
			trimmed.remove_at(n - 1)
	# 合併太近的點
	for p in trimmed:
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 1.0:
			out.append(p)
	return out


func _seg_in_view(a: Vector2, b: Vector2, pad: float) -> bool:
	var minx := minf(a.x, b.x)
	var maxx := maxf(a.x, b.x)
	var miny := minf(a.y, b.y)
	var maxy := maxf(a.y, b.y)
	return not (maxx < -pad or minx > size.x + pad or maxy < -pad or miny > size.y + pad)


func _draw_links(ctx: Dictionary) -> void:
	var z: float = ctx["z"]
	var ranks: Dictionary = ctx["ranks"]
	var vis: Dictionary = ctx["vis"]
	var states: Dictionary = ctx["states"]
	var path_edges: Dictionary = ctx["path_edges"]
	var has_focus: bool = ctx["has_focus"]
	var root_id := TalentTree.root_id(tree_id)
	var width_mul := 1.0 if z >= 0.45 else 0.8
	for rec in _records:
		var id := String(rec["id"])
		if not vis.has(id):
			continue
		var st: Dictionary = states[id]
		var rec_branch := String(rec["branch"])
		var rec_def: Dictionary = _branch_defs.get(rec_branch, {})
		var branch_col := Color(String(rec_def.get("color", "#8FD8F2")))
		for p_v in rec["parents"]:
			var pid := String(p_v)
			var parent_rec: Dictionary = _by_id.get(pid, {})
			if parent_rec.is_empty() or not vis.has(pid):
				continue
			var edge_key := id + "<" + pid
			var highlighted := path_edges.has(edge_key)
			var parent_owned := int(ranks.get(pid, 0)) > 0
			var child_owned := bool(st["owned"])
			var col := Color("#263743")
			var width := 1.5
			var alpha := 0.85
			if highlighted:
				col = Color("#FFE7A8")
				width = 3.4
				alpha = 0.98
			elif parent_owned and child_owned:
				col = branch_col.lightened(0.12)
				width = 2.8
				alpha = 0.90
			elif parent_owned:
				col = Color("#C7A35E")
				width = 2.2
				alpha = 0.80
			if z < _far_lod_zoom():
				# 遠景：只讓已點亮路徑與引導線保留存在感，其餘壓暗變細，避免星盤被線淹沒
				if highlighted:
					width = 2.4
				elif parent_owned and child_owned:
					width = 1.5
					alpha = 0.60
				elif parent_owned:
					width = 1.2
					alpha = 0.42
				else:
					col = Color("#223340")
					width = 1.0
					alpha = 0.30
			if has_focus and not highlighted:
				alpha *= 0.30
			if focus_branch != "" and rec_branch != focus_branch and not highlighted:
				alpha *= 0.35
			col.a = alpha
			width *= width_mul
			if pid == root_id:
				# 核心放射線：只畫樹幹到核心外緣，不擠在正中央
				var target := _screen(rec["pos"])
				var dir: Vector2 = rec["pos"]
				if dir.length() < 1.0:
					continue
				var start_world := dir.normalized() * 150.0
				var start := _screen(start_world)
				var dvec := target - start
				var r1 := _node_draw_size(rec) * 0.42
				if dvec.length() <= r1 + 6.0:
					continue
				var end := target - dvec.normalized() * r1
				var ray_col := col
				if not highlighted:
					ray_col = Color(branch_col.r, branch_col.g, branch_col.b, alpha * (0.42 if bool(st["owned"]) else 0.28))
					width = 2.0 if bool(st["owned"]) else 1.2
				_draw_px_path(PackedVector2Array([start, end]), ray_col, width)
				continue
			var pts := _edge_path(rec, parent_rec)
			if pts.size() >= 2:
				_draw_px_path(pts, col, width)


func _draw_px_path(pts: PackedVector2Array, col: Color, width: float) -> void:
	if pts.size() < 2:
		return
	var shadow := Color(0.0, 0.0, 0.0, col.a * 0.45)
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		if width >= 2.6:
			draw_line(a + Vector2(1, 1), b + Vector2(1, 1), shadow, width, false)
		draw_line(a, b, col, width, false)
	# 轉角補丁（避免折線接縫破口）
	if width >= 2.0:
		for i in range(1, pts.size() - 1):
			var c := pts[i]
			var s := floorf(width * 0.5)
			draw_rect(Rect2(round(c.x) - s, round(c.y) - s, s * 2.0, s * 2.0), col, true)


# ============================================================ 繪製：節點
func _short_name(full: String) -> String:
	var idx := full.rfind(" · ")
	if idx >= 0:
		return full.substr(idx + 3)
	return full


func _repair_palette(branch: String) -> Dictionary:
	if branch == "":
		return {}
	return _branch_defs.get(branch, {})


func _draw_nodes(ctx: Dictionary) -> void:
	var z: float = ctx["z"]
	var states: Dictionary = ctx["states"]
	var vis: Dictionary = ctx["vis"]
	var path_nodes: Dictionary = ctx["path_nodes"]
	var branch_nodes: Dictionary = ctx["branch_nodes"]
	var has_focus: bool = ctx["has_focus"]
	var order: Array[Dictionary] = []
	for rec in _records:
		if vis.has(String(rec["id"])):
			order.append(rec)
	# 鎖定/暗節點先畫，已點亮與焦點後畫
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa: Dictionary = states[String(a["id"])]
		var sb: Dictionary = states[String(b["id"])]
		var pa := 0
		var pb := 0
		if bool(sa["owned"]) or bool(sa["can_buy"]):
			pa += 4
		if bool(sb["owned"]) or bool(sb["can_buy"]):
			pb += 4
		if String(a["kind"]) == "core":
			pa += 9
		if String(b["kind"]) == "core":
			pb += 9
		if String(a["id"]) == selected_id or String(a["id"]) == hover_id:
			pa += 20
		if String(b["id"]) == selected_id or String(b["id"]) == hover_id:
			pb += 20
		if pa == pb:
			return float(a["size"]) < float(b["size"])
		return pa < pb)
	var node_rects: Array = []
	for rec in order:
		var rect_info := _draw_one_node(rec, ctx)
		if rect_info.size.x > 0.0:
			node_rects.append({"id": String(rec["id"]), "rect": rect_info})
	ctx["node_rects"] = node_rects


## 遠景精簡節點：以像素星石標記保留輪廓與狀態（菱形＝普通、切角方＝主幹、星芒＝關鍵、方座＝增量）
func _draw_far_node(rec: Dictionary, st: Dictionary, c: Vector2, kind: String, col: Color, bright: Color, selected: bool, hovered: bool, in_path: bool, dimmed: bool) -> Rect2:
	var owned: bool = st["owned"]
	var maxed: bool = st["maxed"]
	var available: bool = st["can_buy"]
	var is_incr := kind == "increment"
	var r := 4
	if kind == "trunk":
		r = 5
	elif kind == "key":
		r = 6
	elif is_incr:
		r = 5
	if selected or hovered:
		r += 2
	var m := r + 9.0
	if c.x < -m or c.x > size.x + m or c.y < -m or c.y > size.y + m:
		return Rect2()
	var fill := col
	var edge := col
	var hi := Color("#FFFFFF")
	if owned:
		fill = bright
		edge = col.darkened(0.15)
		hi = Color("#FFFFFF")
		if maxed:
			edge = TalentStyle.C["gold_hi"]
	elif available:
		fill = Color("#2A6E7C")
		edge = TalentStyle.C["cyan"]
		hi = TalentStyle.C["cyan_pale"]
	else:
		fill = Color("#1C2B37")
		edge = Color("#2E4353")
		hi = Color("#41596B")
	if dimmed:
		var fog := Color("#0B141B")
		fill = fill.lerp(fog, 0.62)
		edge = edge.lerp(fog, 0.55)
		hi = hi.lerp(fog, 0.6)
	var ic := Vector2(roundf(c.x), roundf(c.y))
	if is_incr:
		_draw_far_square(ic, r, fill, edge, hi)
	elif kind == "trunk":
		_draw_far_oct(ic, r, fill, edge, hi)
	elif kind == "key":
		_draw_far_star(ic, r, fill, edge, hi)
	else:
		_draw_far_diamond(ic, r, fill, edge, hi)
	if in_path and not selected and not dimmed:
		_draw_far_bracket(ic, r + 3, TalentStyle.C["gold_pale"], 0.85)
	if selected or hovered:
		_draw_far_bracket(ic, r + 3, TalentStyle.C["ice_pale"] if selected else Color("#FFE7A8"), 0.95)
	return Rect2(ic - Vector2(r + 2, r + 2), Vector2(r * 2 + 4, r * 2 + 4))


func _draw_far_diamond(c: Vector2, r: int, fill: Color, edge: Color, hi: Color) -> void:
	for dy in range(-r, r + 1):
		var w := r - absi(dy)
		draw_rect(Rect2(c.x - w, c.y + dy, 2 * w + 1, 1), edge, true)
		if w >= 1:
			draw_rect(Rect2(c.x - w + 1, c.y + dy, 2 * w - 1, 1), fill, true)
	if r >= 2:
		draw_rect(Rect2(c.x - 1, c.y - r + 1, 1, 1), hi, true)
		draw_rect(Rect2(c.x - 2, c.y - r + 2, 1, 1), hi, true)


func _draw_far_oct(c: Vector2, r: int, fill: Color, edge: Color, hi: Color) -> void:
	for dy in range(-r, r + 1):
		var ady := absi(dy)
		var cut := 0
		if ady == r:
			cut = 2 if r >= 5 else 1
		elif ady == r - 1:
			cut = 1
		var w := r - cut
		draw_rect(Rect2(c.x - w, c.y + dy, 2 * w + 1, 1), edge, true)
		if w >= 1:
			draw_rect(Rect2(c.x - w + 1, c.y + dy, 2 * w - 1, 1), fill, true)
	draw_rect(Rect2(c.x - r + 3, c.y - r + 2, 2, 1), hi, true)


func _draw_far_star(c: Vector2, r: int, fill: Color, edge: Color, hi: Color) -> void:
	_draw_far_diamond(c, r, fill, edge, hi)
	draw_rect(Rect2(c.x - 1, c.y - r - 2, 3, 1), edge, true)
	draw_rect(Rect2(c.x, c.y - r - 3, 1, 1), hi, true)
	draw_rect(Rect2(c.x - 1, c.y + r + 2, 3, 1), edge, true)
	draw_rect(Rect2(c.x, c.y + r + 3, 1, 1), hi, true)
	draw_rect(Rect2(c.x - r - 2, c.y - 1, 1, 3), edge, true)
	draw_rect(Rect2(c.x - r - 3, c.y, 1, 1), hi, true)
	draw_rect(Rect2(c.x + r + 2, c.y - 1, 1, 3), edge, true)
	draw_rect(Rect2(c.x + r + 3, c.y, 1, 1), hi, true)


func _draw_far_square(c: Vector2, r: int, fill: Color, edge: Color, hi: Color) -> void:
	draw_rect(Rect2(c.x - r - 1, c.y - r - 1, r * 2 + 3, r * 2 + 3), edge, true)
	draw_rect(Rect2(c.x - r, c.y - r, r * 2 + 1, r * 2 + 1), fill, true)
	draw_rect(Rect2(c.x - 1, c.y - 1, 3, 3), hi, true)
	draw_rect(Rect2(c.x - 2, c.y, 5, 1), hi, true)
	draw_rect(Rect2(c.x, c.y - 2, 1, 5), hi, true)


func _draw_far_bracket(c: Vector2, r: int, col: Color, alpha: float) -> void:
	var cc := Color(col.r, col.g, col.b, alpha)
	var l := 3.0
	var x0 := c.x - r
	var y0 := c.y - r
	var s := float(r * 2)
	draw_rect(Rect2(x0, y0, l, 1), cc, true)
	draw_rect(Rect2(x0, y0, 1, l), cc, true)
	draw_rect(Rect2(x0 + s - l + 1, y0, l, 1), cc, true)
	draw_rect(Rect2(x0 + s, y0, 1, l), cc, true)
	draw_rect(Rect2(x0, y0 + s, l, 1), cc, true)
	draw_rect(Rect2(x0, y0 + s - l + 1, 1, l), cc, true)
	draw_rect(Rect2(x0 + s - l + 1, y0 + s, l, 1), cc, true)
	draw_rect(Rect2(x0 + s, y0 + s - l + 1, 1, l), cc, true)


func _draw_one_node(rec: Dictionary, ctx: Dictionary) -> Rect2:
	var id := String(rec["id"])
	var kind := String(rec["kind"])
	var branch := String(rec["branch"])
	var st: Dictionary = (ctx["states"] as Dictionary)[id]
	var z: float = ctx["z"]
	var c := _screen(rec["pos"])
	var draw_size := _node_draw_size(rec)
	var half := draw_size * 0.5
	# 視野裁剪
	if c.x + half < -30.0 or c.x - half > size.x + 30.0 or c.y + half < -30.0 or c.y - half > size.y + 30.0:
		return Rect2()
	var def: Dictionary = _branch_defs.get(branch, {})
	var col := Color(String(def.get("color", "#8FD8F2")))
	var bright := Color(String(def.get("bright", "#E6FAFF")))
	var selected := id == selected_id
	var hovered := id == hover_id
	var in_path := (ctx["path_nodes"] as Dictionary).has(id) or (ctx["branch_nodes"] as Dictionary).has(id)
	var has_focus: bool = ctx["has_focus"]
	var focus_id := String(ctx["focus_id"])
	var dimmed := false
	if focus_branch != "" and branch != focus_branch and kind != "core":
		dimmed = true
	if has_focus and id != focus_id and not in_path:
		dimmed = true
	var owned: bool = st["owned"]
	var maxed: bool = st["maxed"]
	var available: bool = st["can_buy"]
	var locked: bool = st["locked"]
	var is_incr := kind == "increment"
	if z < _far_lod_zoom() and kind != "core":
		return _draw_far_node(rec, st, c, kind, col, bright, selected, hovered, in_path, dimmed)

	# 光量（階梯方框，非平滑光暈）
	if (owned or available or selected or hovered) and not dimmed and kind != "core":
		var glow_col := col
		if maxed:
			glow_col = TalentStyle.C["gold_hi"]
		elif available and not owned:
			glow_col = TalentStyle.C["cyan"]
		elif selected or hovered:
			glow_col = bright
		draw_rect(Rect2(c.x - half - 11, c.y - half - 11, draw_size + 22, draw_size + 22), Color(glow_col.r, glow_col.g, glow_col.b, 0.055), true)
		draw_rect(Rect2(c.x - half - 6, c.y - half - 6, draw_size + 12, draw_size + 12), Color(glow_col.r, glow_col.g, glow_col.b, 0.085), true)
		draw_rect(Rect2(c.x - half - 2, c.y - half - 2, draw_size + 4, draw_size + 4), Color(glow_col.r, glow_col.g, glow_col.b, 0.14), true)

	# 貼圖狀態
	var state := "dim"
	var overlay_max := false
	if kind == "core":
		state = "lit"
	elif owned:
		state = "max" if (maxed and kind != "normal") else "lit"
		if maxed and kind == "normal":
			overlay_max = true
	var tex := TalentStyle.node_tex(kind, branch, state, tree_id)
	var mod := Color(1, 1, 1, 1)
	if dimmed:
		mod = Color(0.62, 0.68, 0.78, 0.62)
	elif not owned and not available and kind != "core":
		mod = Color(0.86, 0.90, 0.96, 0.78)
	var rect := Rect2(round(c.x - half), round(c.y - half), round(draw_size), round(draw_size))
	if tex != null:
		draw_texture_rect(tex, rect, false, mod)
	else:
		# 素材缺失時的硬邊降級，不影響功能
		draw_rect(rect, Color(col.r * 0.25, col.g * 0.25, col.b * 0.25, 0.9), true)
		draw_rect(rect, Color(col.r, col.g, col.b, 0.9), false, 2.0)

	# 普通節點滿級：疊加金框
	if overlay_max:
		var ot := TalentStyle.overlay_tex("normal", "max")
		var osize := 64.0 * _node_factor() * z
		if ot != null:
			draw_texture_rect(ot, Rect2(round(c.x - osize * 0.5), round(c.y - osize * 0.5), round(osize), round(osize)), false, mod)

	# 可購買：冷青框
	if available and not owned and kind != "core":
		var av := TalentStyle.overlay_tex(kind, "avail")
		var asize := float(TalentStyle.OVERLAY_SIZES.get(kind, 64)) * _node_factor() * z * 1.03
		if av != null:
			draw_texture_rect(av, Rect2(round(c.x - asize * 0.5), round(c.y - asize * 0.5), round(asize), round(asize)), false, Color(1, 1, 1, 1.0))
		# 左上角小加號指示（像素十字）
		var px := roundf(c.x - half - 2.0)
		var py := roundf(c.y - half - 2.0)
		draw_rect(Rect2(px - 2, py - 2, 7, 7), Color(0.03, 0.08, 0.10, 0.9))
		draw_rect(Rect2(px, py - 2, 2, 6), TalentStyle.C["cyan_pale"])
		draw_rect(Rect2(px - 2, py, 6, 2), TalentStyle.C["cyan_pale"])

	# 鎖定小鎖（未滿足前置 / 未實裝）
	if locked and not owned and kind != "core" and z >= 0.38:
		var lock := TalentStyle.tex("icon_lock.png")
		var ls := clampf(22.0 * (z / 0.6), 14.0, 24.0)
		var lx := roundf(c.x + half - ls * 0.88)
		var ly := roundf(c.y + half - ls * 0.92)
		if lock != null:
			draw_texture_rect(lock, Rect2(lx, ly, ls, ls), false, Color(1, 1, 1, 0.92))

	# 增量樞紐：底部 5 格等級刻度
	if is_incr and z >= 0.40:
		_draw_incr_pips(rec, st, c, half, col, bright, dimmed, selected, hovered, z)
	# 依賴路徑高亮：節點外框
	if in_path and not selected and kind != "core" and not dimmed:
		var pc := Color("#FFE7A8")
		draw_rect(Rect2(c.x - half - 3, c.y - half - 3, draw_size + 6, draw_size + 6), Color(pc.r, pc.g, pc.b, 0.65), false, 2.0)

	# 選中 / 懸停框
	if selected or hovered:
		var sel := TalentStyle.overlay_tex(kind, "select")
		var ssize := float(TalentStyle.OVERLAY_SIZES.get(kind, 64)) * _node_factor() * z
		if kind == "core":
			ssize = draw_size * 1.12
		if kind == "normal":
			ssize = 64.0 * _node_factor() * z * 1.0
		ssize *= 1.14
		if sel != null:
			draw_texture_rect(sel, Rect2(round(c.x - ssize * 0.5), round(c.y - ssize * 0.5), round(ssize), round(ssize)), false,
				Color(1, 1, 1, 1.0 if selected else 0.62))
		# 選中四角向外像素箭頭
		if selected:
			var acol := TalentStyle.C["ice_pale"]
			var off := half + 9.0
			for k in 4:
				var ax := c.x + (off if k % 2 == 1 else -off)
				var ay := c.y + (off if k >= 2 else -off)
				draw_rect(Rect2(round(ax) - 2, round(ay) - 2, 5, 5), acol, true)
				draw_rect(Rect2(round(ax) - 1, round(ay) - 1, 3, 3), col, true)

	# 展開式子組徽章（收合時顯示 +N）
	if tree_id != "hero" and z >= BADGE_ZOOM and bool(rec["is_trunk"]) and kind != "increment" and not _cluster_open(String(rec["cluster"])):
		var cdata := TalentTree.cluster_data(tree_id, String(rec["cluster"]))
		if bool(cdata.get("expandable", false)) and not dimmed:
			_draw_expand_badge(rec, c, half, col, cdata, selected or hovered)

	return Rect2(rect.position - Vector2(8, 8), rect.size + Vector2(16, 16))


func _pip_total_width() -> float:
	return 5.0 * (PIP_W + PIP_GAP) - PIP_GAP


const PIP_W := 9.0
const PIP_GAP := 2.0


func _draw_incr_pips(rec: Dictionary, st: Dictionary, c: Vector2, half: float, col: Color, bright: Color, dimmed: bool, selected: bool, hovered: bool, z: float) -> void:
	var rank: int = st["rank"]
	var max_rank: int = st["max_rank"]
	var maxed: bool = st["maxed"]
	var s := clampf(z / 0.75, 0.70, 1.04)
	var pw := PIP_W * s
	var ph := 15.0 * s
	var gap := PIP_GAP * s
	var total := float(max_rank) * (pw + gap) - gap
	var x0 := c.x - total * 0.5
	var y0 := c.y + half + 3.0
	var mod_a := 0.45 if dimmed else 1.0
	# 刻度底托
	draw_rect(Rect2(round(x0) - 3, round(y0) - 1, round(total) + 6, round(ph) + 2), Color(0.02, 0.04, 0.06, 0.62 * mod_a))
	for i in max_rank:
		var r := Rect2(round(x0 + i * (pw + gap)), round(y0), round(pw), round(ph))
		var tname := "pip_empty.png"
		var tint := Color(1, 1, 1, mod_a)
		if i < rank:
			if maxed:
				tname = "pip_gold.png"
			else:
				tname = "pip_full.png"
				tint = Color(col.r, col.g, col.b, mod_a).lightened(0.18)
		elif i == rank and not maxed:
			tname = "pip_next.png"
			tint = Color(1, 1, 1, mod_a)
		var pt := TalentStyle.tex(tname)
		if pt != null:
			draw_texture_rect(pt, r, false, tint)
	# 數字（放大時）
	if z >= 0.66 and not dimmed:
		var font := UiTheme.font("ui")
		var txt := ("%d/%d" % [rank, max_rank])
		var fs := 11
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var y := roundf(y0 + ph + 12.0)
		draw_string(font, Vector2(round(c.x - tw * 0.5) + 1, y + 1), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.02, 0.03, 0.05, 0.9))
		var tcol := TalentStyle.C["gold_hi"] if maxed else (TalentStyle.C["cyan_pale"] if rank == 0 else bright)
		draw_string(font, Vector2(round(c.x - tw * 0.5), y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tcol)


func _draw_expand_badge(rec: Dictionary, c: Vector2, half: float, col: Color, cdata: Dictionary, active: bool) -> void:
	var r := _expand_badge_rect(rec)
	var count := int(cdata.get("size", 0)) - 1
	if count <= 0:
		return
	var bg := Color("#0A131C").lerp(col, 0.18)
	draw_rect(Rect2(round(r.position.x) + 1, round(r.position.y) + 1, r.size.x, r.size.y), Color(0.0, 0.0, 0.0, 0.5), true)
	draw_rect(Rect2(round(r.position.x), round(r.position.y), r.size.x, r.size.y), bg, true)
	draw_rect(Rect2(round(r.position.x), round(r.position.y), r.size.x, 1), col.lightened(0.25), true)
	draw_rect(Rect2(round(r.position.x), round(r.position.y), 1, r.size.y), col.lightened(0.1), true)
	draw_rect(Rect2(round(r.position.x), round(r.position.y + r.size.y - 1), r.size.x, 1), col.darkened(0.35), true)
	draw_rect(Rect2(round(r.position.x + r.size.x - 1), round(r.position.y), 1, r.size.y), col.darkened(0.35), true)
	var font := UiTheme.font("ui")
	var txt := "+%d" % count
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2(round(r.position.x + (r.size.x - tw) * 0.5), round(r.position.y + 13)), txt,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, TalentStyle.C["gold_pale"] if active else col.lightened(0.35))


# ============================================================ 繪製：標籤（防遮擋）
func _label_candidates(ctx: Dictionary) -> Array:
	var z: float = ctx["z"]
	var out: Array = []
	var vis: Dictionary = ctx["vis"]
	var states: Dictionary = ctx["states"]
	var focus_id := String(ctx["focus_id"])
	for rec in _records:
		var id := String(rec["id"])
		if not vis.has(id):
			continue
		var kind := String(rec["kind"])
		var st: Dictionary = states[id]
		var forced := id == selected_id or id == hover_id
		var show := false
		if kind == "core":
			show = z >= 0.24
		elif forced:
			show = true
		else:
			show = z >= _label_zoom_for(kind)
		if not show:
			continue
		var prio := 40
		if kind == "core":
			prio = 70
		elif kind == "increment":
			prio = 64
		elif kind == "trunk":
			prio = 58
		elif kind == "key":
			prio = 54
		if id == focus_id:
			prio = 90
		if id == selected_id:
			prio = 100
		if id == hover_id:
			prio = 110
		out.append({"rec": rec, "prio": prio, "forced": forced, "st": st, "kind": kind})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["prio"]) == int(b["prio"]):
			return String(a["rec"]["id"]) < String(b["rec"]["id"])
		return int(a["prio"]) > int(b["prio"]))
	return out


func _draw_labels(ctx: Dictionary) -> void:
	_label_rects.clear()
	var z: float = ctx["z"]
	var cands := _label_candidates(ctx)
	if cands.is_empty():
		return
	var font := UiTheme.font("ui")
	var node_rects: Array = ctx.get("node_rects", [])
	var placed: Array[Rect2] = []
	var overflow: Array = []
	for cand in cands:
		var rec: Dictionary = cand["rec"]
		var id := String(rec["id"])
		var kind := String(cand["kind"])
		var st: Dictionary = cand["st"]
		var forced: bool = cand["forced"]
		var c := _screen(rec["pos"])
		var draw_size := _node_draw_size(rec)
		var half := draw_size * 0.5
		var text := String(rec["node"].get("name", id))
		if kind == "core":
			text = String(rec["node"].get("name", TalentStyle.kind_name("core", tree_id)))
		else:
			text = _short_name(text)
		var fs := 13
		if forced or kind == "core":
			fs = 14
		elif kind == "increment":
			fs = 12
		var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var th := 19.0
		var pad_x := 5.0
		var rect_w := tw + pad_x * 2.0
		var extra_below := 0.0
		if kind == "increment" and z >= 0.40:
			var s := clampf(z / 0.75, 0.70, 1.04)
			extra_below = 15.0 * s + 5.0
			if z >= 0.66:
				extra_below += 14.0
		# 默認放在節點下方；太靠下則放上方
		var top := c.y + half + extra_below + 3.0
		var rect := Rect2(c.x - rect_w * 0.5, top, rect_w, th)
		var above := false
		if rect.position.y + rect.size.y > size.y - 6.0:
			above = true
		if above:
			top = c.y - half - (extra_below if kind == "increment" else 4.0) - th - 3.0
			rect = Rect2(c.x - rect_w * 0.5, top, rect_w, th)
		if rect.position.x < 4.0:
			rect.position.x = 4.0
		if rect.position.x + rect.size.x > size.x - 4.0:
			rect.position.x = size.x - 4.0 - rect.size.x
		if rect.position.y < 4.0 or rect.position.y + rect.size.y > size.y - 4.0:
			continue
		# 碰撞：節點矩形
		var collides := false
		var test_rect := rect.grow(1.0)
		for nr_v in node_rects:
			var nr_item: Dictionary = nr_v
			if String(nr_item["id"]) == id:
				continue
			var nr: Rect2 = nr_item["rect"]
			if nr.has_area() and test_rect.intersects(nr):
				collides = true
				break
		if not collides:
			for pr in placed:
				if test_rect.intersects(pr):
					collides = true
					break
		if collides and not forced:
			continue
		if collides and forced:
			overflow.append({"cand": cand, "rect": rect, "text": text, "fs": fs, "tw": tw})
			continue
		placed.append(test_rect)
		_draw_one_label(cand, rect, text, fs, tw, z)
	for item in overflow:
		_draw_one_label(item["cand"], item["rect"], item["text"], int(item["fs"]), float(item["tw"]), z)
		placed.append((item["rect"] as Rect2).grow(1.0))
	# 輸出供自動化檢測的矩形（螢幕座標）
	for r in placed:
		_label_rects.append(r)


func _draw_one_label(cand: Dictionary, rect: Rect2, text: String, fs: int, tw: float, z: float) -> void:
	var rec: Dictionary = cand["rec"]
	var id := String(rec["id"])
	var kind := String(cand["kind"])
	var st: Dictionary = cand["st"]
	var branch := String(rec["branch"])
	var def: Dictionary = _branch_defs.get(branch, {})
	var col := Color(String(def.get("color", "#8FD8F2")))
	var bright := Color(String(def.get("bright", "#E6FAFF")))
	var font := UiTheme.font("ui")
	var selected := id == selected_id
	var hovered := id == hover_id
	var text_col := TalentStyle.C["text_dim"]
	if kind == "core":
		text_col = TalentStyle.C["gold_pale"]
	elif selected or hovered:
		text_col = Color("#F4FCFF")
	elif bool(st["owned"]):
		text_col = bright
	elif bool(st["can_buy"]):
		text_col = TalentStyle.C["cyan_pale"]
	var bg := Color(0.026, 0.043, 0.063, 0.86 if (selected or hovered) else 0.62)
	draw_rect(rect, bg, true)
	# 上下緣與分支色底線
	var lc := (Color("#FFE7A8") if (selected or hovered) else col)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 1), Color(lc.r, lc.g, lc.b, 0.72 if (selected or hovered) else 0.34))
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 1, rect.size.x, 1), Color(0.0, 0.0, 0.0, 0.55))
	var base_y := rect.position.y + (rect.size.y + float(fs) * 0.72) * 0.5
	var tx := rect.position.x + (rect.size.x - tw) * 0.5
	draw_string(font, Vector2(round(tx) + 1, round(base_y) + 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.0, 0.0, 0.0, 0.85))
	draw_string(font, Vector2(round(tx), round(base_y)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, text_col)


# ============================================================ 繪製：懸停提示
func _draw_tooltip(ctx: Dictionary) -> void:
	if hover_id == "" or _drag_active:
		return
	var vis: Dictionary = ctx["vis"]
	if not vis.has(hover_id):
		return
	var rec: Dictionary = _by_id.get(hover_id, {})
	if rec.is_empty():
		return
	var st: Dictionary = (ctx["states"] as Dictionary)[hover_id]
	var id := String(rec["id"])
	var kind := String(rec["kind"])
	var branch := String(rec["branch"])
	var def: Dictionary = _branch_defs.get(branch, {})
	var col := Color(String(def.get("color", "#8FD8F2")))
	var bright := Color(String(def.get("bright", "#E6FAFF")))
	var font := UiTheme.font("ui")
	var title := String(rec["node"].get("name", id))
	var line1 := TalentStyle.kind_name(kind, tree_id)
	if int(st["max_rank"]) > 1:
		line1 += " · %d/%d 級" % [int(st["rank"]), int(st["max_rank"])]
	elif bool(st["owned"]):
		line1 += " · 已點亮"
	var line2 := ""
	var unit := "精華" if TalentTree.currency_of(tree_id, rec["node"]) == "essence" else "天賦點"
	if not bool(st["implemented"]):
		line2 = "尚未實裝"
	elif not bool(st["reqs_ok"]):
		var missing := ""
		for p_v in rec["parents"]:
			if int((ctx["ranks"] as Dictionary).get(String(p_v), 0)) <= 0:
				var pnode := TalentTree.node_data(tree_id, String(p_v))
				missing = String(pnode.get("name", str(p_v)))
				break
		line2 = "未解鎖 · 需前置 %s" % missing
	elif bool(st["maxed"]):
		line2 = "已滿級 · 完成"
	elif bool(st["can_buy"]):
		line2 = "可升級 · 花費 %d %s" % [int(st["cost"]), unit]
	else:
		var diff: int = int(st["cost"]) - int(ctx["currency"])
		line2 = "%s不足 · 還差 %d" % [unit, maxi(diff, 0)]
	var line3 := ""
	if kind == "increment":
		var pr: Dictionary = rec["node"].get("effects_per_rank", {})
		for k in pr:
			line3 = "每級 %s" % TalentTree.effect_line(str(k), float(pr[k]))
			break
	elif not bool(st["owned"]):
		line3 = String(rec["node"].get("desc", ""))
	var fs_t := 15
	var fs_s := 12
	var w1 := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_t).x
	var w2 := font.get_string_size(line1, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_s).x
	var w3 := font.get_string_size(line2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_s).x
	var w4 := font.get_string_size(line3, HORIZONTAL_ALIGNMENT_LEFT, -1, fs_s).x
	var lines := 2 + (1 if line3 != "" else 0)
	var bw := maxf(maxf(w1, w2), maxf(w3, w4)) + 26.0
	bw = clampf(bw, 150.0, 330.0)
	var bh := 20.0 + lines * 17.0 + 12.0
	var pos := _mouse_pos + Vector2(18, 20)
	if pos.x + bw > size.x - 6.0:
		pos.x = _mouse_pos.x - bw - 14.0
	if pos.y + bh > size.y - 6.0:
		pos.y = _mouse_pos.y - bh - 12.0
	pos.x = clampf(pos.x, 6.0, maxf(6.0, size.x - bw - 6.0))
	pos.y = clampf(pos.y, 6.0, maxf(6.0, size.y - bh - 6.0))
	pos = pos.round()
	# 框體
	draw_rect(Rect2(pos + Vector2(3, 3), Vector2(bw, bh)), Color(0.0, 0.0, 0.0, 0.5), true)
	draw_rect(Rect2(pos, Vector2(bw, bh)), Color("#05090D"), true)
	draw_rect(Rect2(pos + Vector2(1, 1), Vector2(bw - 2, bh - 2)), Color(0.043, 0.075, 0.106, 0.97), true)
	draw_rect(Rect2(pos + Vector2(1, 1), Vector2(3, bh - 2)), col, true)
	# 金色角標
	draw_rect(Rect2(pos, Vector2(9, 2)), TalentStyle.C["gold_hi"])
	draw_rect(Rect2(pos, Vector2(2, 9)), TalentStyle.C["gold_hi"])
	draw_rect(Rect2(pos + Vector2(bw - 9, bh - 2), Vector2(9, 2)), TalentStyle.C["gold_dk"])
	draw_rect(Rect2(pos + Vector2(bw - 2, bh - 9), Vector2(2, 9)), TalentStyle.C["gold_dk"])
	draw_rect(Rect2(pos + Vector2(1, 1), Vector2(bw - 2, bh - 2)), Color(col.r, col.g, col.b, 0.5), false, 1.0)
	var tx := pos.x + 12.0
	var ty := pos.y + 22.0
	draw_string(font, Vector2(tx, ty), title, HORIZONTAL_ALIGNMENT_LEFT, bw - 22, fs_t, bright)
	draw_string(font, Vector2(tx, ty + 17.0), line1, HORIZONTAL_ALIGNMENT_LEFT, bw - 22, fs_s, TalentStyle.C["muted_hi"])
	var l2_col := TalentStyle.C["gold_hi"]
	if not bool(st["implemented"]):
		l2_col = TalentStyle.C["muted"]
	elif not bool(st["reqs_ok"]):
		l2_col = TalentStyle.C["danger_hi"]
	elif bool(st["maxed"]):
		l2_col = TalentStyle.C["gold_pale"]
	elif bool(st["can_buy"]):
		l2_col = TalentStyle.C["cyan_pale"]
	draw_string(font, Vector2(tx, ty + 34.0), line2, HORIZONTAL_ALIGNMENT_LEFT, bw - 22, fs_s, l2_col)
	if line3 != "":
		draw_string(font, Vector2(tx, ty + 51.0), line3, HORIZONTAL_ALIGNMENT_LEFT, bw - 22, fs_s, TalentStyle.C["text_dim"])


# ============================================================ 繪製：特效
func _draw_fx(ctx: Dictionary) -> void:
	for fx_v in _fx:
		var fx: Dictionary = fx_v
		var t := float(fx["t"])
		var dur := float(fx["dur"])
		var p := clampf(t / dur, 0.0, 1.0)
		var c := _screen(fx["pos"])
		var branch := String(fx["branch"])
		var def: Dictionary = _branch_defs.get(branch, {})
		var col := Color(String(def.get("bright", "#E6FAFF")))
		if String(fx["type"]) == "upgrade":
			var n := 8
			for i in n:
				var ang := TAU * float(i) / float(n) + 0.3
				var rad := 12.0 + 42.0 * p
				var px := roundf(c.x + cos(ang) * rad)
				var py := roundf(c.y + sin(ang) * rad)
				var sz := 4.0 if p < 0.5 else 3.0
				draw_rect(Rect2(px - sz * 0.5, py - sz * 0.5, sz, sz), Color(col.r, col.g, col.b, 1.0 - p), true)
			# 中心閃光菱形
			var rr := 18.0 + 26.0 * p
			for k in 4:
				var ang2 := TAU * float(k) / 4.0
				var p1 := c + Vector2(cos(ang2), sin(ang2)) * rr
				draw_rect(Rect2(round(p1.x) - 2, round(p1.y) - 2, 5, 5), Color(1, 1, 1, 1.0 - p))
			draw_rect(Rect2(c.x - 5, c.y - 5, 10, 10), Color(1, 1, 1, (1.0 - p) * 0.55), true)
		elif String(fx["type"]) == "max":
			var n2 := 14
			for i in n2:
				var ang3 := TAU * float(i) / float(n2)
				var rad2 := 16.0 + 62.0 * p
				var px2 := roundf(c.x + cos(ang3) * rad2)
				var py2 := roundf(c.y + sin(ang3) * rad2)
				var gc := Color("#F6E6BE") if i % 2 == 0 else Color("#D9B36C")
				var sz2 := 5.0 if p < 0.4 else 3.0
				draw_rect(Rect2(px2 - sz2 * 0.5, py2 - sz2 * 0.5, sz2, sz2), Color(gc.r, gc.g, gc.b, 1.0 - p), true)
			var ring_r := 28.0 + 52.0 * p
			_draw_diamond_outline(c, ring_r, Color(0.96, 0.85, 0.63, 1.0 - p))
			var font := UiTheme.font("ui")
			var txt := "MAX"
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			draw_string(font, Vector2(round(c.x - tw * 0.5), round(c.y - 26.0 - 22.0 * p)), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.98, 0.92, 0.76, 1.0 - p))
		elif String(fx["type"]) == "error":
			var ec := Color("#F4A288")
			var ax := roundf(c.x)
			var ay := roundf(c.y - 34.0 - 10.0 * p)
			# 像素 ✕
			for i in 5:
				draw_rect(Rect2(ax - 10 + i * 4, ay - 10 + i * 4, 4, 4), Color(ec.r, ec.g, ec.b, 1.0 - p), true)
				draw_rect(Rect2(ax + 6 - i * 4, ay - 10 + i * 4, 4, 4), Color(ec.r, ec.g, ec.b, 1.0 - p), true)


func _draw_diamond_outline(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0), c + Vector2(0, -r)])
	for i in range(4):
		draw_line(pts[i], pts[i + 1], col, 2.0, false)


# ============================================================ 偵錯 / 測試接口
func debug_label_rects() -> Array:
	return _label_rects.duplicate()


func debug_screen_of(id: String) -> Vector2:
	var rec: Dictionary = _by_id.get(id, {})
	if rec.is_empty():
		return Vector2.ZERO
	return _screen(rec["pos"])


func debug_visible_rects() -> Array:
	var out: Array = []
	var ranks: Dictionary = Meta.talent_ranks.get(tree_id, {})
	for rec in _records:
		if not _is_visible(rec, ranks):
			continue
		var c := _screen(rec["pos"])
		var d := _node_draw_size(rec)
		out.append({"id": String(rec["id"]), "rect": Rect2(c - Vector2(d, d) * 0.5, Vector2(d, d))})
	return out


func debug_node_screen_radius(id: String) -> float:
	var rec: Dictionary = _by_id.get(id, {})
	if rec.is_empty():
		return 0.0
	return _node_draw_size(rec) * 0.5
