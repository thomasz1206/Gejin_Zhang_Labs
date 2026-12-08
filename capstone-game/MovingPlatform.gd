
extends AnimatableBody2D

@export var speed: float = 100.0
@export var distance: float = 150.0

var start_position: Vector2
var moving_right: bool = true

func _ready():
	start_position = global_position

func _physics_process(delta):
	if moving_right:
		global_position.x += speed * delta

		if global_position.x >= start_position.x + distance:
			global_position.x = start_position.x + distance
			moving_right = false

	else:
		global_position.x -= speed * delta

		if global_position.x <= start_position.x:
			global_position.x = start_position.x
			moving_right = true
