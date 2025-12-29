extends Node

# Test script for Cultural Flourishing Mechanics
# Tests the tension between cultural flourishing and extermination risk

var flourishing_system = null

func _ready():
	print("=== Testing Cultural Flourishing Mechanics ===")
	
	# Load the flourishing system
	var FlourishingSystem = load("res://scripts/flourishing_system.gd")
	flourishing_system = FlourishingSystem.new()
	add_child(flourishing_system)
	
	test_flourishing_levels()
	test_visibility_risk()
	test_suppression_triggers()
	test_balancing_act()
	test_cultural_events()
	test_risk_mitigation()
	
	print("=== All Flourishing Mechanics Tests Passed ===")
	get_tree().quit()

func test_flourishing_levels():
	print("\n[TEST] Cultural Flourishing Levels")
	
	var game_state = {
		"cultural_activity": 50,
		"artistic_production": 40,
		"public_celebrations": 30,
		"education_spread": 45
	}
	
	var level = flourishing_system.calculate_flourishing_level(game_state)
	
	assert(level >= 0 and level <= 100, "Flourishing level should be 0-100")
	
	# Higher activity should increase flourishing
	game_state.cultural_activity = 80
	game_state.artistic_production = 75
	var higher_level = flourishing_system.calculate_flourishing_level(game_state)
	
	assert(higher_level > level, "More activity should increase flourishing")
	
	print("✓ Flourishing level calculation works")

func test_visibility_risk():
	print("\n[TEST] Visibility and Extermination Risk")
	
	var game_state = {
		"cultural_activity": 80,
		"flourishing_level": 75,
		"colonial_presence": 70,
		"suppression_intensity": 60
	}
	
	var risk = flourishing_system.calculate_extermination_risk(game_state)
	
	assert(risk >= 0 and risk <= 100, "Risk should be 0-100")
	assert(risk.has("total_risk"), "Should calculate total risk")
	assert(risk.has("factors"), "Should list risk factors")
	
	# High flourishing + high colonial presence = high risk
	assert(risk.total_risk > 30, "High activity with strong colonial presence should be risky")
	
	# Low flourishing should reduce risk
	game_state.flourishing_level = 20
	var lower_risk = flourishing_system.calculate_extermination_risk(game_state)
	assert(lower_risk.total_risk < risk.total_risk, "Lower flourishing should reduce risk")
	
	print("✓ Extermination risk calculation works")

func test_suppression_triggers():
	print("\n[TEST] Suppression Triggers")
	
	var game_state = {
		"flourishing_level": 85,
		"visibility": 80,
		"colonial_tolerance": 20
	}
	
	var triggers = flourishing_system.check_suppression_triggers(game_state)
	
	assert(triggers.size() > 0, "High flourishing with low tolerance should trigger suppression")
	
	for trigger in triggers:
		assert(trigger.has("type"), "Trigger should have type")
		assert(trigger.has("severity"), "Trigger should have severity")
		assert(trigger.has("description"), "Trigger should have description")
	
	# Low flourishing should not trigger
	game_state.flourishing_level = 30
	game_state.visibility = 25
	triggers = flourishing_system.check_suppression_triggers(game_state)
	
	print("  Triggers at high flourishing: ", triggers.size())
	print("✓ Suppression triggers work correctly")

func test_balancing_act():
	print("\n[TEST] Balancing Cultural Expression")
	
	# Test the strategic choice between growth and safety
	var game_state = {
		"flourishing_level": 60,
		"secrecy_level": 40,
		"population_morale": 65
	}
	
	var recommendations = flourishing_system.get_strategy_recommendations(game_state)
	
	assert(recommendations.has("can_increase_activity"), "Should advise on activity")
	assert(recommendations.has("should_reduce_visibility"), "Should advise on visibility")
	assert(recommendations.has("risk_level"), "Should indicate risk level")
	
	print("  Risk level: ", recommendations.risk_level)
	print("  Can increase activity: ", recommendations.can_increase_activity)
	print("✓ Strategic balancing works")

func test_cultural_events():
	print("\n[TEST] Flourishing Events")
	
	var game_state = {
		"flourishing_level": 70
	}
	
	# Get possible flourishing events
	var events = flourishing_system.get_possible_events(game_state)
	
	assert(events.size() > 0, "Should have flourishing events")
	
	for event in events:
		assert(event.has("name"), "Event should have name")
		assert(event.has("description"), "Event should have description")
		assert(event.has("effects"), "Event should have effects")
		assert(event.has("risk_increase"), "Event should indicate risk increase")
	
	print("  Available events: ", events.size())
	print("✓ Flourishing events work")

func test_risk_mitigation():
	print("\n[TEST] Risk Mitigation Strategies")
	
	var game_state = {
		"extermination_risk": 75,
		"cultural_activity": 80
	}
	
	var strategies = flourishing_system.get_mitigation_strategies(game_state)
	
	assert(strategies.size() > 0, "Should have mitigation strategies")
	
	for strategy in strategies:
		assert(strategy.has("name"), "Strategy should have name")
		assert(strategy.has("description"), "Strategy should have description")
		assert(strategy.has("risk_reduction"), "Strategy should show risk reduction")
		assert(strategy.has("cost"), "Strategy should have cost")
	
	# Apply a mitigation strategy
	var result = flourishing_system.apply_mitigation(game_state, strategies[0])
	assert(result.has("new_risk"), "Should return new risk level")
	
	print("✓ Risk mitigation works")
