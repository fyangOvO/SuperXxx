extends RefCounted
## 战役状态流转：开局重置、通关结算与换局、主题切换、胜败结束。
## 由 main.gd 持有并呼叫；所有状态栏位（state / run_gold / first_wave_started 等）仍留在 main。

var host


func setup(p_host) -> void:
	host = p_host


## 開局金幣：基礎值 + 星盤 start_gold 機制加成。
func start_gold() -> int:
	var total := int(roundf(Balance.value("start_gold")))
	if Meta.has_feature("start_gold_1"):
		total += 30
	if Meta.has_feature("start_gold_2"):
		total += 60
	return total


## 整局通關：結算本局精華、推進戰役；沒有下一局則直接結束，否則顯示局間結算。
func on_all_cleared() -> void:
	var finished_name: String = host.waves.run_name()
	var flawless: bool = host.crystal.hp >= host.crystal.max_hp - 0.5
	var parts: Dictionary = Meta.run_gain(host.waves.total_waves(), true, flawless)
	var gain: int = Meta.finish_run(host.waves.total_waves(), true, flawless)
	if not host.waves.next_run():
		end_game("%s戰役 · 全數通關" % host.waves.campaign_display_name(), true, gain)
		return
	host._run_gain = gain
	Music.set_battle(false)
	host.cam_rig.set_overview(false)
	host.summary.show_summary(finished_name, parts, gain)


## 局間結算「繼續」：收起結算面板並重置開下一局（帶入本局精華）。
func on_summary_continue() -> void:
	host.summary.close()
	begin_run(host._run_gain)


## 新局重置（S0-03／ADR-006 D-02）：把「一局開始時要歸零的局內狀態」收成單一入口。
## **`begin_run()` 與 `on_theme_chosen()` 都只透過這裡重置**——之後 M7／M9 的局內狀態
## 一律在這裡註冊，不要在各自呼叫端補一行（否則遲早漏一邊）。
## 末尾兩條具名鉤子是**註釋**，不是呼叫：S4-02／S5-04 落地時把註釋換成真的呼叫。
func _reset_run_state() -> void:
	host.state = host.State.PREP
	host._paused = false
	Engine.time_scale = 1.0
	host.hud.set_paused(false)
	host.first_wave_started = false
	host.run_gold = start_gold()
	Balance.reset_run()
	Balance.apply_equipment(host.hero.loadout)
	host.hero.level = 1
	host.hero.xp = 0.0
	host.hero.xp_need = 100.0
	host.hero.alive = true
	host.hero.set_world_pos(host._arena.hero_start_pos())
	host.hero.refresh_stats()
	host.hero.reset_actives()
	host.hero.hp = host.hero.max_hp
	host.crystal.reset()
	if host.battlefield != null:
		host.battlefield.reset_destructibles()
	for tower in host.towers:
		tower.reset()
	for barrack in host.barracks:
		barrack.reset()
	host.loadout.setup(host.towers)
	host.cards.visible = false
	host.event_panel.visible = false
	host._panels.close_side_panels()
	host.inventory.reset_reforges()
	host.hud.hide_alert()
	## TODO(S4-02): crystal_active.reset_run_state()  ← M7 cd_left 归零（＋GCD／active_effect／selected）
	## TODO(S5-04): 全塔 run_boost 清空              ← M9 run_boost


## 重置一局：狀態、英雄、水晶、建築、箭塔、兵營、面板與鏡頭全部回到開局配置。
func begin_run(gain: int) -> void:
	_reset_run_state()
	if host.forest_active:
		host.cam_rig.configure(host.forest_map.config.get("camera", {}), host._arena.overview_focus())
	host.cam_rig.set_overview(false, true)
	host.hud.set_hint("%s 開始（精華 +%d）　·　重新配置箭塔後按空白鍵開波" % [host.waves.run_name(), gain])


## 主題選擇：切換 campaign 並重置戰役。波次未開始時才允許切換。
func on_theme_chosen(theme_id: String) -> void:
	if host.first_wave_started:
		return
	if not ThemeCatalog.select_theme(theme_id):
		return
	ThemeCombat.set_current(theme_id)
	if host.scene_ambient != null:
		host.scene_ambient.build(theme_id)
	var path: String = ThemeCatalog.campaign_path_for(theme_id)
	if not host.waves.reload_campaign(path):
		host.hud.set_hint("主題載入失敗：%s" % ThemeCatalog.theme_display_name(theme_id))
		return
	_reset_run_state()
	host.hud.set_hint("%s 開始（%s）　·　空白鍵開波　·　Q/E 技能　·　I 背包　·　K 水晶星盤　·　H 英雄星盤" % [
		ThemeCatalog.theme_display_name(theme_id), host.waves.campaign_display_name()])


## 水晶崩解倒數耗盡：直接判敗。
func on_collapse_failed() -> void:
	end_game("水晶崩解 · 失敗", false)


## 結束戰役：勝利播通關演出、失敗顯示結算提示；同時停用敵人與英雄物理更新。
func end_game(title: String, won: bool, gain: int = -1) -> void:
	host.state = host.State.END
	host._paused = false
	Engine.time_scale = 1.0
	host.hud.set_paused(false)
	Music.set_battle(false)
	Sfx.play("victory" if won else "defeat", -3.0)
	host.hud.hide_alert()
	if gain < 0:
		gain = Meta.finish_run(maxi(host.waves.current_wave, 0), won, false)
	if won:
		var stats := [
			"%s　·　第 %d / %d 波" % [host.waves.run_name(), host.waves.total_waves(), host.waves.total_waves()],
			"水晶殘存 %d / %d　·　%s" % [int(host.crystal.hp), int(host.crystal.max_hp), "未破水晶" if host.crystal.hp >= host.crystal.max_hp - 0.5 else "歷經修復"],
			"英雄 Lv.%d　·　附屬箭塔 %d 座" % [host.hero.level, host.towers.size()],
			"水晶精華 +%d　·　現有 %d" % [gain, Meta.essence],
		]
		var rewards := [
			"冰晶徽記\n全數通關",
			"精華 +%d\n局外成長" % gain,
			"新章節\n待解鎖",
		]
		host.cinematic.play_victory(title, stats, rewards)
	else:
		host.hud.show_end(title, "%s　·　水晶精華 +%d　·　按 R 重新開始" % [host.waves.run_name(), gain])
	host.get_tree().call_group("enemies", "set_physics_process", false)
	host.hero.set_physics_process(false)
