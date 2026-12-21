class_name Equipment
extends RefCounted
## 裝備資料層：品級、基底、詞條、套裝、命名、傷害三池。
## 這裡只放資料與純函式；掉落流程、UI、存檔在別的地方接。
## 設計依據：design/equipment.md

const GRADE_NAMES := ["普通", "精良", "稀有", "史詩", "神話"]
const GRADE_COLORS := [
	Color(0.86, 0.86, 0.86), Color(0.45, 0.86, 0.45), Color(0.40, 0.66, 0.96),
	Color(0.72, 0.50, 0.96), Color(0.96, 0.76, 0.30),
]
const AFFIX_COUNT := [1, 2, 3, 4, 4]
const WEAPON_DAMAGE := [6.0, 9.0, 13.0, 18.0, 26.0]

## W1 武器外型：variant_code → 中文基底名。與 hero.gd WEAPON_VARIANTS /
## 武器層檔名 gear_weapon_<code>_<action>_<DIR>.png 一致。
## 外型與品級解耦：品級(grade) 決定數值，外型(variant) 決定外觀，兩者獨立隨機。
const WEAPON_VARIANTS := {
	"shortsword": "短劍", "tachi": "太刀", "rapier": "細劍",
	"waraxe": "戰斧", "mace": "釘錘", "scimitar": "彎刀",
}

## 槽位 → 基底名稱（由低到高）
const BASES := {
	"weapon": ["短劍", "長劍", "太刀", "細劍", "符文劍"],
	"head": ["髮帶", "貝雷帽", "兜帽", "頭盔", "王冠"],
	"body": ["運動外套", "夾克", "皮甲", "戰袍", "聖衣"],
	"neck": ["護符", "項鍊", "臂環", "吊墜", "聖印"],
	"hand": ["護腕", "手套", "拳套", "指虎", "符文護手"],
	"leg": ["短褲", "緊身褲", "戰裙", "腿甲", "腿甲"],
	"shin": ["綁腿", "護脛", "脛甲", "脛甲", "脛甲"],
	"foot": ["運動鞋", "短靴", "長靴", "戰靴", "戰靴"],
	"cape": ["短披", "披風", "斗篷", "長袍", "長袍"],
}

## 詞條：中文名、每品級最小值、每品級最大值
const AFFIXES := {
	"damage_pct": {"name": "傷害", "min": [3, 5, 8, 12, 18], "max": [5, 8, 12, 18, 25]},
	"attack_speed": {"name": "攻速", "min": [2, 4, 6, 9, 13], "max": [4, 6, 9, 13, 18]},
	"crit_chance": {"name": "暴擊率", "min": [2, 3, 5, 7, 10], "max": [3, 5, 7, 10, 14]},
	"crit_damage": {"name": "暴擊傷害", "min": [6, 10, 16, 24, 34], "max": [10, 16, 24, 34, 48]},
	"hp_flat": {"name": "生命", "min": [10, 16, 26, 40, 60], "max": [16, 26, 40, 60, 90]},
	"armor": {"name": "護甲", "min": [2, 4, 7, 11, 16], "max": [4, 7, 11, 16, 22]},
	"move_speed": {"name": "移速", "min": [2, 3, 5, 7, 10], "max": [3, 5, 7, 10, 14]},
	"cooldown": {"name": "冷卻縮減", "min": [1, 2, 4, 6, 9], "max": [2, 4, 6, 9, 13]},
	"element_damage": {"name": "元素傷害", "min": [4, 6, 10, 15, 22], "max": [6, 10, 15, 22, 30]},
	"essence_gain": {"name": "精華獲取", "min": [2, 4, 7, 11, 16], "max": [4, 7, 11, 16, 22]},
}

## 詞條 → 命名前綴（第一條詞條決定名字第一段）
const PREFIX_OF := {
	"damage_pct": "銳利的", "attack_speed": "迅捷的", "crit_chance": "精準的",
	"crit_damage": "殘酷的", "hp_flat": "堅韌的", "armor": "厚實的",
	"move_speed": "輕盈的", "cooldown": "流暢的", "element_damage": "沸騰的",
	"essence_gain": "貪婪的",
}

const SUFFIXES := ["之刃", "之誓", "之息", "之痕", "之心", "之怒", "之守望"]

## 神話專屬詞條（只出現在神話品級）
const MYTHIC_AFFIXES := {
	"chain": {"name": "連鎖", "desc": "劍氣命中後分裂一道，50% 傷害"},
	"execute": {"name": "處決", "desc": "目標生命低於 20% 時傷害 ×2"},
	"echo": {"name": "回響", "desc": "近戰命中 30% 機率再打一次 40% 傷害"},
	"leech": {"name": "汲取", "desc": "造成傷害的 3% 轉為自身生命"},
	"resonance": {"name": "元素共鳴", "desc": "箭塔與你同元素時傷害 +15%"},
	"pierce_resist": {"name": "破界", "desc": "無視目標 30% 抗性"},
}

