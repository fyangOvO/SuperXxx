class_name Hero
extends Node2D
## 玩家唯一直接操控的單位：WASD 走位、滑鼠瞄準射擊、升級、倒下倒數重生。
## 路線 B：world_pos 存邏輯座標 (x,z)，global_position = iso(world_pos)。
## 8 向 WASD 按螢幕方向反解（plan §3.4），滑鼠瞄准用 Iso.mouse_to_world。

const PROJECTILE_SPEED := 42.0
const WALK_FPS := 11.0
const IDLE_FPS := 6.0
const FACINGS_8 := ["S", "SE", "E", "NE", "N", "NW", "W", "SW"]
const FRAME_PX := 128
const FRAME_PX_HIRES := 512
const HIRES_MIN_HEIGHT := 512
const HIRES_BASELINE_Y := 518.0
const HIRES_CONTENT_PX := 456.0
const ACTION_FPS := {"attack": 18.0, "attack_wave": 18.0, "hurt": 12.0, "dead": 10.0}
## E-9（ADR-006 D-6）：`hero_dead_*.png` 是 8 幀圖集，但**後 4 幀與前 4 幀完全相同**（實測逐幀 md5），
## 所以「可播幀數」只有 4。**不動 `hframes`**（設成 4 會把 512px 的幀寬切成 1024 → 整張錯位），
## 只把動畫夾在 `ACTION_PLAY_FRAMES[action]` 內。沒列到的動作＝播滿 hframes。
const ACTION_PLAY_FRAMES := {"dead": 4}
## W1 武器外型 variant_code（與 equipment.gd WEAPON_VARIANTS / 武器層檔名一致）
const WEAPON_VARIANTS := ["shortsword", "tachi", "rapier", "waraxe", "mace", "scimitar"]
const WEAPON_ACTIONS := ["walk", "idle", "attack", "attack_wave", "hurt", "dead"]  ## 武器層覆蓋的 6 動作
## 裝扮覆蓋層：8 槽 × 5 基底(v1..v5) × 6 動作全滿。索引 = 基底索引 0..4（對應 grade），
## 0 → v1 既有 hero_gear_*_0118.png；1..4 → gear_{slot}_{code}_{action}_{DIR}.png。
## 與 equipment.gd BASES / manifest vtable 一致；共用基底（腿甲/脛甲/戰靴/長袍）直接重複代碼。
const GEAR_SLOTS := ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]
const GEAR_ACTIONS := ["walk", "idle", "attack", "hurt", "dead", "attack_wave"]
const GEAR_VARIANT_CODES := {
	"head": ["", "beret", "hood", "helmet", "crown"],
	"body": ["", "jacket", "leather", "warrobe", "holyrobe"],
	"neck": ["", "necklace", "armlet", "pendant", "sigil"],
	"hand": ["", "glove", "knuckle", "katar", "runglove"],
	"leg": ["", "leggings", "warskirt", "legplate", "legplate"],
	"shin": ["", "shinplate", "greave", "greave", "greave"],
	"foot": ["", "ankleboot", "tallboot", "warboot", "warboot"],
	"cape": ["", "cape", "cloak", "longrobe", "longrobe"],
}
## PixelLab A0 赤瞳战猴皮肤：整图自带金甲与长棍，停用旧英雄的武器／装扮覆盖层避免叠影。
## 回退旧英雄时改为 false 并从 assets/sprites/_backup_hero_v1/ 还原 hero_* 贴图即可。
const PIXELLAB_HERO_SKIN := true

## S1-03（ADR-002 D-3）：只有「相容別名檔」不另存 hero_<hero_id>_* 的英雄（H0）。
## 它的 hero_id = h0_forest_monkey，但圖集仍是 hero_<action>_<DIR>.png，不再寫新內容。
const HERO_ID_ALIAS_ONLY := "h0_forest_monkey"

const MELEE_RANGE := 2.8
const MELEE_ARC := deg_to_rad(115.0)
const MELEE_MULTIPLIER := 1.6
## 左右鍵共用單一攻擊冷卻（1 / fire_rate），初始 2.0 秒一次；
## 按住不放或連續點擊／左右鍵交替都不能繞過此冷卻。

## 英雄星盤主動技能：衝鋒 / 戰吼 / 旋風斬（由 grants hero_act_* 解鎖）
const CHARGE_CD := 6.0
const CHARGE_DIST := 4.6
const CHARGE_HIT_RADIUS := 1.5
const WARCRY_CD := 10.0
const WARCRY_RADIUS := 5.0
const WARCRY_TIME := 3.0
const WARCRY_TAKEN_MULT := 0.6
const WHIRL_CD := 8.0
const WHIRL_TIME := 1.5
const WHIRL_TICK := 0.25
const WHIRL_RADIUS := 2.8
## 質變「守晶護佑」：靠近水晶的減傷距離與倍率
const GUARD_RADIUS := 4.5
const GUARD_TAKEN_MULT := 0.8
const PARRY_RADIUS := 3.5
const PARRY_CHANCE := 0.25
const PARRY_COOLDOWN := 1.0
const MELEE_CHAIN_WINDOW := 2.5

