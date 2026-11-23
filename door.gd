extends Node2D

@export_file("*.tscn") var next_level: String = ""

var _changing_level := false

func _on_next_level_body_entered(body: Node2D) -> void:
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
