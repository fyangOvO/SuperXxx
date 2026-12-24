class_name SkillRuntime
extends Node
## 技能执行层（由 main.gd 持有实例）：Q 近战 / E 元素弹 / R 元素大招的充能、冷却与范围伤害。
## P2 升级：Q/E/R 全部读取 data/skills.json 的 progressions 分级表——
## 等级越高 → 数量更多、体积更大、配色更亮、伤害倍率更高。普通攻击公式完全不动。
## 视觉走 SkillFx / Fx；素材缺失时 SkillFx.play 返回 null，不影响伤害逻辑。

const CATALOG_PATH := "res://data/skills.json"
const MAX_TIER := 3
const MAX_CHARGES := 3
const REGEN_SECONDS := 3.0
const Q_COST := 1
const E_COST := 2
const R_COST := 3
const Q_CD := 5.0
const E_CD := 7.0
const R_CD := 12.0
const Q_RANGE := 4.6
const Q_ARC := 150.0
const R_RANGE := 6.5
const SHOT_SPEED := 48.0

## 元素 → 普通弹道技能线（风沿用既有剑气，不占分级线）
const SHOT_LINE := {
	"火": "fire", "冰": "ice", "雷": "lightning",
	"毒": "poison", "光": "holy", "暗": "shadow",
}
## 元素 → R 大招技能线
const ULTIMATE_LINE := {
	"火": "tide_fire", "冰": "tide_ice", "雷": "tide_storm",
	"暗": "tide_shadow", "风": "tornado", "毒": "tornado", "光": "tide_fire",
	Elements.NONE: "tornado",
}
## 素材缺失时的旧版 fallback
const E_BY_ELEMENT := {
	"火": "skill_fireball", "冰": "skill_ice_lance", "雷": "skill_lightning_bolt",
	"毒": "skill_poison_orb", "光": "skill_holy_bolt", "暗": "skill_shadow_orb",
	"风": "skill_slash_spin", Elements.NONE: "skill_fireball",
}

signal level_changed(line: String, tier: int)

var charges := MAX_CHARGES
## 模態閘（S0-06／債-09）：由 main.gd 注入 Callable(_panels, "modal_lock_active")。
## 未注入時（單元測試／早期啟動）視為「沒鎖」→ 行為與改動前一致。
var modal_gate: Callable = Callable()
var cd_q := 0.0
var cd_e := 0.0
var cd_r := 0.0
var _regen := 0.0
var _lines: Dictionary = {}
var _levels: Dictionary = {}


func _init() -> void:
	load_catalog()


func load_catalog() -> int:
	if not FileAccess.file_exists(CATALOG_PATH):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return 0
	var list: Variant = parsed.get("progressions", [])
	if typeof(list) != TYPE_ARRAY:
		return 0
	_lines.clear()
	_levels.clear()
	for item in list:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var line := str(item.get("line", ""))
		if line.is_empty():
			continue
		_lines[line] = item
		_levels[line] = 1
	return _lines.size()


func lines() -> Array:
	return _lines.keys()


func has(line: String) -> bool:
	return _lines.has(line)


func level(line: String) -> int:
	if not _lines.has(line):
		return 0
	return int(_levels.get(line, 1))


func maxed(line: String) -> bool:
	return level(line) >= MAX_TIER


func set_level(line: String, tier: int) -> bool:
	if not _lines.has(line):
		return false
	var next_tier := clampi(tier, 1, MAX_TIER)
	if next_tier == level(line):
		return false
	_levels[line] = next_tier
	level_changed.emit(line, next_tier)
	return true


func upgrade(line: String) -> bool:
	if not _lines.has(line) or maxed(line):
		return false
	return set_level(line, level(line) + 1)


func reset() -> void:
	for line in _lines:
		_levels[line] = 1
	charges = MAX_CHARGES
	cd_q = 0.0
	cd_e = 0.0
	cd_r = 0.0
	_regen = 0.0


func tier_info(line: String, at_tier := -1) -> Dictionary:
	if not _lines.has(line):
		return {}
	var tiers: Array = (_lines[line] as Dictionary).get("tiers", [])
	var wanted := level(line) if at_tier < 0 else clampi(at_tier, 1, MAX_TIER)
	if tiers.is_empty() or wanted > tiers.size():
		return {}
	return tiers[wanted - 1] as Dictionary


func effect_id(line: String) -> String:
	return str(tier_info(line).get("id", ""))


func shot_line(element: String) -> String:
	## 冰元素：水球線等級較高時改用水球視覺（升級卡自然替換冰彈外觀）。
	if element == "冰" and level("water") > level("ice"):
		return "water"
	return str(SHOT_LINE.get(element, ""))


