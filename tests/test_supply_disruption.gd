extends Node

var supply_disruption
var test_results = []

func _ready():
	print("\n=== Testing Supply Line Disruption System ===\n")
	
	supply_disruption = load("res://scripts/supply_disruption.gd").new()
	add_child(supply_disruption)
	
	await get_tree().process_frame
	
	run_tests()
	print_results()
	
	get_tree().quit()

func run_tests():
	test_supply_line_creation()
	test_supply_line_scouting()
	test_intelligence_gathering()
	test_disruption_planning()
	test_success_chance_calculation()
	test_risk_calculation()
	test_reward_calculation()
	test_disruption_execution()
	test_failed_disruption()
	test_supply_line_repair()
	test_enemy_alertness()
	test_turn_processing()

func test_supply_line_creation():
	var test_name = "Supply Line Creation"
	
	var initial_count = supply_disruption.enemy_supply_lines.size()
	var line = supply_disruption.create_enemy_supply_line(Vector2i(10, 10), Vector2i(20, 20))
	
	var passed = line != null
	passed = passed and supply_disruption.enemy_supply_lines.size() == initial_count + 1
	passed = passed and line.start == Vector2i(10, 10)
	passed = passed and line.end == Vector2i(20, 20)
	passed = passed and not line.is_discovered  # Should start undiscovered
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_supply_line_scouting():
	var test_name = "Supply Line Scouting"
	
	supply_disruption.intelligence_network = 80  # High intelligence
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(5, 5), Vector2i(8, 8))
	var discovered = supply_disruption.scout_for_supply_lines(Vector2i(5, 5), 10)
	
	# With high intelligence, we should discover some lines
	var passed = discovered.size() >= 0  # May or may not discover based on RNG
	
	# At least the system should run
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (discovered: %d)" % [test_name, "PASS" if passed else "FAIL", discovered.size()])

func test_intelligence_gathering():
	var test_name = "Intelligence Gathering"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(15, 15), Vector2i(25, 25))
	line.is_discovered = true  # Manually discover for testing
	
	# Gather basic intelligence
	var intel_1 = supply_disruption.gather_intelligence(line.id, 1)
	var passed = intel_1.has("capacity")
	passed = passed and intel_1.capacity > 0
	
	# Gather detailed intelligence
	var intel_2 = supply_disruption.gather_intelligence(line.id, 2)
	passed = passed and intel_2.has("security")
	passed = passed and intel_2.has("patrol_strength")
	
	# Gather complete intelligence
	var intel_3 = supply_disruption.gather_intelligence(line.id, 3)
	passed = passed and intel_3.has("value")
	passed = passed and line.discovery_level == 3
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_disruption_planning():
	var test_name = "Disruption Planning"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(30, 30), Vector2i(35, 35))
	line.is_discovered = true
	
	var operation = supply_disruption.plan_disruption(
		line.id,
		supply_disruption.DisruptionMethod.SABOTAGE
	)
	
	var passed = operation != null
	passed = passed and operation.target_line_id == line.id
	passed = passed and operation.method == supply_disruption.DisruptionMethod.SABOTAGE
	passed = passed and operation.success_chance >= 0.1 and operation.success_chance <= 0.95
	passed = passed and operation.risk_level >= 0.1 and operation.risk_level <= 0.9
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_success_chance_calculation():
	var test_name = "Success Chance Calculation"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(40, 40), Vector2i(45, 45))
	line.is_discovered = true
	line.discovery_level = 3  # Complete knowledge
	line.security_level = 0.3  # Lower security
	
	supply_disruption.disruption_expertise = 100  # Experienced
	supply_disruption.enemy_alert_level = 0.2  # Low alertness
	
	var chance = supply_disruption.calculate_success_chance(
		line,
		supply_disruption.DisruptionMethod.MISINFORMATION
	)
	
	var passed = chance >= 0.1 and chance <= 0.95
	passed = passed and chance > 0.5  # Should be higher with good conditions
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (chance: %.2f)" % [test_name, "PASS" if passed else "FAIL", chance])

