extends CharacterBody2D


const SPEED = 200.0
const JUMP_VELOCITY = -300.0

## How far below the visible screen the player may fall before dying.
const DEATH_MARGIN := 32.0

var _is_dead := false

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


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

	if _is_below_screen():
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
	get_tree().reload_current_scene.call_deferred()
