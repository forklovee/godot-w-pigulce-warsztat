class_name Player extends CharacterBody2D

signal jumped
signal landed
signal wall_bounced
signal landed_on_win_platform

#@onready var sprite: AnimatedSprite2D = $Sprite2D

@export var max_speed := 800.0
@export var acceleration := 1000.0
@export var jump_force := 500.0

var was_on_floor: bool = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		var boost := maxf(1.0, absf(velocity.x) / 350.0)
		velocity.y = -jump_force * boost
		jumped.emit()

	var last_speed_x := velocity.x
	move_and_slide()
	if is_on_wall_only():
		var wall := get_last_slide_collision().get_collider()
		if wall and wall.is_in_group("bouncy"):
			velocity.x = get_wall_normal().x * absf(last_speed_x)
			wall_bounced.emit()
	
	if is_on_floor() and not was_on_floor:
		var platform := get_last_slide_collision().get_collider()
		if platform and platform.is_in_group("win_platform"):
			landed_on_win_platform.emit()
		landed.emit()
	was_on_floor = is_on_floor()
	
	#if abs(velocity.y) > 0.0:
		#sprite.play("jump" if velocity.y > 0.0 else "fall" )
	#elif abs(velocity.x) > 0.0:
		#sprite.play("walk")
	#else:
		#sprite.play("default")
	#
	#if abs(velocity.x) > 0.0:
		#sprite.scale.x = sign(velocity.x)
