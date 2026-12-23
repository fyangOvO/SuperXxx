class_name Aura
extends RefCounted
## 共振光環（局外天賦 grants）：以水晶為圓心的常駐被動。
## 半徑吃共鳴增量「aura_radius_flat」，強度吃「aura_power_pct」；
## 多光環同時開啟時按設計衰減半徑（共振節點可緩解），半徑下限 3 公尺。

const BASE_RADIUS := 8.0
const MIN_RADIUS := 3.0
const FEATURES := ["aura_heal", "aura_might", "aura_frost", "aura_break", "aura_guard", "aura_focus"]


static func active_features() -> Array:
	var out: Array = []
	for feature in FEATURES:
		if Meta.has_feature(feature):
			out.append(feature)
	return out


static func has(feature: String) -> bool:
	return Meta.has_feature(feature)


static func radius() -> float:
	var r: float = BASE_RADIUS + Meta.bonus_flat("aura_radius")
	## 癒合·精通：半徑 +2m
	if Meta.has_feature("aura_heal_mastery"):
		r += 2.0
	var count: int = active_features().size()
	if count > 1:
		var penalty: float = 0.15 if Meta.has_feature("aura_resonance") else 0.25
		r *= pow(1.0 - penalty, float(count - 1))
	return maxf(MIN_RADIUS, r)


static func power() -> float:
	return 1.0 + Meta.bonus_pct("aura_power")


static func center() -> Vector2:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return Vector2.ZERO
	var crystal := tree.get_first_node_in_group("crystal") as Node2D
	if crystal == null:
		return Vector2.ZERO
	var pos: Vector2 = crystal.get("world_pos")
	return pos


static func in_range(pos: Vector2) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	if tree.get_first_node_in_group("crystal") == null:
		return false
	return pos.distance_to(center()) <= radius()


## 癒合光環：英雄每秒回復 2（精通 +2）
static func heal_per_sec(pos: Vector2) -> float:
	if not has("aura_heal") or not in_range(pos):
		return 0.0
	var base: float = 4.0 if Meta.has_feature("aura_heal_mastery") else 2.0
	return base * power()


## 銳鋒光環：英雄與塔傷害 +10%（精通：對首領追加 +15%）
static func might_mult(pos: Vector2) -> float:
	if not has("aura_might") or not in_range(pos):
		return 1.0
	return 1.0 + 0.10 * power()


static func might_boss_bonus(pos: Vector2) -> float:
	## 回傳額外倍率（1.0 = 無）；僅銳鋒·精通對首領生效。
	if not has("aura_might") or not Meta.has_feature("aura_might_mastery") or not in_range(pos):
		return 1.0
	return 1.0 + 0.15 * power()


## 霜息光環：敵人移速 -15%（精通：-25%）
static func frost_mult(pos: Vector2) -> float:
	if not has("aura_frost") or not in_range(pos):
		return 1.0
	var slow: float = 0.25 if Meta.has_feature("aura_frost_mastery") else 0.15
	return maxf(0.2, 1.0 - slow * power())


## 破甲光環：敵人受到傷害 +10%；精通前對首領無效
static func break_mult(pos: Vector2, kind := -1) -> float:
	if not has("aura_break") or not in_range(pos):
		return 1.0
	if kind == 8 and not Meta.has_feature("aura_break_mastery"):
		return 1.0
	return 1.0 + 0.10 * power()


## 堅壁光環：塔與兵受到傷害 -15%
static func guard_taken_mult(pos: Vector2) -> float:
	if not has("aura_guard") or not in_range(pos):
		return 1.0
	return maxf(0.2, 1.0 - 0.15 * power())


## 堅壁·精通：水晶也獲得減傷
static func crystal_taken_mult(pos: Vector2) -> float:
	if not has("aura_guard") or not Meta.has_feature("aura_guard_mastery") or not in_range(pos):
		return 1.0
	return maxf(0.2, 1.0 - 0.15 * power())


## 專注光環：塔攻速 +12%；精通後兵也 +12%
static func focus_mult(pos: Vector2, for_troop := false) -> float:
	if not has("aura_focus") or not in_range(pos):
		return 1.0
	if for_troop and not Meta.has_feature("aura_focus_mastery"):
		return 1.0
	return 1.0 + 0.12 * power()
