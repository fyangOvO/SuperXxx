extends CanvasLayer
## 集中式像素轉場（autoload: UiTrans）。
## 以 canvas_item shader 做碎塊溶解／像素擦拭／淡入淡出，呼應特效的凌亂像素簇。
## process_mode = ALWAYS，暫停時仍能轉場。

const SHADER := """
shader_type canvas_item;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(0.035, 0.055, 0.080, 1.0);
uniform float cell_size = 10.0;
uniform int mode = 0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 block = floor(FRAGCOORD.xy / cell_size);
	float n = hash21(block);
	float mask = 0.0;
	if (mode == 0) {
		// 碎塊溶解：隨機像素簇逐塊浮現
		mask = step(n, progress);
	} else if (mode == 1) {
		// 像素擦拭：帶抖動的前緣
		float t = SCREEN_UV.x + (n - 0.5) * 0.10;
		mask = step(t, progress);
	} else {
		mask = progress;
	}
	vec3 col = tint_color.rgb;
	if (mode != 2 && mask > 0.5 && n > progress - 0.06) {
		col = vec3(0.45, 0.75, 0.74); // 冷青溶邊
	}
	COLOR = vec4(col, mask * tint_color.a);
}
"""

var _rect: ColorRect
var _mat: ShaderMaterial
var _busy := false


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shader := Shader.new()
	shader.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.material = _mat
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.visible = false
	add_child(_rect)


func is_busy() -> bool:
	return _busy


func _set_mode(kind: String) -> void:
	_mat.set_shader_parameter("mode", 0 if kind == "dissolve" else (1 if kind == "wipe" else 2))
	_mat.set_shader_parameter("cell_size", 10.0 if kind != "fade" else 4.0)


## 覆蓋畫面（progress 0 → 1）。
func cover(kind := "dissolve", duration := 0.42) -> void:
	if _busy:
		return
	_busy = true
	_set_mode(kind)
	_rect.visible = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_mat.set_shader_parameter("progress", 0.0)
	var tw := create_tween()
	tw.tween_method(_set_progress, 0.0, 1.0, duration).set_ease(Tween.EASE_IN_OUT)


## 揭開畫面（progress 1 → 0）。
func uncover(kind := "dissolve", duration := 0.42) -> void:
	if not _rect.visible:
		_busy = false
		return
	_busy = true
	_set_mode(kind)
	_mat.set_shader_parameter("progress", 1.0)
	var tw := create_tween()
	tw.tween_method(_set_progress, 1.0, 0.0, duration).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(_finish)


func _set_progress(p: float) -> void:
	_mat.set_shader_parameter("progress", p)


func _finish() -> void:
	_rect.visible = false
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


## 轉場到另一場景：溶解覆蓋 → 換場 → 溶解揭開。
func transition_to(scene_path: String, kind := "dissolve") -> void:
	if _busy:
		return
	cover(kind, 0.38)
	await get_tree().create_timer(0.40).timeout
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("[UiTrans] 換場失敗：%s (%d)" % [scene_path, err])
		_finish()
		return
	await get_tree().process_frame
	uncover(kind, 0.42)
