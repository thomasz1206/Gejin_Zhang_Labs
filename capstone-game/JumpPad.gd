extends Area2D

@export var jump_multiplier: float = 2.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound

var activated: bool = false

func _ready():
	sprite.play("idle")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not body.is_in_group("player"):
		return
	jump_sound.play()
	# Launch the player
	body.velocity.y = -abs(body.jump_velocity) * jump_multiplier

	# Play the hit animation
	if not activated:
		activated = true
		sprite.play("hit")

		await sprite.animation_finished

		sprite.play("idle")
		activated = false
