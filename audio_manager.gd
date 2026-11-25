extends Node

## Shared non-positional sound effects. Registered as the "Audio" autoload so
## every scene can play a sound without declaring its own AudioStreamPlayer.

const TRAP_SCRAPE := preload("res://assets/sounds/scrap1.wav")

## Death cries, picked at random so repeated deaths don't sound identical.
const DEATH_SOUNDS: Array[AudioStream] = [
	preload("res://assets/sounds/death1.wav"),
	preload("res://assets/sounds/death2.wav"),
	preload("res://assets/sounds/death3.wav"),
]

const POOL_SIZE := 6

var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)


func play(stream: AudioStream, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if _players.is_empty():
		return

	var player := _players[_next]
	_next = (_next + 1) % _players.size()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()


func play_trap() -> void:
	play(TRAP_SCRAPE, 0.0, randf_range(0.95, 1.05))

func play_die():
	play(DEATH_SOUNDS.pick_random(), 0.0, randf_range(0.95, 1.05))
