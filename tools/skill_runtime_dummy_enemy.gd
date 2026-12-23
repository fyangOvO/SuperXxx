extends Node2D
## 技能探针用的敌人桩：只实现 SkillRuntime 会调用的字段/方法。

var world_pos := Vector2.ZERO
var hp := 1000.0
var hit_calls := 0
var element_calls := 0
var knockback_calls := 0


func take_damage(amount: float, _element_name := "") -> void:
	hp -= amount
	hit_calls += 1


func apply_element(_element_name: String) -> void:
	element_calls += 1


func knockback(_distance: float, _from: Vector2) -> void:
	knockback_calls += 1
