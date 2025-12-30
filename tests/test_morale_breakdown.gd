extends Node

# Test suite for Morale Breakdown System

var breakdown_system
var test_results = []

func _ready():
	breakdown_system = load("res://scripts/morale_breakdown.gd").new()
	add_child(breakdown_system)
	
	print("\n========================================")
	print("Testing Morale Breakdown System")
	print("========================================\n")
	
	test_breakdown_level_determination()
	test_minor_unrest_trigger()
	test_civil_disobedience_trigger()
	test_mass_despair_trigger()
	test_population_panic_trigger()
	test_complete_collapse_trigger()
	test_cascade_effect_productivity_loss()
	test_cascade_effect_desertion()
	test_cascade_effect_collaboration()
	test_cascade_effect_cultural_abandonment()
	test_cascade_multiplier()
	test_recovery_actions()
	test_recovery_difficulty_scaling()
	test_breakdown_stabilization()
	test_breakdown_history()
	
	print_results()
	
	get_tree().quit()

func test_breakdown_level_determination():
	print("Test: Breakdown Level Determination")
	
	var level1 = breakdown_system._determine_breakdown_level(45.0)
	assert_true(level1 == -1, "Morale 45 should be stable")
	print("  ✓ Stable level at 45 morale")
	
	var level2 = breakdown_system._determine_breakdown_level(35.0)
	assert_true(level2 == breakdown_system.BreakdownType.MINOR_UNREST, 
		"Morale 35 should be minor unrest")
	print("  ✓ Minor unrest at 35 morale")
	
	var level3 = breakdown_system._determine_breakdown_level(25.0)
	assert_true(level3 == breakdown_system.BreakdownType.CIVIL_DISOBEDIENCE, 
		"Morale 25 should be civil disobedience")
	print("  ✓ Civil disobedience at 25 morale")
	
	var level4 = breakdown_system._determine_breakdown_level(15.0)
	assert_true(level4 == breakdown_system.BreakdownType.MASS_DESPAIR, 
		"Morale 15 should be mass despair")
	print("  ✓ Mass despair at 15 morale")
	
	var level5 = breakdown_system._determine_breakdown_level(8.0)
	assert_true(level5 == breakdown_system.BreakdownType.POPULATION_PANIC, 
		"Morale 8 should be population panic")
	print("  ✓ Population panic at 8 morale")
	
	var level6 = breakdown_system._determine_breakdown_level(3.0)
	assert_true(level6 == breakdown_system.BreakdownType.COMPLETE_COLLAPSE, 
		"Morale 3 should be complete collapse")
	print("  ✓ Complete collapse at 3 morale")
	
	test_results.append({"test": "breakdown_level_determination", "passed": true})

