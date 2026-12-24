extends Node
## 程式化的打擊回饋：槍口閃光、命中衝擊環、火花、受擊閃白。不需要任何貼圖素材。
## 路線 B：所有特效入口收 Vector2 world 座標，內部轉 iso 螢幕座標；shader 由 spatial 轉 canvas_item。

var _sprite_effects: Dictionary = {}
const SPRITE_EFFECT_MANIFEST := "res://data/vfx/manifest.json"


func _ready() -> void:
	load_sprite_effect_manifest(SPRITE_EFFECT_MANIFEST)


func load_sprite_effect_manifest(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Fx: invalid sprite effect manifest: %s" % path)
		return 0
	if int(parsed.get("format_version", 0)) != 1:
		push_warning("Fx: unsupported sprite effect manifest version: %s" % path)
		return 0
	var definitions: Variant = parsed.get("effects", {})
	if typeof(definitions) != TYPE_DICTIONARY:
		push_warning("Fx: manifest 'effects' must be an object: %s" % path)
		return 0
	var loaded_count := 0
	for effect_key in definitions:
		var effect_name := str(effect_key)
		var definition: Variant = definitions[effect_key]
		if typeof(definition) != TYPE_DICTIONARY or not bool(definition.get("enabled", true)):
			continue
		var texture_path := str(definition.get("path", ""))
		if texture_path.is_empty() or not ResourceLoader.exists(texture_path):
			continue
		var frame_size_data: Variant = definition.get("frame_size", [])
		if typeof(frame_size_data) != TYPE_ARRAY or frame_size_data.size() != 2:
			continue
		var texture := load(texture_path) as Texture2D
		var frame_size := Vector2i(int(frame_size_data[0]), int(frame_size_data[1]))
		var frame_count := int(definition.get("frame_count", 0))
		var fps := float(definition.get("fps", 24.0))
		var pixel_size := float(definition.get("pixel_size", 0.018))
		var loop := bool(definition.get("loop", false))
		if register_sprite_sheet(effect_name, texture, frame_size, frame_count, fps, pixel_size, loop):
			var anchor_data: Variant = definition.get("anchor", [])
			if typeof(anchor_data) == TYPE_ARRAY and anchor_data.size() == 2:
				_sprite_effects[effect_name]["anchor"] = Vector2(float(anchor_data[0]), float(anchor_data[1]))
			loaded_count += 1
	return loaded_count


func register_sprite_sheet(
	effect_name: String, texture: Texture2D, frame_size: Vector2i,
	frame_count: int, fps := 24.0, pixel_size := 0.018, loop := false
) -> bool:
	if texture == null or frame_size.x <= 0 or frame_size.y <= 0 or frame_count <= 0 or fps <= 0.0:
		return false
	if texture.get_width() % frame_size.x != 0 or texture.get_height() % frame_size.y != 0:
		return false
	var columns := texture.get_width() / frame_size.x
	var rows := texture.get_height() / frame_size.y
	if frame_count > columns * rows:
		return false
	var frames := SpriteFrames.new()
	frames.add_animation("effect")
	frames.set_animation_speed("effect", fps)
	frames.set_animation_loop("effect", loop)
	for index in frame_count:
		var frame := AtlasTexture.new()
		frame.atlas = texture
		frame.region = Rect2(
			float((index % columns) * frame_size.x),
			float((index / columns) * frame_size.y),
			float(frame_size.x), float(frame_size.y))
		frames.add_frame("effect", frame)
	_sprite_effects[effect_name] = {
		"frames": frames, "pixel_size": pixel_size, "loop": loop,
		"frame_size": Vector2(frame_size), "anchor": Vector2(0.5, 0.5),
	}
	return true


## 技能特效目錄用：查某個 key 是否已成功註冊（素材缺失時讓上層保留 fallback）。
func has_effect(effect_name: String) -> bool:
	return _sprite_effects.has(effect_name)


## 取得 manifest 記錄的錨點；沒記錄時用精靈中心。
func get_effect_anchor(effect_name: String) -> Vector2:
	var data: Dictionary = _sprite_effects.get(effect_name, {})
	if data.is_empty():
		return Vector2(0.5, 0.5)
	return data.get("anchor", Vector2(0.5, 0.5)) as Vector2


## 供投射物等持續性節點借用已註冊的 frames（避免重複解析 manifest）。
func get_effect_frames(effect_name: String) -> SpriteFrames:
	var data: Dictionary = _sprite_effects.get(effect_name, {})
	if data.is_empty():
		return null
	return data.get("frames", null) as SpriteFrames


## 取得特效單幀尺寸；場景氛圍全屏鋪設時據此縮放到視口。
func get_effect_frame_size(effect_name: String) -> Vector2:
	var data: Dictionary = _sprite_effects.get(effect_name, {})
	if data.is_empty():
		return Vector2.ZERO
	return data.get("frame_size", Vector2.ZERO) as Vector2


func play_sprite_effect(
	effect_name: String, world: Vector2, scale := 1.0,
	tint := Color.WHITE, rotation := 0.0, anchor := Vector2(0.5, 0.5)
) -> AnimatedSprite2D:
	var data: Dictionary = _sprite_effects.get(effect_name, {})
	if data.is_empty():
		return null
	var world_node := get_tree().current_scene
	if world_node == null:
		return null
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = data["frames"]
	sprite.animation = "effect"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(maxf(scale, 0.01), maxf(scale, 0.01))
	sprite.rotation = rotation
	sprite.modulate = tint
	## pixel_size 是 3D 世界尺度；2D 下映射成約 64px 基準縮放
	var px := float(data["pixel_size"])
	sprite.scale *= clampf(px / 0.018, 0.2, 3.0)
	world_node.add_child(sprite)
	## anchor 補償：精靈中心預設在 (0.5,0.5)；地面錨定特效（如 holy_impact 0.5,0.86）
	## 需把精靈上移，讓圖內錨點而不是中心對齊 world 座標。
	var frame_size: Vector2 = data.get("frame_size", Vector2.ZERO)
	if frame_size != Vector2.ZERO:
		var shift := Vector2(0.5, 0.5) - anchor
		sprite.global_position = Iso.view_pos(world) + shift * frame_size * sprite.scale.x
	else:
		sprite.global_position = Iso.view_pos(world)
	if not bool(data["loop"]):
		sprite.animation_finished.connect(sprite.queue_free)
	sprite.play("effect")
	return sprite


## ---- canvas_item shaders（2D 版）--------------------------------------
const FLASH_SHADER := """
shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 tint : source_color = vec4(1.0, 0.95, 0.75, 1.0);
uniform float progress = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float core = pow(1.0 - smoothstep(0.0, 0.34, radius), 2.0);
	float angle = atan(p.y, p.x);
	float spikes = pow(abs(cos(angle * 2.0)), 26.0) * (1.0 - smoothstep(0.05, 1.0, radius));
	COLOR = vec4(tint.rgb, clamp(core * 0.85 + spikes, 0.0, 1.0) * (1.0 - progress) * tint.a);
}
"""

const RING_SHADER := """
shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.5, 1.0);
uniform float progress = 0.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float edge = mix(0.05, 0.82, progress);
	float ring = 1.0 - smoothstep(0.0, 0.26, abs(radius - edge));
	COLOR = vec4(tint.rgb, ring * (1.0 - progress * 0.7) * tint.a);
}
"""

const ARC_SHADER := """
shader_type canvas_item;
render_mode blend_add, unshaded;
uniform vec4 tint : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform float progress = 0.0;
uniform float half_angle = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float angle = abs(atan(p.x, p.y));
	float inside = smoothstep(half_angle, half_angle * 0.70, angle);
	float radial = smoothstep(0.08, 0.30, radius) * (1.0 - smoothstep(0.80, 1.0, radius));
	COLOR = vec4(tint.rgb, radial * inside * (1.0 - progress) * tint.a * 1.5);
}
"""


func arc(origin: Vector2, dir: Vector2, radius: float, spread: float) -> void:
	## 近戰扇形刀光。2D 下 dir 是 world 方向，轉到螢幕角度供整圖特效使用。
	var screen_dir := Iso.to_screen(dir) - Iso.to_screen(Vector2.ZERO)
	var projected_angle := screen_dir.angle()
	if play_sprite_effect("slash", origin, 1.0, Color.WHITE, projected_angle) != null:
		return
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = ARC_SHADER
	material.shader = shader
	material.set_shader_parameter("tint", Color(1.0, 0.97, 0.86))
	material.set_shader_parameter("half_angle", spread * 0.5)

	var quad := ColorRect.new()
	quad.color = Color.WHITE
	quad.size = Vector2(radius * 2.0, radius * 2.0) * 32.0
	quad.material = material
	var pivot := Node2D.new()
	pivot.rotation = screen_dir.angle()
	pivot.add_child(quad)
	quad.position = -quad.size * 0.5
	_add_to_world(pivot, origin)

	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		material.set_shader_parameter("progress", value), 0.0, 1.0, 0.24)
	tween.tween_callback(pivot.queue_free)


