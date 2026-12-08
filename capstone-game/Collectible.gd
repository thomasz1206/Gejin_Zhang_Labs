extends Area2D

@export var collectible_id: String = ""

@onready var sprite = $AnimatedSprite2D


func _ready():
	if GameTimer.is_collected(collectible_id):
		queue_free()
		return

	sprite.play("idle")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not body.is_in_group("player"):
		return

	GameTimer.collect_item(collectible_id)
	var sound = get_tree().current_scene.find_child("CollectibleSound", true, false)
	if sound: sound.play()
	queue_free()
