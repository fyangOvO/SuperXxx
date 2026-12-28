class_name Enemy
extends Node2D
## 森林戰役：8 種敵人 + 首領巨角鹿王。行為分四類：衝水晶、週期衝撞、定點遠程、定點抓人。
## 路線 B：world_pos 邏輯座標，global_position = iso(world_pos)，全部距離判定用 world_pos。

signal died(enemy: Enemy)
signal summon_requested(kind: int, position: Vector2, hp_mult: float)

const WOLF := 0
const BOAR := 1
const BISON := 2
const SWARM := 3
const SPIDER := 4
const CENTIPEDE := 5
const FLOWER := 6
const VINE := 7
const BOSS := 8
## 街道 1.1 小怪（B2/B3）；常數值必須等於 KIND_NAMES 陣列索引（probe_enemy_sheets 以索引查 SHEET_INFO）
const BARRICADE_BRUISER := 9
const ROOFTOP_THROWER := 10
## 街道其餘 6 種正典名冊預留 kind（design/mobs/modern_street/street_roster.md）；
## 尚無貼圖，刻意不進 KIND_NAMES／SHEET_INFO，等四動作表入庫後再啟用
const STREET_PUNK := 11
const STREET_RACER := 12
const STREET_BOMBER := 13
const STREET_SNIPER := 14
const STREET_LIEUTENANT := 15
const STREET_RIOT_MOB := 16

const WEB_SLOW := 0.55
const WEB_SLOW_TIME := 3.0
const REACTION_BASE := 45.0
const REACTION_LOCK := 1.5
const CHARGE_SPEED := 2.6
## 全怪種移速統一縮放（保留狼/蜂群/野豬等相對快慢；衝鋒速度亦隨之下降）
const SPEED_SCALE := 0.68
const WOLF_IDLE_FPS := 5.0
const WOLF_WALK_FPS := 8.0
const WOLF_ATTACK_FPS := 12.0
const WOLF_HURT_FPS := 12.0
const WOLF_DEATH_FPS := 10.0
const WOLF_ATTACK_TIME := 8.0 / WOLF_ATTACK_FPS  ## 回退值；實際依 _wolf_attack_tex 幀數計算
const WOLF_HURT_TIME := 8.0 / WOLF_HURT_FPS      ## 回退值；實際依 _wolf_hurt_tex 幀數計算
const WOLF_DEATH_BUFFER := 0.15
const WOLF_SCALE := 0.20          ## 768 幀（新 144×112 5× 像素稿）→ 約 91px 可讀身高
const WOLF_OFFSET_Y := -55.0      ## 腳底對齊（幀高 768，基線 y=660 → 中心偏移 -276×0.20 ≈ -55）
const WOLF_ANIM_IDLE := 0
const WOLF_ANIM_WALK := 1
const WOLF_ANIM_ATTACK := 2
const WOLF_ANIM_HURT := 3
const WOLF_ANIM_DEATH := 4
const WOLF_ATTACK_PATH := "res://assets/sprites/wolf_attack.png"
const WOLF_HURT_PATH := "res://assets/sprites/wolf_hurt.png"
const WOLF_DEATH_PATH := "res://assets/sprites/wolf_death.png"
const WOLF_ATTACK_FX := "mob_claw"  ## 近戰爪擊特效（pixelfx 庫 mob_claw，6 幀／0.375s）
const WOLF_ATTACK_FX_SCALE := 0.55  ## 96px 原幀縮至 53px，約狼可讀高度 43%，不壓過頭部
## 森林敵人正式精靈表（40 張）：Manifest 對齊 spec-card-forest-enemies.md §七。
const KIND_NAMES := ["wolf", "boar", "bison", "swarm", "spider", "centipede", "flower", "vine", "boss",
                     "barricade_bruiser", "rooftop_thrower"]
const SHEET_INFO := {
	BOAR: {"name": "boar", "fw": 768, "base": 660, "world": 200,
	       "states": ["idle", "move", "attack", "hurt", "death"]},
	BISON: {"name": "bison", "fw": 768, "base": 660, "world": 200,
	        "states": ["idle", "move", "attack", "hurt", "death"]},
	SWARM: {"name": "swarm", "fw": 512, "base": 440, "world": 120,
	        "states": ["idle", "move", "attack", "hurt", "death"]},
	SPIDER: {"name": "spider", "fw": 512, "base": 440, "world": 120,
	         "states": ["idle", "move", "attack", "hurt", "death"]},
	CENTIPEDE: {"name": "centipede", "fw": 512, "base": 440, "world": 120,
	            "states": ["idle", "move", "attack", "hurt", "death"]},
	FLOWER: {"name": "flower", "fw": 512, "base": 440, "world": 120,
	         "states": ["idle", "attack", "hurt", "death"]},
	VINE: {"name": "vine", "fw": 512, "base": 440, "world": 120,
	       "states": ["idle", "attack", "hurt", "death"]},
	BOSS: {"name": "boss", "fw": 1536, "base": 1320, "world": 550,
	       "states": ["idle", "move", "attack", "hurt", "death", "spawn", "phase2"]},
	BARRICADE_BRUISER: {"name": "barricade_bruiser", "fw": 512, "base": 440, "world": 120,
	                    "states": ["idle", "attack", "hurt", "death"]},
	ROOFTOP_THROWER: {"name": "rooftop_thrower", "fw": 512, "base": 440, "world": 120,
	                  "states": ["idle", "attack", "hurt", "death"]},
}
const SHEET_FPS := {"idle": 5.0, "move": 8.0, "attack": 12.0, "hurt": 12.0,
                    "death": 10.0, "spawn": 8.0, "phase2": 8.0}

