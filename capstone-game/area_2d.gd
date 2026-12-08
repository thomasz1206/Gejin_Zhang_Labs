extends Area2D

@onready var spike_sound: AudioStreamPlayer2D = $SpikeSound

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		spike_sound.play()
		body.hide()
		body.set_physics_process(false)
		body.set_process(false)
		await get_tree().create_timer(1.0).timeout
		body.respawn()
		body.show()
		body.set_physics_process(true)
		body.set_process(true)
