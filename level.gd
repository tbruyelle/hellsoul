extends Node2D

## Scene file loaded when the player enters this level's exit area.
## Leave empty to make the exit inert (for example on the last level).
@export_file("*.tscn") var next_level: String = ""

var _changing_level := false

@onready var _exit: Area2D = get_node_or_null("Door/NextLevel") as Area2D


func _ready() -> void:
	if _exit == null:
		push_warning("No Door/NextLevel Area2D found; this level has no exit.")
		return
	_exit.body_entered.connect(_on_exit_body_entered)


func _on_exit_body_entered(body: Node2D) -> void:
	if _changing_level or next_level.is_empty():
		return
	if not body.is_in_group("player"):
		return

	_changing_level = true
	_load_next_level.call_deferred()


func _load_next_level() -> void:
	var error := get_tree().change_scene_to_file(next_level)
	if error != OK:
		push_error("Could not load next level '%s' (error %d)." % [next_level, error])
		_changing_level = false

func _on_trap1(body: Node2D) -> void:
	print_debug("trap1")
	pass # Replace with function body.
