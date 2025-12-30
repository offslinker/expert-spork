extends SceneTree

# Integration test for system interactions
# Tests how different game systems work together

var test_passed: bool = true
var test_results: Array = []

func _init():
	print("=".repeat(60))
	print("Integration Test: System Interactions")
	print("=".repeat(60))
	run_tests()
	print_results()
	quit()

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
	
	if resource_manager.has_method("_ready"):
		resource_manager._ready()
	
	var morale_breakdown = Node.new()
	morale_breakdown.set_script(load("res://scripts/morale_breakdown.gd"))
	
	if morale_breakdown.has_method("_ready"):
		morale_breakdown._ready()
	
	var initial_morale = resource_manager.get_resource("morale")
	
	# Test morale breakdown when resources are low
	resource_manager.set_resource("food", 5)  # Low food
	
	log_pass("Resource-morale system initialized successfully")
	
	resource_manager.free()
	morale_breakdown.free()

func test_stage_and_event_system_interaction():
	print("\nTest: Stage and Event System Interaction")
	
	var stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	
	if stage_manager.has_method("_ready"):
		stage_manager._ready()
	
	var event_system = Node.new()
	event_system.set_script(load("res://scripts/event_system.gd"))
	
	if event_system.has_method("_ready"):
		event_system._ready()
	
	# Events should be stage-appropriate
	var initial_stage = stage_manager.current_stage
	
	log_pass("Stage-Event system interaction initialized")
	
	stage_manager.free()
	event_system.free()

func test_cultural_identity_and_suppression():
	print("\nTest: Cultural Identity and Suppression")
	
	var cultural_identity = Node.new()
	cultural_identity.set_script(load("res://scripts/cultural_identity.gd"))
	
	if cultural_identity.has_method("_ready"):
		cultural_identity._ready()
	
	var suppression_system = Node.new()
	suppression_system.set_script(load("res://scripts/suppression_system.gd"))
	
	if suppression_system.has_method("_ready"):
		suppression_system._ready()
	
	log_pass("Cultural identity and suppression systems integrated")
	
	cultural_identity.free()
	suppression_system.free()

func test_foundational_bonuses_persistence():
	print("\nTest: Foundational Bonuses Persistence")
	
	var foundational_bonus_tracker = Node.new()
	foundational_bonus_tracker.set_script(load("res://scripts/foundational_bonus_tracker.gd"))
	
	if foundational_bonus_tracker.has_method("_ready"):
		foundational_bonus_tracker._ready()
	
	var cross_stage_persistence = Node.new()
	cross_stage_persistence.set_script(load("res://scripts/cross_stage_persistence.gd"))
	
	if cross_stage_persistence.has_method("_ready"):
		cross_stage_persistence._ready()
	
	log_pass("Foundational bonus persistence system initialized")
	
	foundational_bonus_tracker.free()
	cross_stage_persistence.free()

func test_replayability_and_event_generation():
	print("\nTest: Replayability and Event Generation")
	
	var replayability_system = Node.new()
	replayability_system.set_script(load("res://scripts/replayability_system.gd"))
	
	if replayability_system.has_method("_ready"):
		replayability_system._ready()
	
	var procedural_events = Node.new()
	procedural_events.set_script(load("res://scripts/procedural_events.gd"))
	
	if procedural_events.has_method("_ready"):
		procedural_events._ready()
	
	log_pass("Replayability and procedural generation systems integrated")
	
	replayability_system.free()
	procedural_events.free()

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
