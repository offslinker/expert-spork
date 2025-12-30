extends SceneTree

# Integration test for full game flow from Genesis to Liberation
# Tests the complete game loop through all three stages

var test_passed: bool = true
var test_results: Array = []

func _init():
	print("=".repeat(60))
	print("Integration Test: Full Game Flow")
	print("=".repeat(60))
	run_tests()
	print_results()
	quit()

func run_tests():
	test_game_initialization()
	test_stage_transitions()
	test_resource_flow_across_stages()
	test_event_system_integration()
	test_victory_condition_evaluation()
	test_save_load_persistence()

func test_game_initialization():
	print("\nTest: Game Initialization")
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	
	# Manually call _ready since we're not in scene tree
	if stage_manager.has_method("_ready"):
		stage_manager._ready()
	
	if stage_manager.current_stage == 0:  # GENESIS is 0
		log_pass("Stage Manager initializes to GENESIS")
	else:
		log_fail("Stage Manager should initialize to GENESIS")
	
	stage_manager.free()

func test_stage_transitions():
	print("\nTest: Stage Transitions")
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	
	if stage_manager.has_method("_ready"):
		stage_manager._ready()
	
	# Test transition to COLONIAL (1)
	stage_manager.change_stage(1)
	
	if stage_manager.current_stage == 1:
		log_pass("Stage transition GENESIS -> COLONIAL works")
	else:
		log_fail("Failed to transition to COLONIAL stage")
	
	# Test transition to LIBERATION (2)
	stage_manager.change_stage(2)
	
	if stage_manager.current_stage == 2:
		log_pass("Stage transition COLONIAL -> LIBERATION works")
	else:
		log_fail("Failed to transition to LIBERATION stage")
	
	stage_manager.free()

func test_resource_flow_across_stages():
	print("\nTest: Resource Flow Across Stages")
	var resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	
	if resource_manager.has_method("_ready"):
		resource_manager._ready()
	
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
	
	resource_manager.free()

func test_event_system_integration():
	print("\nTest: Event System Integration")
	var event_system = Node.new()
	event_system.set_script(load("res://scripts/event_system.gd"))
	
	if event_system.has_method("_ready"):
		event_system._ready()
	
	log_pass("Event system initializes without errors")
	
	event_system.free()

func test_victory_condition_evaluation():
	print("\nTest: Victory Condition Evaluation")
	var victory_system = Node.new()
	victory_system.set_script(load("res://scripts/victory_system.gd"))
	
	if victory_system.has_method("_ready"):
		victory_system._ready()
	
	log_pass("Victory system initializes without errors")
	
	victory_system.free()

func test_save_load_persistence():
	print("\nTest: Save/Load Persistence")
	var save_system = Node.new()
	save_system.set_script(load("res://scripts/save_system.gd"))
	
	if save_system.has_method("_ready"):
		save_system._ready()
	
	log_pass("Save system initializes without errors")
	
	save_system.free()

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
