extends GutTest

# Test that the game allows players to survive to turn 11 without taking actions
# This ensures the starting resources are balanced for new players

func test_survive_to_turn_11_without_actions():
	"""Player should be able to survive to turn 11 (Colonial stage) without taking any actions"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	
	assert_not_null(game_manager, "Should have GameManager")
	assert_not_null(resource_manager, "Should have ResourceManager")
	
	print("\n=== Testing survival to turn 11 without player actions ===")
	print("Starting resources:")
	print("  Food: ", resource_manager.get_resource("food"))
	print("  Morale: ", resource_manager.get_resource("morale"))
	print("  Education: ", resource_manager.get_resource("education"))
	print("  Resistance: ", resource_manager.get_resource("resistance"))
	
	# Run until turn 11
	for i in range(15):  # Run extra turns to be safe
		if game_manager.current_turn > 11:
			break
		
		if game_manager.is_showing_end_summary:
			print("\nGame ended early at turn ", game_manager.current_turn)
			break
		
		game_manager.end_turn()
		await wait_frames(1)
	
	print("\nFinal turn reached: ", game_manager.current_turn)
	print("Game ended: ", game_manager.is_showing_end_summary)
	
	if not game_manager.is_showing_end_summary:
		print("Final resources:")
		print("  Food: ", resource_manager.get_resource("food"))
		print("  Morale: ", resource_manager.get_resource("morale"))
		print("  Education: ", resource_manager.get_resource("education"))
		print("  Resistance: ", resource_manager.get_resource("resistance"))
	
	# Assert that we reached turn 11 without defeat
	assert_true(game_manager.current_turn >= 11, "Should reach turn 11")
	assert_false(game_manager.is_showing_end_summary, "Should not end before turn 11")
	
	# Verify resources are still reasonable
	assert_true(resource_manager.get_resource("morale") > 0, "Morale should remain positive")
	assert_true(resource_manager.get_resource("food") > 0, "Food should remain positive")

func test_starting_resources_are_sufficient():
	"""Verify starting resources are set to survivable levels"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(2)
	
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	assert_not_null(resource_manager, "Should have ResourceManager")
	
	# Check starting resources meet minimum thresholds
	assert_true(resource_manager.get_resource("food") >= 100, "Food should start at 100+")
	assert_true(resource_manager.get_resource("morale") >= 50, "Morale should start at 50+")
	assert_true(resource_manager.get_resource("education") >= 20, "Education should start at 20+")
	assert_true(resource_manager.get_resource("resistance") >= 20, "Resistance should start at 20+")
	
	print("\nStarting resources verified:")
	print("  Food: ", resource_manager.get_resource("food"))
	print("  Morale: ", resource_manager.get_resource("morale"))
	print("  Education: ", resource_manager.get_resource("education"))
	print("  Resistance: ", resource_manager.get_resource("resistance"))

func test_genesis_stage_lasts_10_turns():
	"""Verify Genesis stage (tutorial period) lasts until turn 11"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(2)
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	var stage_manager = main_scene.get_node_or_null("StageManager")
	
	assert_not_null(game_manager, "Should have GameManager")
	assert_not_null(stage_manager, "Should have StageManager")
	
	# Should start in Genesis (stage 0)
	assert_eq(stage_manager.current_stage, 0, "Should start in Genesis stage")
	
	# Run to turn 10 - should still be Genesis
	for i in range(9):
		game_manager.end_turn()
		await wait_frames(1)
	
	assert_eq(game_manager.current_turn, 10, "Should be at turn 10")
	assert_eq(stage_manager.current_stage, 0, "Should still be in Genesis at turn 10")
	
	# One more turn - should transition to Colonial
	game_manager.end_turn()
	await wait_frames(1)
	
	print("\nAfter turn 11:")
	print("  Current turn: ", game_manager.current_turn)
	print("  Current stage: ", stage_manager.current_stage)
	
	assert_eq(game_manager.current_turn, 11, "Should be at turn 11")
	assert_eq(stage_manager.current_stage, 1, "Should transition to Colonial stage at turn 11")
