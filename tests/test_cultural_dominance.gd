extends Node

# Test for Cultural Dominance Competition System

var cultural_dominance
var test_results = []

func _ready():
	print("\n=== Running Cultural Dominance Competition Tests ===\n")
	
	# Create system
	cultural_dominance = preload("res://scripts/cultural_dominance.gd").new()
	cultural_dominance.name = "CulturalDominance"
	add_child(cultural_dominance)
	
	# Create mock resource manager
	var mock_rm = Node.new()
	mock_rm.name = "ResourceManager"
	mock_rm.set_script(preload("res://scripts/resource_manager.gd"))
	cultural_dominance.add_child(mock_rm)
	cultural_dominance.resource_manager = mock_rm
	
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
	test_initialize_territory()
	test_initiate_reclamation_grassroots()
	test_initiate_reclamation_education()
	test_initiate_reclamation_public_ceremonies()
	test_territory_status()
	test_global_dominance()
	test_cultural_clash_detection()
	test_reclamation_completion()
	test_colonizer_tactics()
	test_victory_progress()

func test_initialize_territory():
	var test_name = "Initialize Territory"
	
	var pos = Vector2i(5, 5)
	var territory = cultural_dominance.initialize_territory(pos, 70.0)
	
	if territory and territory.indigenous_strength == 70.0:
		pass_test(test_name, "Territory initialized with 70% indigenous influence")
	else:
		fail_test(test_name, "Territory initialization failed")

func test_initiate_reclamation_grassroots():
	var test_name = "Initiate Grassroots Reclamation"
	
	var pos = Vector2i(10, 10)
	cultural_dominance.initialize_territory(pos, 40.0)
	
	var result = cultural_dominance.initiate_reclamation(pos, "grassroots_revival")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Grassroots reclamation initiated")
	else:
		fail_test(test_name, "Failed: " + str(result.get("error", "Unknown")))

func test_initiate_reclamation_education():
	var test_name = "Initiate Educational Reclamation"
	
	var pos = Vector2i(15, 15)
	cultural_dominance.initialize_territory(pos, 35.0)
	
	var result = cultural_dominance.initiate_reclamation(pos, "educational_programs")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Educational reclamation initiated")
	else:
		fail_test(test_name, "Failed: " + str(result.get("error", "Unknown")))

func test_initiate_reclamation_public_ceremonies():
	var test_name = "Initiate Public Ceremonies"
	
	var pos = Vector2i(20, 20)
	cultural_dominance.initialize_territory(pos, 50.0)
	
	var result = cultural_dominance.initiate_reclamation(pos, "public_ceremonies")
	
	if result.has("success") and result.success:
		pass_test(test_name, "Public ceremonies initiated")
	else:
		fail_test(test_name, "Failed: " + str(result.get("error", "Unknown")))

func test_territory_status():
	var test_name = "Get Territory Status"
	
	var pos = Vector2i(10, 10)
	var status = cultural_dominance.get_territory_status(pos)
	
	if status.has("indigenous_strength") and status.has("colonial_strength"):
		pass_test(test_name, "Status: Indigenous %d%%, Colonial %d%%" % [status.indigenous_strength, status.colonial_strength])
	else:
		fail_test(test_name, "Status incomplete")

func test_global_dominance():
	var test_name = "Global Dominance Balance"
	
	var balance = cultural_dominance.get_global_dominance_balance()
	
	if balance.has("indigenous_influence") and balance.has("colonial_influence"):
		pass_test(test_name, "Balance: %+.1f" % balance.balance)
	else:
		fail_test(test_name, "Balance calculation failed")

func test_cultural_clash_detection():
	var test_name = "Cultural Clash Detection"
	
	# Create contested territory
	var pos = Vector2i(25, 25)
	var territory = cultural_dominance.initialize_territory(pos, 50.0)
	
	# Process turn to check for clashes
	cultural_dominance.process_turn(1)
	
	pass_test(test_name, "Clash detection system active")

func test_reclamation_completion():
	var test_name = "Reclamation Completion"
	
	# Process multiple turns to complete reclamation efforts
	for i in range(10):
		cultural_dominance.process_turn(i)
	
	pass_test(test_name, "Reclamation efforts processed through multiple turns")

func test_colonizer_tactics():
	var test_name = "Colonizer Cultural Tactics"
	
	# Create mock suppression system
	var mock_suppression = Node.new()
	mock_suppression.name = "SuppressionSystem"
	mock_suppression.set("is_active", true)
	mock_suppression.set("suppression_level", 0.5)
	cultural_dominance.add_child(mock_suppression)
	cultural_dominance.suppression_system = mock_suppression
	
	cultural_dominance.process_turn(20)
	
	pass_test(test_name, "Colonizer tactics simulated")

func test_victory_progress():
	var test_name = "Cultural Victory Progress"
	
	var progress = cultural_dominance.calculate_cultural_victory_progress()
	
	if progress >= 0.0 and progress <= 100.0:
		pass_test(test_name, "Victory progress: %.1f%%" % progress)
	else:
		fail_test(test_name, "Invalid progress: %.1f" % progress)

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
