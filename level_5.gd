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
		$Trap1, "position", $Trap1.position + Vector2(0,200), 0.35,
	)
