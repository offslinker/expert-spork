extends Node

var guerrilla_tactics
var test_results = []

func _ready():
	print("\n=== Testing Guerrilla Tactics System ===\n")
	
	guerrilla_tactics = load("res://scripts/guerrilla_tactics.gd").new()
	add_child(guerrilla_tactics)
	
	await get_tree().process_frame
	
	run_tests()
	print_results()
	
	get_tree().quit()

func run_tests():
	test_operation_planning()
	test_hit_and_run()
	test_ambush_setup()
	test_raid_execution()
	test_terrain_learning()
	test_success_chance_calculation()
	test_risk_level_calculation()
	test_local_support_mechanics()
	test_enemy_alertness()
	test_operation_preparation()
	test_turn_processing()

func test_operation_planning():
	var test_name = "Operation Planning"
	
	var mock_units = [MockUnit.new(10)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN,
		Vector2i(5, 5),
		mock_units
	)
	
	var passed = operation != null and operation.tactic == guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN
	passed = passed and operation.location == Vector2i(5, 5)
	passed = passed and operation.units_involved.size() == 1
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_hit_and_run():
	var test_name = "Hit and Run Execution"
	
	var mock_units = [MockUnit.new(20)]
	var result = guerrilla_tactics.execute_hit_and_run(Vector2i(10, 10), mock_units)
	
	var passed = result.has("success")
	passed = passed and result.has("tactic")
	passed = passed and result.tactic == "HIT_AND_RUN"
	
	if result.success:
		passed = passed and result.has("gains")
		passed = passed and result.gains.has("enemy_casualties")
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_ambush_setup():
	var test_name = "Ambush Setup"
	
	var mock_units = [MockUnit.new(15)]
	var operation = guerrilla_tactics.set_ambush(Vector2i(7, 8), mock_units)
	
	var passed = operation != null
	passed = passed and operation.tactic == guerrilla_tactics.GuerrillaTactic.AMBUSH
	passed = passed and operation.location == Vector2i(7, 8)
	passed = passed and not operation.is_ready  # Should require preparation
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_raid_execution():
	var test_name = "Raid Execution"
	
	var mock_units = [MockUnit.new(25)]
	var result = guerrilla_tactics.conduct_raid(Vector2i(12, 15), mock_units)
	
	var passed = result.has("success")
	passed = passed and result.tactic == "RAID"
	
	if result.success:
		passed = passed and result.has("gains")
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_terrain_learning():
	var test_name = "Terrain Learning"
	
	var location = Vector2i(5, 5)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.FOREST)
	
	var bonus = guerrilla_tactics.get_terrain_bonus(location)
	
	var passed = guerrilla_tactics.terrain_knowledge.has(location)
	passed = passed and bonus > 1.0  # Forest should provide combat bonus
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_success_chance_calculation():
	var test_name = "Success Chance Calculation"
	
	# Set up favorable conditions
	guerrilla_tactics.local_support = 0.8
	guerrilla_tactics.enemy_alertness = 0.2
	guerrilla_tactics.guerrilla_experience = 100
	
	var mock_units = [MockUnit.new(30)]
	var chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN,
		Vector2i(5, 5),
		mock_units
	)
	
	var passed = chance >= 0.1 and chance <= 0.95  # Should be clamped
	passed = passed and chance > 0.5  # Should be higher with good conditions
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (chance: %.2f)" % [test_name, "PASS" if passed else "FAIL", chance])

func test_risk_level_calculation():
	var test_name = "Risk Level Calculation"
	
	guerrilla_tactics.local_support = 0.7
	guerrilla_tactics.enemy_alertness = 0.3
	
	var risk = guerrilla_tactics.calculate_risk_level(
		guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN,
		Vector2i(5, 5)
	)
	
	var passed = risk >= 0.1 and risk <= 0.9  # Should be clamped
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (risk: %.2f)" % [test_name, "PASS" if passed else "FAIL", risk])

func test_local_support_mechanics():
	var test_name = "Local Support Mechanics"
	
	var initial_support = 0.5
	guerrilla_tactics.local_support = initial_support
	
	guerrilla_tactics.increase_local_support(0.2)
	var passed = guerrilla_tactics.local_support > initial_support
	
	guerrilla_tactics.increase_local_support(1.0)  # Should clamp at 1.0
	passed = passed and guerrilla_tactics.local_support <= 1.0
	
	guerrilla_tactics.increase_local_support(-2.0)  # Should clamp at 0.0
	passed = passed and guerrilla_tactics.local_support >= 0.0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_enemy_alertness():
	var test_name = "Enemy Alertness"
	
	guerrilla_tactics.enemy_alertness = 0.5
	
	guerrilla_tactics.increase_enemy_alertness(0.2)
	var passed = guerrilla_tactics.enemy_alertness == 0.7
	
	guerrilla_tactics.decrease_enemy_alertness(0.3)
	passed = passed and is_equal_approx(guerrilla_tactics.enemy_alertness, 0.4)
	
	# Test clamping
	guerrilla_tactics.increase_enemy_alertness(2.0)
	passed = passed and guerrilla_tactics.enemy_alertness <= 1.0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_operation_preparation():
	var test_name = "Operation Preparation"
	
	var mock_units = [MockUnit.new(15)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(5, 5),
		mock_units
	)
	
	var initial_ready = operation.is_ready
	var initial_chance = operation.success_chance
	
	operation.prepare()
	operation.prepare()  # Ambush requires 2 turns
	
	var passed = not initial_ready  # Should start not ready
	passed = passed and operation.is_ready  # Should be ready after preparation
	passed = passed and operation.success_chance >= initial_chance  # Should improve
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_turn_processing():
	var test_name = "Turn Processing"
	
	guerrilla_tactics.enemy_alertness = 0.5
	var initial_alertness = guerrilla_tactics.enemy_alertness
	
	# Create an unprepared operation
	var mock_units = [MockUnit.new(10)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.INFILTRATION,
		Vector2i(3, 3),
		mock_units
	)
	
	var initial_prep = operation.preparation_turns
	
	guerrilla_tactics.process_turn()
	
	var passed = guerrilla_tactics.enemy_alertness < initial_alertness  # Should decrease
	passed = passed and operation.preparation_turns > initial_prep  # Should increase
	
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

# Mock Unit class for testing
class MockUnit:
	var count: int
	var morale: float = 1.0
	
	func _init(p_count: int):
		count = p_count
	
	func get_combat_strength() -> float:
		return count * 1.5 * morale
