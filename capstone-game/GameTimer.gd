
extends Node

@export var starting_time: float = 90.0

var time_left: float
var running: bool = true

# Stores the IDs of collectibles already collected
var collected_items: Dictionary = {}

const LEVEL_1_PATH = "res://Scenes/Level 1.tscn"

func _ready():
	time_left = starting_time

func _process(delta):
	if not running:
		return

	time_left -= delta

	if time_left <= 0:
		time_left = 0
		reset_run()

# Add 15 seconds and remember the collectible
func collect_item(item_id: String):
	if collected_items.has(item_id):
		return

	collected_items[item_id] = true
	time_left += 15.0

# Check whether an item was already collected
func is_collected(item_id: String) -> bool:
	return collected_items.has(item_id)

# Reset everything when time runs out
func reset_run():
	running = false

	time_left = starting_time
	collected_items.clear()

	get_tree().change_scene_to_file(LEVEL_1_PATH)

	running = true
