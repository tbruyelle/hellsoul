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

## Touch zones for mobile: the screen is split into three vertical bands.
## Resting a finger in the left band runs left, the right band runs right and
## the middle band jumps. The bands press the same ui_* actions as the
## keyboard, so both control schemes work side by side.
const ZONE_LEFT := 0
const ZONE_JUMP := 1
const ZONE_RIGHT := 2

## Sentinel zone for touches that currently hold no action.
const ZONE_NONE := -1

## Input action held while a finger rests in each zone.
const ZONE_ACTIONS := {
	ZONE_LEFT: "ui_left",
	ZONE_JUMP: "ui_accept",
	ZONE_RIGHT: "ui_right",
}

var _is_dead := false
var _initial_position := Vector2.ZERO
var _footstep_timer := FOOTSTEP_INTERVAL

## Touch index -> zone that finger currently holds.
var _touch_zones: Dictionary[int, int] = {}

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


func _unhandled_input(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch:
		_handle_touch(touch.index, _zone_at(touch.position), touch.pressed)
		return

	var drag := event as InputEventScreenDrag
	if drag:
		# Sliding between the side zones switches direction. Jumping needs a
		# fresh press in the middle zone so drags can not fire it by accident.
		var zone := _zone_at(drag.position)
		_handle_touch(drag.index, ZONE_NONE if zone == ZONE_JUMP else zone, true)


func _zone_at(position: Vector2) -> int:
	# Touch events arrive in content coordinates, which exclude the letterbox
	# bars added by the "keep" stretch aspect. Map the touch back to real
	# window pixels so the three zones span the whole screen, bars included.
	var window := get_window()
	var content: Vector2 = get_viewport().get_visible_rect().size
	var stretch := minf(window.size.x / content.x, window.size.y / content.y)
	var offset := (Vector2(window.size) - content * stretch) / 2.0
	var window_x := position.x * stretch + offset.x

	if window_x < window.size.x / 3.0:
		return ZONE_LEFT
	if window_x > window.size.x * 2.0 / 3.0:
		return ZONE_RIGHT
	return ZONE_JUMP


func _handle_touch(touch_index: int, zone: int, pressed: bool) -> void:
	var previous: int = _touch_zones.get(touch_index, ZONE_NONE)
	if pressed and zone == previous:
		return

	_release_touch(touch_index)
	if not pressed or zone == ZONE_NONE:
		return

	_touch_zones[touch_index] = zone
	var action: String = ZONE_ACTIONS[zone]
	Input.action_press(action)


func _release_touch(touch_index: int) -> void:
	var previous: int = _touch_zones.get(touch_index, ZONE_NONE)
	if previous == ZONE_NONE:
		return

	_touch_zones.erase(touch_index)
	# Keep the action held while another finger still rests in the same zone.
	if _touch_zones.values().has(previous):
		return

	var action: String = ZONE_ACTIONS[previous]
	Input.action_release(action)


func _exit_tree() -> void:
	# Drop any virtual key still held by a finger when the level reloads or
	# changes so the action does not stay stuck in the pressed state.
	for touch_index in _touch_zones.keys():
		_release_touch(touch_index)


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
