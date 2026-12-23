class_name PixelLabel
extends Control
## 12px 二值點陣標題：從 pixel_font_atlas 逐字繪製，整數倍放大不糊邊。
## 用舊金主色＋冰藍偏移光＋暗影，做出封面／章節的奇幻字樣。

const ATLAS_PATHS := {
	"body": "res://assets/ui/pixel_font_atlas.png",
	"title": "res://assets/ui/pixel_title_atlas.png",
}
const MAP_PATHS := {
	"body": "res://assets/ui/pixel_font_atlas.json",
	"title": "res://assets/ui/pixel_title_atlas.json",
}

@export_enum("body", "title") var atlas_variant: String = "body":
	set(value):
		atlas_variant = value if ATLAS_PATHS.has(value) else "body"
		if is_inside_tree():
			_load_atlas()
@export var text: String = "":
	set(value):
		text = value
		queue_redraw()
		update_minimum_size()
@export_range(1, 8, 1) var pixel_scale: int = 3:
	set(value):
		pixel_scale = maxi(1, value)
		queue_redraw()
		update_minimum_size()
@export var tint: Color = Color("#E0C68A")
@export var glow_color: Color = Color("#72B2AC")
@export var glow_strength: float = 0.55

var _atlas: Texture2D
var _glyphs: Dictionary = {}
var _cell: int = 12
var _cols: int = 32


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_load_atlas()


func _load_atlas() -> void:
	_atlas = load(String(ATLAS_PATHS.get(atlas_variant, ATLAS_PATHS["body"]))) as Texture2D
	var file := FileAccess.open(String(MAP_PATHS.get(atlas_variant, MAP_PATHS["body"])), FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			_cell = int(parsed.get("cell", 12))
			_cols = int(parsed.get("cols", 32))
			_glyphs = parsed.get("glyphs", {})
	queue_redraw()
	update_minimum_size()


func set_title(value: String) -> void:
	text = value


func _get_minimum_size() -> Vector2:
	var lines := text.split("\n")
	var widest := 0
	for line in lines:
		var width := 0
		for ch in line:
			width += (7 if ch == " " else _cell) * pixel_scale
		widest = maxi(widest, width)
	# 預留 1 個 pixel_scale 的內邊距，讓陰影／冰藍偏移光不被容器裁切
	var pad := pixel_scale
	return Vector2(widest + pad * 2, maxi(1, lines.size()) * _cell * pixel_scale + pad * 2)


func _draw() -> void:
	if _atlas == null or _glyphs.is_empty():
		return
	var pad := Vector2(pixel_scale, pixel_scale)
	_draw_pass(pad + Vector2(pixel_scale, pixel_scale), Color(0, 0, 0, 0.88))
	if glow_strength > 0.0:
		var glow := glow_color
		glow.a *= glow_strength
		_draw_pass(pad + Vector2(-pixel_scale, 0), glow)
	_draw_pass(pad + Vector2(0, -pixel_scale), Color(0.48, 0.36, 0.20, 0.85))
	_draw_pass(pad, tint)


func _draw_pass(offset: Vector2, color: Color) -> void:
	var x := 0
	var y := 0
	for ch in text:
		if ch == "\n":
			x = 0
			y += _cell * pixel_scale
			continue
		if ch == " ":
			x += 7 * pixel_scale
			continue
		var entry: Variant = _glyphs.get(ch, null)
		if entry is Array and entry.size() >= 2:
			var col := int(entry[0])
			var row := int(entry[1])
			var src := Rect2(col * _cell, row * _cell, _cell, _cell)
			var dst := Rect2(Vector2(x, y) + offset, Vector2(_cell * pixel_scale, _cell * pixel_scale))
			draw_texture_rect_region(_atlas, dst, src, color)
		x += _cell * pixel_scale