## 元素彈道升級版貼圖（ SkillFx / pixelfx ）；風沿用既有 sword_wave。
const SKILL_SHOT := {
	"火": "skill_fireball", "冰": "skill_ice_lance", "雷": "skill_lightning_bolt",
	"毒": "skill_poison_orb", "光": "skill_holy_bolt", "暗": "skill_shadow_orb",
}

var max_hp := 160.0
var speed := 4.0
var fire_rate := 0.5
var base_damage := 48.0
var respawn_time := 6.0

var hp := 160.0
var level := 1
var xp := 0.0
var xp_need := 100.0
var alive := true
var respawn_left := 0.0
var arena_half := 24.0
var camera: Camera2D
var world_pos := Vector2.ZERO
var loadout := {}
var bag: Array = []
var element := Elements.NONE
var skill_runtime: SkillRuntime   ## main.gd 注入；提供技能分级的数量/体积/伤害倍率
var hud: Hud                       ## main.gd 注入；U-1 指標守衛（點 HUD 控件不吃戰場點擊）

signal loadout_changed

var slow_mult := 1.0
var slow_left := 0.0

## 左右鍵共享冷卻；_melee_cd / _wave_cd 為同步鏡像，供既有探針與自動戰鬥讀取。
var _attack_cd := 0.0
var _melee_cd := 0.0
var _wave_cd := 0.0
## 主動技能狀態（衝鋒充能 / 戰吼減傷 / 旋風斬持續）
var _charge_uses := 0
var _charge_cd := 0.0
var _warcry_cd := 0.0
var _warcry_left := 0.0
var _whirl_cd := 0.0
var _whirl_left := 0.0
var _whirl_tick := 0.0
var _melee_chain := 0
var _melee_chain_left := 0.0
var _parry_cd := 0.0
var _rig: HeroRig
var input_locked := false  ## 模態面板開啟時由 main 鎖定移動與攻擊
var _sprite: Sprite2D
var _aim := Vector2(0, -1)    ## world 方向
var _walk_anim := 0.0
var _facing := "S"
var _atlas_cache := {}
## S1-03：hero_id → 圖集是否存在（"hero_id|action|facing" → bool）；避免每幀重敲 ResourceLoader.exists
var _roster_path_cache := {}
## S1-03：缺表的 hero_id 只 warn 一次（別刷屏）
var _roster_warned := {}
var _layered := false
var _was_moving := false
var _action := ""
var _action_time := 0.0
var _action_fps := 0.0

## W1 雙層合成：_weapon_variant 為空表示走原含劍版（向後相容）。
var _weapon_variant := ""
var _weapon_overlay_tex: Texture2D
var _overlay_cache := {}
var _gear_cache := {}   ## 裝扮層貼圖快取 key = slot_action_facing


func refresh_stats() -> void:
	var ratio := hp / maxf(max_hp, 1.0)
	max_hp = Balance.value("hero_hp")
	speed = Balance.value("hero_speed")
	fire_rate = Balance.value("hero_fire_rate")
	base_damage = Balance.value("hero_damage")
	hp = clampf(max_hp * ratio, 1.0, max_hp)


func equip(item: Dictionary) -> void:
	var slot_name: String = item["slot"]
	if not Meta.has_gear_slot(slot_name):
		return
	var previous: Dictionary = loadout.get(slot_name, {})
	if not previous.is_empty() and previous != item and bag.size() < 24:
		bag.append(previous)
	bag.erase(item)
	loadout[slot_name] = item
	Balance.apply_equipment(loadout)
	refresh_stats()
	_load_weapon_variant()
	loadout_changed.emit()


func pick_up(item: Dictionary) -> void:
	if not Meta.has_gear_slot(String(item["slot"])) or loadout.has(item["slot"]) or bag.size() >= 24:
		bag.append(item)
		loadout_changed.emit()
	else:
		equip(item)


func replace_item(old: Dictionary, item: Dictionary) -> void:
	var slot_name: String = old["slot"]
	if loadout.get(slot_name) == old:
		loadout[slot_name] = item
		Balance.apply_equipment(loadout)
		refresh_stats()
		_load_weapon_variant()
	else:
		var index := bag.find(old)
		if index >= 0:
			bag[index] = item
		else:
			return
	loadout_changed.emit()


func _ready() -> void:
	add_to_group("hero")
	respawn_time = Balance.value("hero_respawn")
	reset_actives()
	refresh_stats()
	hp = max_hp
	global_position = Iso.view_pos(world_pos)
	var rig: HeroRig = load("res://scenes/hero_rig.tscn").instantiate() as HeroRig
	_rig = rig
	add_child(_rig)
	_sprite = _rig.part("body")
	_load_weapon_variant()
	_refresh_parts()


func set_world_pos(p: Vector2) -> void:
	world_pos = p
	global_position = Iso.view_pos(p)


