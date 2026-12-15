extends Node
## 音效匯流排（autoload）：任何節點直接呼叫 Sfx.play("hit")。

const STREAMS := {
	"shoot": preload("res://assets/audio/hero_shoot.wav"),
	"tower_shoot": preload("res://assets/audio/tower_shoot.wav"),
	"hit": preload("res://assets/audio/hit.wav"),
	"enemy_die": preload("res://assets/audio/enemy_die.wav"),
	"crystal_hit": preload("res://assets/audio/crystal_hit.wav"),
	"crystal_break": preload("res://assets/audio/crystal_break.wav"),
	"repair_done": preload("res://assets/audio/repair_done.wav"),
	"build": preload("res://assets/audio/build.wav"),
	"tower_down": preload("res://assets/audio/tower_down.wav"),
	"wave_start": preload("res://assets/audio/wave_start.wav"),
	"hero_down": preload("res://assets/audio/hero_down.wav"),
	"victory": preload("res://assets/audio/victory.wav"),
	"defeat": preload("res://assets/audio/defeat.wav"),
	"ui_click": preload("res://assets/audio/ui_click.wav"),
}

const VOICES := 8
const BASE_DB := -8.0
# 高頻音效的最小間隔，避免十幾座塔同時開火時爆音
const MIN_GAP := {"hit": 0.05, "crystal_hit": 0.15, "tower_shoot": 0.05}

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _last := {}


func _ready() -> void:
	for i in VOICES:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func play(sound: String, volume_db := 0.0, pitch := 1.0) -> void:
	if not STREAMS.has(sound):
		return
	var now := Time.get_ticks_msec() * 0.001
	var gap := float(MIN_GAP.get(sound, 0.0))
	if gap > 0.0 and now - float(_last.get(sound, -99.0)) < gap:
		return
	_last[sound] = now
	var player := _players[_next]
	_next = (_next + 1) % VOICES
	player.stream = STREAMS[sound]
	player.volume_db = BASE_DB + volume_db
	player.pitch_scale = pitch * randf_range(0.94, 1.06)
	player.play()
