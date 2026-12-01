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
		$Spikes1, "position", $Spikes1.position + Vector2(0,-96), 0.35,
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
		$Spikes2, "position", $Spikes2.position + Vector2(-184,0), 0.35,
	)

var _trap3 := false

func _on_trap3(body: Node2D) -> void:
	if _trap3 or not body.is_in_group("player"):
		return
	_trap3 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Spikes4, "position", $Spikes4.position + Vector2(0,-24), 0.25,
	)

var _trap4 := false

func _on_trap4(body: Node2D) -> void:
	if _trap4 or not body.is_in_group("player"):
		return
	_trap4 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Spikes5, "position", $Spikes5.position + Vector2(0,-24), 0.25,
	)

var _trap6 := false

func _on_trap6(body: Node2D) -> void:
	if _trap6 or not body.is_in_group("player"):
		return
	_trap6 = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		$Spikes3, "position", $Spikes3.position + Vector2(0,-24), 0.25,
	)
