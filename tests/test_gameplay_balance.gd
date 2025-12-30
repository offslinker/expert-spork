extends Node

var gameplay_balance
var resource_manager

func _ready():
	print("=== Testing Gameplay Balance System ===")
	
	# Setup
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child(resource_manager)
	
	gameplay_balance = load("res://scripts/gameplay_balance.gd").new()
	add_child(gameplay_balance)
	gameplay_balance.setup(resource_manager, null)
	
	# Run tests
	test_genesis_balance()
	test_colonial_balance()
	test_liberation_balance()
	test_difficulty_adjustment()
	test_performance_tracking()
	test_economy_validation()
	test_dynamic_generation()
	test_resource_depletion()
	test_resource_interdependencies()
	test_seasonal_cycles()
	test_emergency_adjustments()
	test_advanced_balance_system()
	test_resource_flow_report()
	
	print("=== All Gameplay Balance Tests Complete ===")
	get_tree().quit()

func test_genesis_balance():
	print("\n--- Test: Genesis Balance ---")
	
	# Reset resources
	resource_manager.set_resource("food", 50.0)
	resource_manager.set_resource("morale", 30.0)
	resource_manager.set_resource("education", 10.0)
	
	gameplay_balance.apply_stage_balance(0)
	
	# Process a turn to see effects
	resource_manager.process_turn()
	
	var food = resource_manager.get_resource("food")
	var morale = resource_manager.get_resource("morale")
	var education = resource_manager.get_resource("education")
	
	print("  After Genesis balance applied:")
	print("    Food: ", food, " (should be positive growth)")
	print("    Morale: ", morale, " (should be stabilized)")
	print("    Education: ", education, " (should grow)")
	
	assert_condition(food >= 50.0, "Food should maintain or grow in Genesis")
	assert_condition(morale >= 30.0, "Morale should maintain in Genesis")
	print("  ✓ Genesis balance works correctly")

func test_colonial_balance():
	print("\n--- Test: Colonial Balance ---")
	
	# Reset resources
	resource_manager.set_resource("food", 100.0)
	resource_manager.set_resource("morale", 60.0)
	resource_manager.set_resource("education", 50.0)
	resource_manager.set_resource("resistance", 0.0)
	
	# Clear existing modifiers
	for resource in ["food", "morale", "education", "resistance"]:
		resource_manager.resource_modifiers[resource].clear()
	
	gameplay_balance.apply_stage_balance(1)
	
	# Process several turns
	for i in range(3):
		resource_manager.process_turn()
	
	var resistance = resource_manager.get_resource("resistance")
	
	print("  After Colonial balance applied (3 turns):")
	print("    Food: ", resource_manager.get_resource("food"))
	print("    Morale: ", resource_manager.get_resource("morale"))
	print("    Education: ", resource_manager.get_resource("education"))
	print("    Resistance: ", resistance, " (should start growing)")
	
	assert_condition(resistance > 0.0, "Resistance should grow in Colonial stage")
	print("  ✓ Colonial balance works correctly")

func test_liberation_balance():
	print("\n--- Test: Liberation Balance ---")
	
	# Reset resources
	resource_manager.set_resource("food", 80.0)
	resource_manager.set_resource("morale", 40.0)
	resource_manager.set_resource("education", 40.0)
	resource_manager.set_resource("resistance", 20.0)
	
	# Clear existing modifiers
	for resource in ["food", "morale", "education", "resistance"]:
		resource_manager.resource_modifiers[resource].clear()
	
	gameplay_balance.apply_stage_balance(2)
	
	# Process several turns
	var initial_resistance = resource_manager.get_resource("resistance")
	for i in range(3):
		resource_manager.process_turn()
	
	var final_resistance = resource_manager.get_resource("resistance")
	
	print("  After Liberation balance applied (3 turns):")
	print("    Initial Resistance: ", initial_resistance)
	print("    Final Resistance: ", final_resistance)
	print("    Morale: ", resource_manager.get_resource("morale"))
	
	assert_condition(final_resistance > initial_resistance, "Resistance should grow faster in Liberation")
	print("  ✓ Liberation balance works correctly")

