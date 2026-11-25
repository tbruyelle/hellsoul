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
		$Spikes2, "position", $Spikes2.position + Vector2(-60,0), 0.2,
	)

var _trap2 := false

func _on_trap2_body_entered(body: Node2D) -> void:
	if _trap2  or not body.is_in_group("player"):
		return
	_trap2 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Spikes3, "position", $Spikes3.position + Vector2(60,0), 0.2,
	)