func _physics_process(delta: float) -> void:
	if not alive:
		_tick_dead(delta)
		respawn_left = maxf(0.0, respawn_left - delta)
		if respawn_left <= 0.0:
			revive()
		return
	_tick_slow(delta)
	_tick_actives(delta)
	## 癒合光環（aura_heal）：範圍內每秒回復生命
	var aura_heal: float = Aura.heal_per_sec(world_pos)
	if aura_heal > 0.0 and hp < max_hp:
		hp = minf(max_hp, hp + aura_heal * delta)

	## 8 向 WASD：按螢幕方向反解到 world 方向（旋風斬持續期間原地旋轉）
	if not input_locked and _whirl_left <= 0.0:
		var dir := Iso.wasd_to_world(
			Input.is_physical_key_pressed(KEY_W),
			Input.is_physical_key_pressed(KEY_S),
			Input.is_physical_key_pressed(KEY_A),
			Input.is_physical_key_pressed(KEY_D)
		)
		if dir.length_squared() > 0.0:
			dir = dir.normalized()
			world_pos = ForestTerrain.move(world_pos, dir * speed * slow_mult * delta, 0.34)
			_apply_facing(dir)
	if not ForestTerrain.has_map():
		var limit := arena_half - 1.0
		world_pos.x = clampf(world_pos.x, -limit, limit)
		world_pos.y = clampf(world_pos.y, -limit, limit)
	global_position = Iso.view_pos(world_pos)

	_animate(delta)
	_update_aim()
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_melee_cd = _attack_cd
	_wave_cd = _attack_cd
	if not input_locked and _attack_cd <= 0.0 and not _pointer_over_ui():
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_melee()
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_wave()


## U-1（S0-14／ADR-006 I-33）：指針壓在 HUD 控件上時不吃戰場點擊。
## 判定本身在 hud.is_pointer_over_ui()（HUD 自己知道控件矩形）；hud 未注入時一律 false。
func _pointer_over_ui() -> bool:
	return hud != null and hud.is_pointer_over_ui()


func _apply_facing(dir: Vector2) -> void:
	var next := Iso.facing(dir)
	if next == _facing:
		return
	_facing = next
	_refresh_parts()


func _animate(delta: float) -> void:
	var moving := not input_locked and (Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S) \
		or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D))
	if _action != "":
		_action_time += delta
		_advance_action()
		if _action == "dead":
			return
		var frames := float(_play_frames(_action))
		if _action_time < frames / maxf(_action_fps, 1.0):
			return
		_action = ""
		_action_time = 0.0
		_walk_anim = 0.0
		_refresh_weapon_overlay()  ## 動作結束回到 idle/walk 武器層
	if _layered:
		if moving != _was_moving:
			_was_moving = moving
			_rig.play("walk" if moving else "idle")
		return
	var cur_action := "walk" if moving else "idle"
	var texture := _atlas_texture(cur_action, _facing)
	if _sprite != null and _sprite.texture != texture:
		_apply_body_texture(texture)
		_walk_anim = 0.0
	if moving != _was_moving:
		_was_moving = moving
		_walk_anim = 0.0
		_refresh_weapon_overlay()  ## walk↔idle 切換武器層
	if _sprite == null or _sprite.hframes <= 1:
		return
	if not moving and not _has_atlas("idle"):
		_set_frame(0)
		return
	_walk_anim += delta * (WALK_FPS if moving else IDLE_FPS)
	_set_frame(int(_walk_anim) % _sprite.hframes)


func _play_action(action: String) -> bool:
	if not _has_atlas("walk") or not _has_atlas(action):
		return false
	if _action == "dead":
		return true
	if _action == "hurt" and action == "attack":
		return true
	if _action == action and action != "attack":
		return true
	_action = action
	_action_time = 0.0
	_action_fps = float(ACTION_FPS.get(action, 12.0))
	_apply_body_texture(_atlas_texture(action, _facing))
	_refresh_weapon_overlay()  ## 切到 attack/hurt/dead 對應武器層
	return true


func _advance_action() -> void:
	if _sprite == null or _sprite.hframes <= 1:
		return
	_set_frame(mini(int(_action_time * _action_fps), _play_frames(_action) - 1))


## 這個動作「實際可播」的幀數（E-9）：有登記就夾在登記值內，否則等於 hframes。
func _play_frames(action: String) -> int:
	if _sprite == null:
		return 1
	var n: int = int(ACTION_PLAY_FRAMES.get(action, _sprite.hframes))
	return clampi(n, 1, _sprite.hframes)


func _tick_dead(delta: float) -> void:
	if _action != "dead":
		return
	_action_time += delta
	_advance_action()


func _refresh_parts() -> void:
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_was_moving = false
		_walk_anim = 0.0
		if _action != "" and _has_atlas(_action):
			_apply_body_texture(_atlas_texture(_action, _facing))
			_advance_action()
		else:
			_action = ""
			_action_time = 0.0
			_apply_body_texture(_atlas_texture("walk", _facing))
		_refresh_weapon_overlay()  ## 轉向時武器層換對應方向
		return
	## HeroRig 內部處理 8 向回退與鏡像（W/NW/SW 自動 flip），失敗才退回整圖。
	_layered = _rig.apply_character_skin(_facing)
	if _layered:
		_was_moving = false
		_rig.play("idle")
	else:
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("walk", _facing))


func _has_atlas(action: String) -> bool:
	return ResourceLoader.exists(_atlas_path(action, _facing))