## 首領輪播的視覺技能：只播特效，不改既有傷害/冷卻/判定。
const BOSS_SKILLS := [
	"boss_ground_pound", "boss_meteor_call", "boss_lightning_call",
	"boss_holy_smite", "boss_shadow_nova", "boss_sunburst",
]

var kind := WOLF
var counted := true
var resistances := {}
var hp := 60.0
var max_hp := 60.0
var speed := 3.0
var damage := 10.0
var attack_range := 1.9
var attack_interval := 1.0
var xp_reward := 10.0
var world_pos := Vector2.ZERO

var _cd := 0.0
var _special_cd := 0.0
var _dash_left := 0.0
var _dash_dir := Vector2.ZERO
var _trampled := false
var _summoned := false
var _hp_mult := 1.0
var _sprite: Sprite2D
var _collide_radius := 0.35
var _stun_left := 0.0
var _slow_left := 0.0
var _slow_mult := 1.0
var _burn_left := 0.0
var _burn_dps := 0.0
var _poison_left := 0.0
var _poison_dps := 0.0
var _status_left := {}      ## 元素 → 剩餘秒數（僅用於元素反應判定）
var _reaction_cd := 0.0
var _taunt_left := 0.0
var _taunt_target: Node2D = null
var _fx_cd := 0.0
var _boss_skill_index := 0
var _wolf := false
var _wolf_anim := WOLF_ANIM_IDLE
var _wolf_frames := 8
var _anim_time := 0.0
var _wolf_attack_tex: Texture2D
var _wolf_hurt_tex: Texture2D
var _wolf_death_tex: Texture2D
var _use_sheet := false
var _sheet_name := ""
var _sheet_states := {}
var _sheet_state := ""
var _sheet_fps := 5.0
var _sheet_frames := 8
var _sheet_oneshot_left := 0.0
var _sheet_time := 0.0
var _phase2 := false
var _attack_left := 0.0
var _hurt_left := 0.0
var _dying := false
var _velocity := Vector2.ZERO


func _ready() -> void:
	add_to_group("enemies")
	global_position = Iso.view_pos(world_pos)
	_sprite = Sprite2D.new()
	_sprite.centered = true
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.view_pos(p)


func setup(enemy_kind: int, hp_mult: float) -> void:
	kind = enemy_kind
	_hp_mult = hp_mult
	match kind:
		WOLF:
			_stats(50.0, 4.4, 9.0, 2.0, 0.9, 10.0)
			_look_wolf(0.32)
			resistances = {"雷": "weak", "毒": "resist"}
		BOAR:
			_stats(120.0, 2.9, 14.0, 2.0, 1.1, 16.0)
			_look(Art.GRUNT, Color(1.0, 0.72, 0.55), 0.5)
			resistances = {"火": "weak", "風": "resist"}
		BISON:
			_stats(380.0, 1.9, 26.0, 2.2, 1.3, 40.0)
			_look(Art.SAPPER, Color(0.70, 0.72, 0.82), 0.75)
			resistances = {"毒": "weak", "冰": "resist"}
		SWARM:
			_stats(16.0, 5.6, 4.0, 1.6, 0.7, 4.0)
			_look(Art.GRUNT, Color(1.0, 0.92, 0.45), 0.3)
			resistances = {"火": "weak", "毒": "immune"}
		SPIDER:
			_stats(85.0, 3.0, 8.0, 7.5, 2.8, 14.0)
			_look(Art.GRUNT, Color(0.86, 0.62, 1.0), 0.48)
			resistances = {"光": "weak", "毒": "resist"}
		CENTIPEDE:
			_stats(140.0, 2.6, 11.0, 2.0, 1.0, 12.0)
			_look(Art.SAPPER, Color(0.65, 1.0, 0.66), 0.45)
			resistances = {"冰": "weak", "雷": "resist"}
		FLOWER:
			_stats(150.0, 0.0, 14.0, 11.0, 2.2, 12.0)
			_look(Art.SAPPER, Color(1.0, 0.58, 0.85), 0.6)
			resistances = {"火": "weak", "毒": "resist"}
		VINE:
			_stats(130.0, 0.0, 7.0, 4.5, 0.6, 10.0)
			_look(Art.SAPPER, Color(0.50, 0.90, 0.55), 0.52)
			resistances = {"火": "weak", "冰": "resist"}
		BOSS:
			_stats(1400.0, 2.1, 45.0, 2.6, 1.3, 150.0)
			_look(Art.ELITE, Color(1.0, 0.86, 0.55), 1.1)
			resistances = {"毒": "weak", "暗": "weak", "火": "resist", "冰": "resist"}
		BARRICADE_BRUISER:
			_stats(180.0, 2.4, 18.0, 2.0, 1.2, 18.0)
			_look(Art.SAPPER, Color(0.72, 0.80, 0.86), 0.6)
			resistances = {"雷": "weak", "冰": "resist"}
		ROOFTOP_THROWER:
			_stats(90.0, 3.0, 12.0, 8.0, 1.8, 14.0)
			_look(Art.GRUNT, Color(0.88, 0.68, 0.42), 0.48)
			resistances = {"火": "weak", "毒": "resist"}
		## 街道其餘 6 種尚無貼圖：先用 crystal-tree 建議數值與佔位外觀，避免campaign 生成 0 血敵人
		STREET_PUNK:
			_stats(45.0, 4.2, 8.0, 1.6, 0.9, 6.0)
			_look(Art.GRUNT, Color(0.72, 0.80, 0.86), 0.42)
			resistances = {"光": "weak", "毒": "resist"}
		STREET_RACER:
			_stats(110.0, 4.8, 16.0, 2.0, 1.4, 14.0)
			_look(Art.SAPPER, Color(0.82, 0.64, 0.42), 0.55)
			resistances = {"雷": "weak", "暗": "resist"}
		STREET_BOMBER:
			_stats(60.0, 4.0, 28.0, 1.4, 2.0, 12.0)
			_look(Art.GRUNT, Color(0.94, 0.58, 0.34), 0.46)
			resistances = {"冰": "weak", "火": "resist"}
		STREET_SNIPER:
			_stats(70.0, 2.0, 22.0, 11.0, 2.6, 16.0)
			_look(Art.SAPPER, Color(0.56, 0.78, 0.82), 0.46)
			resistances = {"暗": "weak", "光": "resist"}
		STREET_LIEUTENANT:
			_stats(320.0, 2.4, 20.0, 2.2, 1.3, 45.0)
			_look(Art.ELITE, Color(0.88, 0.70, 0.36), 0.85)
			resistances = {"毒": "weak", "雷": "resist"}
		STREET_RIOT_MOB:
			_stats(14.0, 5.2, 4.0, 1.4, 0.8, 3.0)
			_look(Art.GRUNT, Color(0.86, 0.52, 0.44), 0.34)
			resistances = {"風": "weak", "毒": "immune"}
	max_hp *= hp_mult
	hp = max_hp
	_setup_sheet(kind)


