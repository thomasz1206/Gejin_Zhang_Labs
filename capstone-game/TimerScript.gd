extends Label

func _process(_delta):
	var minutes = int(GameTimer.time_left) / 60
	var seconds = int(GameTimer.time_left) % 60

	text = "%02d:%02d" % [minutes, seconds]