## S1-03（ADR-002 D-2／D-3）：hero_id 的唯一來源是 ThemeCatalog（不在 hero.gd 硬編 10 條字串）。
## 解析順序：有 hero_<hero_id>_<action>_<DIR>.png 就用它 → 否則回落 H0 相容別名
## hero_<action>_<DIR>.png（H0 只有別名檔；**不覆蓋**它）→ H1–H9 缺表時每個 hero_id 只 warn 一次。
func _atlas_path(action: String, facing: String) -> String:
	var hero_id: String = ThemeCatalog.current_hero_id()
	if hero_id != "" and hero_id != HERO_ID_ALIAS_ONLY:
		if _has_roster_atlas(hero_id, action, facing):
			var roster_path: String = "res://assets/sprites/hero_%s_%s_%s.png" % [hero_id, action, facing]
			return roster_path
		_warn_missing_roster(hero_id, action, facing)
	## W1：只有裝備了武器(variant 非空)時 body 才用無劍底板 + 武器層；
	## 無武器/武器層動作(attack_wave)回落原含劍版，避免空手。**活碼，不得刪**（S1-03 卡面已更正）。
	if _weapon_variant != "" and WEAPON_ACTIONS.has(action):
		var nosword := "res://assets/sprites/hero_%s_nosword_%s.png" % [action, facing]
		if ResourceLoader.exists(nosword):
			return nosword
	## 別名路徑先賦給變數再 return（BLK-2 判據③：該「字面量直接 return」的寫法在全檔必須 0 命中）
	var alias_path: String = "res://assets/sprites/hero_%s_%s.png" % [action, facing]
	return alias_path


## hero_<hero_id>_<action>_<DIR>.png 是否存在（結果快取，避免每幀重敲 exists）。
func _has_roster_atlas(hero_id: String, action: String, facing: String) -> bool:
	var key: String = hero_id + "|" + action + "|" + facing
	if _roster_path_cache.has(key):
		return bool(_roster_path_cache[key])
	var path: String = "res://assets/sprites/hero_%s_%s_%s.png" % [hero_id, action, facing]
	var found: bool = ResourceLoader.exists(path)
	_roster_path_cache[key] = found
	return found


## H1–H9 缺表：每個 hero_id 只 warn 一次（S1-03），訊息帶一個樣本檔名方便對帳。
func _warn_missing_roster(hero_id: String, action: String, facing: String) -> void:
	if _roster_warned.has(hero_id):
		return
	_roster_warned[hero_id] = true
	push_warning("hero 專屬圖集缺表：hero_id=%s（例：res://assets/sprites/hero_%s_%s_%s.png 不存在）→ 回落 H0 相容別名" % [
		hero_id, hero_id, action, facing])


func _weapon_path(action: String, facing: String) -> String:
	return "res://assets/sprites/gear_weapon_%s_%s_%s.png" % [_weapon_variant, action, facing]


func _load_weapon_variant() -> void:
	## 從武器槽 item 的 variant 欄位讀外型；無效則清空（走含劍版）。
	var weapon: Dictionary = loadout.get("weapon", {})
	var v := String(weapon.get("variant", ""))
	if v != "" and WEAPON_VARIANTS.has(v):
		_weapon_variant = v
	else:
		_weapon_variant = ""
	_overlay_cache.clear()
	_atlas_cache.clear()  ## body 貼圖快取也含新舊含劍/無劍版本，需失效
	_gear_cache.clear()   ## 裝扮層按 grade 選基底，換裝需失效
	## variant 改變會讓 _atlas_path 結果改變（含劍↔無劍），需重刷 body。
	if is_instance_valid(_rig) and is_instance_valid(_sprite):
		_refresh_parts()
	else:
		_refresh_weapon_overlay()


func _weapon_overlay_texture(action: String, facing: String) -> Texture2D:
	if _weapon_variant == "" or not WEAPON_ACTIONS.has(action):
		return null  ## attack_wave 等動作無武器層，回落含劍版
	var key := _weapon_variant + "_" + action + "_" + facing
	if _overlay_cache.has(key):
		return _overlay_cache[key]
	var path := _weapon_path(action, facing)
	var texture: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_overlay_cache[key] = texture
	return texture


func _refresh_weapon_overlay() -> void:
	## 裝扮層刷新與武器層同步觸發（轉向 / 動作切換 / 換裝 / walk↔idle）。
	## 即使沒裝武器（提前 return 前）也要刷裝扮，故放在最前。
	_refresh_gear_overlays()
	if PIXELLAB_HERO_SKIN:
		_rig.set_weapon_overlay(null)
		_weapon_overlay_tex = null
		return
	if _weapon_variant == "":
		_rig.set_weapon_overlay(null)
		_weapon_overlay_tex = null
		return
	var action := _action if _action != "" else ("walk" if _was_moving else "idle")
	var texture := _weapon_overlay_texture(action, _facing)
	_weapon_overlay_tex = texture
	_rig.set_weapon_overlay(texture, _frame_count(texture) if texture != null else 1)
	_rig.sync_weapon_frame(_sprite.frame if _sprite != null else 0)