## 普通彈道（滑鼠右鍵）分級參數；無分級線時回傳空字典，由 Hero._wave() 回退舊表。
func shot_info(element: String) -> Dictionary:
	return tier_info(shot_line(element))


## 主題英雄綁定：lines = [近戰, 彈道, 大招]；目前僅女劍士實作，其他主題回退預設。
func hero_line(slot_index: int) -> String:
	var lines: Array = ThemeCombat.hero_lines(ThemeCombat.current_theme_id)
	if not ThemeCombat.hero_implemented(ThemeCombat.current_theme_id) or lines.size() <= slot_index:
		return ""
	var line := str(lines[slot_index])
	return line if has(line) else ""


func ultimate_line(element: String) -> String:
	return str(ULTIMATE_LINE.get(element, "tornado"))


func display(line: String) -> String:
	if not _lines.has(line):
		return ""
	var title := str((_lines[line] as Dictionary).get("name", line))
	return "%s Lv.%d · %s" % [title, level(line), str(tier_info(line).get("name", ""))]


func tick(delta: float) -> void:
	cd_q = maxf(0.0, cd_q - delta)
	cd_e = maxf(0.0, cd_e - delta)
	cd_r = maxf(0.0, cd_r - delta)
	if charges >= MAX_CHARGES:
		_regen = 0.0
		return
	_regen += delta
	while _regen >= REGEN_SECONDS and charges < MAX_CHARGES:
		_regen -= REGEN_SECONDS
		charges += 1


func e_id(hero: Hero) -> String:
	var key := str(hero.element) if hero != null else Elements.NONE
	var id := effect_id(shot_line(key))
	return id if not id.is_empty() else String(E_BY_ELEMENT.get(key, E_BY_ELEMENT[Elements.NONE]))


## 模態鎖是否生效（公開查詢，探針直接呼叫；S4-02 的 crystal_active.cast() 也吃同一道閘）。
func is_modal_locked() -> bool:
	return modal_gate.is_valid() and bool(modal_gate.call())


func can_cast(slot: String, hero: Hero) -> bool:
	if hero == null or not hero.alive:
		return false
	match slot:
		"Q":
			return charges >= Q_COST and cd_q <= 0.0
		"E":
			return charges >= E_COST and cd_e <= 0.0
		"R":
			return charges >= R_COST and cd_r <= 0.0
	return false


func cast(slot: String, hero: Hero) -> bool:
	## 債-09：任何覆蓋層（卡片／事件／結算／側邊面板／商店）開啟時，技能一律不結算、不扣充能。
	## 這裡是技能結算的唯一入口，所以 gate 放這裡；呼叫端（main_input）不再各自判斷。
	if is_modal_locked():
		return false
	if not can_cast(slot, hero):
		return false
	## 冷卻縮減：天賦 cooldown_pct（負值）＋冷卻共鳴 grant
	var cd_scale := _cooldown_scale()
	match slot:
		"Q":
			charges -= Q_COST
			cd_q = Q_CD * cd_scale
			_cast_slash(hero)
		"E":
			charges -= E_COST
			cd_e = E_CD * cd_scale
			_cast_shot(hero)
		"R":
			charges -= R_COST
			cd_r = R_CD * cd_scale
			_cast_ultimate(hero)
		_:
			return false
	return true


func _cooldown_scale() -> float:
	var reduction: float = -Balance.total_pct("cooldown")
	if Meta.has_feature("skill_cooldown"):
		reduction += 0.15
	return clampf(1.0 - reduction, 0.25, 1.0)


func _cast_slash(hero: Hero) -> void:
	var info := tier_info("slash")
	var id := str(info.get("id", "skill_slash_crescent"))
	var visual_scale := float(info.get("scale", 1.0))
	var damage_mul := float(info.get("damage", 1.0))
	var waves_count := maxi(1, int(info.get("count", 1)))
	var spread := float(info.get("spread", 0.0))
	var dir: Vector2 = hero.get("_aim") as Vector2
	if dir.length() < 0.05:
		dir = Vector2(0.0, -1.0)
	## 不套元素 tint：素材本身的分级配色才是升級視覺重點
	for i in waves_count:
		var swing := float(i - (waves_count - 1) / 2.0) * spread
		var arc_dir := dir.rotated(swing)
		SkillFx.play(id, hero.world_pos + arc_dir * 0.6, visual_scale, Color.WHITE, arc_dir.angle() * 0.15)
	Fx.arc(hero.world_pos, dir, Q_RANGE, deg_to_rad(Q_ARC))
	var damage := float(hero.call("_damage", hero.base_damage * 2.0 * damage_mul + float(hero.level - 1) * 6.0))
	var arc := deg_to_rad(Q_ARC)
	var hits := 0
	for enemy in hero.get_tree().get_nodes_in_group("enemies"):
		var ep: Variant = enemy.get("world_pos")
		if ep == null:
			continue
		var to: Vector2 = (ep as Vector2) - hero.world_pos
		if to.length() > Q_RANGE or to.length() < 0.01:
			continue
		if dir.angle_to(to) > arc * 0.5:
			continue
		enemy.call("take_damage", damage, str(hero.element))
		if enemy.has_method("apply_element"):
			enemy.call("apply_element", hero.element)
		if enemy.has_method("knockback"):
			enemy.call("knockback", 1.8, hero.world_pos)
		Fx.impact(ep, Elements.color(str(hero.element)), 1.1)
		hits += 1
	if hits > 0:
		hero.call("_shake", 0.22)


