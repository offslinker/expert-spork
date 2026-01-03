extends GutTest

# Integration test that starts the game and simulates clicking "Start Game"
# This verifies all systems are properly initialized and connected

var root_scene = preload("res://scenes/root.tscn")
var root

func before_each():
	root = root_scene.instantiate()
	add_child_autofree(root)
	await wait_physics_frames(3)  # Give time for _ready to complete

func test_root_scene_loads():
	assert_not_null(root, "Root scene should load")

func test_main_menu_created_on_start():
	# Root creates MainMenu dynamically, find it by checking children
	var main_menu = null
	for child in root.get_children():
		if child.name == "MainMenu" or child.get_script() == load("res://scripts/main_menu.gd"):
			main_menu = child
			break
	
	assert_not_null(main_menu, "MainMenu should be created in root")

func test_start_button_exists():
	var main_menu = null
	for child in root.get_children():
		if child.name == "MainMenu" or (child.get_script() and child.get_script().resource_path.contains("main_menu")):
			main_menu = child
			break
	
	if main_menu:
		var start_button = main_menu.get_node_or_null("VBoxContainer/StartButton")
		assert_not_null(start_button, "Start button should exist")

func test_start_game_creates_game_scene():
	# Find main menu
	var main_menu = null
	for child in root.get_children():
		if child.name == "MainMenu" or (child.get_script() and child.get_script().resource_path.contains("main_menu")):
			main_menu = child
			break
	
	assert_not_null(main_menu, "MainMenu should exist initially")
	
	# Trigger start game
	root.start_game()
	await wait_physics_frames(5)
	
	# Game scene should now be created
	var game_scene = null
	for child in root.get_children():
		if child.name == "Main" or (child.get_script() and child.get_script().resource_path.contains("main")):
			game_scene = child
			break
	
	assert_not_null(game_scene, "Game scene should be created after start_game")

func test_game_systems_initialized_after_start():
	# Start the game
	root.start_game()
	await wait_physics_frames(5)
	
	# Find the game scene
	var game_scene = null
	for child in root.get_children():
		if child.name == "Main":
			game_scene = child
			break
	
	if game_scene:
		# Check critical game systems are present in game scene
		var game_manager = game_scene.get_node_or_null("GameManager")
		var resource_manager = game_scene.get_node_or_null("ResourceManager")
		var stage_manager = game_scene.get_node_or_null("StageManager")
		
		assert_not_null(game_manager, "GameManager should exist in game scene")
		assert_not_null(resource_manager, "ResourceManager should exist in game scene")
		assert_not_null(stage_manager, "StageManager should exist in game scene")

func test_hud_systems_initialized_after_start():
	# Start the game
	root.start_game()
	await wait_physics_frames(5)
	
	# Find the game scene
	var game_scene = null
	for child in root.get_children():
		if child.name == "Main":
			game_scene = child
			break
	
	if game_scene:
		# Check both HUD panels exist in game scene
		var left_hud = game_scene.get_node_or_null("LeftHUD")
		var right_hud = game_scene.get_node_or_null("RightHUD")
		
		assert_not_null(left_hud, "LeftHUD should exist in game scene")
		assert_not_null(right_hud, "RightHUD should exist in game scene")

func test_hud_update_methods_exist():
	# Start the game
	root.start_game()
	await wait_physics_frames(5)
	
	# Find the game scene
	var game_scene = null
	for child in root.get_children():
		if child.name == "Main":
			game_scene = child
			break
	
	if game_scene:
		var left_hud = game_scene.get_node_or_null("LeftHUD")
		var right_hud = game_scene.get_node_or_null("RightHUD")
		
		if left_hud:
			assert_true(left_hud.has_method("update_resources"), "LeftHUD should have update_resources method")
			assert_true(left_hud.has_method("update_turn"), "LeftHUD should have update_turn method")
			assert_true(left_hud.has_method("update_identity"), "LeftHUD should have update_identity method")
		
		if right_hud:
			assert_true(right_hud.has_method("update_objectives"), "RightHUD should have update_objectives method")
			assert_true(right_hud.has_method("on_turn_ended"), "RightHUD should have on_turn_ended method")

func test_no_errors_on_first_turn():
	# Start the game
	root.start_game()
	await wait_physics_frames(5)
	
	# Find the game scene
	var game_scene = null
	for child in root.get_children():
		if child.name == "Main":
			game_scene = child
			break
	
	if game_scene:
		var game_manager = game_scene.get_node_or_null("GameManager")
		
		if game_manager:
			# Game should have started at turn 1
			assert_eq(game_manager.current_turn, 1, "Game should start at turn 1")
			
			# Try to end the turn - this will test update_resources calls
			game_manager.end_turn()
			await wait_physics_frames(3)
			
			# Should have progressed to turn 2
			assert_eq(game_manager.current_turn, 2, "Game should progress to turn 2 after end_turn")
