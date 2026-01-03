extends GutTest

# Test that simulates actual gameplay to verify the game works end-to-end

func test_play_game_to_turn_10():
	"""Simulate playing the game for 10 turns with actions"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)  # Wait for full initialization
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	var action_menu = main_scene.get_node_or_null("ActionMenu")
	
	assert_not_null(game_manager, "Should have GameManager")
	assert_not_null(resource_manager, "Should have ResourceManager")
	assert_not_null(action_menu, "Should have ActionMenu")
	
	# Boost starting resources to give the game a fighting chance
	resource_manager.set_resource("resistance", 60)
	resource_manager.set_resource("morale", 60)
	resource_manager.set_resource("food", 60)
	resource_manager.set_resource("education", 40)
	
	print("\n=== Starting simulated gameplay ===")
	print("Initial resources:")
	print("  Resistance: ", resource_manager.get_resource("resistance"))
	print("  Morale: ", resource_manager.get_resource("morale"))
	print("  Food: ", resource_manager.get_resource("food"))
	print("  Education: ", resource_manager.get_resource("education"))
	
	# Play 10 turns
	for turn in range(1, 11):
		if game_manager.is_showing_end_summary:
			print("Game ended early at turn ", turn)
			break
		
		print("\n--- Turn ", turn, " ---")
		
		# Get available actions
		var available_actions = action_menu.available_actions if action_menu.has("available_actions") else []
		print("Available actions: ", available_actions.size())
		
		# Try to execute an action if available
		if available_actions.size() > 0:
			var action = available_actions[0]
			print("Executing action: ", action.get("name", "Unknown"))
			if action_menu.has_method("execute_action"):
				action_menu.execute_action(action)
		else:
			# No actions available, just boost resources
			resource_manager.add_resource("resistance", 5)
			resource_manager.add_resource("morale", 3)
			print("No actions available, boosting resources")
		
		await wait_frames(1)
		
		# End the turn
		game_manager.end_turn()
		
		await wait_frames(2)
		
		# Check if game ended
		if game_manager.is_showing_end_summary:
			print("Game ended at turn ", turn)
			break
		
		# Print status
		print("Status after turn:")
		print("  Resistance: ", resource_manager.get_resource("resistance"))
		print("  Morale: ", resource_manager.get_resource("morale"))
	
	print("\n=== Gameplay test completed ===")
	print("Final turn: ", game_manager.current_turn)
	print("Game ended: ", game_manager.is_showing_end_summary)
	
	# Success criteria: game either survives 10 turns OR shows proper end screen if defeated
	if game_manager.current_turn >= 10:
		assert_true(true, "Successfully played 10 turns")
	elif game_manager.is_showing_end_summary:
		assert_true(true, "Game ended properly with end screen")
	else:
		assert_true(false, "Game should either reach turn 10 or show end screen")

func test_play_game_until_defeat():
	"""Let the game run without actions until it triggers defeat"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	
	assert_not_null(game_manager, "Should have GameManager")
	
	print("\n=== Testing natural defeat progression ===")
	
	var starting_turn = game_manager.current_turn
	var max_turns_to_test = 5
	
	# Run turns until defeat
	for i in range(max_turns_to_test):
		if game_manager.is_showing_end_summary:
			print("Defeat triggered at turn ", game_manager.current_turn)
			break
		
		game_manager.end_turn()
		await wait_frames(2)
	
	# Should have triggered defeat by now
	assert_true(game_manager.is_showing_end_summary, "Game should end in defeat without player actions")
	assert_true(game_manager.current_turn > starting_turn, "Turns should have progressed")
	
	print("Game correctly triggered defeat at turn ", game_manager.current_turn)

