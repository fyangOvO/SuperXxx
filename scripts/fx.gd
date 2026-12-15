extends Node
## 程式化的打擊回饋：槍口閃光、命中衝擊環、火花、受擊閃白。不需要任何貼圖素材。

const FLASH_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;

uniform vec4 tint : source_color = vec4(1.0, 0.95, 0.75, 1.0);
uniform float progress = 0.0;

	void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float core = pow(1.0 - smoothstep(0.0, 0.34, radius), 2.0);
	float angle = atan(p.y, p.x);
	float spikes = pow(abs(cos(angle * 2.0)), 26.0) * (1.0 - smoothstep(0.05, 1.0, radius));
	ALBEDO = tint.rgb;
	ALPHA = clamp(core * 0.85 + spikes, 0.0, 1.0) * (1.0 - progress) * tint.a;
}
"""

const RING_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 tint : source_color = vec4(1.0, 0.85, 0.5, 1.0);
uniform float progress = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float edge = mix(0.05, 0.82, progress);
	float ring = 1.0 - smoothstep(0.0, 0.26, abs(radius - edge));
	ALBEDO = tint.rgb;
	ALPHA = ring * (1.0 - progress * 0.7) * tint.a;
}
"""


const ARC_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 tint : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform float progress = 0.0;
uniform float half_angle = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float angle = abs(atan(p.x, p.y));
	float inside = smoothstep(half_angle, half_angle * 0.70, angle);
	float radial = smoothstep(0.08, 0.30, radius) * (1.0 - smoothstep(0.80, 1.0, radius));
	ALBEDO = tint.rgb;
	ALPHA = radial * inside * (1.0 - progress) * tint.a * 1.5;
}
"""


func arc(origin: Vector3, dir: Vector3, radius: float, spread: float) -> void:
	## 近戰扇形刀光：貼在地面掃過去的亮弧，不遮住角色。
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = ARC_SHADER
	material.shader = shader
	material.set_shader_parameter("tint", Color(1.0, 0.97, 0.86))
	material.set_shader_parameter("half_angle", spread * 0.5)

	var plane := PlaneMesh.new()
	plane.orientation = PlaneMesh.FACE_Y
	plane.size = Vector2(radius * 2.0, radius * 2.0)

	var mesh := MeshInstance3D.new()
	mesh.mesh = plane
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pivot := Node3D.new()
	pivot.rotation.y = atan2(dir.x, dir.z)
	pivot.add_child(mesh)
	_add_to_world(pivot, origin)

	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		material.set_shader_parameter("progress", value), 0.0, 1.0, 0.24)
	tween.tween_callback(pivot.queue_free)


func muzzle(origin: Vector3, dir: Vector3, color := Color(1.0, 0.92, 0.62)) -> void:
	## 槍口閃光：投射物出膛的位置炸出四角星芒，讓射擊有起點。
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length() < 0.01:
		flat = Vector3(0.0, 0.0, 1.0)
	var position := origin + Vector3(0, 0.30, 0) + flat.normalized() * 0.85
	_quad(position, 0.35, 1.0, 0.11, color, FLASH_SHADER)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.6
	light.omni_range = 4.5
	_add_to_world(light, position)
	var tween := create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.12)
	tween.tween_callback(light.queue_free)


func impact(position: Vector3, color := Color(1.0, 0.85, 0.5), strength := 1.0) -> void:
	## 命中衝擊：一圈向外擴散的亮環 + 中央閃光，遠看也抓得到。
	_quad(position, 0.6 * strength, 2.6 * strength, 0.22, color, RING_SHADER)
	_quad(position, 0.35 * strength, 1.0 * strength, 0.12, color, FLASH_SHADER)
	spark(position, color, int(9 * strength))


func spark(position: Vector3, color := Color(1.0, 0.85, 0.5), amount := 8) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.0

	var quad := QuadMesh.new()
	quad.size = Vector2(0.2, 0.2)
	quad.material = material

	var particles := CPUParticles3D.new()
	particles.mesh = quad
	particles.amount = maxi(amount, 2)
	particles.lifetime = 0.35
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.initial_velocity_min = 3.5
	particles.initial_velocity_max = 8.0
	particles.gravity = Vector3(0, -14.0, 0)
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.6
	_add_to_world(particles, position)
	get_tree().create_timer(1.0).timeout.connect(particles.queue_free)


func flash(sprite: Sprite3D) -> void:
	if sprite == null:
		return
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(2.2, 2.2, 2.2), 0.04)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.14)


func _quad(position: Vector3, start_scale: float, end_scale: float, duration: float, color: Color, code: String) -> void:
	var world := get_tree().current_scene
	if world == null:
		return

	var shader := Shader.new()
	shader.code = code
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", color)

	var mesh := MeshInstance3D.new()
	mesh.mesh = QuadMesh.new()
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pivot := Node3D.new()
	pivot.scale = Vector3.ONE * start_scale
	world.add_child(pivot)
	pivot.global_position = position
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		pivot.look_at(camera.global_position, Vector3.UP)
	pivot.add_child(mesh)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_method(func(value: float) -> void:
		material.set_shader_parameter("progress", value), 0.0, 1.0, duration)
	tween.tween_property(pivot, "scale", Vector3.ONE * end_scale, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(pivot.queue_free)


func _add_to_world(node: Node3D, position: Vector3) -> void:
	var world := get_tree().current_scene
	if world == null:
		return
	world.add_child(node)
	node.global_position = position