func muzzle(origin: Vector2, dir: Vector2, color := Color(1.0, 0.92, 0.62)) -> void:
	var flat := dir.normalized() if dir.length() > 0.01 else Vector2(0, -1)
	var position := origin + flat * 0.85
	if play_sprite_effect("muzzle_flash", position, 1.0, color) != null:
		return
	_quad(position, 0.35, 1.0, 0.11, color, FLASH_SHADER)
	## 3D 點光在 2D 用短暫亮點代替
	var glow := PointLight2D.new()
	var tex := _radial_texture()
	glow.texture = tex
	glow.color = color
	glow.energy = 1.6
	glow.texture_scale = 0.5
	add_child(glow)
	glow.global_position = Iso.view_pos(position)
	var tween := create_tween()
	tween.tween_property(glow, "energy", 0.0, 0.12)
	tween.tween_callback(glow.queue_free)


func impact(world: Vector2, color := Color(1.0, 0.85, 0.5), strength := 1.0) -> void:
	if play_sprite_effect("hit", world, strength, color) != null:
		return
	_quad(world, 0.6 * strength, 2.6 * strength, 0.22, color, RING_SHADER)
	_quad(world, 0.35 * strength, 1.0 * strength, 0.12, color, FLASH_SHADER)
	spark(world, color, int(9 * strength))


