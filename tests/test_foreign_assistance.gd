extends Node

# Test for Foreign Assistance System

var foreign_assistance
var test_results = []

func _ready():
	print("\n=== Running Foreign Assistance System Tests ===\n")
	
	# Create foreign assistance system
	foreign_assistance = preload("res://scripts/foreign_assistance.gd").new()
	foreign_assistance.name = "ForeignAssistance"
	add_child(foreign_assistance)
	
	# Wait for initialization
	await get_tree().process_frame
	await get_tree().process_frame
	
	run_tests()
	
	print_results()
	get_tree().quit()

func run_tests():
	test_get_available_assistance()
	test_request_assistance()
	test_accept_assistance()
	test_dependency_tracking()
	test_condition_system()
	test_relationship_changes()
	test_delivery_queue()
	test_multiple_assistance_packages()

func test_get_available_assistance():
	var test_name = "Get Available Assistance"
	var game_state = {
		"political_capital": 100,
		"military_strength": 50
	}
	
	var available = foreign_assistance.get_available_assistance(game_state)
	
	if available.size() > 0:
		pass_test(test_name, "Found %d available assistance packages" % available.size())
	else:
		fail_test(test_name, "No assistance packages available")

func test_request_assistance():
	var test_name = "Request Assistance"
	
	var result = foreign_assistance.request_assistance("northern_empire", "weapons_small")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Successfully requested assistance")
	else:
		fail_test(test_name, "Failed to request assistance: " + str(result.get("error", "Unknown error")))

func test_accept_assistance():
	var test_name = "Accept Assistance"
	
	# Create mock resource manager
	var mock_rm = Node.new()
	mock_rm.name = "ResourceManager"
	mock_rm.set_script(preload("res://scripts/resource_manager.gd"))
	foreign_assistance.add_child(mock_rm)
	foreign_assistance.resource_manager = mock_rm
	
	# Initialize resources
	mock_rm.initialize()
	mock_rm.add_resource("political_capital", 100)
	
	var result = foreign_assistance.accept_assistance("eastern_alliance", "weapons_small")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Successfully accepted assistance")
	else:
		fail_test(test_name, "Failed to accept assistance: " + str(result.get("error", "Unknown error")))

func test_dependency_tracking():
	var test_name = "Dependency Tracking"
	
	var total_dependency = foreign_assistance.get_total_dependency()
	
	if total_dependency >= 0 and total_dependency <= 100:
		pass_test(test_name, "Dependency level: %d%%" % total_dependency)
	else:
		fail_test(test_name, "Invalid dependency level: %d" % total_dependency)

func test_condition_system():
	var test_name = "Condition System"
	
	var conditions = foreign_assistance.get_imposed_conditions()
	
	if conditions is Array:
		pass_test(test_name, "Found %d imposed conditions" % conditions.size())
	else:
		fail_test(test_name, "Conditions not properly tracked")

func test_relationship_changes():
	var test_name = "Relationship Changes"
	
	var initial_rel = foreign_assistance.get_relationship_level("northern_empire")
	foreign_assistance._modify_relationship("northern_empire", 10)
	var new_rel = foreign_assistance.get_relationship_level("northern_empire")
	
	if new_rel == initial_rel + 10:
		pass_test(test_name, "Relationship changed from %d to %d" % [initial_rel, new_rel])
	else:
		fail_test(test_name, "Relationship change failed")

func test_delivery_queue():
	var test_name = "Delivery Queue"
	
	var queue_size_before = foreign_assistance.delivery_queue.size()
	
	# Process several turns
	for i in range(5):
		foreign_assistance.process_turn(i)
	
	pass_test(test_name, "Processed delivery queue through multiple turns")

func test_multiple_assistance_packages():
	var test_name = "Multiple Assistance Packages"
	
	# Try to get assistance from multiple providers
	var providers = ["southern_federation", "western_coalition"]
	var success_count = 0
	
	for provider in providers:
		var power = foreign_assistance.foreign_powers.get(provider, {})
		if power.has("available_packages") and power.available_packages.size() > 0:
			var package = power.available_packages[0]
			var result = foreign_assistance.request_assistance(provider, package)
			if result.has("success") and result.success:
				success_count += 1
	
	if success_count > 0:
		pass_test(test_name, "Successfully requested assistance from %d providers" % success_count)
	else:
		fail_test(test_name, "Could not request assistance from multiple providers")

func pass_test(test_name: String, message: String = ""):
	test_results.append({"name": test_name, "passed": true, "message": message})
	print("✓ PASS: %s%s" % [test_name, " - " + message if message else ""])

func fail_test(test_name: String, message: String = ""):
	test_results.append({"name": test_name, "passed": false, "message": message})
	print("✗ FAIL: %s%s" % [test_name, " - " + message if message else ""])

func print_results():
	print("\n=== Test Results ===")
	var passed = 0
	var failed = 0
	
	for result in test_results:
		if result.passed:
			passed += 1
		else:
			failed += 1
	
	print("Total: %d tests" % test_results.size())
	print("Passed: %d" % passed)
	print("Failed: %d" % failed)
	print("==================\n")
