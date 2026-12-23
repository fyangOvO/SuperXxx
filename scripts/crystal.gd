class_name Crystal
extends Node2D
## 中心水晶塔：會被打破，碎掉後英雄站進圈內讀條修復，超時則本局結束。
## 路線 B：world_pos (0,0)；P0 素材接入：idle/pulse/broken 動畫 + 基座 + 符文圈貼圖。

signal broken
signal repaired
signal collapse_failed

const REPAIR_RADIUS := 3.6
const SHATTER_RADIUS := 8.0
const SHATTER_BASE := 150.0
const SHATTER_KNOCKBACK := 1.6

const TEX_IDLE := "res://assets/crystal/crystal_idle.png"
const TEX_PULSE := "res://assets/crystal/crystal_pulse.png"
const TEX_BASE := "res://assets/crystal/crystal_base.png"
const TEX_RING := "res://assets/crystal/crystal_ring.png"
const TEX_BROKEN := "res://assets/crystal/crystal_broken.png"
const TEX_REPAIR := "res://assets/crystal/crystal_repair.png"

var max_hp := 1200.0
var hp := 1200.0
var max_shield := 0.0
var shield := 0.0
var is_broken := false
var collapse_left := 0.0
var repair_progress := 0.0
var world_pos := Vector2.ZERO

var _crystal: AnimatedSprite2D
var _base: Sprite2D
var _ring: Sprite2D
var _repair: AnimatedSprite2D
var _t := 0.0
var _aura_cd := 0.0
const AURA_INTERVAL := 1.2


func _ready() -> void:
	add_to_group("crystal")
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	max_shield = maxf(0.0, Balance.value("crystal_shield"))
	shield = max_shield
	global_position = Iso.view_pos(world_pos)
	_build_visual()


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.view_pos(p)


static func _sheet(path: String, fw: int, fh: int, count: int) -> SpriteFrames:
	## 從橫向等格圖集建立 SpriteFrames（單一動畫 "effect"）。
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("effect")
	var tex := load(path) as Texture2D
	for i in count:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(float(i * fw), 0.0, float(fw), float(fh))
		frames.add_frame("effect", at)
	return frames


func _anim_sprite(path: String, fw: int, fh: int, count: int, fps: float,
		loop: bool, anchor: Vector2, z: int) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = _sheet(path, fw, fh, count)
	sprite.animation = "effect"
	sprite.sprite_frames.set_animation_speed("effect", fps)
	sprite.sprite_frames.set_animation_loop("effect", loop)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	## 讓貼圖的 anchor 點落在節點原點（world 投影點）。
	sprite.offset = Vector2(fw, fh) * 0.5 - anchor
	sprite.z_index = z
	add_child(sprite)
	return sprite


func _build_visual() -> void:
	## 地面貼花：符文圈（最底層），修復輝光疊其上。
	_ring = Sprite2D.new()
	_ring.texture = load(TEX_RING) as Texture2D
	_ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ring.offset = Vector2(256, 128) * 0.5 - Vector2(128, 64)
	_ring.z_index = 5
	_ring.visible = false
	add_child(_ring)

	_repair = _anim_sprite(TEX_REPAIR, 256, 128, 4, 8.0, true, Vector2(128, 64), 6)
	_repair.visible = false

	## 基隻（菱形石台），anchor (64,32)。
	_base = Sprite2D.new()
	_base.texture = load(TEX_BASE) as Texture2D
	_base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_base.offset = Vector2(128, 64) * 0.5 - Vector2(64, 32)
	_base.z_index = 9
	add_child(_base)

	## 水晶本體：脈動迴圈，anchor (64,176) 腳底落在 world 點。
	_crystal = _anim_sprite(TEX_PULSE, 128, 192, 4, 8.0, true, Vector2(64, 176), 10)
	_crystal.play("effect")


func _process(delta: float) -> void:
	if is_broken:
		collapse_left = maxf(0.0, collapse_left - delta)
		if collapse_left <= 0.0:
			set_process(false)
			collapse_failed.emit()
		return
	_t += delta
	_aura_cd -= delta
	## 主題水晶光環：週期性播放；素材未註冊時完全跳過。
	if _aura_cd <= 0.0:
		_aura_cd = AURA_INTERVAL
		var aura_id := ThemeCombat.current_fx("crystal_aura")
		if not aura_id.is_empty() and Fx.has_effect(aura_id):
			SkillFx.play(aura_id, world_pos, 0.9)


## 水晶主動技（技能樹 grant 或事件觸發）：只播視覺，機制由呼叫端自行結算。
func play_active(grant := "") -> void:
	var fx_id := ThemeCombat.grant_fx_id(grant) if not grant.is_empty() else ThemeCombat.current_fx("crystal_active")
	if fx_id.is_empty() or not Fx.has_effect(fx_id):
		return
	SkillFx.play(fx_id, world_pos, 1.3)
	Fx.impact(world_pos, Color.WHITE, 1.2)