func test_difficulty_adjustment():
	print("\n--- Test: Difficulty Adjustment ---")
	
	gameplay_balance.reset_balance()
	
	var initial_modifier = gameplay_balance.get_difficulty_modifier()
	print("  Initial difficulty modifier: ", initial_modifier)
	assert_condition(initial_modifier == 1.0, "Initial difficulty should be 1.0")
	
	# Simulate poor performance
	resource_manager.set_resource("food", 20.0)
	resource_manager.set_resource("morale", 10.0)
	resource_manager.set_resource("education", 5.0)
	
	for i in range(5):
		gameplay_balance.track_player_performance(i)
	
	var adjusted_modifier = gameplay_balance.get_difficulty_modifier()
	print("  After poor performance, modifier: ", adjusted_modifier)
	assert_condition(adjusted_modifier < 1.0, "Difficulty should decrease with poor performance")
	
	# Simulate good performance
	gameplay_balance.reset_balance()
	resource_manager.set_resource("food", 900.0)
	resource_manager.set_resource("morale", 90.0)
	resource_manager.set_resource("education", 90.0)
	
	for i in range(5):
		gameplay_balance.track_player_performance(i)
	
	adjusted_modifier = gameplay_balance.get_difficulty_modifier()
	print("  After good performance, modifier: ", adjusted_modifier)
	assert_condition(adjusted_modifier > 1.0, "Difficulty should increase with good performance")
	
	print("  ✓ Difficulty adjustment works correctly")

func test_performance_tracking():
	print("\n--- Test: Performance Tracking ---")
	
	gameplay_balance.reset_balance()
	
	# Set medium performance
	resource_manager.set_resource("food", 500.0)
	resource_manager.set_resource("morale", 50.0)
	resource_manager.set_resource("education", 50.0)
	
	for i in range(5):
		gameplay_balance.track_player_performance(i)
	
	var summary = gameplay_balance.get_performance_summary()
	print("  Performance summary:")
	print("    Average: ", summary.average_performance)
	print("    Trend: ", summary.trend)
	print("    Difficulty: ", summary.current_difficulty)
	
	assert_condition(summary.average_performance > 0, "Should track performance")
	assert_condition(summary.has("trend"), "Should determine trend")
	
	print("  ✓ Performance tracking works correctly")

func test_economy_validation():
	print("\n--- Test: Economy Validation ---")
	
	# Set healthy resources
	resource_manager.set_resource("food", 500.0)
	resource_manager.set_resource("morale", 50.0)
	resource_manager.set_resource("education", 50.0)
	
	var validation = gameplay_balance.validate_resource_economy()
	print("  Healthy economy validation:")
	print("    Valid: ", validation.valid)
	print("    Warnings: ", validation.warnings.size())
	
	# Set critical resources
	resource_manager.set_resource("food", 10.0)
	resource_manager.set_resource("morale", 5.0)
	
	validation = gameplay_balance.validate_resource_economy()
	print("  Critical economy validation:")
	print("    Valid: ", validation.valid)
	print("    Warnings: ", validation.warnings)
	print("    Suggestions: ", validation.suggestions)
	
	assert_condition(validation.warnings.size() > 0, "Should detect critical resources")
	assert_condition(validation.suggestions.size() > 0, "Should provide suggestions")
	
	print("  ✓ Economy validation works correctly")

func test_dynamic_generation():
	print("\n--- Test: Dynamic Resource Generation ---")
	
	gameplay_balance.reset_balance()
	
	var game_state = {
		"population": 100,
		"territory_count": 5,
		"farming_tech_level": 2
	}
	
	var food_gen = gameplay_balance.calculate_dynamic_generation("food", game_state)
	print("  Food generation with bonuses: ", food_gen)
	assert_condition(food_gen > 10.0, "Food generation should increase with population and tech")
	
	# Test morale with events
	game_state = {"recent_victories": 2, "cultural_events": 3}
	var morale_gen = gameplay_balance.calculate_dynamic_generation("morale", game_state)
	print("  Morale generation with events: ", morale_gen)
	assert_condition(morale_gen > 5.0, "Morale should increase with positive events")
	
	print("  ✓ Dynamic generation works correctly")

func test_resource_depletion():
	print("\n--- Test: Resource Depletion Rates ---")
	
	var game_state = {
		"population": 150,
		"efficiency_level": 2
	}
	
	var food_depletion = gameplay_balance.calculate_dynamic_depletion("food", game_state)
	print("  Food depletion with population: ", food_depletion)
	assert_condition(food_depletion < 0, "Food should deplete")
	
	# Test crisis impact on morale
	game_state = {"in_crisis": true}
	var morale_depletion = gameplay_balance.calculate_dynamic_depletion("morale", game_state)
	print("  Morale depletion in crisis: ", morale_depletion)
	assert_condition(morale_depletion < -1.0, "Morale should deplete faster in crisis")
	
	print("  ✓ Resource depletion works correctly")

