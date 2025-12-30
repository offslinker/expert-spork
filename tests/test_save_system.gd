extends GutTest

var save_system

func before_each():
	save_system = preload("res://scripts/save_system.gd").new()
	add_child_autofree(save_system)

func test_save_and_load_game():
	var test_state = {
		"current_turn": 42,
		"resources": {
			"food": 100.0,
			"morale": 75.0,
			"education": 50.0
		},
		"current_stage": 1
	}
	
	var save_name = "test_save"
	var success = save_system.save_game(save_name, test_state)
	assert_true(success, "Should save game successfully")
	
	var loaded_state = save_system.load_game(save_name)
	assert_false(loaded_state.is_empty(), "Should load game state")
	assert_eq(loaded_state.current_turn, 42, "Should preserve turn number")
	assert_eq(loaded_state.resources.food, 100.0, "Should preserve food resource")
	assert_eq(loaded_state.current_stage, 1, "Should preserve stage")
	
	# Clean up
	save_system.delete_save(save_name)

func test_save_metadata():
	var test_state = {"test": "data"}
	var save_name = "metadata_test"
	
	save_system.save_game(save_name, test_state)
	var save_info = save_system.get_save_info(save_name)
	
	assert_false(save_info.is_empty(), "Should get save info")
	assert_eq(save_info.save_name, save_name, "Should have correct save name")
	assert_has(save_info, "timestamp", "Should have timestamp")
	assert_has(save_info, "version", "Should have version")
	
	# Clean up
	save_system.delete_save(save_name)

func test_get_save_list():
	# Create multiple saves
	save_system.save_game("save1", {"turn": 1})
	save_system.save_game("save2", {"turn": 2})
	save_system.save_game("save3", {"turn": 3})
	
	var saves = save_system.get_save_list()
	assert_gte(saves.size(), 3, "Should have at least 3 saves")
	
	# Clean up
	save_system.delete_save("save1")
	save_system.delete_save("save2")
	save_system.delete_save("save3")

func test_delete_save():
	var save_name = "delete_test"
	save_system.save_game(save_name, {"test": "data"})
	
	var deleted = save_system.delete_save(save_name)
	assert_true(deleted, "Should delete save successfully")
	
	var loaded = save_system.load_game(save_name)
	assert_true(loaded.is_empty(), "Should not load deleted save")

func test_autosave():
	var test_state = {"current_turn": 99}
	var success = save_system.autosave(test_state)
	assert_true(success, "Should autosave successfully")
	
	assert_true(save_system.has_autosave(), "Should have autosave")
	
	var loaded = save_system.load_autosave()
	assert_eq(loaded.current_turn, 99, "Should load autosave correctly")
	
	# Clean up
	save_system.delete_save("autosave")

func test_load_nonexistent_save():
	var loaded = save_system.load_game("nonexistent_save_12345")
	assert_true(loaded.is_empty(), "Should return empty dict for nonexistent save")

func test_formatted_timestamp():
	var timestamp = {
		"year": 2024,
		"month": 12,
		"day": 30,
		"hour": 14,
		"minute": 30
	}
	
	var formatted = save_system.get_formatted_timestamp(timestamp)
	assert_string_contains(formatted, "2024", "Should contain year")
	assert_string_contains(formatted, "12", "Should contain month")
	assert_string_contains(formatted, "30", "Should contain day")