func _cast_shot(hero: Hero) -> void:
	var element := str(hero.element)
	var line := shot_line(element)
	var info := tier_info(line)
	var id := str(info.get("id", ""))
	if id.is_empty():
		id = String(E_BY_ELEMENT.get(element, E_BY_ELEMENT[Elements.NONE]))
	var count := maxi(1, int(info.get("count", 1)))
	var visual_scale := float(info.get("scale", 1.0))
	var damage_mul := float(info.get("damage", 1.0))
	var spread := float(info.get("spread", 0.0))
	var hit_id := str(info.get("hit", ""))
	var dir: Vector2 = hero.get("_aim") as Vector2
	if dir.length() < 0.05:
		dir = Vector2(0.0, -1.0)
	var damage := float(hero.call("_damage", (hero.base_damage * 1.7 + float(hero.level - 1) * 5.0) * damage_mul))
	var parent := hero.get_parent()
	if parent == null:
		return
	for i in count:
		var swing := float(i - (count - 1) / 2.0) * spread
		var shot := Projectile.new()
		parent.add_child(shot)
		shot.launch(hero.world_pos, dir.rotated(swing), SHOT_SPEED, damage,
			true, null, element, 0, false, "", id, visual_scale, hit_id)
	SkillFx.play(id, hero.world_pos, 0.8 * visual_scale, Color.WHITE)
	Fx.muzzle(hero.world_pos, dir)
	hero.call("_shake", 0.08)


func _cast_ultimate(hero: Hero) -> void:
	var element := str(hero.element)
	var line := ultimate_line(element)
	var info := tier_info(line)
	var id := str(info.get("id", "tier_tornado_1"))
	var count := maxi(1, int(info.get("count", 1)))
	var visual_scale := float(info.get("scale", 1.0))
	var damage_mul := float(info.get("damage", 1.0))
	var spread := float(info.get("spread", 0.0))
	var dir: Vector2 = hero.get("_aim") as Vector2
	if dir.length() < 0.05:
		dir = Vector2(0.0, -1.0)
	for i in count:
		var swing := float(i - (count - 1) / 2.0) * spread
		var offset := dir.rotated(swing) * (1.4 + float(i % 2) * 0.5)
		SkillFx.play(id, hero.world_pos + offset, visual_scale, Color.WHITE, swing * 0.2)
	Fx.impact(hero.world_pos, Elements.color(element), 1.8)
	var damage := float(hero.call("_damage", hero.base_damage * 3.2 * damage_mul + float(hero.level - 1) * 8.0))
	var hits := 0
	for enemy in hero.get_tree().get_nodes_in_group("enemies"):
		var ep: Variant = enemy.get("world_pos")
		if ep == null:
			continue
		if (ep as Vector2).distance_to(hero.world_pos) > R_RANGE:
			continue
		enemy.call("take_damage", damage, element)
		if enemy.has_method("apply_element"):
			enemy.call("apply_element", element)
		if enemy.has_method("knockback"):
			enemy.call("knockback", 2.4, hero.world_pos)
		Fx.impact(ep, Elements.color(element), 1.2)
		hits += 1
	if hits > 0:
		hero.call("_shake", 0.45)


func hud_text(hero: Hero) -> String:
	var q_name := display("slash")
	var e_line := shot_line(str(hero.element) if hero != null else Elements.NONE)
	var r_line := ultimate_line(str(hero.element) if hero != null else Elements.NONE)
	var e_label := display(e_line) if not e_line.is_empty() else "波動劍氣"
	return "Q %s %s　E %s %s　R %s %s　充能 %d/%d" % [
		q_name, _ready_text(cd_q), e_label, _ready_text(cd_e),
		display(r_line), _ready_text(cd_r), charges, MAX_CHARGES
	]


func _ready_text(cd: float) -> String:
	return "就緒" if cd <= 0.0 else "%.1fs" % cd