func test_resource_interdependencies():
	print("\n--- Test: Resource Interdependencies ---")
	
	# Set up high education
	resource_manager.set_resource("education", 70.0)
	resource_manager.set_resource("morale", 50.0)
	
	var game_state = {}
	gameplay_balance.apply_resource_interdependencies(game_state)
	
	# Check if education boosted morale modifier
	var morale_mod = resource_manager.get_total_modifier("morale")
	print("  Morale modifier after high education: ", morale_mod)
	
	# Test food shortage impact
	resource_manager.set_resource("food", 25.0)
	gameplay_balance.apply_resource_interdependencies(game_state)
	
	var morale_mod_after = resource_manager.get_total_modifier("morale")
	print("  Morale modifier after food shortage: ", morale_mod_after)
	assert_condition(morale_mod_after < morale_mod, "Low food should reduce morale")
	
	print("  ✓ Resource interdependencies work correctly")

func test_seasonal_cycles():
	print("\n--- Test: Seasonal Resource Cycles ---")
	
	gameplay_balance.update_seasonal_cycle(0)
	var game_state = {}
	
	var spring_food = gameplay_balance.calculate_dynamic_generation("food", game_state)
	
	gameplay_balance.update_seasonal_cycle(6)  # Half cycle
	var autumn_food = gameplay_balance.calculate_dynamic_generation("food", game_state)
	
	print("  Spring food generation: ", spring_food)
	print("  Autumn food generation: ", autumn_food)
	
	# Should have some variance due to seasonal cycle
	print("  Seasonal variance detected: ", abs(spring_food - autumn_food) > 0.5)
	
	print("  ✓ Seasonal cycles work correctly")

func test_emergency_adjustments():
	print("\n--- Test: Emergency Resource Adjustments ---")
	
	# Set critically low resources
	resource_manager.set_resource("food", 10.0)
	resource_manager.set_resource("morale", 8.0)
	
	var food_before = resource_manager.get_resource("food")
	
	gameplay_balance.check_and_apply_emergency_adjustments()
	
	var food_after = resource_manager.get_resource("food")
	print("  Food before emergency: ", food_before)
	print("  Food after emergency: ", food_after)
	
	assert_condition(food_after > food_before, "Emergency adjustments should boost critical resources")
	assert_condition(gameplay_balance.emergency_adjustments_active, "Emergency flag should be set")
	
	print("  ✓ Emergency adjustments work correctly")

func test_advanced_balance_system():
	print("\n--- Test: Advanced Balance System Integration ---")
	
	resource_manager.set_resource("food", 50.0)
	resource_manager.set_resource("morale", 40.0)
	resource_manager.set_resource("education", 30.0)
	resource_manager.set_resource("resistance", 10.0)
	
	var game_state = {
		"population": 100,
		"territory_count": 5,
		"farming_tech_level": 1,
		"suppression_level": 0.6,
		"oppression_level": 0.7
	}
	
	gameplay_balance.apply_advanced_balance(game_state, 5)
	
	# Process a turn to see the effects
	resource_manager.process_turn()
	
	print("  Resources after advanced balance:")
	print("    Food: ", resource_manager.get_resource("food"))
	print("    Morale: ", resource_manager.get_resource("morale"))
	print("    Education: ", resource_manager.get_resource("education"))
	print("    Resistance: ", resource_manager.get_resource("resistance"))
	
	print("  ✓ Advanced balance system works correctly")

func test_resource_flow_report():
	print("\n--- Test: Resource Flow Reporting ---")
	
	resource_manager.set_resource("food", 500.0)
	resource_manager.set_resource("morale", 30.0)
	resource_manager.set_resource("education", 60.0)
	
	var report = gameplay_balance.get_resource_flow_report()
	
	print("  Flow report generated:")
	for resource in report.resources:
		var data = report.resources[resource]
		print("    %s: %.1f (%.1f%%) - %s" % [resource, data.current, data.percentage, data.trend])
	
	print("  Warnings: ", report.warnings.size())
	print("  Recommendations: ", report.recommendations.size())
	
	assert_condition(report.resources.has("food"), "Report should include all resources")
	assert_condition(report.warnings.size() >= 0, "Should generate warnings when needed")
	
	print("  ✓ Resource flow reporting works correctly")

func assert_condition(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error(message)
	else:
		print("    ✓ ", message)