func play_attack() -> void:
	## 水晶自動攻擊視覺（若上層未來接入自動攻擊可呼叫）。
	var fx_id := ThemeCombat.current_fx("crystal_attack")
	if fx_id.is_empty() or not Fx.has_effect(fx_id):
		return
	SkillFx.play(fx_id, world_pos, 0.8)


func take_damage(amount: float) -> void:
	if is_broken or hp <= 0.0:
		return
	## 晶核減傷（crystal_damage_taken_pct 負值＝減傷）＋堅壁·精通（水晶也獲得減傷）
	var dmg: float = amount * maxf(0.1, 1.0 + Balance.total_pct("crystal_damage_taken"))
	dmg *= Aura.crystal_taken_mult(world_pos)
	## 英雄質變「守晶護佑」：英雄靠近水晶時，水晶同樣減傷 20%
	if Meta.has_feature("hero_mast_guard"):
		var hero := get_tree().get_first_node_in_group("hero") as Node2D
		if hero != null and bool(hero.get("alive")):
			var hero_pos: Vector2 = hero.get("world_pos")
			if hero_pos.distance_to(world_pos) <= 4.5:
				dmg *= 0.8
	## 開局護盾（crystal_shield_flat）先吸收傷害
	if shield > 0.0:
		var absorbed := minf(shield, dmg)
		shield -= absorbed
		dmg -= absorbed
		if dmg <= 0.0:
			Sfx.play("crystal_hit", -14.0)
			return
	hp = maxf(0.0, hp - dmg)
	if hp <= 0.0:
		_break_down()
	else:
		Sfx.play("crystal_hit", -12.0)


func reset() -> void:
	max_hp = Balance.value("crystal_hp")
	hp = max_hp
	max_shield = maxf(0.0, Balance.value("crystal_shield"))
	shield = max_shield
	is_broken = false
	collapse_left = 0.0
	repair_progress = 0.0
	_ring.visible = false
	_repair.visible = false
	_crystal.sprite_frames = _sheet(TEX_PULSE, 128, 192, 4)
	_crystal.sprite_frames.set_animation_loop("effect", true)
	_crystal.sprite_frames.set_animation_speed("effect", 8.0)
	_crystal.play("effect")
	_crystal.scale = Vector2.ONE
	_crystal.modulate = Color.WHITE
	set_process(true)


func repair_tick(delta: float) -> void:
	if not is_broken:
		return
	repair_progress = minf(1.0, repair_progress + Balance.value("crystal_repair_per_sec") * delta)
	if repair_progress >= 1.0:
		is_broken = false
		hp = max_hp * 0.35
		_ring.visible = false
		_repair.visible = false
		_crystal.sprite_frames = _sheet(TEX_IDLE, 128, 192, 1)
		_crystal.sprite_frames.set_animation_loop("effect", true)
		_crystal.play("effect")
		_crystal.scale = Vector2.ONE
		_crystal.modulate = Color.WHITE
		Sfx.play("repair_done", -4.0)
		repaired.emit()


func _break_down() -> void:
	is_broken = true
	shield = 0.0
	collapse_left = Balance.value("crystal_collapse_time")
	repair_progress = 0.0
	_shatter_nova()
	_ring.visible = true
	_repair.visible = true
	_crystal.sprite_frames = _sheet(TEX_BROKEN, 128, 192, 8)
	_crystal.sprite_frames.set_animation_loop("effect", false)
	_crystal.sprite_frames.set_animation_speed("effect", 12.0)
	_crystal.play("effect")
	_crystal.modulate = Color.WHITE
	Sfx.play("crystal_break", -2.0)
	Fx.play_sprite_effect("shatter", world_pos, 1.5, Color.WHITE)
	broken.emit()


## 碎晶爆（core_shatter grants）：碎裂時對 8m 內敵人造成傷害與擊退；
## 增量「碎晶餘韻」以 shatter_damage_pct 提高爆傷。
func _shatter_nova() -> void:
	if not Meta.has_feature("shatter_nova"):
		return
	var dmg: float = SHATTER_BASE * (1.0 + maxf(0.0, Meta.bonus_pct("shatter_damage")))
	var hit := 0
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.hp <= 0.0:
			continue
		if enemy.world_pos.distance_to(world_pos) > SHATTER_RADIUS:
			continue
		enemy.take_damage(dmg, Elements.NONE)
		if enemy.has_method("knockback"):
			enemy.knockback(SHATTER_KNOCKBACK, world_pos)
		hit += 1
	if hit > 0:
		Fx.impact(world_pos, Color("#8FD8F2"), 2.2)
