extends Node2D

## Scene file loaded when the player enters this level's exit area.
## Leave empty to make the exit inert (for example on the last level).
@export_file("*.tscn") var next_level: String = ""

var _changing_level := false

@onready var _exit: Area2D = $Door/NextLevel


func _ready() -> void:
	_exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if _changing_level or next_level.is_empty():
		return
	if not body.is_in_group("player"):
		return

	_changing_level = true
	var error := get_tree().change_scene_to_file(next_level)
	if error != OK:
		push_error("Could not load next level '%s' (error %d)." % [next_level, error])
		_changing_level = false
