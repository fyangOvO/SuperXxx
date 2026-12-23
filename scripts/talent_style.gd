class_name TalentStyle
extends RefCounted
## 天賦星盤視覺主題：素材路徑、九宮格樣式、色盤與節點貼圖選擇。
## 只負責外觀資源；數值與存檔仍由 TalentTree / Meta 管理。

const DIR := "res://assets/ui/talent/"

const C := {
	"void": Color("#070B10"),
	"panel": Color("#0D161F"),
	"panel_hi": Color("#13202B"),
	"inset": Color("#0A121A"),
	"line": Color("#22323F"),
	"line_hi": Color("#3C5360"),
	"slate": Color("#1D2B36"),
	"slate_hi": Color("#2A3D4A"),
	"steel": Color("#4B5F68"),
	"muted": Color("#7E93A3"),
	"muted_hi": Color("#9FB3C8"),
	"text": Color("#E4ECEF"),
	"text_dim": Color("#A9BCCB"),
	"gold_dk": Color("#6E5026"),
	"gold": Color("#A57C3C"),
	"gold_hi": Color("#D9B36C"),
	"gold_pale": Color("#F6E6BE"),
	"ice_dk": Color("#25506E"),
	"ice": Color("#4C8FB8"),
	"ice_hi": Color("#8FD8F2"),
	"ice_pale": Color("#E6FAFF"),
	"cyan": Color("#6FE0D6"),
	"cyan_pale": Color("#D8FFFA"),
	"mint": Color("#7EDB8F"),
	"violet": Color("#B08CE0"),
	"danger": Color("#E2705A"),
	"danger_hi": Color("#F4A288"),
	"success": Color("#7EDB8F"),
}

const OVERLAY_SIZES := {"normal": 64, "trunk": 64, "key": 72, "increment": 72, "core": 144}
const NODE_SIZES := {"core": 144, "trunk": 64, "normal": 48, "key": 72, "increment": 72, "default": 48}
const KIND_NAMES := {
	"core": "水晶核心",
	"trunk": "主幹節點",
	"normal": "晶石節點",
	"key": "關鍵節點",
	"increment": "增量樞紐",
}

## 英雄樹四個視覺分區各有專屬素材家族（badge_stat/act/pass/mast、node_*_{stat,act,pass,mast}_*.png）
const SPRITE_FAMILY := {
	"stat": "stat", "act": "act", "pass": "pass", "mast": "mast",
}
const KNOWN_FAMILIES := [
	"core", "tower", "defense", "resonance", "harvest",
	"stat", "act", "pass", "mast",
]
## 中央核心貼圖（水晶＝多面水晶；英雄＝盾徽＋守晶之劍）
const CORE_TEX := {
	"crystal": "core_crystal.png",
	"hero": "hero_core.png",
}
## 英雄星盤的節點類型名稱
const HERO_KIND_NAMES := {
	"core": "英雄紋章",
	"trunk": "主幹節點",
	"normal": "符文節點",
	"key": "關鍵節點",
	"increment": "增量樞紐",
}

static var _tex: Dictionary = {}
static var _box: Dictionary = {}

static func clear_cache() -> void:
	_tex.clear()
	_box.clear()

static func tex(file_name: String) -> Texture2D:
	if _tex.has(file_name):
		return _tex[file_name]
	var path := DIR + file_name
	var loaded: Texture2D = null
	if ResourceLoader.exists(path):
		loaded = load(path) as Texture2D
	if loaded == null:
		push_warning("[TalentStyle] 缺少素材：%s" % path)
	_tex[file_name] = loaded
	return loaded

static func box(file_name: String, margins: Array) -> StyleBoxTexture:
	var key := "%s|%s" % [file_name, str(margins)]
	if _box.has(key):
		return _box[key]
	var sb := StyleBoxTexture.new()
	sb.texture = tex(file_name)
	sb.set_texture_margin(SIDE_LEFT, float(margins[0]))
	sb.set_texture_margin(SIDE_TOP, float(margins[1]))
	sb.set_texture_margin(SIDE_RIGHT, float(margins[2]))
	sb.set_texture_margin(SIDE_BOTTOM, float(margins[3]))
	sb.set_content_margin(SIDE_LEFT, 12.0)
	sb.set_content_margin(SIDE_RIGHT, 12.0)
	sb.set_content_margin(SIDE_TOP, 8.0)
	sb.set_content_margin(SIDE_BOTTOM, 8.0)
	sb.set_h_axis_stretch_mode(StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH)
	sb.set_v_axis_stretch_mode(StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH)
	_box[key] = sb
	return sb

static func panel() -> StyleBoxTexture:
	return box("tpanel.png", [28, 28, 28, 28])

static func panel_inset() -> StyleBoxTexture:
	return box("tpanel_inset.png", [16, 16, 16, 16])

static func button_box(state: String) -> StyleBoxTexture:
	var sb := box("tbtn_%s.png" % state, [18, 14, 18, 14])
	return sb

static func apply_button(button: Button, font_color: Color = C["gold_pale"], font_size: int = 18, height: float = 44.0) -> void:
	button.add_theme_font_override("font", UiTheme.font("ui"))
	button.add_theme_font_size_override("font_size", font_size)
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, button_box(state))
	var empty := StyleBoxEmpty.new()
	empty.set_content_margin_all(0.0)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if button.custom_minimum_size.y < height:
		button.custom_minimum_size.y = height
	button.add_theme_color_override("font_color", font_color)
	button.add_theme_color_override("font_hover_color", C["ice_pale"])
	button.add_theme_color_override("font_pressed_color", C["text"])
	button.add_theme_color_override("font_focus_color", C["ice_pale"])
	button.add_theme_color_override("font_disabled_color", C["muted"])
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func sprite_family(branch_id: String) -> String:
	return String(SPRITE_FAMILY.get(branch_id, branch_id))

static func has_branch_sprites(branch_id: String) -> bool:
	return KNOWN_FAMILIES.has(sprite_family(branch_id))

static func core_tex(tree_id: String) -> Texture2D:
	return tex(String(CORE_TEX.get(tree_id, "core_crystal.png")))

static func node_tex(kind: String, branch_id: String, state: String, tree_id: String = "crystal") -> Texture2D:
	if kind == "core":
		return core_tex(tree_id)
	var family := sprite_family(branch_id)
	if not has_branch_sprites(family):
		family = "core"
	if kind == "increment":
		kind = "incr"
	return tex("node_%s_%s_%s.png" % [kind, family, state])

static func overlay_tex(kind: String, overlay: String) -> Texture2D:
	var size := int(OVERLAY_SIZES.get(kind, 64))
	return tex("overlay_%s_%d.png" % [overlay, 72 if size >= 72 else 64])

static func node_size(kind: String) -> float:
	return float(NODE_SIZES.get(kind, 48))

static func kind_name(kind: String, tree_id: String = "crystal") -> String:
	if tree_id == "hero":
		return String(HERO_KIND_NAMES.get(kind, "節點"))
	return String(KIND_NAMES.get(kind, "節點"))
