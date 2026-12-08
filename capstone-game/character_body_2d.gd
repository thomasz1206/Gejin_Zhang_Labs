
extends CharacterBody2D

# ==================================================
# MOVEMENT SETTINGS
# ==================================================
@onready var run_sound = $Running
@onready var jump_sound = $Jumping
@export var move_speed: float = 200.0
@export var acceleration: float = 1200.0
@export var friction: float = 1500.0

# Jump
@export var jump_velocity: float = -400.0
@export var gravity: float = 1200.0
@export var fall_gravity_multiplier: float = 1.5
@export var jump_cut_multiplier: float = 0.5

# Jump forgiveness
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

# ==================================================
# WALL JUMP SETTINGS
# ==================================================

@export var wall_slide_speed: float = 100.0
@export var wall_jump_velocity: Vector2 = Vector2(300.0, -400.0)
@export var wall_jump_lock_time: float = 0.15

var wall_jump_timer: float = 0.0

# ==================================================
# DEATH / RESPAWN
# ==================================================

var spawn_position: Vector2
var is_dead: bool = false

# ==================================================
# INTERNAL VARIABLES
# ==================================================

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

# ==================================================
# REFERENCES
# ==================================================

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

# ==================================================
# INITIALIZATION
# ==================================================

func _ready() -> void:
	spawn_position = global_position
	add_to_group("player")

# ==================================================
# MAIN UPDATE
# ==================================================

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	# Running sound
	if is_on_floor() and abs(velocity.x) > 10:
		if not run_sound.playing: run_sound.play()
	else: run_sound.stop()
	
	handle_timers(delta)
	handle_gravity(delta)
	handle_movement(delta)
	handle_wall_slide()
	handle_jump()
	update_animation()

	move_and_slide()
	# Running sound


# ==================================================
# TIMERS
# ==================================================

func handle_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	if wall_jump_timer > 0:
		wall_jump_timer -= delta

# ==================================================
# GRAVITY
# ==================================================

func handle_gravity(delta: float) -> void:
	if not is_on_floor():
		var current_gravity = gravity

		if velocity.y > 0:
			current_gravity *= fall_gravity_multiplier

		velocity.y += current_gravity * delta

# ==================================================
# HORIZONTAL MOVEMENT
# ==================================================

func handle_movement(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")

	# Allow horizontal movement control after wall jumping
	if wall_jump_timer <= 0:
		if direction != 0:
			velocity.x = move_toward(
				velocity.x,
				direction * move_speed,
				acceleration * delta
			)
		else:
			velocity.x = move_toward(
				velocity.x,
				0.0,
				friction * delta
			)

# ==================================================
# WALL SLIDING
# ==================================================

func handle_wall_slide() -> void:
	# Wall slide only when airborne and moving downward
	if is_on_wall() and not is_on_floor() and velocity.y > 0:
		velocity.y = min(velocity.y, wall_slide_speed)

# ==================================================
# JUMPING
# ==================================================

func handle_jump() -> void:
	if jump_buffer_timer <= 0:
		return

	# Normal jump
	if coyote_timer > 0:
		velocity.y = jump_velocity
		jump_sound.play()
		
		coyote_timer = 0.0
		jump_buffer_timer = 0.0

	  # Directional wall jump
	elif is_on_wall() and not is_on_floor() \
	and Input.is_action_just_pressed("jump"):

		var direction := Input.get_axis("move_left", "move_right")

		# If no direction is pressed, jump away from the wall
		if direction == 0:
			direction = get_wall_normal().x

		# Prevent jumping into the wall
		if direction == -get_wall_normal().x:
			direction = get_wall_normal().x

		velocity.x = direction * wall_jump_velocity.x
		velocity.y = wall_jump_velocity.y
		jump_sound.play()
		
		wall_jump_timer = wall_jump_lock_time
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

# ==================================================
# VARIABLE JUMP HEIGHT
# ==================================================

func handle_jump_release() -> void:
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier

# ==================================================
# ANIMATIONS
# ==================================================

func update_animation() -> void:
	# Facing direction
	if velocity.x != 0:
		animated_sprite.flip_h = velocity.x < 0

	# Wall slide
	if is_on_wall() and not is_on_floor() and velocity.y > 0:
		animated_sprite.play("wall_slide")

	# Jumping upward
	elif velocity.y < 0 and not is_on_floor():
		animated_sprite.play("jump")

	# Falling
	elif velocity.y > 0 and not is_on_floor():
		animated_sprite.play("fall")

	# Running
	elif abs(velocity.x) > 10:
		animated_sprite.play("run")

	# Idle
	else:
		animated_sprite.play("idle")

# ==================================================
# DEATH
# ==================================================

func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	animated_sprite.play("death")

	await get_tree().create_timer(0.5).timeout

	respawn()

# ==================================================
# RESPAWN
# ==================================================

func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO

	is_dead = false

# ==================================================
# CHECKPOINT
# ==================================================

func set_checkpoint(position: Vector2) -> void:
	spawn_position = position
