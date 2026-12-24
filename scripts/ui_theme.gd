extends Node
## 主題像素 UI 樣式中心（autoload: UiTheme）。
## 從 assets/ui/manifest.json 讀取九宮格邊距，統一提供面板、按鈕、血條、字型。
## 只負責外觀；不修改任何戰鬥數值或既有面板 API。

const UI_DIR := "res://assets/ui/"
const MANIFEST_PATH := "res://assets/ui/manifest.json"
## 字體層級：四個 key 目前全走已入庫的 Noto（OFL）。
## 像素 UI 文字暫不啟用（上游 FusionPixel / ArkPixel 12px 產物為 .otf、啟用會與
## docs/studio/03-accessibility-spec.md §4 I-05「像素字只 12/24/36」衝突，
## 見 S7-11 決策記錄 ②）；hud / ui 兩層改走像素字屬 P3 再議項——
## 屆時要先對齊 assets/fonts/ 的落盤檔名與本表兩端，再動這裡。
const FONT_FILES := {
	"hud": "res://assets/fonts/NotoSansTC-Variable.ttf",
	"ui": "res://assets/fonts/NotoSansTC-Variable.ttf",
	"body": "res://assets/fonts/NotoSansTC-Variable.ttf",
	"title": "res://assets/fonts/NotoSerifTC-Variable.ttf",
}
const FONT_FALLBACK := "res://assets/fonts/NotoSansTC-Variable.ttf"

const COLOR := {
	"void": Color("#090E13"),
	"night": Color("#17212B"),
	"slate": Color("#25333E"),
	"slate_hi": Color("#34434B"),
	"steel": Color("#4B5F68"),
	"cyan_dk": Color("#2F5C5C"),
	"cyan": Color("#4D8280"),
	"cyan_hi": Color("#72B2AC"),
	"ice": Color("#A5D7D8"),
	"ice_hi": Color("#D6F0F0"),
	"moss": Color("#52624E"),
	"gold_dk": Color("#7A6238"),
	"gold": Color("#B79A60"),
	"gold_hi": Color("#E0C68A"),
	"text": Color("#E4ECEF"),
	"muted": Color("#9FB3C8"),
	"danger": Color("#C86A54"),
	"violet": Color("#7E6098"),
}

var _manifest: Dictionary = {}
var _textures: Dictionary = {}
var _styles: Dictionary = {}
var _fonts: Dictionary = {}
var _theme: Theme


func _ready() -> void:
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			_manifest = parsed.get("textures", {})
	else:
		push_warning("[UiTheme] 找不到 %s，使用預設九宮格邊距" % MANIFEST_PATH)
	_theme = _build_theme()


func texture(name: String) -> Texture2D:
	if _textures.has(name):
		return _textures[name]
	var path := UI_DIR + name
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		push_warning("[UiTheme] 貼圖載入失敗：%s" % path)
		return null
	_textures[name] = tex
	return tex


## 立繪 A 方向（硬邊限色像素）素材鏈：半身用於對話／英雄資訊，全身用於章節與勝利演出。
## 缺檔案時逐級回退，全部缺失回傳 null，由呼叫端決定是否隱藏。
const HERO_HALF_ART := [
	"res://assets/ui/hero_portrait_cutout_pixel.png",
	"res://assets/ui/hero_portrait_cutout.png",
	"res://assets/ui/hero_portrait_story.jpg",
]
const HERO_FULL_ART := [
	"res://assets/ui/hero_promo_cutout_pixel.png",
	"res://assets/ui/hero_promo_cutout.png",
	"res://assets/ui/hero_promo.jpg",
]


func hero_art(half_body: bool) -> Texture2D:
	var chain: Array = HERO_HALF_ART if half_body else HERO_FULL_ART
	for path in chain:
		if not ResourceLoader.exists(path):
			continue
		var tex: Texture2D = load(path) as Texture2D
		if tex != null:
			return tex
	return null


func hero_art_path(half_body: bool) -> String:
	var chain: Array = HERO_HALF_ART if half_body else HERO_FULL_ART
	for path in chain:
		if ResourceLoader.exists(path):
			return path
	return ""


func _margin_of(name: String, default: Array = [8, 8, 8, 8]) -> Array:
	var entry: Dictionary = _manifest.get(name, {})
	var m: Variant = entry.get("margin", null)
	if m is Array and m.size() == 4:
		return m
	return default


func _make_style(name: String, default_margin: Array = [16, 16, 16, 16],
		expand: float = 0.0) -> StyleBoxTexture:
	var key := "%s|%.2f" % [name, expand]
	if _styles.has(key):
		return _styles[key]
	var sb := StyleBoxTexture.new()
	sb.texture = texture(name)
	var m := _margin_of(name, default_margin)
	sb.set_texture_margin(SIDE_LEFT, float(m[0]))
	sb.set_texture_margin(SIDE_TOP, float(m[1]))
	sb.set_texture_margin(SIDE_RIGHT, float(m[2]))
	sb.set_texture_margin(SIDE_BOTTOM, float(m[3]))
	if expand != 0.0:
		sb.set_expand_margin_all(expand)
	# STRETCH：四角碎花固定在 margin 內，只拉伸中段暗噪點；
	# 素材端已清除 margin 外的亮色像素，因此不會拉出金色直線。
	sb.set_h_axis_stretch_mode(StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH)
	sb.set_v_axis_stretch_mode(StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH)
	_styles[key] = sb
	return sb