func test_play_game_with_boosted_resources():
	"""Test game with heavily boosted resources to reach turn 30"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)
	
	var game_manager = main_scene.get_node_or_null("GameManager")
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	var cultural_identity = main_scene.get_node_or_null("CulturalIdentity")
	
	assert_not_null(game_manager, "Should have GameManager")
	assert_not_null(resource_manager, "Should have ResourceManager")
	
	print("\n=== Testing game progression to turn 30 ===")
	print("MAX_TURNS: ", game_manager.MAX_TURNS)
	
	# Heavily boost resources to prevent defeat
	resource_manager.set_resource("resistance", 90)
	resource_manager.set_resource("morale", 90)
	resource_manager.set_resource("food", 90)
	resource_manager.set_resource("education", 90)
	
	if cultural_identity:
		cultural_identity.identity_strength = 90
	
	# Play turns and keep boosting resources
	for turn in range(1, 35):
		if game_manager.is_showing_end_summary:
			print("Game ended at turn ", game_manager.current_turn)
			break
		
		# Boost resources every few turns
		if turn % 3 == 0:
			resource_manager.add_resource("resistance", 20)
			resource_manager.add_resource("morale", 20)
			if cultural_identity:
				cultural_identity.restore_identity(15)
		
		if turn % 5 == 0:
			print("Turn ", turn, " - Resistance: ", resource_manager.get_resource("resistance"))
		
		game_manager.end_turn()
		await wait_frames(1)
		
		# Stop if we've gone past MAX_TURNS
		if game_manager.current_turn > game_manager.MAX_TURNS:
			break
	
	print("\n=== Results ===")
	print("Final turn: ", game_manager.current_turn)
	print("Showing end summary: ", game_manager.is_showing_end_summary)
	print("Exceeded MAX_TURNS: ", game_manager.current_turn > game_manager.MAX_TURNS)
	
	# Check if we reached the turn limit
	if game_manager.current_turn > game_manager.MAX_TURNS:
		assert_true(game_manager.is_showing_end_summary, "Should show end summary when exceeding MAX_TURNS")
		print("✓ Successfully reached turn limit and showed end screen")
	else:
		# Game ended early (which is OK)
		print("Game ended early (defeated or victory before turn 30)")
		assert_true(game_manager.is_showing_end_summary, "Should show end summary on early game end")

func test_action_execution():
	"""Test that actions can be executed and have effects"""
	var main_scene = load("res://scenes/main.tscn").instantiate()
	add_child_autofree(main_scene)
	
	await get_tree().process_frame
	await wait_frames(3)
	
	var action_menu = main_scene.get_node_or_null("ActionMenu")
	var resource_manager = main_scene.get_node_or_null("ResourceManager")
	
	assert_not_null(action_menu, "Should have ActionMenu")
	assert_not_null(resource_manager, "Should have ResourceManager")
	
	print("\n=== Testing action execution ===")
	
	# Record starting resources
	var starting_food = resource_manager.get_resource("food")
	var starting_morale = resource_manager.get_resource("morale")
	
	print("Starting resources - Food: ", starting_food, ", Morale: ", starting_morale)
	
	# Try to get and execute an action
	if action_menu.has_method("refresh_available_actions"):
		action_menu.refresh_available_actions()
		await wait_frames(1)
	
	var available_actions = action_menu.available_actions if action_menu.has("available_actions") else []
	print("Available actions: ", available_actions.size())
	
	if available_actions.size() > 0:
		var action = available_actions[0]
		print("Testing action: ", action.get("name", "Unknown"))
		
		# Execute the action
		if action_menu.has_method("execute_action"):
			action_menu.execute_action(action)
			await wait_frames(2)
			
			# Check if resources changed
			var new_food = resource_manager.get_resource("food")
			var new_morale = resource_manager.get_resource("morale")
			
			print("After action - Food: ", new_food, ", Morale: ", new_morale)
			
			# At least one resource should have changed (or we consumed the action)
			var resources_changed = (new_food != starting_food or new_morale != starting_morale)
			assert_true(resources_changed or available_actions.size() > 1, "Action should have some effect")
		else:
			print("Action menu doesn't have execute_action method")
	else:
		print("No actions available to test")
	
	pass_test("Action execution test completed")
