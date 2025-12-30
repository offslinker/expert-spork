extends Node

# Test wrapper for automated playtest

func _ready():
	var automated_playtest = load("res://scripts/automated_playtest.gd").new()
	add_child(automated_playtest)
	
	# Wait for tests to complete
	await get_tree().create_timer(2.0).timeout
	
	print("Test completed - Check output above")
	get_tree().quit()