func spark(world: Vector2, color := Color(1.0, 0.85, 0.5), amount := 8) -> void:
	var particles := CPUParticles2D.new()
	particles.amount = maxi(amount, 2)
	particles.lifetime = 0.35
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.initial_velocity_min = 60.0
	particles.initial_velocity_max = 160.0
	particles.gravity = Vector2(0, 280.0)
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.6
	particles.color = color
	_add_to_world(particles, world)
	get_tree().create_timer(1.0).timeout.connect(particles.queue_free)


## ---- E-10（ADR-006 D-7）：閃光收斂到單一入口 -----------------------------
## 全專案只有這一個地方決定「閃多亮」。呼叫端一律走 `flash_node()`：
##   hero.gd → `Fx.flash_node(self)`（Node2D 的 modulate 會乘算傳染給子孫，
##               一次覆蓋 body ＋ 武器覆蓋層 ＋ 8 個裝扮層）
##   enemy.gd → `Fx.flash_node(_sprite)`／guard_soldier.gd → `Fx.flash_node(self, 0.1)`
##   HeroRig.flash() 保留簽名但改薄轉發（ADR-005 I-22 公開面凍結）
## 峰值唯一來源是 `flash_scale`（0.0 = 閃光關）：設 0 時**連 tween 都不建**。
## 由 Access（S7-01）寫入；Access 還不存在時本欄位預設 1.0，本檔可獨立運作。
var flash_scale := 1.0