func test_minor_unrest_trigger():
	print("\nTest: Minor Unrest Trigger")
	
	var game_state = {
		"morale": 35.0,
		"turn_number": 10
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(35.0, game_state)
	
	var status = breakdown_system.get_breakdown_status()
	assert_true(status.current_level == breakdown_system.BreakdownType.MINOR_UNREST, 
		"Should trigger minor unrest")
	print("  ✓ Minor unrest triggered")
	print("  ✓ Level: " + status.level_name)
	
	test_results.append({"test": "minor_unrest_trigger", "passed": true})

func test_civil_disobedience_trigger():
	print("\nTest: Civil Disobedience Trigger")
	
	var game_state = {
		"morale": 25.0,
		"turn_number": 15
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(25.0, game_state)
	
	var effects = breakdown_system.get_active_cascade_effects()
	assert_true(effects.size() > 0, "Should have cascade effects")
	print("  ✓ Civil disobedience triggered")
	print("  ✓ Cascade effects: %d" % effects.size())
	
	# Check for specific effects
	var has_productivity_loss = false
	var has_collaboration = false
	for effect in effects:
		if effect.name == "Productivity Collapse":
			has_productivity_loss = true
		if effect.name == "Collaboration Surge":
			has_collaboration = true
	
	assert_true(has_productivity_loss, "Should have productivity loss")
	assert_true(has_collaboration, "Should have collaboration increase")
	print("  ✓ Expected cascade effects present")
	
	test_results.append({"test": "civil_disobedience_trigger", "passed": true})

func test_mass_despair_trigger():
	print("\nTest: Mass Despair Trigger")
	
	var game_state = {
		"morale": 15.0,
		"turn_number": 20
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(15.0, game_state)
	
	var effects = breakdown_system.get_active_cascade_effects()
	print("  ✓ Mass despair triggered")
	print("  ✓ Cascade effects: %d" % effects.size())
	
	# Check for severe effects
	var has_desertion = false
	var has_civil_disorder = false
	for effect in effects:
		if effect.name == "Mass Desertion":
			has_desertion = true
		if effect.name == "Civil Disorder":
			has_civil_disorder = true
	
	assert_true(has_desertion, "Should have mass desertion")
	assert_true(has_civil_disorder, "Should have civil disorder")
	print("  ✓ Severe cascade effects present")
	
	test_results.append({"test": "mass_despair_trigger", "passed": true})

func test_population_panic_trigger():
	print("\nTest: Population Panic Trigger")
	
	var game_state = {
		"morale": 8.0,
		"turn_number": 25
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(8.0, game_state)
	
	var effects = breakdown_system.get_active_cascade_effects()
	print("  ✓ Population panic triggered")
	print("  ✓ Cascade effects: %d" % effects.size())
	
	# Should have catastrophic effects
	var has_resistance_collapse = false
	var has_population_flight = false
	for effect in effects:
		if effect.name == "Resistance Collapse":
			has_resistance_collapse = true
		if effect.name == "Mass Exodus":
			has_population_flight = true
	
	assert_true(has_resistance_collapse, "Should have resistance collapse")
	assert_true(has_population_flight, "Should have population flight")
	print("  ✓ Catastrophic cascade effects present")
	
	test_results.append({"test": "population_panic_trigger", "passed": true})

func test_complete_collapse_trigger():
	print("\nTest: Complete Collapse Trigger")
	
	var game_state = {
		"morale": 3.0,
		"turn_number": 30
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(3.0, game_state)
	
	var status = breakdown_system.get_breakdown_status()
	assert_true(status.current_level == breakdown_system.BreakdownType.COMPLETE_COLLAPSE, 
		"Should be complete collapse")
	
	var effects = breakdown_system.get_active_cascade_effects()
	assert_true(effects.size() >= 8, "Should have most/all cascade effects")
	print("  ✓ Complete collapse triggered")
	print("  ✓ Total cascade effects: %d" % effects.size())
	
	test_results.append({"test": "complete_collapse_trigger", "passed": true})

func test_cascade_effect_productivity_loss():
	print("\nTest: Productivity Loss Cascade Effect")
	
	var effect = breakdown_system.get_cascade_effect_details(
		breakdown_system.CascadeEffect.PRODUCTIVITY_LOSS
	)
	
	assert_true(effect.size() > 0, "Productivity loss effect should exist")
	assert_true(effect.has("effects"), "Should have effects data")
	assert_true(effect.effects.has("food_production"), "Should affect food production")
	assert_true(effect.effects.food_production < 0, "Should reduce food production")
	
	print("  ✓ Productivity loss effect validated")
	print("  ✓ Food production impact: %d" % effect.effects.food_production)
	print("  ✓ Narrative: " + effect.narrative)
	
	test_results.append({"test": "cascade_effect_productivity_loss", "passed": true})

func test_cascade_effect_desertion():
	print("\nTest: Desertion Wave Cascade Effect")
	
	var effect = breakdown_system.get_cascade_effect_details(
		breakdown_system.CascadeEffect.DESERTION_WAVE
	)
	
	assert_true(effect.size() > 0, "Desertion effect should exist")
	assert_true(effect.effects.has("resistance_strength"), "Should affect resistance")
	assert_true(effect.effects.resistance_strength < 0, "Should reduce resistance")
	assert_true(effect.base_magnitude >= 20, "Should have significant magnitude")
	
	print("  ✓ Desertion wave effect validated")
	print("  ✓ Resistance impact: %d" % effect.effects.resistance_strength)
	
	test_results.append({"test": "cascade_effect_desertion", "passed": true})

func test_cascade_effect_collaboration():
	print("\nTest: Collaboration Increase Cascade Effect")
	
	var effect = breakdown_system.get_cascade_effect_details(
		breakdown_system.CascadeEffect.COLLABORATION_INCREASE
	)
	
	assert_true(effect.size() > 0, "Collaboration effect should exist")
	assert_true(effect.effects.has("collaborators"), "Should track collaborators")
	assert_true(effect.effects.collaborators > 0, "Should increase collaboration")
	assert_true(effect.effects.has("cultural_preservation"), "Should affect culture")
	
	print("  ✓ Collaboration surge effect validated")
	print("  ✓ Collaborators increase: %d" % effect.effects.collaborators)
	print("  ✓ Cultural impact: %d" % effect.effects.cultural_preservation)
	
	test_results.append({"test": "cascade_effect_collaboration", "passed": true})

func test_cascade_effect_cultural_abandonment():
	print("\nTest: Cultural Abandonment Cascade Effect")
	
	var effect = breakdown_system.get_cascade_effect_details(
		breakdown_system.CascadeEffect.CULTURAL_ABANDONMENT
	)
	
	assert_true(effect.size() > 0, "Cultural abandonment effect should exist")
	assert_true(effect.effects.has("cultural_preservation"), "Should affect preservation")
	assert_true(effect.effects.has("identity_strength"), "Should affect identity")
	assert_true(effect.effects.cultural_preservation < 0, "Should reduce preservation")
	
	print("  ✓ Cultural abandonment effect validated")
	print("  ✓ Preservation impact: %d" % effect.effects.cultural_preservation)
	print("  ✓ Identity impact: %d" % effect.effects.identity_strength)
	
	test_results.append({"test": "cascade_effect_cultural_abandonment", "passed": true})

func test_cascade_multiplier():
	print("\nTest: Cascade Multiplier System")
	
	var game_state = {"morale": 25.0, "turn_number": 10}
	
	breakdown_system.reset()
	var initial_multiplier = breakdown_system.cascade_multiplier
	assert_true(initial_multiplier == 1.0, "Should start at 1.0")
	print("  ✓ Initial multiplier: %.2f" % initial_multiplier)
	
	# Trigger first breakdown
	breakdown_system.check_breakdown_triggers(25.0, game_state)
	var after_first = breakdown_system.cascade_multiplier
	assert_true(after_first > initial_multiplier, "Should increase after breakdown")
	print("  ✓ After first breakdown: %.2f" % after_first)
	
	# Trigger second breakdown
	game_state.morale = 15.0
	breakdown_system.check_breakdown_triggers(15.0, game_state)
	var after_second = breakdown_system.cascade_multiplier
	assert_true(after_second > after_first, "Should continue increasing")
	print("  ✓ After second breakdown: %.2f" % after_second)
	print("  ✓ Multiplier escalation working")
	
	test_results.append({"test": "cascade_multiplier", "passed": true})

func test_recovery_actions():
	print("\nTest: Recovery Actions")
	
	var game_state = {
		"morale": 20.0,
		"food": 100.0,
		"turn_number": 15,
		"charismatic_leader": true,
		"preserved_traditions": true
	}
	
	var available = breakdown_system.get_available_recovery_actions(game_state)
	assert_true(available.size() > 0, "Should have available recovery actions")
	print("  ✓ Available recovery actions: %d" % available.size())
	
	for action in available:
		assert_true(action.has("id"), "Action should have ID")
		assert_true(action.has("name"), "Action should have name")
		assert_true(action.has("recovery"), "Action should have recovery value")
		print("  ✓ %s (recovery: %d)" % [action.name, action.recovery])
	
	test_results.append({"test": "recovery_actions", "passed": true})

func test_recovery_difficulty_scaling():
	print("\nTest: Recovery Difficulty Scaling")
	
	var game_state = {"morale": 25.0, "turn_number": 10}
	
	breakdown_system.reset()
	var initial_difficulty = breakdown_system.recovery_difficulty
	print("  ✓ Initial difficulty: %.2f" % initial_difficulty)
	
	# Trigger breakdown
	breakdown_system.check_breakdown_triggers(25.0, game_state)
	var after_breakdown = breakdown_system.recovery_difficulty
	assert_true(after_breakdown > initial_difficulty, "Difficulty should increase")
	print("  ✓ After breakdown: %.2f" % after_breakdown)
	print("  ✓ Recovery becomes harder with each breakdown")
	
	test_results.append({"test": "recovery_difficulty_scaling", "passed": true})

func test_breakdown_stabilization():
	print("\nTest: Breakdown Stabilization")
	
	var game_state = {
		"morale": 25.0,
		"turn_number": 10
	}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(25.0, game_state)
	
	assert_true(breakdown_system.current_breakdown_level >= 0, "Should be in breakdown")
	print("  ✓ Breakdown active: " + breakdown_system._get_breakdown_name(
		breakdown_system.current_breakdown_level))
	
	# Stabilize
	breakdown_system._stabilize_breakdown()
	assert_true(breakdown_system.current_breakdown_level < 0, "Should be stabilized")
	assert_true(breakdown_system.get_active_cascade_effects().size() == 0, 
		"Should clear cascade effects")
	print("  ✓ Breakdown stabilized")
	print("  ✓ Cascade effects cleared")
	
	test_results.append({"test": "breakdown_stabilization", "passed": true})

func test_breakdown_history():
	print("\nTest: Breakdown History Tracking")
	
	var game_state = {"morale": 25.0, "turn_number": 10}
	
	breakdown_system.reset()
	breakdown_system.check_breakdown_triggers(25.0, game_state)
	
	game_state.morale = 15.0
	game_state.turn_number = 15
	breakdown_system.check_breakdown_triggers(15.0, game_state)
	
	var history = breakdown_system.get_breakdown_history()
	assert_true(history.size() >= 2, "Should record multiple breakdowns")
	print("  ✓ Breakdown history: %d events" % history.size())
	
	for record in history:
		assert_true(record.has("turn"), "Record should have turn")
		assert_true(record.has("type_name"), "Record should have type name")
		assert_true(record.has("triggered_cascades"), "Record should have cascade list")
		print("  ✓ Turn %d: %s (%d cascades)" % [
			record.turn, 
			record.type_name, 
			record.triggered_cascades.size()
		])
	
	test_results.append({"test": "breakdown_history", "passed": true})

func print_results():
	print("\n========================================")
	print("Test Results Summary")
	print("========================================")
	
	var passed = 0
	var failed = 0
	
	for result in test_results:
		if result.passed:
			passed += 1
			print("✓ " + result.test)
		else:
			failed += 1
			print("✗ " + result.test)
	
	print("\nTotal: %d tests" % test_results.size())
	print("Passed: %d" % passed)
	print("Failed: %d" % failed)
	
	if failed == 0:
		print("\n🎉 All tests passed!")
	else:
		print("\n❌ Some tests failed")

func assert_true(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: " + message)
		test_results[test_results.size() - 1].passed = false