func _stats(hp_value: float, move_speed: float, hit_damage: float, reach: float, interval: float, xp: float) -> void:
	max_hp = hp_value
	speed = move_speed * SPEED_SCALE
	damage = hit_damage
	attack_range = reach
	attack_interval = interval
	xp_reward = xp


func _look(texture: Texture2D, tint: Color, scale: float) -> void:
	_sprite.texture = texture
	_sprite.modulate = tint
	_sprite.scale = Vector2(scale, scale)
	_sprite.offset = Vector2(0, -8)


func _look_wolf(radius: float) -> void:
	_wolf = true
	_anim_time = 0.0
	_wolf_attack_tex = _optional_texture(WOLF_ATTACK_PATH)
	_wolf_hurt_tex = _optional_texture(WOLF_HURT_PATH)
	_wolf_death_tex = _optional_texture(WOLF_DEATH_PATH)
	_play_wolf_anim(WOLF_ANIM_IDLE)
	_sprite.modulate = Color.WHITE
	_sprite.scale = Vector2(WOLF_SCALE, WOLF_SCALE)
	_sprite.offset = Vector2(0, WOLF_OFFSET_Y)
	_collide_radius = radius


func _optional_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _setup_sheet(enemy_kind: int) -> void:
	## 正式 8 幀表存在才覆蓋佔位；缺表時維持原本 _look() 佔位，不影響可玩性。
	if not SHEET_INFO.has(enemy_kind):
		return
	var info: Dictionary = SHEET_INFO[enemy_kind]
	var sheet_name := String(info["name"])
	if not ResourceLoader.exists("res://assets/sprites/%s_idle.png" % sheet_name):
		return
	_use_sheet = true
	_sheet_name = sheet_name
	_sheet_states.clear()
	_phase2 = false
	for state in info["states"]:
		_sheet_states[state] = _optional_texture("res://assets/sprites/%s_%s.png" % [sheet_name, state])
	var fw := int(info["fw"])
	var scale := float(info["world"]) / float(fw)
	_sprite.modulate = Color.WHITE
	_sprite.scale = Vector2(scale, scale)
	## 腳底基線對齊 Iso.view_pos(world_pos)：幀中心到基線距離 × scale。
	_sprite.offset = Vector2(0.0, -(float(info["base"]) - fw * 0.5) * scale)
	_sprite.flip_h = false
	_sheet_oneshot_left = 0.0
	if _sheet_states.get("spawn", null) != null:
		_play_sheet_state("spawn", false, SHEET_FPS["spawn"])
	else:
		_play_sheet_state("idle", true, SHEET_FPS["idle"])


func _play_sheet_state(state: String, loop: bool, fps: float) -> void:
	var tex: Texture2D = _sheet_states.get(state, null) as Texture2D
	if tex == null:
		tex = _sheet_states.get("idle", null) as Texture2D
		state = "idle"
		loop = true
		fps = SHEET_FPS["idle"]
	if tex == null:
		return
	if _sheet_state == state and _sprite.texture == tex:
		return
	_sheet_state = state
	_sheet_fps = fps
	_sheet_time = 0.0
	_sprite.texture = tex
	_sheet_frames = maxi(1, int(tex.get_width() / maxi(1, tex.get_height())))
	_sprite.hframes = _sheet_frames
	_sprite.vframes = 1
	_sprite.frame = 0
	_sheet_oneshot_left = 0.0 if loop else float(_sheet_frames) / maxf(fps, 0.01)


