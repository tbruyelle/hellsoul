extends Node2D

var _trap1 := false

func _on_trap1_body_entered(body: Node2D) -> void:
	if _trap1  or not body.is_in_group("player"):
		return
	_trap1 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Trap1, "position", $Trap1.position + Vector2(-200,0), 0.25,
	)

var _trap2 := false

## Multiplier applied to gravity while Trap2 falls. Higher = faster drop.
const TRAP2_GRAVITY_SCALE := 3.5

func _on_trap_2_trigger_body_entered(body: Node2D) -> void:
	if _trap2  or not body.is_in_group("player"):
		return
	_trap2 = true
	Audio.play_trap()
	var trap := $Trap2 as RigidBody2D
	trap.set_deferred("sleeping", false)
	trap.set_deferred("gravity_scale", TRAP2_GRAVITY_SCALE)
	trap.set_deferred("freeze", false)
