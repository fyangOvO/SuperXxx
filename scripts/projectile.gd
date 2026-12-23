class_name Projectile
extends Node2D
## 用距離判定命中的投射物；帶元素、可穿透、可擊退。
## 路線 B：world_pos 存邏輯座標 (x,z)，global_position = iso(world_pos) 只用於渲染。
## P1：元素彈道改為 AnimatedSprite2D 播 {element}_shot（按螢幕速度方向旋轉），
##      命中優先播 {element}_impact；未註冊時回落程序菱形/impact，戰鬥數值零改動。
## P0 補接：無元素箭塔彈丸用 visual_effect="tower_arrow"（3 幀 loop）；元素優先。

const HOMING := 7.0
const TOWER_ARROW_EFFECT := "tower_arrow"

## 元素中文名 → 素材 key（與 data/vfx/manifest.json、elements.gd 一致）
const ELEMENT_KEY := {
	"風": "wind", "火": "fire", "冰": "ice", "雷": "lightning",
	"毒": "poison", "光": "holy", "暗": "dark",
}

## 技能目錄的元素命中升級版；素材缺失時完全不影響原有的 {element}_impact。
const SKILL_HIT := {
	"火": "skill_fire_impact", "冰": "skill_water_burst",
	"毒": "skill_toxic_burst", "光": "skill_holy_smite", "暗": "skill_shadow_burst",
}

var velocity := Vector2.ZERO
var damage := 10.0
var life := 1.6
var hits_enemies := true
var speed := 30.0
var target: Node2D = null
var world_pos := Vector2.ZERO
var element := ""
var pierce := 0
var knockback := false
var visual_effect := ""      ## 明確指定彈丸貼圖 key（箭塔用 tower_arrow）；元素 shot 優先
var skill_visual := ""       ## 技能目錄優先於元素 shot；由英雄技能傳入，空值時沿用原行為
var visual_scale := 1.0      ## 技能分級體積：Lv.2/3 的彈丸更大
var hit_visual := ""         ## 技能分級命中特效；空值時沿用元素命中

var _sprite: Polygon2D            ## fallback：元素無 shot 貼圖時的菱形彈丸
var _anim: AnimatedSprite2D       ## P1：元素彈道貼圖
var _hit: Array[Node2D] = []


## 懶初始化：add_child 時 element 尚為空（launch 在 add_child 之後），
## 真正的視覺建立放在 launch() 呼叫的 _ensure_visual()。
func _ensure_visual() -> void:
	if _anim != null or _sprite != null:
		return
	## 優先技能彈道（SkillFx）；其次元素貼圖（P1）；再次指定貼圖（塔箭）；都沒有才回落菱形。
	if not skill_visual.is_empty() and _setup_anim(skill_visual):
		return
	var key: String = ELEMENT_KEY.get(element, "")
	if not key.is_empty() and _setup_anim(key + "_shot"):
		return
	if not visual_effect.is_empty() and _setup_anim(visual_effect):
		return
	_sprite = Polygon2D.new()
	_sprite.polygon = PackedVector2Array([
		Vector2(0, -5), Vector2(8, 0), Vector2(0, 5), Vector2(-8, 0),
	])
	_sprite.z_index = 30
	add_child(_sprite)
	_tint()


func _setup_anim(effect_name: String) -> bool:
	## 從 Fx 已註冊的 sprite_frames 借一份播放（manifest 只解析一次，視覺統一）。
	var fx := get_node_or_null("/root/Fx")
	if fx == null:
		return false
	var frames: SpriteFrames = fx.call("get_effect_frames", effect_name) as SpriteFrames
	if frames == null:
		return false
	_anim = AnimatedSprite2D.new()
	_anim.sprite_frames = frames
	_anim.animation = "effect"
	_anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_anim.z_index = 30
	_anim.scale = Vector2.ONE * visual_scale
	add_child(_anim)
	_anim.play("effect")
	return true


func launch(
	from: Vector2,
	dir: Vector2,
	launch_speed: float,
	dmg: float,
	on_enemies := true,
	homing_target: Node2D = null,
	element_name := "",
	pierce_count := 0,
	does_knockback := false,
	visual_effect_name := "",
	skill_visual_name := "",
	visual_scale_value := 1.0,
	hit_visual_name := ""
) -> void:
	world_pos = from
	global_position = Iso.view_pos(world_pos)
	speed = launch_speed
	velocity = dir.normalized() * speed
	damage = dmg
	hits_enemies = on_enemies
	target = homing_target
	element = element_name
	pierce = pierce_count
	knockback = does_knockback
	visual_effect = visual_effect_name
	skill_visual = skill_visual_name
	visual_scale = maxf(0.1, visual_scale_value)
	hit_visual = hit_visual_name
	_ensure_visual()
	_tint()
	_face_velocity()


func _tint() -> void:
	if _sprite == null:
		return
	var color: Color = Elements.color(element)
	if not hits_enemies:
		color = Color("#ff6b6b")
	_sprite.color = color


func _face_velocity() -> void:
	## 素材畫成水平向右、尾跡在左；按「螢幕空間」速度方向旋轉。
	## world 方向 (vx,vy) 經等角投影後角度會變，必须用 Iso.to_screen 的向量差。
	if _anim == null or velocity.length_squared() < 0.0001:
		return
	var screen_dir := Iso.to_screen(velocity)   # 線性變換：to_screen(v)-to_screen(0)=to_screen(v)
	_anim.rotation = screen_dir.angle()


func _physics_process(delta: float) -> void:
	if target != null and is_instance_valid(target):
		var to: Vector2 = target.world_pos - world_pos
		if to.length() > 0.05:
			velocity = velocity.lerp(to.normalized() * speed, clampf(HOMING * delta, 0.0, 1.0))
	world_pos += velocity * delta
	global_position = Iso.view_pos(world_pos)
	_face_velocity()
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if not hits_enemies:
		return
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if _hit.has(enemy):
			continue
		if world_pos.distance_to(enemy.world_pos) < 1.0:
			enemy.take_damage(damage, element)
			if element != "" and enemy.has_method("apply_element"):
				enemy.apply_element(element)
			if knockback and enemy.has_method("knockback"):
				enemy.knockback(0.8, world_pos)
			if element == "暗":
				_heal_crystal(damage * 0.05)
			Sfx.play("hit", -7.0)
			_play_hit_fx()
			if pierce > 0:
				pierce -= 1
				_hit.append(enemy)
				continue
			queue_free()
			return


func _play_hit_fx() -> void:
	## P1：優先播元素命中貼圖；holy 用地面錨點 (0.5,0.86)，其餘中心。未註冊回落 Fx.impact。
	var key: String = ELEMENT_KEY.get(element, "")
	var played = null
	if not key.is_empty():
		var anchor := Vector2(0.5, 0.86) if key == "holy" else Vector2(0.5, 0.5)
		played = Fx.play_sprite_effect(key + "_impact", world_pos, 1.0, Color.WHITE, 0.0, anchor)
	if played == null:
		Fx.impact(world_pos, Elements.color(element))
	## 技能特效疊一層小尺寸命中表現；分級命中優先，其次元素對照，只視覺不改數值。
	var skill_id: String = hit_visual if not hit_visual.is_empty() else String(SKILL_HIT.get(element, ""))
	if not skill_id.is_empty():
		SkillFx.play(skill_id, world_pos, 0.7 * visual_scale)


func _heal_crystal(amount: float) -> void:
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal != null and crystal.hp > 0.0:
		crystal.hp = minf(crystal.max_hp, crystal.hp + amount)
