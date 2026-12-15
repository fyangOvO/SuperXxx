extends Node
## 數值層（autoload）：最終值 = (基底 + 局外固定) × (1 + 局外百分比 + 局內百分比)。
## 戰鬥程式碼只問 Balance.value("hero_hp")，不直接寫死數字。

const BASE := {
	"hero_hp": 160.0,
	"hero_damage": 16.0,
	"hero_fire_rate": 4.0,
	"hero_speed": 9.0,
	"hero_respawn": 6.0,
	"crystal_hp": 1200.0,
	"crystal_repair_per_sec": 0.13,
	"tower_hp": 140.0,
	"tower_damage": 12.0,
	"tower_fire_rate": 1.0,
	"tower_limit": 3.0,
	"tower_disable_time": 30.0,
	"aura_heal": 0.0,
}

## 局內卡片加成，開新局時清空
var run_bonus := {}


func value(key: String) -> float:
	var base := float(BASE.get(key, 0.0))
	var flat := Meta.bonus_flat(key)
	var pct := Meta.bonus_pct(key) + float(run_bonus.get(key, 0.0))
	return (base + flat) * (1.0 + pct)


func reset_run() -> void:
	run_bonus.clear()