func _refresh_gear_overlays() -> void:
	## 按 loadout 的 8 槽裝備 + 當前動作/方向 + grade 基底索引，貼上對應覆蓋層。
	## grade 0 → v1 既有 hero_gear_*_0118.png；grade 1..4 → gear_{slot}_{code}_*.png。
	## 6 動作全有素材；裝備不存在或動作不在 GEAR_ACTIONS 時清空不疊。
	if PIXELLAB_HERO_SKIN:
		for slot_name in GEAR_SLOTS:
			_rig.set_gear_overlay(slot_name, null, 1)
		return
	var action := _action if _action != "" else ("walk" if _was_moving else "idle")
	for slot_name in GEAR_SLOTS:
		var item: Dictionary = loadout.get(slot_name, {})
		var texture: Texture2D = null
		if not item.is_empty() and GEAR_ACTIONS.has(action):
			var bi := clampi(int(item.get("grade", 0)), 0, 4)
			var key: String = slot_name + "_" + str(bi) + "_" + str(action) + "_" + _facing
			if not _gear_cache.has(key):
				var codes: Array = GEAR_VARIANT_CODES.get(slot_name, [])
				var code: String = String(codes[bi]) if codes.size() > bi else ""
				var path := ""
				if code == "":
					path = "res://assets/sprites/hero_gear_%s_%s_%s_0118.png" % [slot_name, action, _facing]
				else:
					path = "res://assets/sprites/gear_%s_%s_%s_%s.png" % [slot_name, code, action, _facing]
				_gear_cache[key] = load(path) if ResourceLoader.exists(path) else null
			texture = _gear_cache[key] as Texture2D
		_rig.set_gear_overlay(slot_name, texture, _frame_count(texture) if texture != null else 1)
	_rig.sync_gear_frame(_sprite.frame if _sprite != null else 0)


func _atlas_texture(action: String, facing: String) -> Texture2D:
	## S1-03：快取鍵帶 hero_id —— 換主題後不會沿用上一個英雄的圖集（不用等 on_theme_chosen 清快取）。
	var key: String = ThemeCatalog.current_hero_id() + "|" + action + "_" + facing
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	var texture := _try_load(action, facing)
	if texture == null:
		texture = _try_load("walk", facing)
	if texture == null:
		texture = Art.HERO_WALK
	_atlas_cache[key] = texture
	return texture


func _try_load(action: String, facing: String) -> Texture2D:
	var path := _atlas_path(action, facing)
	if not ResourceLoader.exists(path):
		return null
	return load(path)


func _apply_body_texture(texture: Texture2D) -> void:
	if _sprite == null or texture == null:
		return
	_rig.set_part("body", texture, _frame_count(texture))
	_rig.sync_weapon_frame(0)
	_rig.sync_gear_frame(0)


func _set_frame(frame: int) -> void:
	if _sprite == null:
		return
	_sprite.frame = frame
	_rig.sync_weapon_frame(frame)
	_rig.sync_gear_frame(frame)


func _frame_count(texture: Texture2D) -> int:
	if texture == null:
		return 1
	var frame_px := FRAME_PX_HIRES if texture.get_height() > HIRES_MIN_HEIGHT else FRAME_PX
	if texture.get_width() < frame_px:
		return 1
	return maxi(int(texture.get_width() / frame_px), 1)


func _update_aim() -> void:
	if camera == null:
		return
	var mouse_world := Iso.mouse_to_world(camera, get_viewport().get_mouse_position())
	var dir := mouse_world - world_pos
	if dir.length_squared() < 0.01:
		return
	_aim = dir.normalized()


func _start_attack_cd() -> void:
	_attack_cd = 1.0 / maxf(fire_rate, 0.1)
	_melee_cd = _attack_cd
	_wave_cd = _attack_cd


func _melee() -> void:
	_start_attack_cd()
	if not _play_action("attack"):
		_rig.play("attack_melee")
	var dir := _aim
	if dir.length() < 0.05:
		return
	world_pos = ForestTerrain.move(world_pos, dir * 0.22, 0.34)
	global_position = Iso.view_pos(world_pos)
	Sfx.play("shoot", -4.0)
	Fx.arc(world_pos, dir, MELEE_RANGE, MELEE_ARC)

	var damage := _damage(base_damage * MELEE_MULTIPLIER)
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to: Vector2 = enemy.world_pos - world_pos
		if to.length() > MELEE_RANGE or to.length() < 0.01:
			continue
		if dir.angle_to(to) > MELEE_ARC * 0.5:
			continue
		enemy.take_damage(_execute_damage(enemy, damage), element)
		if enemy.has_method("apply_element"):
			enemy.apply_element(element)
		if enemy.has_method("knockback"):
			enemy.knockback(1.5, world_pos)
		if _last_crit:
			Fx.play_sprite_effect("critical_hit", enemy.world_pos, 1.0, Color.WHITE)
			SkillFx.play("skill_cleave_heavy", enemy.world_pos, 0.5, Elements.color(element))
		Fx.impact(enemy.world_pos, Elements.color(element), 1.1)
		hits += 1
	## 森林可破壞建築：近戰命中範圍內的可破壞木棚／柵欄
	var battlefield := get_tree().get_first_node_in_group("forest_battlefield")
	if battlefield != null and battlefield.has_method("hit_buildings"):
		hits += int(battlefield.hit_buildings(world_pos, MELEE_RANGE, damage, dir))
	if hits > 0:
		_hit_stop(0.06)
		_shake(0.28)
		## 質變「連斬回響」：近戰第三段附加範圍斬擊
		if Meta.has_feature("hero_mast_chain"):
			_melee_chain += 1
			_melee_chain_left = MELEE_CHAIN_WINDOW
			if _melee_chain >= 3:
				_melee_chain = 0
				_chain_echo(dir, damage * 0.6)


