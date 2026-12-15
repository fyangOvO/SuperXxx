class_name Events
extends RefCounted
## 波間隨機事件：一則情境 + 2~3 個選項，每個選項都有代價或收益。

const POOL := [
	{
		"id": "shrine", "title": "破損的祭壇",
		"desc": "石台上還殘留著微弱的輝光，觸碰它會抽走你的生命。",
		"options": [
			{"label": "獻祭", "text": "生命上限 -15%，傷害 +30%", "effects": [
				{"type": "bonus", "key": "hero_hp", "value": -0.15},
				{"type": "bonus", "key": "hero_damage", "value": 0.30},
			]},
			{"label": "修復它", "text": "水晶回復 10% 生命", "effects": [
				{"type": "crystal_pct", "value": 0.10},
			]},
		],
	},
	{
		"id": "merchant", "title": "流浪商人",
		"desc": "他攤開一件泛著紫光的裝備，開口要價卻不是錢。",
		"options": [
			{"label": "交易", "text": "獲得一件史詩裝備，水晶 -8%", "effects": [
				{"type": "gear", "grade": 3},
				{"type": "crystal_pct", "value": -0.08},
			]},
			{"label": "買補給", "text": "英雄回復全部生命", "effects": [
				{"type": "heal_full"},
			]},
			{"label": "離開", "text": "什麼都不做", "effects": []},
		],
	},
	{
		"id": "supply", "title": "補給箱",
		"desc": "一只沒人帶走的箱子，鎖扣已經鏽蝕。",
		"options": [
			{"label": "撬開", "text": "獲得一件稀有裝備", "effects": [
				{"type": "gear", "grade": 2},
			]},
			{"label": "無視", "text": "移速 +8%", "effects": [
				{"type": "bonus", "key": "hero_speed", "value": 0.08},
			]},
		],
	},
	{
		"id": "storm", "title": "元素風暴",
		"desc": "狂暴的能量在前方凝聚，走進去會灼傷，也會沸騰。",
		"options": [
			{"label": "衝進去", "text": "元素傷害 +30%，水晶 -12%", "effects": [
				{"type": "bonus", "key": "element_damage", "value": 0.30},
				{"type": "crystal_pct", "value": -0.12},
			]},
			{"label": "繞路", "text": "移速 +6%", "effects": [
				{"type": "bonus", "key": "hero_speed", "value": 0.06},
			]},
		],
	},
	{
		"id": "gambler", "title": "賭徒",
		"desc": "他把一枚骰子拋向你：「敢不敢？」",
		"options": [
			{"label": "押注", "text": "50% 獲得神話裝備，50% 水晶 -20%", "effects": [
				{"type": "gamble_gear"},
			]},
			{"label": "不賭", "text": "暴擊率 +6%", "effects": [
				{"type": "bonus", "key": "crit_chance", "value": 0.06},
			]},
		],
	},
	{
		"id": "rift", "title": "水晶裂痕",
		"desc": "水晶表面裂開一道縫，裡面湧出的能量可以抽取。",
		"options": [
			{"label": "汲取", "text": "水晶 -15%，傷害 +25%", "effects": [
				{"type": "crystal_pct", "value": -0.15},
				{"type": "bonus", "key": "hero_damage", "value": 0.25},
			]},
			{"label": "封閉", "text": "生命上限 +10%", "effects": [
				{"type": "bonus", "key": "hero_hp", "value": 0.10},
			]},
		],
	},
	{
		"id": "soldier", "title": "迷路的士兵",
		"desc": "他握著斷劍，問能不能跟著你守到最後。",
		"options": [
			{"label": "收留", "text": "生命上限 +10%，護甲 +15%", "effects": [
				{"type": "bonus", "key": "hero_hp", "value": 0.10},
				{"type": "bonus", "key": "hero_armor", "value": 0.15},
			]},
			{"label": "拒絕", "text": "傷害 +10%", "effects": [
				{"type": "bonus", "key": "hero_damage", "value": 0.10},
			]},
		],
	},
	{
		"id": "calm", "title": "短暫的寧靜",
		"desc": "風停了。這是這座城最後安靜的片刻。",
		"options": [
			{"label": "休息", "text": "英雄回滿血，水晶 +5%", "effects": [
				{"type": "heal_full"},
				{"type": "crystal_pct", "value": 0.05},
			]},
			{"label": "訓練", "text": "攻速 +15%", "effects": [
				{"type": "bonus", "key": "hero_fire_rate", "value": 0.15},
			]},
		],
	},
]


static func draw(rng: RandomNumberGenerator) -> Dictionary:
	return POOL[rng.randi_range(0, POOL.size() - 1)]
