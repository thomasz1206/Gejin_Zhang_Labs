extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		call_deferred("change_level")

func change_level():
	get_tree().change_scene_to_file("res://Scenes/Level 3.tscn")