func _animate_sheet(delta: float) -> void:
	if not _use_sheet:
		return
	if _dying:
		_play_sheet_state("death", false, SHEET_FPS["death"])
		_sheet_time += delta
		_sprite.frame = mini(int(_sheet_time * _sheet_fps), _sheet_frames - 1)
		return
	if _hurt_left > 0.0 and _sheet_states.get("hurt", null) != null:
		_hurt_left = maxf(0.0, _hurt_left - delta)
		_play_sheet_state("hurt", false, SHEET_FPS["hurt"])
		_sheet_time = minf(_sheet_time + delta, float(_sheet_frames) / _sheet_fps)
		_sprite.frame = mini(int(_sheet_time * _sheet_fps), _sheet_frames - 1)
		if _hurt_left <= 0.0:
			_sheet_oneshot_left = 0.0
		return
	if _attack_left > 0.0 and _sheet_states.get("attack", null) != null:
		_attack_left = maxf(0.0, _attack_left - delta)
		_play_sheet_state("attack", false, SHEET_FPS["attack"])
		_sheet_time = minf(_sheet_time + delta, float(_sheet_frames) / _sheet_fps)
		_sprite.frame = mini(int(_sheet_time * _sheet_fps), _sheet_frames - 1)
		if _attack_left <= 0.0:
			_sheet_oneshot_left = 0.0
		return
	if _sheet_oneshot_left > 0.0:
		_sheet_oneshot_left = maxf(0.0, _sheet_oneshot_left - delta)
		_sheet_time = minf(_sheet_time + delta, float(_sheet_frames) / _sheet_fps)
		_sprite.frame = mini(int(_sheet_time * _sheet_fps), _sheet_frames - 1)
		return
	if _phase2 and _sheet_states.get("phase2", null) != null:
		_play_sheet_state("phase2", false, SHEET_FPS["phase2"])
		_sheet_time = minf(_sheet_time + delta, float(_sheet_frames) / _sheet_fps)
		_sprite.frame = mini(int(_sheet_time * _sheet_fps), _sheet_frames - 1)
		return
	var walking := _velocity.length() > 0.1
	if walking and _sheet_states.get("move", null) != null:
		_play_sheet_state("move", true, SHEET_FPS["move"])
	else:
		_play_sheet_state("idle", true, SHEET_FPS["idle"])
	_sheet_time += delta
	_sprite.frame = int(_sheet_time * _sheet_fps) % _sheet_frames


func _trigger_sheet_attack() -> void:
	if not _dying and _use_sheet and _sheet_states.get("attack", null) != null:
		_attack_left = maxf(_attack_left, float(_sheet_frames) / SHEET_FPS["attack"])


func _begin_sheet_death() -> void:
	_dying = true
	_attack_left = 0.0
	_hurt_left = 0.0
	_sheet_oneshot_left = 0.0
	_velocity = Vector2.ZERO
	remove_from_group("enemies")
	_play_sheet_state("death", false, SHEET_FPS["death"])
	_sprite.modulate = Color.WHITE
	Sfx.play("enemy_die", -7.0)
	died.emit(self)
	var hold := float(_sheet_frames) / SHEET_FPS["death"] + WOLF_DEATH_BUFFER
	get_tree().create_timer(hold).timeout.connect(queue_free)


func _play_wolf_anim(anim: int) -> void:
	if anim == _wolf_anim and _sprite.texture != null:
		return
	var tex: Texture2D = Art.WOLF_IDLE
	match anim:
		WOLF_ANIM_WALK:
			tex = Art.WOLF_WALK
		WOLF_ANIM_ATTACK:
			tex = _wolf_attack_tex
		WOLF_ANIM_HURT:
			tex = _wolf_hurt_tex
		WOLF_ANIM_DEATH:
			tex = _wolf_death_tex
	if tex == null:
		tex = Art.WOLF_IDLE
		anim = WOLF_ANIM_IDLE
	_wolf_anim = anim
	_sprite.texture = tex
	_wolf_frames = maxi(1, int(tex.get_width() / maxi(1, tex.get_height())))
	_sprite.hframes = _wolf_frames
	_sprite.vframes = 1
	_sprite.frame = 0
	_anim_time = 0.0


func _wolf_fx_pos(target_world: Vector2) -> Vector2:
	## 爪痕錨點：狼腳底螢幕正上約 48px（Iso world -1.5,-1.5）
	## 再沿撲擊方向前推 0.4 world（約 18px），落在嘴／前爪前的胸口高度，不飄到頭上。
	var to := target_world - world_pos
	var forward := to.normalized() if to.length_squared() > 0.0001 else Vector2(0.707, -0.707)
	return world_pos + forward * 0.4 + Vector2(-1.5, -1.5)


func _wolf_tex_frames(tex: Texture2D) -> float:
	## 狼專用表為 8/5/4/4 幀橫排，依貼圖實際比例求幀數，避免尾幀僵直。
	if tex == null or tex.get_height() <= 0:
		return 8.0
	return float(tex.get_width()) / float(tex.get_height())


func _wolf_trigger_attack() -> void:
	if _wolf and not _dying and _wolf_attack_tex != null:
		_attack_left = _wolf_tex_frames(_wolf_attack_tex) / WOLF_ATTACK_FPS


