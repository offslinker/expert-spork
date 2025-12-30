extends Node

var fortification_system
var test_results = []

func _ready():
	print("\n=== Testing Fortification System ===\n")
	
	fortification_system = load("res://scripts/fortification_system.gd").new()
	add_child(fortification_system)
	
	await get_tree().process_frame
	
	run_tests()
	print_results()
	
	get_tree().quit()

func run_tests():
	test_fortification_construction()
	test_construction_costs()
	test_fortification_types()
	test_fortification_upgrade()
	test_garrison_assignment()
	test_defense_bonus_calculation()
	test_fortification_damage()
	test_fortification_repair()
	test_camouflage()
	test_defensive_positions()
	test_nearby_fortifications()
	test_turn_processing()

func test_fortification_construction():
	var test_name = "Fortification Construction"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(5, 5)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BUNKER
	)
	
	var passed = fort != null
	passed = passed and fortification_system.fortifications.has(location)
	passed = passed and fort.fortification_type == fortification_system.FortificationType.BUNKER
	passed = passed and fort.level == 1
	passed = passed and fort.health > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_construction_costs():
	var test_name = "Construction Costs"
	
	var bunker_cost = fortification_system.get_construction_cost(
		fortification_system.FortificationType.BUNKER
	)
	var barricade_cost = fortification_system.get_construction_cost(
		fortification_system.FortificationType.BARRICADE
	)
	
	var passed = bunker_cost.resources > barricade_cost.resources
	passed = passed and bunker_cost.time > barricade_cost.time
	passed = passed and barricade_cost.time == 1  # Quick to build
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_fortification_types():
	var test_name = "Fortification Types"
	
	fortification_system.total_construction_resources = 5000
	
	var bunker = fortification_system.construct_fortification(
		Vector2i(1, 1),
		fortification_system.FortificationType.BUNKER
	)
	var watchtower = fortification_system.construct_fortification(
		Vector2i(2, 2),
		fortification_system.FortificationType.WATCHTOWER
	)
	var tunnel = fortification_system.construct_fortification(
		Vector2i(3, 3),
		fortification_system.FortificationType.TUNNEL_NETWORK
	)
	
	var passed = bunker != null and watchtower != null and tunnel != null
	passed = passed and bunker.max_health > watchtower.max_health
	passed = passed and watchtower.get_vision_range() > bunker.get_vision_range()
	passed = passed and tunnel.get_garrison_capacity() > bunker.get_garrison_capacity()
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_fortification_upgrade():
	var test_name = "Fortification Upgrade"
	
	fortification_system.total_construction_resources = 5000
	var location = Vector2i(10, 10)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BARRICADE
	)
	
	var initial_level = fort.level
	var initial_health = fort.max_health
	
	var success = fortification_system.upgrade_fortification(location)
	
	var passed = success
	passed = passed and fort.level == initial_level + 1
	passed = passed and fort.max_health > initial_health
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_garrison_assignment():
	var test_name = "Garrison Assignment"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(7, 7)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BUNKER
	)
	
	var mock_units = [MockUnit.new(10), MockUnit.new(15)]
	var success = fortification_system.assign_garrison(location, mock_units)
	
	var passed = success
	passed = passed and fort.garrison.size() == 2
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_defense_bonus_calculation():
	var test_name = "Defense Bonus Calculation"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(12, 12)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BUNKER
	)
	
	var initial_bonus = fort.get_defense_bonus()
	
	# Upgrade should increase bonus
	fortification_system.total_construction_resources = 5000
	fortification_system.upgrade_fortification(location)
	var upgraded_bonus = fort.get_defense_bonus()
	
	var passed = initial_bonus > 1.0  # Should have defense bonus
	passed = passed and upgraded_bonus > initial_bonus  # Should increase with upgrade
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (initial: %.2f, upgraded: %.2f)" % 
		[test_name, "PASS" if passed else "FAIL", initial_bonus, upgraded_bonus])

func test_fortification_damage():
	var test_name = "Fortification Damage"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(15, 15)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BARRICADE
	)
	
	var initial_health = fort.health
	fortification_system.damage_fortification(location, 30)
	
	var passed = fort.health < initial_health
	passed = passed and fort.health == initial_health - 30
	
	# Test destruction
	fortification_system.damage_fortification(location, 1000)
	passed = passed and not fortification_system.fortifications.has(location)
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_fortification_repair():
	var test_name = "Fortification Repair"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(18, 18)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.BUNKER
	)
	
	fort.apply_damage(50)
	var damaged_health = fort.health
	
	fortification_system.total_construction_resources = 100
	fortification_system.repair_fortification(location, 30)
	
	var passed = fort.health > damaged_health
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_camouflage():
	var test_name = "Fortification Camouflage"
	
	fortification_system.total_construction_resources = 1000
	var location = Vector2i(20, 20)
	var fort = fortification_system.construct_fortification(
		location,
		fortification_system.FortificationType.TUNNEL_NETWORK
	)
	
	var initial_detection = fort.detection_chance
	fortification_system.camouflage_fortification(location)
	
	var passed = fort.is_camouflaged
	passed = passed and fort.detection_chance < initial_detection
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_defensive_positions():
	var test_name = "Defensive Positions"
	
	var center = Vector2i(25, 25)
	var position = fortification_system.create_defensive_position(
		center,
		fortification_system.DefensiveStrategy.LAYERED_DEFENSE
	)
	
	var passed = position != null
	passed = passed and position.center == center
	passed = passed and position.defensive_strategy == fortification_system.DefensiveStrategy.LAYERED_DEFENSE
	
	# Add fortification to position
	fortification_system.total_construction_resources = 1000
	var fort_location = Vector2i(25, 26)
	fortification_system.construct_fortification(
		fort_location,
		fortification_system.FortificationType.BUNKER
	)
	
	fortification_system.add_to_defensive_position(position, fort_location)
	passed = passed and position.fortifications.size() == 1
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_nearby_fortifications():
	var test_name = "Nearby Fortifications Search"
	
	fortification_system.total_construction_resources = 5000
	
	var center = Vector2i(30, 30)
	fortification_system.construct_fortification(center, fortification_system.FortificationType.BUNKER)
	fortification_system.construct_fortification(Vector2i(31, 31), fortification_system.FortificationType.WATCHTOWER)
	fortification_system.construct_fortification(Vector2i(32, 32), fortification_system.FortificationType.BARRICADE)
	fortification_system.construct_fortification(Vector2i(50, 50), fortification_system.FortificationType.BUNKER)
	
	var nearby = fortification_system.get_nearby_fortifications(center, 3)
	
	var passed = nearby.size() == 3  # Should find 3 nearby, exclude the distant one
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (found: %d)" % [test_name, "PASS" if passed else "FAIL", nearby.size()])

func test_turn_processing():
	var test_name = "Turn Processing"
	
	var initial_resources = fortification_system.total_construction_resources
	fortification_system.process_turn()
	
	var passed = fortification_system.total_construction_resources > initial_resources
	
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
	
	func _init(p_count: int):
		count = p_count
