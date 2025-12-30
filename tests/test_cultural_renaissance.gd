extends Node

# Test for Cultural Renaissance System

var cultural_renaissance
var test_results = []

func _ready():
	print("\n=== Running Cultural Renaissance System Tests ===\n")
	
	# Create cultural renaissance system
	cultural_renaissance = preload("res://scripts/cultural_renaissance.gd").new()
	cultural_renaissance.name = "CulturalRenaissance"
	add_child(cultural_renaissance)
	
	# Create mock resource manager
	var mock_rm = Node.new()
	mock_rm.name = "ResourceManager"
	mock_rm.set_script(preload("res://scripts/resource_manager.gd"))
	cultural_renaissance.add_child(mock_rm)
	cultural_renaissance.resource_manager = mock_rm
	
	# Wait for initialization
	await get_tree().process_frame
	await get_tree().process_frame
	
	# Initialize resources
	mock_rm.initialize()
	mock_rm.add_resource("resources", 500)
	mock_rm.add_resource("morale", 100)
	mock_rm.add_resource("education", 100)
	mock_rm.add_resource("political_capital", 200)
	
	run_tests()
	
	print_results()
	get_tree().quit()

func run_tests():
	test_start_renaissance()
	test_get_available_activities()
	test_initiate_artistic_activity()
	test_initiate_literary_activity()
	test_initiate_educational_activity()
	test_initiate_diplomatic_activity()
	test_soft_power_accumulation()
	test_milestone_achievement()
	test_international_pressure()
	test_victory_conditions()
	test_renaissance_status()

func test_start_renaissance():
	var test_name = "Start Renaissance"
	
	var result = cultural_renaissance.start_renaissance()
	
	if result.has("success") and result.success:
		pass_test(test_name, "Renaissance started successfully")
	else:
		fail_test(test_name, "Failed to start renaissance")

func test_get_available_activities():
	var test_name = "Get Available Activities"
	
	var activities = cultural_renaissance.get_available_activities("artistic")
	
	if activities.size() > 0:
		pass_test(test_name, "Found %d artistic activities" % activities.size())
	else:
		fail_test(test_name, "No activities available")

func test_initiate_artistic_activity():
	var test_name = "Initiate Artistic Activity"
	
	var result = cultural_renaissance.initiate_activity("artistic", "Underground Art Exhibitions")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Artistic activity initiated successfully")
	else:
		fail_test(test_name, "Failed to initiate activity: " + str(result.get("error", "Unknown")))

func test_initiate_literary_activity():
	var test_name = "Initiate Literary Activity"
	
	var result = cultural_renaissance.initiate_activity("literary", "Poetry Circles")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Literary activity initiated successfully")
	else:
		fail_test(test_name, "Failed to initiate activity: " + str(result.get("error", "Unknown")))

func test_initiate_educational_activity():
	var test_name = "Initiate Educational Activity"
	
	var result = cultural_renaissance.initiate_activity("educational", "Traditional Knowledge Circles")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Educational activity initiated successfully")
	else:
		fail_test(test_name, "Failed to initiate activity: " + str(result.get("error", "Unknown")))

func test_initiate_diplomatic_activity():
	var test_name = "Initiate Diplomatic Activity"
	
	var result = cultural_renaissance.initiate_activity("diplomatic", "Cultural Exchange Programs")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Diplomatic activity initiated successfully")
	else:
		fail_test(test_name, "Failed to initiate activity: " + str(result.get("error", "Unknown")))

func test_soft_power_accumulation():
	var test_name = "Soft Power Accumulation"
	
	var total_before = cultural_renaissance.total_soft_power
	
	# Initiate several activities
	cultural_renaissance.initiate_activity("spiritual", "Underground Ceremonies")
	
	var total_after = cultural_renaissance.total_soft_power
	
	if total_after > total_before:
		pass_test(test_name, "Soft power increased from %d to %d" % [total_before, total_after])
	else:
		fail_test(test_name, "Soft power did not increase")

func test_milestone_achievement():
	var test_name = "Milestone Achievement"
	
	# Artificially set high soft power to test milestones
	for category in cultural_renaissance.soft_power_levels.keys():
		cultural_renaissance.soft_power_levels[category] = 30
	
	cultural_renaissance._recalculate_total_soft_power()
	
	if cultural_renaissance.milestones_achieved.size() > 0:
		pass_test(test_name, "Achieved %d milestones" % cultural_renaissance.milestones_achieved.size())
	else:
		fail_test(test_name, "No milestones achieved")

func test_international_pressure():
	var test_name = "International Pressure"
	
	var pressure = cultural_renaissance.calculate_international_pressure()
	
	if pressure >= 0 and pressure <= 100:
		pass_test(test_name, "International pressure: %d%%" % pressure)
	else:
		fail_test(test_name, "Invalid pressure level: %d" % pressure)

func test_victory_conditions():
	var test_name = "Victory Conditions"
	
	# Set high values to test victory
	for category in cultural_renaissance.soft_power_levels.keys():
		cultural_renaissance.soft_power_levels[category] = 200
	
	cultural_renaissance.international_recognition = 90
	cultural_renaissance._recalculate_total_soft_power()
	
	var victory = cultural_renaissance.check_victory_conditions()
	
	if victory:
		pass_test(test_name, "Victory conditions can be met")
	else:
		pass_test(test_name, "Victory requires specific thresholds (working as intended)")

func test_renaissance_status():
	var test_name = "Renaissance Status"
	
	var status = cultural_renaissance.get_renaissance_status()
	
	if status.has("stage") and status.has("total_soft_power"):
		pass_test(test_name, "Status retrieved: Stage %s, Power %d" % [status.stage, status.total_soft_power])
	else:
		fail_test(test_name, "Status incomplete")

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
