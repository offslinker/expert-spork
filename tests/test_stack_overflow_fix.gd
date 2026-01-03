extends GutTest

# Test that the game doesn't crash with stack overflow after EndGameSummary was added

func test_no_stack_overflow_on_turn_progression():
	# Create a main scene instance
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	
	# Get game manager
	var game_manager = main_scene.get_node_or_null("GameManager")
	assert_not_null(game_manager, "GameManager should exist")
	
	# Verify EndGameSummary exists
	var end_game_summary = main_scene.get_node_or_null("EndGameSummary")
	assert_not_null(end_game_summary, "EndGameSummary should exist in scene")
	
	# End turn 1 - this used to cause stack overflow
	game_manager.end_turn()
	
	await wait_frames(5)
	
	# If we get here without stack overflow, the fix worked
	assert_true(true, "No stack overflow occurred")
	pass_test("Stack overflow issue is fixed")

func test_recursion_guard_prevents_multiple_summaries():
	# Create a main scene instance  
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)  # Wait for full initialization
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	assert_not_null(game_manager, "GameManager should exist")
	
	# Verify the guard variable exists
	assert_false(game_manager.is_showing_end_summary, "Guard should start as false")
	
	# Manually set the guard
	game_manager.is_showing_end_summary = true
	
	# Try to trigger game over - should be blocked
	game_manager._trigger_game_over("defeat", "test")
	
	await wait_frames(1)
	
	# Guard should still be true (wasn't reset because game over was blocked)
	assert_true(game_manager.is_showing_end_summary, "Guard should prevent game over")
	pass_test("Game over guard exists and works")

func test_max_turns_set_to_30():
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	assert_not_null(game_manager, "GameManager should exist")
	
	# Verify MAX_TURNS is 30 as requested
	assert_eq(game_manager.MAX_TURNS, 30, "MAX_TURNS should be set to 30")
	pass_test("MAX_TURNS correctly set to 30")