func panel() -> StyleBoxTexture:
	return _make_style("panel.png", [20, 20, 20, 20], -8.0)


func panel_inset() -> StyleBoxTexture:
	return _make_style("panel_inset.png", [16, 16, 16, 16], -4.0)


func card() -> StyleBoxTexture:
	return _make_style("card_frame.png", [28, 28, 28, 28], -8.0)


func dialogue() -> StyleBoxTexture:
	return _make_style("dialogue.png", [28, 20, 28, 20], -8.0)


func divider() -> StyleBoxTexture:
	return _make_style("divider.png", [24, 4, 24, 4], 0.0)


func button_normal() -> StyleBoxTexture:
	return _make_style("btn_normal.png", [16, 16, 16, 16], -16.0)


func button_hover() -> StyleBoxTexture:
	return _make_style("btn_hover.png", [16, 16, 16, 16], -16.0)


func button_pressed() -> StyleBoxTexture:
	return _make_style("btn_pressed.png", [16, 16, 16, 16], -16.0)


func button_disabled() -> StyleBoxTexture:
	return _make_style("btn_disabled.png", [16, 16, 16, 16], -16.0)


func bar_frame() -> StyleBoxTexture:
	return _make_style("bar_frame.png", [8, 8, 8, 8], -8.0)


func bar_fill(kind: String = "crystal") -> StyleBoxTexture:
	var sb := _make_style("bar_fill_%s.png" % kind, [6, 2, 6, 2], -4.0)
	sb.set_h_axis_stretch_mode(StyleBoxTexture.AXIS_STRETCH_MODE_TILE)
	return sb


func theme() -> Theme:
	return _theme


## 面板內標籤：沿用 root.theme 的預設字體，只覆寫字級與顏色（與舊各面板 _label 行為一致）。
func panel_label(text: String, size: int, color: Color, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func centered_label(text: String, size: int, color: Color) -> Label:
	return panel_label(text, size, color, true)


## 取得分層字體；指定檔缺席時降級到 FONT_FALLBACK 並 push_warning（缺檔要看得見，不再靜默）。
func font(kind: String = "ui") -> Font:
	if _fonts.has(kind):
		return _fonts[kind]
	var path := String(FONT_FILES.get(kind, FONT_FALLBACK))
	if not FileAccess.file_exists(path):
		push_warning("[UiTheme] 字體檔缺檔：%s（kind=%s）→ 降級 %s" % [path, kind, FONT_FALLBACK])
		path = FONT_FALLBACK
	var loaded := load(path) as Font
	if loaded is FontFile:
		# 像素字不開抗鋸齒與次像素定位，避免 12px 字骨被糊掉。
		loaded.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		loaded.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		loaded.hinting = TextServer.HINTING_NONE
		loaded.force_autohinter = true
	_fonts[kind] = loaded
	return loaded


func _build_theme() -> Theme:
	var t := Theme.new()
	var ui_font: Font = font("ui")
	if ui_font != null:
		t.default_font = ui_font
	t.default_font_size = 19
	t.set_color("font_color", "Label", COLOR["text"])
	t.set_color("font_color", "Button", COLOR["gold_hi"])
	t.set_color("font_hover_color", "Button", COLOR["ice_hi"])
	t.set_color("font_pressed_color", "Button", COLOR["text"])
	t.set_color("font_disabled_color", "Button", COLOR["slate_hi"])
	t.set_color("font_outline_color", "Label", COLOR["void"])
	t.set_constant("outline_size", "Label", 1)
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_stylebox("normal", "Button", button_normal())
	t.set_stylebox("hover", "Button", button_hover())
	t.set_stylebox("pressed", "Button", button_pressed())
	t.set_stylebox("disabled", "Button", button_disabled())
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("background", "ProgressBar", panel_inset())
	t.set_stylebox("fill", "ProgressBar", bar_fill("crystal"))
	return t


## 對單一按鈕套用四態像素外框（保留既有字級／文字／font_color 覆寫）。
func style_button(button: Button, font_color: Color = COLOR["gold_hi"], kind: String = "ui") -> void:
	button.add_theme_font_override("font", font(kind))
	button.add_theme_stylebox_override("normal", button_normal())
	button.add_theme_stylebox_override("hover", button_hover())
	button.add_theme_stylebox_override("pressed", button_pressed())
	button.add_theme_stylebox_override("disabled", button_disabled())
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", COLOR["ice_hi"])
	button.add_theme_color_override("font_pressed_color", COLOR["text"])
	button.add_theme_color_override("font_disabled_color", COLOR["slate_hi"])


## 建立像素血條；kind = crystal / hp / xp / boss / shield。
func make_bar(kind: String, width: float, height: float = 18.0) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(width, height)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", bar_frame())
	bar.add_theme_stylebox_override("fill", bar_fill(kind))
	return bar


func make_label(text: String, size: int = 19, color: Color = COLOR["text"],
		kind: String = "ui") -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font(kind))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func make_button(text: String, min_size: Vector2 = Vector2(220, 52),
		font_color: Color = COLOR["gold_hi"], kind: String = "ui") -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", 24)
	style_button(button, font_color, kind)
	return button
