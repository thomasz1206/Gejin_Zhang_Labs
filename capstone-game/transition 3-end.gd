extends Area2D

func _ready():
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body):
	if body.is_in_group("player"):
		call_deferred("complete_game")


func complete_game():
	GameTimer.running = false
	get_tree().change_scene_to_file("res://GameOver.tscn")
