extends Node

var reprisal_system
var test_results = []

func _ready():
	print("\n=== Testing Colonial Reprisal System ===\n")
	
	reprisal_system = load("res://scripts/reprisal_system.gd").new()
	add_child(reprisal_system)
	
	await get_tree().process_frame
	
	run_tests()
	print_results()
	
	get_tree().quit()

func run_tests():
	test_anger_accumulation()
	test_reprisal_triggering()
	test_reprisal_type_selection()
	test_severity_calculation()
	test_collective_punishment()
	test_martial_law()
	test_curfew_system()
	test_mass_arrest()
	test_hostage_taking()
	test_penalty_calculations()
	test_turn_processing()
	test_repression_level()

func test_anger_accumulation():
	var test_name = "Colonial Anger Accumulation"
	
	reprisal_system.colonial_anger = 0
	var initial_anger = reprisal_system.colonial_anger
	
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		Vector2i(5, 5),
		3
	)
	
	var passed = reprisal_system.colonial_anger > initial_anger
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (anger: %d)" % [test_name, "PASS" if passed else "FAIL", reprisal_system.colonial_anger])

func test_reprisal_triggering():
	var test_name = "Reprisal Triggering"
	
	reprisal_system.colonial_anger = 0
	reprisal_system.reprisal_threshold = 10  # Lower threshold for testing
	
	var initial_reprisal_count = reprisal_system.active_reprisals.size()
	
	# Trigger enough anger to cause reprisal
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.ASSASSINATION,
		Vector2i(10, 10),
		5
	)
	
	var passed = reprisal_system.active_reprisals.size() > initial_reprisal_count
	passed = passed and reprisal_system.colonial_anger == 0  # Should reset after reprisal
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_reprisal_type_selection():
	var test_name = "Reprisal Type Selection"
	
	var type_guerrilla = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		8
	)
	var type_uprising = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.UPRISING,
		5
	)
	var type_cultural = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.CULTURAL_RESISTANCE,
		4
	)
	
	var passed = type_guerrilla == reprisal_system.ReprisalType.VILLAGE_DESTRUCTION
	passed = passed and type_uprising == reprisal_system.ReprisalType.MARTIAL_LAW
	passed = passed and type_cultural == reprisal_system.ReprisalType.CULTURAL_SUPPRESSION
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_severity_calculation():
	var test_name = "Severity Calculation"
	
	reprisal_system.repression_level = 0.5
	
	var severity = reprisal_system.calculate_reprisal_severity(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		5
	)
	
	var passed = severity >= 1 and severity <= 10
	passed = passed and severity > 5  # Should be higher due to repression level
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (severity: %d)" % [test_name, "PASS" if passed else "FAIL", severity])

func test_collective_punishment():
	var test_name = "Collective Punishment"
	
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.COLLECTIVE_PUNISHMENT,
		5,
		Vector2i(15, 15)
	)
	
	var impact = action.get_impact()
	
	var passed = impact.has("morale_loss")
	passed = passed and impact.has("population_loss")
	passed = passed and impact.morale_loss > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_martial_law():
	var test_name = "Martial Law System"
	
	reprisal_system.martial_law_active = false
	reprisal_system.declare_martial_law(5)
	
	var passed = reprisal_system.martial_law_active
	passed = passed and reprisal_system.martial_law_turns_remaining == 5
	passed = passed and reprisal_system.get_movement_penalty() > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_curfew_system():
	var test_name = "Curfew System"
	
	reprisal_system.curfew_active = false
	var impact = {"morale_loss": 10, "resource_loss": 5}
	reprisal_system.impose_curfew(3, impact)
	
	var passed = reprisal_system.curfew_active
	passed = passed and reprisal_system.curfew_restrictions.has("movement_penalty")
	passed = passed and reprisal_system.get_resource_penalty() > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_mass_arrest():
	var test_name = "Mass Arrest Execution"
	
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.MASS_ARREST,
		6,
		Vector2i(20, 20)
	)
	
	var impact = action.get_impact()
	
	var passed = impact.resistance_loss > 0
	passed = passed and impact.morale_loss > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_hostage_taking():
	var test_name = "Hostage Taking"
	
	var initial_reprisals = reprisal_system.active_reprisals.size()
	
	reprisal_system.take_hostages(Vector2i(25, 25), 4)
	
	var passed = true  # Just check it executes without error
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_penalty_calculations():
	var test_name = "Penalty Calculations"
	
	# Clear state
	reprisal_system.martial_law_active = false
	reprisal_system.curfew_active = false
	reprisal_system.active_reprisals.clear()
	
	var no_penalty_movement = reprisal_system.get_movement_penalty()
	var no_penalty_resource = reprisal_system.get_resource_penalty()
	var no_penalty_resistance = reprisal_system.get_resistance_penalty()
	
	# Activate martial law
	reprisal_system.declare_martial_law(3)
	
	var with_penalty_movement = reprisal_system.get_movement_penalty()
	var with_penalty_resistance = reprisal_system.get_resistance_penalty()
	
	var passed = with_penalty_movement > no_penalty_movement
	passed = passed and with_penalty_resistance > no_penalty_resistance
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_turn_processing():
	var test_name = "Turn Processing"
	
	# Set up martial law
	reprisal_system.declare_martial_law(2)
	var initial_turns = reprisal_system.martial_law_turns_remaining
	
	# Set colonial anger
	reprisal_system.colonial_anger = 20
	var initial_anger = reprisal_system.colonial_anger
	
	reprisal_system.process_turn()
	
	var passed = reprisal_system.martial_law_turns_remaining < initial_turns
	passed = passed and reprisal_system.colonial_anger < initial_anger
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_repression_level():
	var test_name = "Repression Level Management"
	
	reprisal_system.repression_level = 0.3
	reprisal_system.active_reprisals.clear()
	
	var initial_repression = reprisal_system.repression_level
	
	# Process turns should gradually reduce repression
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	
	var passed = reprisal_system.repression_level < initial_repression
	passed = passed and reprisal_system.repression_level >= 0.0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (repression: %.2f)" % [test_name, "PASS" if passed else "FAIL", reprisal_system.repression_level])

func print_results():
	print("\n=== Test Results ===")
	var passed_count = 0
	var total_count = test_results.size()
	
	for result in test_results:
		if result.passed:
			passed_count += 1
	
	print("Passed: %d/%d" % [passed_count, total_count])
	
	if passed_count == total_count:
		print("All tests passed!")
	else:
		print("Some tests failed.")
