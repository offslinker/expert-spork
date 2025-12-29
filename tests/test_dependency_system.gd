extends Node

# Test script for Military Liberation Dependency System
# Tests the consequences of seeking military aid for liberation

var dependency_system = null

func _ready():
	print("=== Testing Military Liberation Dependency System ===")
	
	# Load the dependency system
	var DependencySystem = load("res://scripts/dependency_system.gd")
	dependency_system = DependencySystem.new()
	add_child(dependency_system)
	
	test_aid_agreements()
	test_dependency_accumulation()
	test_long_term_consequences()
	test_debt_management()
	test_sovereignty_erosion()
	test_exit_strategies()
	
	print("=== All Dependency System Tests Passed ===")
	get_tree().quit()

func test_aid_agreements():
	print("\n[TEST] Military Aid Agreements")
	
	var agreement = dependency_system.create_aid_agreement("major_power", "weapons")
	
	assert(agreement != null, "Should create aid agreement")
	assert(agreement.has("provider"), "Agreement should have provider")
	assert(agreement.has("aid_type"), "Agreement should have aid type")
	assert(agreement.has("benefits"), "Agreement should list benefits")
	assert(agreement.has("costs"), "Agreement should list costs")
	assert(agreement.has("dependency_increase"), "Agreement should show dependency")
	
	print("  Provider: ", agreement.provider)
	print("  Dependency increase: ", agreement.dependency_increase)
	print("✓ Aid agreement creation works")

func test_dependency_accumulation():
	print("\n[TEST] Dependency Accumulation")
	
	var initial_dependency = dependency_system.get_total_dependency()
	
	# Accept multiple aid packages
	dependency_system.accept_aid_agreement("power_a", "military_training")
	dependency_system.accept_aid_agreement("power_a", "weapons")
	
	var new_dependency = dependency_system.get_total_dependency()
	
	assert(new_dependency > initial_dependency, "Accepting aid should increase dependency")
	
	# Check dependency breakdown
	var breakdown = dependency_system.get_dependency_breakdown()
	assert(breakdown.has("power_a"), "Should track dependency by power")
	
	print("  Total dependency: ", new_dependency)
	print("✓ Dependency accumulation works")

func test_long_term_consequences():
	print("\n[TEST] Long-Term Consequences")
	
	# Set high dependency
	var game_state = {
		"military_dependency": 75,
		"economic_dependency": 60,
		"political_dependency": 50
	}
	
	var consequences = dependency_system.calculate_consequences(game_state)
	
	assert(consequences.size() > 0, "High dependency should have consequences")
	
	for consequence in consequences:
		assert(consequence.has("type"), "Consequence should have type")
		assert(consequence.has("severity"), "Consequence should have severity")
		assert(consequence.has("description"), "Consequence should have description")
		assert(consequence.has("effects"), "Consequence should have effects")
	
	print("  Consequences: ", consequences.size())
	print("✓ Long-term consequences work")

func test_debt_management():
	print("\n[TEST] Debt and Obligation Management")
	
	# Accept aid creates debt
	dependency_system.accept_aid_agreement("foreign_power", "military_support")
	
	var debts = dependency_system.get_active_debts()
	assert(debts.size() > 0, "Aid should create obligations")
	
	# Test debt repayment
	var debt = debts[0]
	var repayment_options = dependency_system.get_repayment_options(debt)
	
	assert(repayment_options.size() > 0, "Should have repayment options")
	
	for option in repayment_options:
		assert(option.has("method"), "Option should have method")
		assert(option.has("cost"), "Option should have cost")
		assert(option.has("dependency_change"), "Option should affect dependency")
	
	print("✓ Debt management works")

func test_sovereignty_erosion():
	print("\n[TEST] Sovereignty Erosion")
	
	var game_state = {
		"military_dependency": 80,
		"foreign_bases": 3,
		"treaty_obligations": 5
	}
	
	var sovereignty = dependency_system.calculate_sovereignty_level(game_state)
	
	assert(sovereignty >= 0 and sovereignty <= 100, "Sovereignty should be 0-100")
	
	# High dependency should reduce sovereignty
	assert(sovereignty < 50, "High dependency should erode sovereignty")
	
	# Get erosion factors
	var factors = dependency_system.get_sovereignty_factors(game_state)
	assert(factors.size() > 0, "Should identify erosion factors")
	
	print("  Sovereignty level: ", sovereignty, "%")
	print("✓ Sovereignty erosion calculation works")

func test_exit_strategies():
	print("\n[TEST] Exit Strategies")
	
	var game_state = {
		"military_dependency": 70,
		"economic_strength": 50,
		"diplomatic_capital": 40
	}
	
	var strategies = dependency_system.get_exit_strategies(game_state)
	
	assert(strategies.size() > 0, "Should have exit strategies")
	
	for strategy in strategies:
		assert(strategy.has("name"), "Strategy should have name")
		assert(strategy.has("description"), "Strategy should have description")
		assert(strategy.has("requirements"), "Strategy should have requirements")
		assert(strategy.has("duration"), "Strategy should have duration")
		assert(strategy.has("success_chance"), "Strategy should have success chance")
	
	# Test executing an exit strategy
	var result = dependency_system.attempt_exit_strategy(game_state, strategies[0])
	assert(result.has("success"), "Should return result")
	
	print("  Available strategies: ", strategies.size())
	print("✓ Exit strategies work")
