extends RefCounted
## 輸入映射：鍵盤事件 → 暫停／面板／技能／元素切換等動作。
## 由 main.gd 持有；規則（模態順序、可用按鍵、提示文字）與拆分前一致，節點事件入口仍是 main._input。

var host


func setup(p_host) -> void:
	host = p_host


func handle(event: InputEvent) -> void:
	if host.story != null and host.story.is_showing():
		return
	if host.cinematic != null and host.cinematic.is_victory_showing():
		return
	if UiTrans.is_busy():
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var key_event := event as InputEventKey
	var key: int = key_event.keycode
	## F1：任何時候都能收合／展開操作說明（非模態）
	if key == KEY_F1:
		host.hud.toggle_controls()
		return
	## Esc：先關最上層可關閉面板；沒有面板才切換暫停
	if key == KEY_ESCAPE and host.state != host.State.END:
		if host._panels.close_top_modal():
			return
		host._paused = not host._paused
		Engine.time_scale = 0.0 if host._paused else 1.0
		host.hud.set_paused(host._paused)
		return
	if host.state == host.State.END:
		if key == KEY_R:
			host.get_tree().reload_current_scene()
		return
	if host._paused:
		return
	if host.theme_select != null and host.theme_select.is_showing():
		return
	## R-UX-3（04-ux-spec §1.5／v1.1）：L4 強制模態（卡片／事件／結算）期間戰鬥輸入全封，
	## 只放行模態自己的鍵：1/2/3/4（選項）、空格（繼續）、Esc（上面已處理）。
	## 白名單是 6 鍵——`=`（星盤放大）屬 L3，與 L4 不可能同場，v1.0 把它列進來是誤植（設計評審 D-03）。
	if (host.cards.visible or host.event_panel.visible or host.summary.is_showing()) 			and key != KEY_1 and key != KEY_2 and key != KEY_3 and key != KEY_4 			and key != KEY_SPACE and key != KEY_ESCAPE:
		return
	## 模態面板開啟時，只允許切換／關閉面板的按鍵
	var side_open: bool = host._panels.is_side_panel_open()
	if side_open and key != KEY_I and key != KEY_K and key != KEY_H:
		return
	match key:
		KEY_SPACE:
			if host.summary != null and host.summary.is_showing():
				host._on_summary_continue()
			elif not side_open:
				host._start_next_wave()
		KEY_R:
			if host.skill_runtime != null and not side_open:
				host.skill_runtime.cast("R", host.hero)
		KEY_I:
			host._panels.toggle_side_panel("inventory")
		KEY_K:
			host._panels.toggle_side_panel("crystal")
		KEY_H:
			host._panels.toggle_side_panel("hero")
		KEY_Q, KEY_E:
			if host.skill_runtime != null:
				host.skill_runtime.cast("Q" if key == KEY_Q else "E", host.hero)
		KEY_F:
			hero_active("charge")
		KEY_G:
			hero_active("warcry")
		KEY_V:
			hero_active("whirl")
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
			if host.cards.visible or host.event_panel.visible:
				return
			var index: int = key - KEY_1
			host.hero.element = Elements.LIST[index]
			host.hud.set_element(host.hero.element)
			host.hud.set_hint("元素切換：%s（%s）" % [host.hero.element, Elements.STATUS.get(host.hero.element, "")])


## 英雄星盤主動技能（F 衝鋒 / G 戰吼 / V 旋風斬）：未解鎖或冷卻中給提示
func hero_active(which: String) -> void:
	var ok := false
	match which:
		"charge":
			ok = host.hero.cast_charge()
			if not Meta.has_feature("hero_act_charge"):
				host.hud.set_hint("衝鋒尚未解鎖　·　於英雄星盤（H）點亮「衝鋒」")
				return
		"warcry":
			ok = host.hero.cast_warcry()
			if not Meta.has_feature("hero_act_warcry"):
				host.hud.set_hint("戰吼尚未解鎖　·　於英雄星盤（H）點亮「戰吼」")
				return
		"whirl":
			ok = host.hero.cast_whirl()
			if not Meta.has_feature("hero_act_whirl"):
				host.hud.set_hint("旋風斬尚未解鎖　·　於英雄星盤（H）點亮「旋風斬」")
				return
	if ok:
		Sfx.play("shoot", -5.0, 0.9)
