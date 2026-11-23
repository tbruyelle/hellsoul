extends Node2D

var _trap2 := false

func _on_trap2(body: Node2D) -> void:
	if _trap2 or not body.is_in_group("player"):
		return
	_trap2 = true
	Audio.play_trap()
	var trap := $Trap2 as RigidBody2D
	trap.set_deferred("sleeping", false)
	trap.set_deferred("freeze", false)
