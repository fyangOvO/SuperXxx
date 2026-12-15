extends Node
## 背景音樂（autoload）：備戰／戰鬥兩層，切波時交叉淡入淡出。

const CALM_DB := -16.0
const BATTLE_DB := -13.0
const SILENT_DB := -60.0
const FADE_SPEED := 30.0

# 用 var 而非 const：const 資源不能改屬性（要設 loop）
var _calm_stream = preload("res://assets/audio/music/crystal_cave.mp3")
var _battle_stream = preload("res://assets/audio/music/creepy_forest.ogg")

var _calm: AudioStreamPlayer
var _battle: AudioStreamPlayer
var _in_battle := false


func _ready() -> void:
	_calm_stream.loop = true
	_battle_stream.loop = true
	_calm = _make(_calm_stream, CALM_DB)
	_battle = _make(_battle_stream, SILENT_DB)


func set_battle(on: bool) -> void:
	_in_battle = on


func _process(delta: float) -> void:
	_calm.volume_db = move_toward(_calm.volume_db, SILENT_DB if _in_battle else CALM_DB, FADE_SPEED * delta)
	_battle.volume_db = move_toward(_battle.volume_db, BATTLE_DB if _in_battle else SILENT_DB, FADE_SPEED * delta)


func _make(stream: AudioStream, db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = db
	add_child(player)
	player.play()
	return player