func _begin_wolf_death() -> void:
	_dying = true
	_attack_left = 0.0
	_hurt_left = 0.0
	_velocity = Vector2.ZERO
	remove_from_group("enemies")
	_play_wolf_anim(WOLF_ANIM_DEATH)
	_sprite.modulate = Color.WHITE
	Sfx.play("enemy_die", -7.0)
	died.emit(self)
	var hold := float(_wolf_frames) / WOLF_DEATH_FPS + WOLF_DEATH_BUFFER
	get_tree().create_timer(hold).timeout.connect(queue_free)


func _animate_wolf(delta: float) -> void:
	if not _wolf:
		return
	if _dying or _wolf_anim == WOLF_ANIM_DEATH:
		_play_wolf_anim(WOLF_ANIM_DEATH)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_DEATH_FPS), _wolf_frames - 1)
		return
	if _hurt_left > 0.0 and _wolf_hurt_tex != null:
		_hurt_left = maxf(0.0, _hurt_left - delta)
		_play_wolf_anim(WOLF_ANIM_HURT)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_HURT_FPS), _wolf_frames - 1)
		return
	if _attack_left > 0.0 and _wolf_attack_tex != null:
		_attack_left = maxf(0.0, _attack_left - delta)
		_play_wolf_anim(WOLF_ANIM_ATTACK)
		_anim_time += delta
		_sprite.frame = mini(int(_anim_time * WOLF_ATTACK_FPS), _wolf_frames - 1)
		return
	var walking := _velocity.length() > 0.1
	if walking:
		_play_wolf_anim(WOLF_ANIM_WALK)
		_anim_time += delta
		_sprite.frame = int(_anim_time * WOLF_WALK_FPS) % _wolf_frames
	else:
		_play_wolf_anim(WOLF_ANIM_IDLE)
		_anim_time += delta
		_sprite.frame = int(_anim_time * WOLF_IDLE_FPS) % _wolf_frames