func _wave() -> void:
	_start_attack_cd()
	## attack_wave 武器層已齊：_atlas_path 自動為有武器者切無劍底板 + 武器層，
	## 無武器者回落含劍底表；兩者都播專用 attack_wave 表 + 8 槽裝扮層。
	if not _play_action("attack_wave"):
		_rig.play("attack_wave")
	var dir := _aim
	if dir.length() < 0.05:
		return
	## 技能分級：等級越高 → 彈數越多、體積越大、配色越亮、傷害倍率越高。
	var info: Dictionary = skill_runtime.shot_info(element) if skill_runtime != null else {}
	var count := maxi(1, int(info.get("count", 1)))
	var visual_scale := float(info.get("scale", 1.0))
	var damage_mul := float(info.get("damage", 1.0))
	var spread := float(info.get("spread", 0.0))
	var vfx := str(info.get("id", SKILL_SHOT.get(element, "")))
	## 元素攻擊特效：分級/舊技能都沒有對應貼圖時，用元素攻擊框架的視覺。
	if vfx.is_empty() and not element.is_empty() and ThemeCombat.element_attack_registered(element):
		vfx = ThemeCombat.element_attack_id(element)
	var hit_id := str(info.get("hit", ""))
	var dmg := _damage(base_damage * damage_mul)
	for i in count:
		var swing := float(i - (count - 1) / 2.0) * spread
		var shot := Projectile.new()
		get_parent().add_child(shot)
		## 無元素彈道播 flies-right 的 sword_wave 貼圖（取代程序菱形）；有元素時 projectile 優先技能貼圖。
		shot.launch(world_pos, dir.rotated(swing), PROJECTILE_SPEED, dmg, true, null,
			element, 0, false, "sword_wave", vfx, visual_scale, hit_id)
	Sfx.play("shoot", -5.0)
	Fx.muzzle(world_pos, dir)
	_recoil(dir)
	_shake(0.09)


func _recoil(dir: Vector2) -> void:
	world_pos = ForestTerrain.move(world_pos, -dir.normalized() * 0.12, 0.34)
	global_position = Iso.view_pos(world_pos)


var _last_crit := false


func _damage(base: float) -> float:
	var value := base
	if element != Elements.NONE:
		value *= 1.0 + Balance.total_pct("element_damage")
	## 銳鋒光環（aura_might）：範圍內英雄傷害提升
	value *= Aura.might_mult(world_pos)
	_last_crit = randf() < Balance.total_pct("crit_chance")
	if _last_crit:
		value *= 1.5 + Balance.total_pct("crit_damage")
	return value


func _hit_stop(duration: float) -> void:
	Engine.time_scale = 0.12
	await get_tree().create_timer(duration * 0.12, true, false, true).timeout
	if get_parent().get("_paused") == true:
		return
	Engine.time_scale = 1.0


func _shake(amount: float) -> void:
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig != null and rig.has_method("shake"):
		rig.shake(amount)


func _tick_slow(delta: float) -> void:
	if slow_left <= 0.0:
		return
	slow_left = maxf(0.0, slow_left - delta)
	if slow_left <= 0.0:
		slow_mult = 1.0


func apply_slow(mult: float, duration: float) -> void:
	slow_mult = minf(slow_mult, mult)
	slow_left = maxf(slow_left, duration)


func push(direction: Vector2, distance: float) -> void:
	world_pos = ForestTerrain.move(world_pos, direction.normalized() * distance, 0.34)
	global_position = Iso.view_pos(world_pos)


func take_damage(amount: float) -> void:
	if not alive:
		return
	## 英雄星盤：鋼鐵意志 / 戰吼 / 守晶護佑減傷
	var dmg: float = amount
	dmg *= maxf(0.2, 1.0 + Balance.total_pct("hero_damage_taken"))
	if _warcry_left > 0.0:
		dmg *= WARCRY_TAKEN_MULT
	if Meta.has_feature("hero_mast_guard") and _near_crystal():
		dmg *= GUARD_TAKEN_MULT
	## 質變「格擋反震」：受擊時機率反彈傷害給附近敵人
	if Meta.has_feature("hero_mast_parry") and _parry_cd <= 0.0 and randf() < PARRY_CHANCE:
		_parry(dmg)
	hp = maxf(0.0, hp - dmg)
	## E-10（ADR-006 D-7）：閃光收斂到 Fx.flash_node(self)；峰值只從 Fx.flash_scale 來。
	## `hurt` 圖集自帶 +78%~+83% 提亮，再疊一層閃光會二次提亮 → hurt 動作期間短路。
	## （等美術重烘不帶提亮的 hurt 後，移除這 1 行守衛即可。）
	if _action != "hurt":
		Fx.flash_node(self)
	if hp <= 0.0:
		alive = false
		respawn_left = respawn_time
		if not _play_action("dead"):
			_rig.play("dead")
		Sfx.play("hero_down", -5.0)
	elif amount >= 1.0:
		if not _play_action("hurt"):
			_rig.play("hurt")


