extends CharacterBody2D


const SPEED = 200.0
const JUMP_VELOCITY = -300.0

## How far below the visible screen the player may fall before dying.
const DEATH_MARGIN := 32.0

## Distance used to probe for solid surfaces when checking whether the player
## is wedged between two physics objects.
const CRUSH_PROBE := 1.0

## Seconds between dying and reloading the level. Long enough to watch the
## death effect play out.
const DEATH_DELAY := 1

const DEATH_EFFECT := preload("res://death_effect.tscn")

## Seconds between footstep sounds while running.
const FOOTSTEP_INTERVAL := 0.3

## Intro drop on level entry: the player pops in above the screen and drifts
## down to its starting position, rests a moment, then controls unlock.
const INTRO_DROP_HEIGHT := 80.0
const INTRO_DROP_TIME := 0.6

## Seconds the player rests in place after the drop before controls unlock.
const INTRO_PAUSE := 0.20

var _is_dead := false
var _initial_position := Vector2.ZERO
var _footstep_timer := FOOTSTEP_INTERVAL

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _footsteps: AudioStreamPlayer = $Footsteps


func _ready() -> void:
	_initial_position = global_position
	_play_intro()


func _play_intro() -> void:
	# Freeze the player while the intro plays: no gravity, no input, and the
	# collider off so mid-air overlap can not fire traps or the exit door.
	set_physics_process(false)
	$CollisionShape2D.set_deferred("disabled", true)
	_sprite.play(&"pop")

	var viewport := get_viewport()
	var screen_top: float = (viewport.get_canvas_transform().affine_inverse() * Vector2.ZERO).y
	var start := Vector2(_initial_position.x, minf(_initial_position.y, screen_top - INTRO_DROP_HEIGHT))
	global_position = start

	var tween := create_tween()
	tween.tween_property(self, "global_position", _initial_position, INTRO_DROP_TIME)
	await tween.finished

	await get_tree().create_timer(INTRO_PAUSE).timeout

	_sprite.play(&"idle")
	$CollisionShape2D.set_deferred("disabled", false)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	_update_animation(direction)
	_update_footsteps(delta)

	if _is_crushed() or _is_below_screen():
		die()


func _update_animation(direction: float) -> void:
	if not is_zero_approx(direction):
		_sprite.flip_h = direction < 0.0

	var animation: StringName = &"idle"
	if not is_on_floor():
		animation = &"jump"
	elif not is_zero_approx(direction) or not is_zero_approx(velocity.x):
		animation = &"run"

	if _sprite.animation != animation:
		_sprite.play(animation)


func _update_footsteps(delta: float) -> void:
	var is_running := is_on_floor() and absf(velocity.x) > 10.0
	if not is_running:
		_footstep_timer = FOOTSTEP_INTERVAL
		if _footsteps.playing:
			_footsteps.stop()
		return

	_footstep_timer += delta
	if _footstep_timer < FOOTSTEP_INTERVAL:
		return

	_footstep_timer = 0.0
	_footsteps.pitch_scale = randf_range(0.95, 1.05)
	_footsteps.play()



func _is_crushed() -> bool:
	var up := test_move(global_transform, Vector2(0.0, -CRUSH_PROBE))
	var down := test_move(global_transform, Vector2(0.0, CRUSH_PROBE))
	if up and down:
		return true

	var left := test_move(global_transform, Vector2(-CRUSH_PROBE, 0.0))
	var right := test_move(global_transform, Vector2(CRUSH_PROBE, 0.0))
	return left and right


func _is_below_screen() -> bool:
	var viewport := get_viewport()
	var screen_bottom := viewport.get_canvas_transform().affine_inverse() * Vector2(0, viewport.get_visible_rect().size.y)
	return global_position.y > screen_bottom.y + DEATH_MARGIN


func die() -> void:
	if _is_dead:
		return

	_is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
	Game.add_death()
	_spawn_death_effect()

	await get_tree().create_timer(DEATH_DELAY).timeout
	get_tree().reload_current_scene.call_deferred()


func _spawn_death_effect() -> void:
	# Parent to the level root, not the player, so hiding the player does not
	# hide the effect and the burst survives player node cleanup.
	var effect: Node2D = DEATH_EFFECT.instantiate()
	# Pit deaths happen below the viewport; clamp the burst so it stays visible.
	var viewport := get_viewport()
	var canvas_to_world := viewport.get_canvas_transform().affine_inverse()
	var screen_bottom: float = (canvas_to_world * Vector2(0, viewport.get_visible_rect().size.y)).y
	# The level root sits at the origin, so local == global here. Positioning
	# before add_child keeps the transform valid from the very first frame.
	effect.position = Vector2(global_position.x, minf(global_position.y, screen_bottom - DEATH_MARGIN))
	get_parent().add_child(effect)
