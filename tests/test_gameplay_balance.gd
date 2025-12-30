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

func assert_condition(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error(message)
	else:
		print("    ✓ ", message)