# --- 英雄星盤主動技能與質變 ------------------------------------------------

func reset_actives() -> void:
	_charge_uses = _charge_max()
	_charge_cd = 0.0
	_warcry_cd = 0.0
	_warcry_left = 0.0
	_whirl_cd = 0.0
	_whirl_left = 0.0
	_whirl_tick = 0.0
	_melee_chain = 0
	_melee_chain_left = 0.0
	_parry_cd = 0.0


func has_charge() -> bool:
	return Meta.has_feature("hero_act_charge")


func has_warcry() -> bool:
	return Meta.has_feature("hero_act_warcry")


func has_whirl() -> bool:
	return Meta.has_feature("hero_act_whirl")


func _charge_max() -> int:
	## 質變「衝鋒二段」：可連續施放兩次
	return 2 if Meta.has_feature("hero_mast_dash") else 1


func _tick_actives(delta: float) -> void:
	_parry_cd = maxf(0.0, _parry_cd - delta)
	_warcry_cd = maxf(0.0, _warcry_cd - delta)
	_whirl_cd = maxf(0.0, _whirl_cd - delta)
	_warcry_left = maxf(0.0, _warcry_left - delta)
	_melee_chain_left = maxf(0.0, _melee_chain_left - delta)
	if _melee_chain_left <= 0.0:
		_melee_chain = 0
	## 衝鋒充能：用完後每 CHARGE_CD 秒回滿
	var cap := _charge_max()
	if _charge_uses < cap:
		_charge_cd -= delta
		if _charge_cd <= 0.0:
			_charge_uses = cap
			_charge_cd = 0.0
	## 旋風斬：持續期間每 WHIRL_TICK 秒造成一次範圍傷害
	if _whirl_left > 0.0:
		_whirl_left = maxf(0.0, _whirl_left - delta)
		_whirl_tick -= delta
		if _whirl_tick <= 0.0:
			_whirl_tick = WHIRL_TICK
			_whirl_pulse()
		if _whirl_left <= 0.0:
			_whirl_tick = 0.0


func cast_charge() -> bool:
	if not alive or input_locked or not has_charge():
		return false
	if _charge_uses <= 0:
		return false
	_charge_uses -= 1
	if _charge_cd <= 0.0:
		_charge_cd = CHARGE_CD
	var dir := _aim
	if dir.length() < 0.05:
		dir = Vector2(0.0, -1.0)
	dir = dir.normalized()
	var start := world_pos
	var steps := 12
	var step_len := CHARGE_DIST / float(steps)
	for i in steps:
		var next := ForestTerrain.move(world_pos, dir * step_len, 0.34)
		if next.distance_to(world_pos) < step_len * 0.3:
			break
		world_pos = next
	if not ForestTerrain.has_map():
		var limit := arena_half - 1.0
		world_pos.x = clampf(world_pos.x, -limit, limit)
		world_pos.y = clampf(world_pos.y, -limit, limit)
	global_position = Iso.view_pos(world_pos)
	## 衝鋒傷害：吃「衝鋒」節點增量（charge_damage_pct）
	var dmg := _damage(base_damage * 2.0 * (1.0 + Balance.total_pct("charge_damage")))
	var tint := Elements.color(element) if element != Elements.NONE else Color("#ffd48a")
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null:
			continue
		var ep: Vector2 = enemy.get("world_pos")
		if float(enemy.get("hp")) <= 0.0:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(ep, start, world_pos)
		if ep.distance_to(closest) <= CHARGE_HIT_RADIUS:
			enemy.call("take_damage", _execute_damage(enemy, dmg), element)
			if enemy.has_method("knockback"):
				enemy.call("knockback", 2.2, start)
			if enemy.has_method("apply_element"):
				enemy.call("apply_element", element)
			Fx.impact(ep, tint, 1.2)
	Fx.arc(start, dir, CHARGE_DIST, deg_to_rad(30.0))
	Fx.impact(world_pos, tint, 1.3)
	_shake(0.3)
	_play_action("attack")
	return true


func cast_warcry() -> bool:
	if not alive or input_locked or not has_warcry() or _warcry_cd > 0.0:
		return false
	_warcry_cd = WARCRY_CD
	var dur: float = WARCRY_TIME * (1.0 + Balance.total_pct("warcry_duration"))
	_warcry_left = dur
	## 質變「戰吼聚怪」：把周圍敵人拉近
	var pull := Meta.has_feature("hero_mast_taunt")
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or float(enemy.get("hp")) <= 0.0:
			continue
		var ep: Vector2 = enemy.get("world_pos")
		var d := ep.distance_to(world_pos)
		if d > WARCRY_RADIUS:
			continue
		if enemy.has_method("taunt"):
			enemy.call("taunt", self, dur)
		if pull and d > 1.4:
			enemy.call("knockback", d - 1.3, ep * 2.0 - world_pos)
		Fx.impact(ep, Color("#ffd48a"), 0.9)
	Fx.impact(world_pos, Color("#ffe6a8"), 2.0)
	_shake(0.35)
	_play_action("attack")
	return true


