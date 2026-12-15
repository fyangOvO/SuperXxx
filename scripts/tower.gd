class_name ArrowTower
extends StaticBody3D
## 附屬箭塔：自動索敵射擊；被打爆後癱瘓，倒數結束自動修復。
## 每座塔有一個元素槽與一個強化槽，數值由 Balance + 模組決定。

signal destroyed(tower: ArrowTower)
signal revived(tower: ArrowTower)

const PROJECTILE_SPEED := 34.0
const RANGE := 12.0

var element := ""
var enhance := ""
var hp := 100.0
var max_hp := 100.0
var disabled := false
var disable_left := 0.0

var _cd := 0.0
var _damage := 11.0
var _fire_rate := 1.6
var _shots := 1
var _pierce := 0
var _knockback := false
var _sprite: Sprite3D
var _shape: CollisionShape3D


func _ready() -> void:
	add_to_group("towers")
	_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 2.2, 1.0)
	_shape.shape = box
	_shape.position.y = 1.1
	add_child(_shape)

	_sprite = Sprite3D.new()
	_sprite.texture = Art.TOWER
	_sprite.pixel_size = 0.15
	_sprite.offset = Vector2(0, 8)
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_sprite)

	max_hp = Balance.value("tower_hp")
	hp = max_hp
	_apply_modules()


func setup(element_name: String, enhance_name: String) -> void:
	element = element_name
	enhance = enhance_name
	_apply_modules()


func _apply_modules() -> void:
	_damage = Balance.value("tower_damage")
	_fire_rate = Balance.value("tower_fire_rate")
	_shots = 1
	_pierce = 0
	_knockback = false

	match element:
		"風":
			_fire_rate *= 1.2
		"光":
			_damage *= 1.1
	match enhance:
		"破刃":
			_damage *= 1.15
		"擊退":
			_knockback = true
		"穿透":
			_pierce = 1
		"數量":
			_shots = 2
			_damage *= 0.7

	## 有元素的塔吃全局元素傷害加成；傷害本身會被敵人抗性再乘一次。
	if element != "" and element != Elements.NONE:
		_damage *= 1.0 + Balance.total_pct("element_damage")


func _physics_process(delta: float) -> void:
	if disabled:
		disable_left = maxf(0.0, disable_left - delta)
		if disable_left <= 0.0:
			_revive()
		return

	_cd = maxf(0.0, _cd - delta)
	if _cd > 0.0:
		return
	var target := _nearest_enemy()
	if target == null:
		return
	_cd = 1.0 / _fire_rate
	var origin := global_position + Vector3(0, 1.5, 0)
	var dir := target.global_position - origin
	dir.y = 0.0
	if dir.length() < 0.05:
		return
	for i in _shots:
		var spread := 0.0 if i == 0 else (0.12 if i % 2 == 1 else -0.12)
		var shot_dir := dir.normalized().rotated(Vector3.UP, spread)
		var shot := Projectile.new()
		get_parent().add_child(shot)
		shot.launch(origin, shot_dir, PROJECTILE_SPEED, _damage, true, target, element, _pierce, _knockback)
	Sfx.play("tower_shoot", -9.0, 1.12)


func _nearest_enemy() -> Node3D:
	var best: Node3D = null
	var best_dist := RANGE
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var d := global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best


func take_damage(amount: float) -> void:
	if disabled or hp <= 0.0:
		return
	hp -= amount
	if hp <= 0.0:
		_disable()


func _disable() -> void:
	disabled = true
	hp = 0.0
	disable_left = Balance.value("tower_disable_time")
	_sprite.modulate = Color(0.45, 0.45, 0.5, 0.85)
	_shape.set_deferred("disabled", true)
	destroyed.emit(self)


func _revive() -> void:
	disabled = false
	hp = max_hp
	_sprite.modulate = Color.WHITE
	_shape.set_deferred("disabled", false)
	revived.emit(self)


func reset() -> void:
	## 新的一局：滿血復活、模組清空，回到開局配置前。
	disabled = false
	disable_left = 0.0
	element = ""
	enhance = ""
	max_hp = Balance.value("tower_hp")
	hp = max_hp
	_cd = 0.0
	_sprite.modulate = Color.WHITE
	_shape.set_deferred("disabled", false)
	_apply_modules()
