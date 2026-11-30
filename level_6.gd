extends Node2D

var _trap1 := false

func _on_trap1(body: Node2D) -> void:
	if _trap1 or not body.is_in_group("player"):
		return
	_trap1 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Trap1, "rotation_degrees", 90, 0.35,
	)

var _trap2 := false

func _on_trap2(body: Node2D) -> void:
	if _trap2 or not body.is_in_group("player"):
		return
	_trap2 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Trap2, "rotation_degrees", -90, 0.35,
	)

var _trap3 := false

## Seconds between Trap3 dropping and Trap2 sliding in behind it.
const TRAP3_DELAY := 0.5

func _on_trap3(body: Node2D) -> void:
	if _trap3 or not body.is_in_group("player"):
		return
	_trap3 = true
	Audio.play_trap()
	$Trap3.set_deferred("freeze", false)
	await get_tree().create_timer(TRAP3_DELAY).timeout
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Trap2, "position", $Trap2.position + Vector2(200,0), 0.25,
	)

var _trap4 := false
@onready var follower: PathFollow2D = $Path2D/PathFollow2D

func _on_trap4(body: Node2D) -> void:
	if _trap4 or not body.is_in_group("player"):
		return
	_trap4 = true
	Audio.play_trap()
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(follower, "progress_ratio", 1.0, 0.7)
