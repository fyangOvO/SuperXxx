extends RefCounted
## 面板協調：建立戰鬥內所有面板、接信號、模態互斥與 ESC 收合順序、側邊面板切換。
## 由 main.gd 持有並呼叫；面板節點仍掛在 main 底下，實例欄位仍宣告在 main（探針直接讀取）。

var host


func build(p_host) -> void:
	host = p_host
	host.inventory = InventoryPanel.new()
	host.add_child(host.inventory)
	host.inventory.setup(host.hero)
	host.cards = CardPanel.new()
	host.add_child(host.cards)
	host.cards.picked.connect(host._on_card_picked)
	host.event_panel = EventPanel.new()
	host.add_child(host.event_panel)
	host.event_panel.chosen.connect(host._on_event_chosen)
	host.tree_panel = CrystalPanel.new()
	host.add_child(host.tree_panel)
	host.tree_panel.setup(host.hero)
	host.talent_panel = TalentPanel.new()
	host.add_child(host.talent_panel)
	host.summary = RunSummaryPanel.new()
	host.add_child(host.summary)
	host.summary.continue_requested.connect(host._on_summary_continue)
	host.theme_select = ThemeSelectPanel.new()
	host.add_child(host.theme_select)
	host.theme_select.theme_chosen.connect(host._on_theme_chosen)
	host.cinematic = UiCinematic.new()
	host.add_child(host.cinematic)
	host.cinematic.continue_requested.connect(host._return_to_cover)
	host.cinematic.restart_requested.connect(func() -> void: host.get_tree().reload_current_scene())
	host.story = StoryDialogue.new()
	host.add_child(host.story)
	host.story.action_selected.connect(host._on_story_action)


## 模態互斥的唯一判定點（S0-06／債-09）：回傳「鎖住的是哪一層」，沒鎖回 ""。
## 為什麼要回層名而不是只回 bool：出問題時要知道是誰把戰鬥鎖住的（設計評審 D-01 的要求），
## 且 `modal_lock_active()` 的每一個 true 都對應到這裡的一個具名字串，除錯時不必再讀原始碼。
## 判定範圍＝**任何覆蓋層**（ux-spec U-2）：側邊面板（L3）、商店覆蓋層（L3.5，M9 之後才有）、
## 強制模態（L4：卡片／事件／結算）、劇情／演出／主題選擇。
const LAYER_PAUSED := "paused"
const LAYER_INVENTORY := "inventory"
const LAYER_CRYSTAL_PANEL := "crystal_panel"
const LAYER_TALENT_PANEL := "talent_panel"
const LAYER_SHOP := "shop"
const LAYER_CARDS := "cards"
const LAYER_EVENT := "event"
const LAYER_SUMMARY := "summary"
const LAYER_STORY := "story"
const LAYER_CINEMATIC := "cinematic"
const LAYER_THEME_SELECT := "theme_select"


func modal_lock_layer() -> String:
	if host._paused:
		return LAYER_PAUSED
	if host.inventory != null and host.inventory.is_open():
		return LAYER_INVENTORY
	if host.tree_panel != null and host.tree_panel.is_open():
		return LAYER_CRYSTAL_PANEL
	if host.talent_panel != null and host.talent_panel.visible:
		return LAYER_TALENT_PANEL
	## 商店（M9／S5-02 之後才有 host.shop_panel）——先接好，免得 M9 上線時這裡沒吃進鎖
	var shop_panel = host.get("shop_panel")
	if shop_panel != null and shop_panel.visible:
		return LAYER_SHOP
	if host.cards != null and host.cards.visible:
		return LAYER_CARDS
	if host.event_panel != null and host.event_panel.visible:
		return LAYER_EVENT
	if host.summary != null and host.summary.is_showing():
		return LAYER_SUMMARY
	if host.story != null and host.story.is_showing():
		return LAYER_STORY
	if host.cinematic != null and host.cinematic.is_victory_showing():
		return LAYER_CINEMATIC
	if host.theme_select != null and host.theme_select.is_showing():
		return LAYER_THEME_SELECT
	return ""


## 模態互斥：側邊面板、商店、卡片、事件、結算、劇情或章節演出開啟時鎖住英雄走位與攻擊。
## 這是**唯一判定點**（C-14）：新模態一律加在 modal_lock_layer() 裡，不要在呼叫端複製判斷。
func modal_lock_active() -> bool:
	return modal_lock_layer() != ""


func is_side_panel_open() -> bool:
	return (host.inventory != null and host.inventory.is_open()) \
		or (host.tree_panel != null and host.tree_panel.is_open()) \
		or (host.talent_panel != null and host.talent_panel.visible)


## Esc：先收起最上層可關閉面板，沒有面板才切換暫停。
func close_top_modal() -> bool:
	if host.inventory != null and host.inventory.is_open():
		host.inventory.close()
		return true
	if host.tree_panel != null and host.tree_panel.is_open():
		host.tree_panel.close()
		return true
	if host.talent_panel != null and host.talent_panel.visible:
		host.talent_panel.close()
		return true
	return false


## 側邊面板互斥：開啟背包或星盤其一時先收起其餘（避免疊圖與焦點爭奪）；
## 星盤內的「水晶／英雄」兩棵樹由 K/H 直接切換。
func close_other_side_panels(_keep: String) -> void:
	if host.inventory != null:
		host.inventory.close()
	if host.tree_panel != null:
		host.tree_panel.close()


## I / K / H：切換對應側邊面板（背包、水晶星盤、英雄星盤）。
func toggle_side_panel(which: String) -> void:
	if which == "inventory":
		if host.inventory.is_open():
			host.inventory.close()
			return
		close_other_side_panels(which)
		host.inventory.toggle()
		return
	close_other_side_panels(which)
	if which == "crystal" or which == "hero":
		if host.talent_panel.visible and host.talent_panel.current_tree == which:
			host.talent_panel.close()
		else:
			host.talent_panel.open(which)


## 開新一局前收起所有側邊面板。
func close_side_panels() -> void:
	host.inventory.close()
	host.tree_panel.close()
	host.talent_panel.close()
