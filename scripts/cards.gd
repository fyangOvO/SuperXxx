class_name Cards
extends RefCounted
## 波間三選一卡片的資料池與抽卡。卡片一律改 Balance.run_bonus（局內加成，換局清空）。

const TIER_COLORS := [Color(0.86, 0.86, 0.86), Color(0.40, 0.66, 0.96), Color(0.96, 0.76, 0.30)]

const POOL := [
	{"id": "sharp", "name": "鋒利", "tier": 0, "effects": [{"key": "hero_damage", "value": 0.15}], "desc": "傷害 +15%"},
	{"id": "swift", "name": "疾風", "tier": 0, "effects": [{"key": "hero_fire_rate", "value": 0.12}], "desc": "攻速 +12%"},
	{"id": "tough", "name": "堅韌", "tier": 0, "effects": [{"key": "hero_hp", "value": 0.18}], "desc": "生命 +18%"},
	{"id": "fleet", "name": "輕盈", "tier": 0, "effects": [{"key": "hero_speed", "value": 0.10}], "desc": "移速 +10%"},
	{"id": "precise", "name": "精準", "tier": 0, "effects": [{"key": "crit_chance", "value": 0.08}], "desc": "暴擊率 +8%"},
	{"id": "brutal", "name": "殘酷", "tier": 0, "effects": [{"key": "crit_damage", "value": 0.30}], "desc": "暴擊傷害 +30%"},
	{"id": "vigor", "name": "銳氣", "tier": 1, "effects": [{"key": "hero_damage", "value": 0.25}], "desc": "傷害 +25%"},
	{"id": "storm", "name": "疾影", "tier": 1, "effects": [{"key": "hero_fire_rate", "value": 0.20}], "desc": "攻速 +20%"},
	{"id": "wall", "name": "鐵壁", "tier": 1, "effects": [{"key": "hero_hp", "value": 0.30}], "desc": "生命 +30%"},
	{"id": "affinity", "name": "元素親和", "tier": 1, "effects": [{"key": "element_damage", "value": 0.25}], "desc": "元素傷害 +25%"},
	{"id": "berserk", "name": "狂戰", "tier": 2, "effects": [{"key": "hero_damage", "value": 0.45}, {"key": "hero_hp", "value": -0.15}], "desc": "傷害 +45%　生命 -15%"},
	{"id": "bloodlust", "name": "嗜血", "tier": 2, "effects": [{"key": "crit_damage", "value": 0.60}, {"key": "crit_chance", "value": 0.05}], "desc": "暴擊傷害 +60%　暴擊率 +5%"},
]


static func draw(count: int, rng: RandomNumberGenerator, wave: int) -> Array:
	## 波次越高，高階卡出現機率越高；同一次抽卡不重複。
	var pool := POOL.duplicate()
	pool.shuffle()
	var result: Array = []
	for card in pool:
		if result.size() >= count:
			break
		var tier: int = card["tier"]
		var chance := 1.0 if tier == 0 else (0.45 + wave * 0.03 if tier == 1 else 0.12 + wave * 0.02)
		if rng.randf() <= chance:
			result.append(card)
	while result.size() < count:
		result.append(POOL[rng.randi_range(0, POOL.size() - 1)])
	return result