func _physics_process(delta: float) -> void:
	if hp <= 0.0:
		if _dying:
			_animate_wolf(delta)
			_animate_sheet(delta)
		return
	_tick_status(delta)
	if hp <= 0.0:
		return
	_cd = maxf(0.0, _cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	if _stun_left > 0.0:
		_velocity = Vector2.ZERO
		_animate_wolf(delta)
		return
	match kind:
		FLOWER, VINE, ROOFTOP_THROWER, STREET_SNIPER:
			_tick_siege(delta)
		BOAR, BOSS, STREET_RACER:
			_tick_charger(delta)
		SPIDER:
			_tick_spider(delta)
		_:
			_tick_walker(delta)
	_tick_hero_contact()
	_animate_wolf(delta)
	_animate_sheet(delta)


func _is_crystal_target(target: Node2D) -> bool:
	return target != null and target.is_in_group("crystal")


func _steer_move(target_world: Vector2, move_speed: float, delta: float, use_flow: bool) -> Vector2:
	## 霜息光環（aura_frost）：範圍內敵人移速降低
	move_speed *= Aura.frost_mult(world_pos)
	## 森林地形轉向：往水晶的長程移動走 BFS 流場繞開水域、崖壁與建築；
	## 短程追擊直線前進，撞到障礙時沿軸滑動；沒有地形時退回原本直線移動。
	var to := target_world - world_pos
	if to.length_squared() < 0.0001:
		return Vector2.ZERO
	var dir := to.normalized()
	var flow := ForestTerrain.flow_dir(world_pos)
	if use_flow and flow != Vector2.ZERO and to.length() > 2.4:
		dir = flow
	elif ForestTerrain.has_map():
		if not ForestTerrain.map.is_circle_free(world_pos + dir * 0.7, 0.3) and flow != Vector2.ZERO:
			dir = flow
	var step := dir * move_speed * delta
	if ForestTerrain.has_map():
		var next := ForestTerrain.move(world_pos, step, 0.32)
		if next.distance_to(world_pos) < 0.0005 and flow != Vector2.ZERO:
			next = ForestTerrain.move(world_pos, flow * move_speed * delta, 0.32)
		world_pos = next
	else:
		world_pos += step
	global_position = Iso.view_pos(world_pos)
	_face(dir)
	return dir


func _tick_walker(delta: float) -> void:
	var target := _pick_target()
	if target == null:
		return
	var to: Vector2 = target.world_pos - world_pos
	if to.length() > attack_range:
		var move_speed := speed * _slow_mult * _rage_mult()
		var dir := _steer_move(target.world_pos, move_speed, delta, _is_crystal_target(target))
		_velocity = dir * move_speed
		if world_pos.distance_to(target.world_pos) <= attack_range:
			_velocity = Vector2.ZERO
			_hit_target(target)
	else:
		_velocity = Vector2.ZERO
		_hit_target(target)


func _tick_charger(delta: float) -> void:
	var target := _pick_target()
	if target == null:
		return
	var to: Vector2 = target.world_pos - world_pos
	var dist := to.length()
	if _dash_left > 0.0:
		_dash_left = maxf(0.0, _dash_left - delta)
		_velocity = _dash_dir * speed * CHARGE_SPEED * Aura.frost_mult(world_pos)
		var before := world_pos
		world_pos = ForestTerrain.move(world_pos, _velocity * delta, 0.34)
		if world_pos.distance_to(before) < 0.001:
			_dash_left = 0.0
		global_position = Iso.view_pos(world_pos)
		_trample()
		return
	if dist > attack_range and dist < 9.0 and _special_cd <= 0.0:
		_dash_dir = to.normalized()
		if ForestTerrain.has_map():
			var probe := world_pos + _dash_dir * 1.6
			if not ForestTerrain.map.is_circle_free(probe, 0.34):
				var flow := ForestTerrain.flow_dir(world_pos)
				if flow != Vector2.ZERO:
					_dash_dir = flow
		_dash_left = 0.55
		_trampled = false
		_special_cd = 4.0 if kind == BOAR else 5.0
		if kind == BOSS:
			var skill_id: String = BOSS_SKILLS[_boss_skill_index % BOSS_SKILLS.size()]
			_boss_skill_index += 1
			SkillFx.play(skill_id, world_pos, 0.9)
			## 主題 Boss 大招疊一層，與既有技能視覺共存；未註冊時跳過。
			if ThemeCombat.current_registered("boss_nova"):
				SkillFx.play(ThemeCombat.current_fx("boss_nova"), world_pos, 1.0)
		return
	_tick_walker(delta)


func _tick_spider(delta: float) -> void:
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal == null:
		return
	var to: Vector2 = crystal.world_pos - world_pos
	if to.length() > 7.0:
		var spider_speed := speed * _slow_mult
		var sdir := _steer_move(crystal.world_pos, spider_speed, delta, true)
		_velocity = sdir * spider_speed
	else:
		_velocity = Vector2.ZERO
	var hero := _find_hero()
	if hero == null or not hero.alive or _special_cd > 0.0:
		return
	if world_pos.distance_to(hero.world_pos) > 10.0:
		return
	_special_cd = attack_interval
	_spit(hero, WEB_SLOW, WEB_SLOW_TIME, Color("#c9a6ff"), 16.0, damage * 0.5, "mob_web_upgrade")


func _tick_siege(delta: float) -> void:
	_velocity = Vector2.ZERO
	if kind == VINE:
		_tick_vine(delta)
		return
	if _special_cd > 0.0:
		return
	var target := _pick_ranged_target()
	if target == null:
		return
	_special_cd = attack_interval
	_spit(target, 1.0, 0.0, Color("#ffb3d9"), 13.0, damage, "mob_spore_burst" if kind == FLOWER else "mob_spit")


func _tick_vine(delta: float) -> void:
	var hero := _find_hero()
	if hero == null or not hero.alive:
		return
	var to: Vector2 = hero.world_pos - world_pos
	if to.length() > attack_range or to.length() < 0.8:
		return
	hero.world_pos = ForestTerrain.move(hero.world_pos, -to.normalized() * 1.5 * delta, 0.34)
	hero.global_position = Iso.view_pos(hero.world_pos)
	if _cd <= 0.0:
		_cd = attack_interval
		hero.take_damage(damage)
		_trigger_sheet_attack()
		_fx("mob_vine_whip", hero.world_pos, Color.WHITE, 1.0)


func _tick_hero_contact() -> void:
	var hero := _find_hero()
	if hero == null or not hero.alive or _cd > 0.0:
		return
	if world_pos.distance_to(hero.world_pos) > 1.5:
		return
	_cd = attack_interval
	hero.take_damage(damage * 0.6)
	if kind == WOLF:
		_fx(WOLF_ATTACK_FX, _wolf_fx_pos(hero.world_pos), Color.WHITE, WOLF_ATTACK_FX_SCALE)
	_wolf_trigger_attack()
	_trigger_sheet_attack()


func _fx(effect: String, world: Vector2, tint := Color.WHITE, scale := 1.0) -> bool:
	## 貼圖特效優先；未註冊時由上層 fallback 程序特效。
	return Fx.play_sprite_effect(effect, world, scale, tint) != null


func _trample() -> void:
	if _trampled:
		return
	var hero := _find_hero()
	if hero == null or not hero.alive:
		return
	if world_pos.distance_to(hero.world_pos) > 1.8:
		return
	_trampled = true
	hero.take_damage(damage * 1.3)
	_trigger_sheet_attack()
	hero.push(_dash_dir, 1.8)
	_shake(0.45)
	var charge_fx := "boss_ground_pound" if kind == BOSS else "mob_ground_slam"
	if not _fx(charge_fx, world_pos + _dash_dir, Color.WHITE, 1.0):
		if not _fx("mob_charge", world_pos + _dash_dir, Color.WHITE, 1.0):
			Fx.impact(hero.world_pos, Color("#ffb56b"), 0.9)


func _hit_target(target: Node2D) -> void:
	if _cd > 0.0:
		return
	_cd = attack_interval
	if target.has_method("take_damage"):
		target.take_damage(damage)
	if kind == SWARM or kind == SPIDER or kind == CENTIPEDE:
		_fx("mob_claw_upgrade", world_pos, Color.WHITE, 1.0)
	elif kind == WOLF:
		_fx(WOLF_ATTACK_FX, _wolf_fx_pos(target.world_pos), Color.WHITE, WOLF_ATTACK_FX_SCALE)
	elif kind == BARRICADE_BRUISER:
		_fx("mob_hammer_smash", world_pos, Color.WHITE, 0.6)
	_wolf_trigger_attack()
	_trigger_sheet_attack()


func _spit(target: Node2D, slow_mult: float, slow_time: float, tint: Color, shot_speed: float, dmg: float, effect := "mob_spit") -> void:
	var shot := EnemyShot.new()
	get_parent().add_child(shot)
	## 主題怪物/Boss 彈道：Boss 用 boss_bolt，其餘用 mob_bolt；未註冊時沿用程序菱形。
	var slot := "boss_bolt" if kind == BOSS else "mob_bolt"
	var visual := ThemeCombat.current_fx(slot) if ThemeCombat.current_registered(slot) else ""
	shot.launch(world_pos, target, shot_speed, dmg, slow_mult, slow_time, tint, visual)
	_trigger_sheet_attack()
	_fx(effect, world_pos, Color.WHITE, 0.9)
	Sfx.play("shoot", -16.0, 0.62)


func _rage_mult() -> float:
	if kind != CENTIPEDE:
		return 1.0
	return 1.0 + (1.0 - hp / maxf(max_hp, 1.0)) * 0.9


func _pick_target() -> Node2D:
	## 戰吼嘲諷：期間優先攻擊嘲諷來源（英雄），死亡或超時自動失效
	if _taunt_left > 0.0 and is_instance_valid(_taunt_target) and bool(_taunt_target.get("alive")):
		return _taunt_target
	if kind == BISON:
		var tower := _nearest_tower(9.0)
		if tower != null:
			return tower
	var guard := _nearest_guard(8.0)
	if guard != null:
		return guard
	return get_tree().get_first_node_in_group("crystal") as Node2D


func _nearest_guard(max_distance: float) -> Node2D:
	var best: Node2D
	var best_distance := max_distance
	for node in get_tree().get_nodes_in_group("allied_troops"):
		if not is_instance_valid(node) or not node.get("alive"):
			continue
		var distance := world_pos.distance_to(node.world_pos)
		var guard_radius := minf(max_distance, float(node.get("taunt_radius")))
		if distance < best_distance and distance <= guard_radius:
			best = node as Node2D
			best_distance = distance
	return best


func _pick_ranged_target() -> Node2D:
	var best := _nearest_tower(attack_range)
	if best != null:
		return best
	var crystal := get_tree().get_first_node_in_group("crystal")
	if crystal != null and world_pos.distance_to(crystal.world_pos) < attack_range:
		return crystal
	return null


func _nearest_tower(radius: float) -> Node2D:
	var best: Node2D = null
	var best_dist := radius
	for tower in get_tree().get_nodes_in_group("towers"):
		var d := world_pos.distance_to(tower.world_pos)
		if d < best_dist:
			best_dist = d
			best = tower
	return best


func _find_hero() -> Hero:
	return get_tree().get_first_node_in_group("hero") as Hero


func _face(to: Vector2) -> void:
	if absf(to.x) > 0.05:
		_sprite.flip_h = to.x < 0.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


func apply_element(element_name: String) -> void:
	if hp <= 0.0:
		return
	## 狀態延長增量（status_duration_pct）
	var dur: float = maxf(0.1, 1.0 + Meta.bonus_pct("status_duration"))
	var partner := ""
	for other in _status_left.keys():
		var other_name := String(other)
		if other_name != element_name and float(_status_left[other]) > 0.0:
			partner = other_name
			break
	match element_name:
		"風":
			knockback(0.9, world_pos + Vector2(0, -1))
		"火":
			_burn_left = 3.0 * dur
			_burn_dps = 3.0
		"冰":
			_slow_left = 2.0 * dur
			_slow_mult = 0.75
		"雷":
			_stun_left = 0.5 * dur
		"毒":
			_poison_left = 4.0 * dur
			_poison_dps = 2.0
		_:
			pass
	_status_left[element_name] = _status_window(element_name, dur)
	if not partner.is_empty():
		_try_reaction(partner, element_name)


func _status_window(element_name: String, dur: float) -> float:
	match element_name:
		"火":
			return 3.0 * dur
		"冰":
			return 2.0 * dur
		"雷":
			return 0.5 * dur
		"毒":
			return 4.0 * dur
		"風":
			return 0.6
		"光", "暗":
			return 1.2
	return 0.0


## 元素反應：雙狀態共存且已解鎖對應 reaction_<a>_<b> 節點時觸發，
## 消耗雙狀態並造成反應傷害；增量「反應增傷」與反應精通節點提高傷害。
func _try_reaction(first: String, second: String) -> void:
	if _reaction_cd > 0.0:
		return
	var ia := Elements.LIST.find(first)
	var ib := Elements.LIST.find(second)
	if ia < 0 or ib < 0 or ia == ib:
		return
	var pair := "reaction_%s_%s" % [
		Elements.key(Elements.LIST[mini(ia, ib)]),
		Elements.key(Elements.LIST[maxi(ia, ib)]),
	]
	if not Meta.has_feature(pair):
		return
	_reaction_cd = REACTION_LOCK
	_status_left.clear()
	_burn_left = 0.0
	_slow_left = 0.0
	_slow_mult = 1.0
	_stun_left = 0.0
	_poison_left = 0.0
	var bonus: float = Meta.bonus_pct("reaction_mastery")
	if Meta.has_feature("reaction_mastery_1"):
		bonus += 0.15
	if Meta.has_feature("reaction_mastery_2"):
		bonus += 0.30
	var dmg: float = REACTION_BASE * (1.0 + maxf(0.0, bonus))
	Fx.impact(world_pos, Elements.color(first), 1.3)
	take_damage(dmg, Elements.NONE)


func knockback(distance: float, from: Vector2) -> void:
	var dir := world_pos - from
	if dir.length() < 0.01:
		return
	world_pos = ForestTerrain.move(world_pos, dir.normalized() * distance, 0.32)
	global_position = Iso.view_pos(world_pos)


func taunt(target: Node2D, duration: float) -> void:
	## 英雄「戰吼」：強制敵人短時間內以英雄為目標
	_taunt_target = target
	_taunt_left = maxf(_taunt_left, duration)


func _tick_status(delta: float) -> void:
	_fx_cd = maxf(0.0, _fx_cd - delta)
	_reaction_cd = maxf(0.0, _reaction_cd - delta)
	_taunt_left = maxf(0.0, _taunt_left - delta)
	if _taunt_left <= 0.0:
		_taunt_target = null
	for key in _status_left.keys():
		var left: float = float(_status_left[key]) - delta
		if left <= 0.0:
			_status_left.erase(key)
		else:
			_status_left[key] = left
	_stun_left = maxf(0.0, _stun_left - delta)
	_slow_left = maxf(0.0, _slow_left - delta)
	if _slow_left <= 0.0:
		_slow_mult = 1.0
	if _burn_left > 0.0:
		_burn_left = maxf(0.0, _burn_left - delta)
		take_damage(_burn_dps * delta)
	if _poison_left > 0.0:
		_poison_left = maxf(0.0, _poison_left - delta)
		take_damage(_poison_dps * delta)


func take_damage(amount: float, element_name := "") -> void:
	if hp <= 0.0:
		return
	var final_damage := amount
	if element_name != "" and element_name != Elements.NONE:
		var mult := Elements.multiplier(String(resistances.get(element_name, "normal")))
		## 元素穿透（resist_pen_pct + 穿透節點 grants）：削減抗性減傷
		if mult > 0.0 and mult < 1.0:
			var pen: float = Meta.bonus_pct("resist_pen")
			if Meta.has_feature("resist_pen_1"):
				pen += 0.15
			if Meta.has_feature("resist_pen_2"):
				pen += 0.30
			## 破甲（英雄星盤 armor_pen_pct）：同樣削減敵人的抗性減傷
			pen += Meta.bonus_pct("armor_pen")
			mult = lerpf(mult, 1.0, clampf(pen, 0.0, 0.9))
		final_damage *= mult
		if final_damage <= 0.01:
			_fx_cd = 0.12
			Fx.spark(world_pos, Elements.color(element_name), 3)
			return
	## 破甲光環（aura_break）：範圍內敵人受到傷害提高（首領需破甲·精通）
	final_damage *= Aura.break_mult(world_pos, kind)
	## 銳鋒·精通：對首領追加 +15%
	if kind == BOSS:
		final_damage *= Aura.might_boss_bonus(world_pos)
	hp -= final_damage
	var has_hurt := (_wolf and _wolf_hurt_tex != null) or (_use_sheet and _sheet_states.get("hurt", null) != null)
	if hp > 0.0 and final_damage >= 1.0 and _hurt_left <= 0.0 and has_hurt:
		_hurt_left = 8.0 / SHEET_FPS["hurt"] if _use_sheet else _wolf_tex_frames(_wolf_hurt_tex) / WOLF_HURT_FPS
		_attack_left = 0.0
	if _fx_cd <= 0.0:
		_fx_cd = 0.12
		## E-10：閃光唯一入口 Fx.flash_node()（峰值只看 Fx.flash_scale，關掉時不建 tween）。
		Fx.flash_node(_sprite)
		Fx.spark(world_pos, Color(1.0, 0.85, 0.5), 6)
	if kind == BOSS and not _summoned and hp > 0.0 and hp <= max_hp * 0.3:
		_summoned = true
		_phase2 = true
		_sheet_oneshot_left = 0.0
		if _use_sheet and _sheet_states.get("phase2", null) != null:
			_play_sheet_state("phase2", false, SHEET_FPS["phase2"])
		_summon_pack()
	if hp <= 0.0:
		if _wolf and _wolf_death_tex != null:
			_begin_wolf_death()
			return
		if _use_sheet and _sheet_states.get("death", null) != null:
			_begin_sheet_death()
			return
		var death_fx := "big_explosion" if kind == BOSS else "explosion"
		var death_scale := 1.6 if kind == BOSS else 1.15
		if Fx.play_sprite_effect(death_fx, world_pos, death_scale, Color(1.0, 0.75, 0.65)) == null:
			Fx.impact(world_pos, Color(1.0, 0.45, 0.35), 1.3)
		Sfx.play("enemy_die", -7.0)
		died.emit(self)
		queue_free()


func _summon_pack() -> void:
	for i in 4:
		var angle := TAU * float(i) / 4.0
		var offset := Vector2(cos(angle), sin(angle)) * 2.6
		summon_requested.emit(WOLF, world_pos + offset, _hp_mult)
	if not _fx("mob_stomp", world_pos, Color.WHITE, 1.3):
		Fx.impact(world_pos, Color("#ffcf6b"), 1.8)
	Sfx.play("wave_start", -12.0)