const FLASH_PEAK_DEFAULT := 2.4
## 同一節點的最短閃光間隔（秒）。連擊時 moduate 不再互相覆寫（見 03 章 §7.1 債-08）。
const FLASH_MIN_INTERVAL := 0.33

## 實際套用閃光的次數（探針用：不讀私有欄位也能驗「有沒有閃」）。
var flash_calls := 0

var _flash_last_msec: Dictionary = {}


## 峰值只從 flash_scale 來：0.0 → 白（＝不閃）；1.0 → Color(2.4,2.4,2.4)；中間線性。
func flash_peak() -> Color:
	if flash_scale <= 0.01:
		return Color.WHITE
	var v: float = 1.0 + (FLASH_PEAK_DEFAULT - 1.0) * clampf(flash_scale, 0.0, 1.0)
	return Color(v, v, v)


## 節點閃光唯一入口。duration 是總時長（前 25% 升到峰值、後 75% 落回白）。
func flash_node(node: CanvasItem, duration := 0.16) -> void:
	if node == null or not is_instance_valid(node):
		return
	var peak := flash_peak()
	if peak == Color.WHITE:
		return
	var now := Time.get_ticks_msec()
	var id := node.get_instance_id()
	var last: int = int(_flash_last_msec.get(id, -1000000000))
	if now - last < int(FLASH_MIN_INTERVAL * 1000.0):
		return
	_flash_last_msec[id] = now
	flash_calls += 1
	var prev: Variant = null
	if node.has_meta("_flash_tween"):
		prev = node.get_meta("_flash_tween")
	if prev != null and prev is Tween and (prev as Tween).is_valid():
		(prev as Tween).kill()
	node.modulate = Color.WHITE
	var tween := node.create_tween()
	tween.tween_property(node, "modulate", peak, duration * 0.25)
	tween.tween_property(node, "modulate", Color.WHITE, duration * 0.75)
	node.set_meta("_flash_tween", tween)


## 探針用：清掉節流記錄並歸零計數（避免跨測試互相影響）。
func reset_flash_throttle() -> void:
	_flash_last_msec.clear()
	flash_calls = 0


## 舊入口（保留以維持 I-22 公開面）。等價於 flash_node，峰值同樣只看 flash_scale。
func flash(sprite: Sprite2D) -> void:
	flash_node(sprite)


func _quad(world: Vector2, start_scale: float, end_scale: float, duration: float, color: Color, code: String) -> void:
	var world_node := get_tree().current_scene
	if world_node == null:
		return
	var shader := Shader.new()
	shader.code = code
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", color)
	var quad := ColorRect.new()
	quad.color = Color.WHITE
	quad.size = Vector2(96, 96)
	quad.material = material
	quad.position = -quad.size * 0.5
	var pivot := Node2D.new()
	pivot.scale = Vector2(start_scale, start_scale)
	pivot.add_child(quad)
	world_node.add_child(pivot)
	pivot.global_position = Iso.view_pos(world)
	pivot.z_index = 40

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_method(func(value: float) -> void:
		material.set_shader_parameter("progress", value), 0.0, 1.0, duration)
	tween.tween_property(pivot, "scale", Vector2(end_scale, end_scale), duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(pivot.queue_free)


func _add_to_world(node: Node2D, world: Vector2) -> void:
	var world_node := get_tree().current_scene
	if world_node == null:
		return
	world_node.add_child(node)
	node.global_position = Iso.view_pos(world)
	node.z_index = 35


func _radial_texture() -> Texture2D:
	## 生成一張 64×64 徑向渐变貼圖供 PointLight2D 使用（快取）。
	if _glow_tex != null:
		return _glow_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var center := Vector2(32, 32)
	for y in 64:
		for x in 64:
			var d := Vector2(x, y).distance_to(center) / 32.0
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex


var _glow_tex: Texture2D