## 套裝：元素 → 名稱與 2/4 件效果
const SETS := {
	"wind": {"name": "疾風套", "two": "攻速 +12%、移速 +8%", "four": "連續命中同目標 5 次後，下一次攻擊追加 60% 傷害"},
	"fire": {"name": "熾炎套", "two": "火元素傷害 +20%", "four": "灼燒目標死亡時爆炸，對周圍造成該目標最大生命 8% 火焰傷害"},
	"ice": {"name": "霜華套", "two": "冰元素傷害 +20%", "four": "凍結目標受到傷害 +25%，凍結延長 1 秒"},
	"thunder": {"name": "雷霆套", "two": "雷元素傷害 +20%", "four": "麻痺目標死亡時向最近 2 個目標跳電，各 40% 傷害"},
	"poison": {"name": "腐蝕套", "two": "毒元素傷害 +20%", "four": "中毒可疊加 2 層，每層獨立計算"},
	"light": {"name": "聖輝套", "two": "治療與護盾 +25%", "four": "每 8 秒為水晶恢復 1.5% 最大生命"},
	"dark": {"name": "幽影套", "two": "吸血 +4%", "four": "擊殺額外獲得 3 點精華"},
}


static func roll(slot_name: String, grade: int, rng: RandomNumberGenerator, affix_scale := 1.0) -> Dictionary:
	## 抽一件裝備：基底 → 品級 → 詞條 → 組名字。grade 由呼叫端先夾軍械庫上限。
	var bases: Array = BASES.get(slot_name, ["未知"])
	var g := clampi(grade, 0, GRADE_NAMES.size() - 1)
	var picked := _pick_affixes(g, rng, affix_scale)
	var base_name: String = bases[mini(g, bases.size() - 1)]
	## W1：武器外型與品級解耦，隨機選一個 variant_code 決定外觀。
	var variant_code := ""
	if slot_name == "weapon":
		var codes := WEAPON_VARIANTS.keys()
		variant_code = String(codes[rng.randi_range(0, codes.size() - 1)])
		base_name = String(WEAPON_VARIANTS[variant_code])
	var result := {
		"slot": slot_name,
		"grade": g,
		"grade_name": GRADE_NAMES[g],
		"color": GRADE_COLORS[g],
		"base": base_name,
		"variant": variant_code,
		"affixes": picked,
		"mythic": "",
		"element": Elements.LIST[rng.randi_range(0, Elements.LIST.size() - 1)],
		"name": "",
	}
	if g == GRADE_NAMES.size() - 1 and not picked.is_empty():
		result["mythic"] = MYTHIC_AFFIXES.keys()[rng.randi_range(0, MYTHIC_AFFIXES.size() - 1)]
	result["name"] = full_name(result, rng)
	if slot_name == "weapon":
		result["damage"] = WEAPON_DAMAGE[g]
	return result


static func reroll(
	item: Dictionary,
	rng: RandomNumberGenerator,
	affix_scale := 1.0,
	lock_best := false
) -> Dictionary:
	## 重鑄：只換詞條不換基底；lock_best 時保留原本數值最高的那一條。
	var picked := _pick_affixes(int(item["grade"]), rng, affix_scale)
	var old: Dictionary = item["affixes"]
	if lock_best and not old.is_empty():
		var best_key := ""
		var best_value := -1.0
		for key in old:
			if float(old[key]) > best_value:
				best_value = float(old[key])
				best_key = key
		if not picked.has(best_key) and not picked.is_empty():
			var drop_key := ""
			var drop_value := 1e9
			for key in picked:
				if float(picked[key]) < drop_value:
					drop_value = float(picked[key])
					drop_key = key
			picked.erase(drop_key)
		picked[best_key] = float(old[best_key])
	var result := item.duplicate(true)
	result["affixes"] = picked
	result["name"] = full_name(result, rng)
	return result


static func full_name(item: Dictionary, rng: RandomNumberGenerator) -> String:
	var affixes: Dictionary = item["affixes"]
	var prefix := "素樸的"
	if not affixes.is_empty():
		prefix = PREFIX_OF.get(affixes.keys()[0], "素樸的")
	var text := prefix + String(item["base"])
	var grade: int = item["grade"]
	if grade >= 3:
		text += SUFFIXES[rng.randi_range(0, SUFFIXES.size() - 1)]
	if String(item["mythic"]) != "":
		text += "・" + String(MYTHIC_AFFIXES[item["mythic"]]["name"])
	return text


static func damage(base: float, general_pct: float, type_pct: float, crit: float, weakness: float) -> float:
	## 三個池相乘：通用（加法累積）× 類型（元素/近戰/劍氣）× 條件（暴擊、弱點）。
	return base * (1.0 + general_pct) * (1.0 + type_pct) * crit * weakness


static func _pick_affixes(grade: int, rng: RandomNumberGenerator, affix_scale := 1.0) -> Dictionary:
	var keys: Array = AFFIXES.keys()
	keys.shuffle()
	var picked := {}
	var count: int = AFFIX_COUNT[grade]
	for i in count:
		var key: String = keys[i]
		var table: Dictionary = AFFIXES[key]
		var low: int = table["min"][grade]
		var high: int = table["max"][grade]
		picked[key] = maxf(1.0, roundf(float(rng.randi_range(low, high)) * affix_scale))
	return picked
