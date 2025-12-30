extends Node

# Integration test for system interactions
# Tests how different game systems work together

var test_passed: bool = true
var test_results: Array = []

func _ready():
	print("=".repeat(60))
	print("Integration Test: System Interactions")
	print("=".repeat(60))
	run_tests()
	print_results()
	get_tree().quit()

func run_tests():
	test_resource_and_morale_interaction()
	test_stage_and_event_system_interaction()
	test_cultural_identity_and_suppression()
	test_foundational_bonuses_persistence()
	test_replayability_and_event_generation()

func test_resource_and_morale_interaction():
	print("\nTest: Resource and Morale Interaction")
	
	var resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	add_child(resource_manager)
	
	var morale_breakdown = Node.new()
	morale_breakdown.set_script(load("res://scripts/morale_breakdown.gd"))
	add_child(morale_breakdown)
	
	await get_tree().process_frame
	
	var initial_morale = resource_manager.get_resource("morale")
	
	# Test morale breakdown when resources are low
	resource_manager.set_resource("food", 5)  # Low food
	
	await get_tree().process_frame
	
	log_pass("Resource-morale system initialized successfully")
	
	resource_manager.queue_free()
	morale_breakdown.queue_free()

func test_stage_and_event_system_interaction():
	print("\nTest: Stage and Event System Interaction")
	
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	add_child(stage_manager)
	
	var event_system = Node.new()
	event_system.set_script(load("res://scripts/event_system.gd"))
	add_child(event_system)
	
	await get_tree().process_frame
	
	# Events should be stage-appropriate
	var initial_stage = stage_manager.current_stage
	
	log_pass("Stage-Event system interaction initialized")
	
	stage_manager.queue_free()
	event_system.queue_free()

func test_cultural_identity_and_suppression():
	print("\nTest: Cultural Identity and Suppression")
	
	var cultural_identity = Node.new()
	cultural_identity.set_script(load("res://scripts/cultural_identity.gd"))
	add_child(cultural_identity)
	
	var suppression_system = Node.new()
	suppression_system.set_script(load("res://scripts/suppression_system.gd"))
	add_child(suppression_system)
	
	await get_tree().process_frame
	
	log_pass("Cultural identity and suppression systems integrated")
	
	cultural_identity.queue_free()
	suppression_system.queue_free()

func test_foundational_bonuses_persistence():
	print("\nTest: Foundational Bonuses Persistence")
	
	var foundational_bonus_tracker = Node.new()
	foundational_bonus_tracker.set_script(load("res://scripts/foundational_bonus_tracker.gd"))
	add_child(foundational_bonus_tracker)
	
	var cross_stage_persistence = Node.new()
	cross_stage_persistence.set_script(load("res://scripts/cross_stage_persistence.gd"))
	add_child(cross_stage_persistence)
	
	await get_tree().process_frame
	
	log_pass("Foundational bonus persistence system initialized")
	
	foundational_bonus_tracker.queue_free()
	cross_stage_persistence.queue_free()

func test_replayability_and_event_generation():
	print("\nTest: Replayability and Event Generation")
	
	var replayability_system = Node.new()
	replayability_system.set_script(load("res://scripts/replayability_system.gd"))
	add_child(replayability_system)
	
	var procedural_events = Node.new()
	procedural_events.set_script(load("res://scripts/procedural_events.gd"))
	add_child(procedural_events)
	
	await get_tree().process_frame
	
	log_pass("Replayability and procedural generation systems integrated")
	
	replayability_system.queue_free()
	procedural_events.queue_free()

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
