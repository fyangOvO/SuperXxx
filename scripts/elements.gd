class_name Elements
extends RefCounted
## 七元素定義：顏色、狀態、對抗性倍率。
## 傷害公式：基礎傷害 × (1 + 通用池) × (1 + 元素傷害加成) × 抗性倍率。

const NONE := "無"
const LIST := ["風", "火", "冰", "雷", "毒", "光", "暗"]

const COLORS := {
	"無": Color(0.95, 0.95, 0.86),
	"風": Color(0.55, 0.95, 0.70),
	"火": Color(1.00, 0.55, 0.25),
	"冰": Color(0.55, 0.85, 1.00),
	"雷": Color(1.00, 0.92, 0.40),
	"毒": Color(0.70, 1.00, 0.45),
	"光": Color(1.00, 0.98, 0.72),
	"暗": Color(0.62, 0.45, 0.90),
}

## 命中時附帶的狀態
const STATUS := {
	"風": "擊退",
	"火": "燃燒",
	"冰": "減速",
	"雷": "麻痺",
	"毒": "中毒",
	"光": "回復",
	"暗": "吸血",
}

const MULTIPLIERS := {
	"weak": 1.5,
	"normal": 1.0,
	"resist": 0.5,
	"immune": 0.0,
}


static func color(element_name: String) -> Color:
	return COLORS.get(element_name, COLORS[NONE])


static func multiplier(resistance: String) -> float:
	return MULTIPLIERS.get(resistance, 1.0)


static func next(current: String) -> String:
	var index := LIST.find(current)
	return LIST[(index + 1) % LIST.size()]