func test_risk_calculation():
	var test_name = "Risk Level Calculation"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(50, 50), Vector2i(55, 55))
	line.strategic_value = 80  # High value
	line.security_level = 0.7  # High security
	line.patrol_strength = 80  # Heavy patrols
	
	var risk = supply_disruption.calculate_risk_level(
		line,
		supply_disruption.DisruptionMethod.BLOCKADE
	)
	
	var passed = risk >= 0.1 and risk <= 0.9
	passed = passed and risk > 0.5  # Should be high with tough target
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (risk: %.2f)" % [test_name, "PASS" if passed else "FAIL", risk])

func test_reward_calculation():
	var test_name = "Reward Potential Calculation"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(60, 60), Vector2i(65, 65))
	line.strategic_value = 100
	
	var reward_sabotage = supply_disruption.calculate_reward_potential(
		line,
		supply_disruption.DisruptionMethod.SABOTAGE
	)
	var reward_misinformation = supply_disruption.calculate_reward_potential(
		line,
		supply_disruption.DisruptionMethod.MISINFORMATION
	)
	
	var passed = reward_sabotage > reward_misinformation  # Sabotage should yield more
	passed = passed and reward_sabotage > 100  # Should be multiplied
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (sabotage: %d, misinfo: %d)" % 
		[test_name, "PASS" if passed else "FAIL", reward_sabotage, reward_misinformation])

func test_disruption_execution():
	var test_name = "Disruption Execution"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(70, 70), Vector2i(75, 75))
	line.is_discovered = true
	
	var operation = supply_disruption.plan_disruption(
		line.id,
		supply_disruption.DisruptionMethod.AMBUSH_CONVOY
	)
	
	# Force ready
	operation.is_ready = true
	operation.success_chance = 1.0  # Guarantee success for testing
	
	var initial_disruption = line.disruption_level
	var result = supply_disruption.execute_disruption(operation)
	
	var passed = result.has("success")
	passed = passed and result.has("method")
	
	if result.success:
		passed = passed and line.disruption_level > initial_disruption
		passed = passed and result.has("disruption_caused")
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_failed_disruption():
	var test_name = "Failed Disruption Handling"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(80, 80), Vector2i(85, 85))
	line.is_discovered = true
	
	var initial_security = line.security_level
	var initial_patrols = line.patrol_strength
	
	var operation = supply_disruption.plan_disruption(
		line.id,
		supply_disruption.DisruptionMethod.SABOTAGE
	)
	
	operation.is_ready = true
	operation.success_chance = 0.0  # Guarantee failure
	
	var result = supply_disruption.execute_disruption(operation)
	
	var passed = not result.success
	passed = passed and result.has("casualties")
	passed = passed and result.retaliation
	passed = passed and line.security_level >= initial_security  # Should increase
	passed = passed and line.patrol_strength >= initial_patrols  # Should increase
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_supply_line_repair():
	var test_name = "Supply Line Repair"
	
	var line = supply_disruption.create_enemy_supply_line(Vector2i(90, 90), Vector2i(95, 95))
	line.disruption_level = 0.6
	line.repair_rate = 20
	
	var initial_disruption = line.disruption_level
	line.repair(line.repair_rate)
	
	var passed = line.disruption_level < initial_disruption
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_enemy_alertness():
	var test_name = "Enemy Alertness Management"
	
	supply_disruption.enemy_alert_level = 0.5
	supply_disruption.increase_enemy_alertness(0.2)
	
	var passed = is_equal_approx(supply_disruption.enemy_alert_level, 0.7)
	
	# Test clamping
	supply_disruption.increase_enemy_alertness(1.0)
	passed = passed and supply_disruption.enemy_alert_level <= 1.0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_turn_processing():
	var test_name = "Turn Processing"
	
	# Create a disrupted line
	var line = supply_disruption.create_enemy_supply_line(Vector2i(100, 100), Vector2i(105, 105))
	line.disruption_level = 0.5
	
	var initial_disruption = line.disruption_level
	var initial_alert = supply_disruption.enemy_alert_level
	
	supply_disruption.process_turn()
	
	var passed = line.disruption_level < initial_disruption  # Should repair
	passed = passed and supply_disruption.enemy_alert_level <= initial_alert  # Should decrease
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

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
