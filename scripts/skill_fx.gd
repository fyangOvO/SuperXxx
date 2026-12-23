extends Node
## 技能特效目錄：讀 data/skills.json，把 pixelfx 匯出的貼圖特效按 id/分組/元素播出。
## 只負責視覺，不改任何戰鬥數值；素材未註冊時回傳 null，讓呼叫端保留原有 fallback。
## 資料來源：data/skills.json + data/vfx/manifest.json（由 tools/export_pixelfx_skills.mjs 產生）。

const CATALOG_PATH := "res://data/skills.json"

var _skills: Dictionary = {}
var _by_group: Dictionary = {}
var _by_owner: Dictionary = {}


func _ready() -> void:
	load_catalog()


func load_catalog() -> int:
	if not FileAccess.file_exists(CATALOG_PATH):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SkillFx: invalid skill catalog: %s" % CATALOG_PATH)
		return 0
	var list: Variant = parsed.get("skills", [])
	if typeof(list) != TYPE_ARRAY:
		push_warning("SkillFx: catalog 'skills' must be an array")
		return 0
	## 分級條目也收進目錄，讓 SkillFx.play("tier_fire_3") 與 일반 skill id 行為一致。
	var entries: Array = (list as Array).duplicate()
	var progressions: Variant = parsed.get("progressions", [])
	if typeof(progressions) == TYPE_ARRAY:
		for p in progressions:
			if typeof(p) != TYPE_DICTIONARY:
				continue
			var tiers: Variant = p.get("tiers", [])
			if typeof(tiers) != TYPE_ARRAY:
				continue
			for t in tiers:
				if typeof(t) != TYPE_DICTIONARY:
					continue
				var entry: Dictionary = (t as Dictionary).duplicate()
				entry["group"] = "tiers"
				entry["owner"] = "hero"
				entry["element"] = p.get("element", "")
				entries.append(entry)
	list = entries
	_skills.clear()
	_by_group.clear()
	_by_owner.clear()
	for item in list:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var id := str(item.get("id", ""))
		if id.is_empty() or not Fx.has_effect(id):
			continue
		_skills[id] = item
		var group := str(item.get("group", ""))
		if not _by_group.has(group):
			_by_group[group] = []
		_by_group[group].append(id)
		var owner := str(item.get("owner", ""))
		if not _by_owner.has(owner):
			_by_owner[owner] = []
		_by_owner[owner].append(id)
	return _skills.size()


func has(id: String) -> bool:
	return _skills.has(id)


func info(id: String) -> Dictionary:
	return _skills.get(id, {}) as Dictionary


func ids(group := "", owner := "") -> Array:
	var source: Array = []
	if not group.is_empty() and _by_group.has(group):
		source = _by_group[group] as Array
	elif not owner.is_empty() and _by_owner.has(owner):
		source = _by_owner[owner] as Array
	else:
		source = _skills.keys()
	return source.duplicate()


## 從目錄挑一個已註冊的特效 id；可依 owner / element 過濾。找不到回空字串。
func pick(group := "", owner := "", element := "", rng: RandomNumberGenerator = null) -> String:
	var candidates: Array = []
	for id in ids(group, owner):
		if not element.is_empty() and str(info(id).get("element", "")) != element:
			continue
		candidates.append(id)
	if candidates.is_empty():
		return ""
	var index := rng.randi_range(0, candidates.size() - 1) if rng != null else randi_range(0, candidates.size() - 1)
	return str(candidates[index])


## 播放指定技能特效；anchor 沒指定時用 manifest 記錄的錨點。
func play(
	id: String, world: Vector2, scale := 1.0, tint := Color.WHITE,
	rotation := 0.0, anchor := Vector2(-1.0, -1.0)
) -> AnimatedSprite2D:
	if not has(id):
		return null
	var resolved := anchor
	if resolved.x < 0.0 or resolved.y < 0.0:
		resolved = Fx.get_effect_anchor(id)
	return Fx.play_sprite_effect(id, world, scale, tint, rotation, resolved)


## 挑一個並播放；找不到時回 null，呼叫端照原邏輯走。
func pick_and_play(
	group := "", owner := "", element := "", world := Vector2.ZERO,
	scale := 1.0, tint := Color.WHITE, rotation := 0.0,
	rng: RandomNumberGenerator = null
) -> AnimatedSprite2D:
	var id := pick(group, owner, element, rng)
	if id.is_empty():
		return null
	return play(id, world, scale, tint, rotation)
