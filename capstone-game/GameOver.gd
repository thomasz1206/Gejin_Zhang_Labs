extends Control

@onready var result_text: Label = $ResultText
@onready var return_button: Button = $ReturnButton

func _ready():
	var remaining_time = GameTimer.time_left

	if remaining_time >= 120:
		result_text.text = "Outstanding! You completed all levels with plenty of time remaining."

	elif remaining_time >= 60:
		result_text.text = "Well done! You completed all levels with some time to spare."

	else:
		result_text.text = "You made it! You completed all levels just in time."

	return_button.pressed.connect(_on_return_button_pressed)


func _on_return_button_pressed():
	GameTimer.time_left = GameTimer.starting_time
	GameTimer.collected_items.clear()
	GameTimer.running = true

	get_tree().change_scene_to_file("res://Scenes/Level 1.tscn")