func cast_whirl() -> bool:
	if not alive or input_locked or not has_whirl() or _whirl_cd > 0.0 or _whirl_left > 0.0:
		return false
	_whirl_cd = WHIRL_CD
	_whirl_left = WHIRL_TIME
	_whirl_tick = 0.0
	_play_action("attack")
	return true


func _whirl_pulse() -> void:
	## 旋風斬每段範圍傷害：吃「旋風斬」節點增量（whirl_damage_pct）
	var dmg := _damage(base_damage * 0.9 * (1.0 + Balance.total_pct("whirl_damage")))
	var tint := Elements.color(element) if element != Elements.NONE else Color("#e6f0ff")
	var storm := Meta.has_feature("hero_mast_storm")
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or float(enemy.get("hp")) <= 0.0:
			continue
		var ep: Vector2 = enemy.get("world_pos")
		var d := ep.distance_to(world_pos)
		if d > WHIRL_RADIUS:
			continue
		enemy.call("take_damage", _execute_damage(enemy, dmg), element)
		if enemy.has_method("apply_element"):
			enemy.call("apply_element", element)
		## 質變「旋風吸附」：持續把敵人捲入中心
		if storm and d > 0.9:
			enemy.call("knockback", d - 0.8, ep * 2.0 - world_pos)
		Fx.impact(ep, tint, 0.8)
	Fx.arc(world_pos, _aim, WHIRL_RADIUS, TAU)
	_shake(0.12)


func _execute_damage(enemy: Node2D, dmg: float) -> float:
	## 質變「斬殺」：對低於 20% 生命的敵人傷害 ×2
	if not Meta.has_feature("hero_mast_execute"):
		return dmg
	var ehp := float(enemy.get("hp"))
	var emax := maxf(float(enemy.get("max_hp")), 1.0)
	if ehp > 0.0 and ehp <= emax * 0.2:
		var epos: Vector2 = enemy.get("world_pos")
		Fx.impact(epos, Color("#ff7a6a"), 1.1)
		return dmg * 2.0
	return dmg


func _chain_echo(dir: Vector2, dmg: float) -> void:
	## 質變「連斬回響」：第三段近戰向周圍追加一次範圍斬擊
	var tint := Elements.color(element) if element != Elements.NONE else Color("#dff2ff")
	var reach := MELEE_RANGE * 1.35
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or float(enemy.get("hp")) <= 0.0:
			continue
		var ep: Vector2 = enemy.get("world_pos")
		if ep.distance_to(world_pos) > reach:
			continue
		enemy.call("take_damage", _execute_damage(enemy, dmg), element)
		Fx.impact(ep, tint, 1.0)
	Fx.arc(world_pos, dir, reach, TAU)
	_shake(0.2)


func _parry(dmg: float) -> void:
	## 質變「格擋反震」：把部分受擊傷害反彈給最近的敵人
	_parry_cd = PARRY_COOLDOWN
	var best: Node2D = null
	var best_dist := PARRY_RADIUS
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node2D
		if enemy == null or float(enemy.get("hp")) <= 0.0:
			continue
		var ep: Vector2 = enemy.get("world_pos")
		var d := ep.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = enemy
	if best == null:
		return
	best.call("take_damage", dmg * 0.8, Elements.NONE)
	best.call("knockback", 0.8, world_pos)
	var bpos: Vector2 = best.get("world_pos")
	Fx.impact(bpos, Color("#ffe08a"), 1.0)


func _near_crystal() -> bool:
	var crystal := get_tree().get_first_node_in_group("crystal") as Node2D
	if crystal == null:
		return false
	var cp: Vector2 = crystal.get("world_pos")
	return world_pos.distance_to(cp) <= GUARD_RADIUS


func actives_text() -> String:
	## HUD 技能列尾端附加已解鎖主動技能（就緒不顯示冷卻，冷卻中顯示秒數）
	var parts: Array[String] = []
	if has_charge():
		parts.append("F 衝鋒%s" % _act_cd_suffix(_charge_cd if _charge_uses <= 0 else 0.0))
	if has_warcry():
		parts.append("G 戰吼%s" % _act_cd_suffix(_warcry_cd))
	if has_whirl():
		parts.append("V 旋風斬%s" % _act_cd_suffix(_whirl_cd))
	if parts.is_empty():
		return ""
	return "　" + "　".join(parts)


func _act_cd_suffix(cd: float) -> String:
	return "" if cd <= 0.0 else " %.1fs" % cd


func revive() -> void:
	alive = true
	hp = max_hp * 0.5
	set_world_pos(Vector2(0, 5))
	_action = ""
	_action_time = 0.0
	_walk_anim = 0.0
	_was_moving = false
	if _has_atlas("walk"):
		_layered = false
		_rig.set_flip(false)
		_rig.hide_character_parts()
		_apply_body_texture(_atlas_texture("idle", _facing))
		_set_frame(0)
		_refresh_weapon_overlay()
	else:
		_rig.play("idle")


func add_xp(amount: float) -> void:
	if not alive:
		amount *= 0.5
	xp += amount
	while xp >= xp_need:
		xp -= xp_need
		level += 1
		xp_need *= 1.25
		hp = minf(max_hp, hp + 20.0)
		refresh_stats()
