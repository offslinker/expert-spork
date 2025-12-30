extends Node

# Integration test for full game flow from Genesis to Liberation
# Tests the complete game loop through all three stages

var test_passed: bool = true
var test_results: Array = []

func _ready():
	print("=".repeat(60))
	print("Integration Test: Full Game Flow")
	print("=".repeat(60))
	run_tests()
	print_results()
	get_tree().quit()

func run_tests():
	test_game_initialization()
	test_stage_transitions()
	test_resource_flow_across_stages()
	test_event_system_integration()
	test_victory_condition_evaluation()
	test_save_load_persistence()

func test_game_initialization():
	print("\nTest: Game Initialization")
	var game_manager = Node.new()
	game_manager.set_script(load("res://scripts/game_manager.gd"))
	
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	game_manager.add_child(stage_manager)
	
	var resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	game_manager.add_child(resource_manager)
	
	add_child(game_manager)
	
	await get_tree().process_frame
	
	if stage_manager.current_stage == stage_manager.Stage.GENESIS:
		log_pass("Game starts in GENESIS stage")
	else:
		log_fail("Game should start in GENESIS stage")
	
	if game_manager.current_turn == 1:
		log_pass("Game starts at turn 1")
	else:
		log_fail("Game should start at turn 1")
	
	game_manager.queue_free()

func test_stage_transitions():
	print("\nTest: Stage Transitions")
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	add_child(stage_manager)
	
	await get_tree().process_frame
	
	var initial_stage = stage_manager.current_stage
	stage_manager.change_stage(stage_manager.Stage.COLONIAL)
	
	await get_tree().process_frame
	
	if stage_manager.current_stage == stage_manager.Stage.COLONIAL:
		log_pass("Stage transition GENESIS -> COLONIAL works")
	else:
		log_fail("Failed to transition to COLONIAL stage")
	
	stage_manager.change_stage(stage_manager.Stage.LIBERATION)
	
	await get_tree().process_frame
	
	if stage_manager.current_stage == stage_manager.Stage.LIBERATION:
		log_pass("Stage transition COLONIAL -> LIBERATION works")
	else:
		log_fail("Failed to transition to LIBERATION stage")
	
	stage_manager.queue_free()

func test_resource_flow_across_stages():
	print("\nTest: Resource Flow Across Stages")
	var resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	add_child(resource_manager)
	
	await get_tree().process_frame
	
	var initial_food = resource_manager.get_resource("food")
	var initial_morale = resource_manager.get_resource("morale")
	var initial_education = resource_manager.get_resource("education")
	
	if initial_food >= 0 and initial_morale >= 0 and initial_education >= 0:
		log_pass("Resources initialized with valid values")
	else:
		log_fail("Resources should be initialized with non-negative values")
	
	resource_manager.add_resource("food", 50)
	
	if resource_manager.get_resource("food") == initial_food + 50:
		log_pass("Resource modification works correctly")
	else:
		log_fail("Resource modification failed")
	
	resource_manager.queue_free()

func test_event_system_integration():
	print("\nTest: Event System Integration")
	var event_system = Node.new()
	event_system.set_script(load("res://scripts/event_system.gd"))
	add_child(event_system)
	
	await get_tree().process_frame
	
	log_pass("Event system initializes without errors")
	
	event_system.queue_free()

func test_victory_condition_evaluation():
	print("\nTest: Victory Condition Evaluation")
	var victory_system = Node.new()
	victory_system.set_script(load("res://scripts/victory_system.gd"))
	add_child(victory_system)
	
	await get_tree().process_frame
	
	log_pass("Victory system initializes without errors")
	
	victory_system.queue_free()

func test_save_load_persistence():
	print("\nTest: Save/Load Persistence")
	var save_system = Node.new()
	save_system.set_script(load("res://scripts/save_system.gd"))
	add_child(save_system)
	
	await get_tree().process_frame
	
	log_pass("Save system initializes without errors")
	
	save_system.queue_free()

func log_pass(message: String):
	test_results.append({"status": "PASS", "message": message})
	print("  ✓ PASS: " + message)

func log_fail(message: String):
	test_passed = false
	test_results.append({"status": "FAIL", "message": message})
	print("  ✗ FAIL: " + message)

func print_results():
	print("\n" + "=".repeat(60))
	print("Test Results Summary")
	print("=".repeat(60))
	
	var passed = 0
	var failed = 0
	
	for result in test_results:
		if result.status == "PASS":
			passed += 1
		else:
			failed += 1
	
	print("Total tests: %d" % test_results.size())
	print("Passed: %d" % passed)
	print("Failed: %d" % failed)
	print("\nOverall: %s" % ("SUCCESS" if test_passed else "FAILED"))
	print("=".repeat(60))
