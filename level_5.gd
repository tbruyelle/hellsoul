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
		$Trap1, "position", $Trap1.position + Vector2(100,0), 0.35,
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
		$Trap2, "position", $Trap2.position + Vector2(0,200), 0.35,
	)

var _trap3 := false

func _on_trap3(body: Node2D) -> void:
	if _trap3 or not body.is_in_group("player"):
		return
	_trap3 = true
	Audio.play_trap()
	$Trap3.set_deferred("freeze", false)

var _trap4 := false

func _on_trap4(body: Node2D) -> void:
	if _trap4 or not body.is_in_group("player"):
		return
	_trap4 = true
	Audio.play_trap()
	$Trap4.set_deferred("freeze", false)

var _trap5 := false

func _on_trap5(body: Node2D) -> void:
	if _trap5 or not body.is_in_group("player"):
		return
	_trap5 = true
	Audio.play_trap()
	$Trap5.set_deferred("freeze", false)

var _splikes := false
@onready var spikes := $Trap1/Spikes 

func _on_spikes(body: Node2D) -> void:
	if _splikes or not body.is_in_group("player"):
		return
	_splikes = true
	Audio.play_trap()
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(
		spikes, "position", spikes.position + Vector2(0,-8), 0.15,
	)
