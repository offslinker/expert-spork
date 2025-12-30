extends Node

# Test suite for Resource Scarcity and Allocation System

var scarcity_system
var test_results = []

func _ready():
	scarcity_system = load("res://scripts/resource_scarcity.gd").new()
	add_child(scarcity_system)
	
	print("\n========================================")
	print("Testing Resource Scarcity System")
	print("========================================\n")
	
	test_scarcity_level_calculation()
	test_scarcity_tracking()
	test_allocation_decision_conditions()
	test_food_crisis_decision()
	test_education_vs_resistance_decision()
	test_morale_crisis_decision()
	test_medical_triage_decision()
	test_harvest_vs_resistance_decision()
	test_resource_cache_decision()
	test_crisis_intensity_calculation()
	test_allocation_history()
	test_pending_allocations()
	test_rationing_activation()
	
	print_results()
	
	get_tree().quit()

func test_scarcity_level_calculation():
	print("Test: Scarcity Level Calculation")
	
	# Test abundant food
	var level1 = scarcity_system._calculate_scarcity_level("food", 90.0)
	assert_true(level1 == scarcity_system.ScarcityLevel.ABUNDANT, "Should be abundant at 90")
	print("  ✓ Abundant level detected")
	
	# Test sufficient food
	var level2 = scarcity_system._calculate_scarcity_level("food", 65.0)
	assert_true(level2 == scarcity_system.ScarcityLevel.SUFFICIENT, "Should be sufficient at 65")
	print("  ✓ Sufficient level detected")
	
	# Test stressed food
	var level3 = scarcity_system._calculate_scarcity_level("food", 45.0)
	assert_true(level3 == scarcity_system.ScarcityLevel.STRESSED, "Should be stressed at 45")
	print("  ✓ Stressed level detected")
	
	# Test critical food
	var level4 = scarcity_system._calculate_scarcity_level("food", 15.0)
	assert_true(level4 == scarcity_system.ScarcityLevel.CRITICAL, "Should be critical at 15")
	print("  ✓ Critical level detected")
	
	# Test crisis food
	var level5 = scarcity_system._calculate_scarcity_level("food", 5.0)
	assert_true(level5 == scarcity_system.ScarcityLevel.CRISIS, "Should be crisis at 5")
	print("  ✓ Crisis level detected")
	
	test_results.append({"test": "scarcity_level_calculation", "passed": true})

func test_scarcity_tracking():
	print("\nTest: Scarcity Status Tracking")
	
	var game_state = {
		"food": 25.0,
		"morale": 45.0,
		"education": 70.0
	}
	
	scarcity_system.update_scarcity_status(game_state)
	
	var food_scarcity = scarcity_system.get_scarcity_level("food")
	assert_true(food_scarcity == scarcity_system.ScarcityLevel.CRITICAL, "Food should be critical")
	
	var morale_scarcity = scarcity_system.get_scarcity_level("morale")
	assert_true(morale_scarcity == scarcity_system.ScarcityLevel.STRESSED, "Morale should be stressed")
	
	var education_scarcity = scarcity_system.get_scarcity_level("education")
	assert_true(education_scarcity == scarcity_system.ScarcityLevel.ABUNDANT, "Education should be abundant")
	
	print("  ✓ Multiple resource scarcity levels tracked")
	print("  ✓ Food: " + scarcity_system.get_scarcity_level_name(food_scarcity))
	print("  ✓ Morale: " + scarcity_system.get_scarcity_level_name(morale_scarcity))
	
	test_results.append({"test": "scarcity_tracking", "passed": true})

func test_allocation_decision_conditions():
	print("\nTest: Allocation Decision Condition Checking")
	
	# Set up critical food state
	scarcity_system.active_scarcity_levels["food"] = scarcity_system.ScarcityLevel.CRITICAL
	scarcity_system.active_scarcity_levels["morale"] = scarcity_system.ScarcityLevel.CRITICAL
	
	var game_state = {
		"food": 18.0,
		"morale": 12.0,
		"active_resistance": true,
		"colonial_stage": true
	}
	
	var available = scarcity_system.get_available_decisions(game_state)
	
	assert_true(available.size() > 0, "Should have available decisions")
	print("  ✓ Found %d available allocation decisions" % available.size())
	
	# Check specific decisions are available
	var has_food_crisis = false
	var has_morale_crisis = false
	for decision in available:
		if decision.id == "food_crisis_military_vs_civilian":
			has_food_crisis = true
		if decision.id == "morale_crisis_celebration_vs_austerity":
			has_morale_crisis = true
	
	assert_true(has_food_crisis, "Food crisis decision should be available")
	assert_true(has_morale_crisis, "Morale crisis decision should be available")
	print("  ✓ Correct decisions available for game state")
	
	test_results.append({"test": "allocation_decision_conditions", "passed": true})

func test_food_crisis_decision():
	print("\nTest: Food Crisis Allocation Decision")
	
	var decision = scarcity_system.get_allocation_decision("food_crisis_military_vs_civilian")
	
	assert_true(decision.size() > 0, "Food crisis decision should exist")
	assert_true(decision.has("choices"), "Should have choices")
	assert_true(decision.choices.size() == 3, "Should have 3 choices")
	
	print("  ✓ Food crisis decision loaded")
	print("  ✓ Title: " + decision.title)
	print("  ✓ Choices: %d" % decision.choices.size())
	
	# Test making a choice
	var allocation = scarcity_system.make_allocation_decision(
		"food_crisis_military_vs_civilian", 
		"prioritize_military"
	)
	
	assert_true(allocation.size() > 0, "Allocation should be recorded")
	assert_true(allocation.has("immediate_effects"), "Should have immediate effects")
	assert_true(allocation.has("long_term_effects"), "Should have long term effects")
	
	print("  ✓ Allocation decision made and recorded")
	
	test_results.append({"test": "food_crisis_decision", "passed": true})

func test_education_vs_resistance_decision():
	print("\nTest: Education vs Resistance Funding Decision")
	
	var decision = scarcity_system.get_allocation_decision("education_vs_resistance_funding")
	
	assert_true(decision.size() > 0, "Decision should exist")
	assert_true(decision.choices.size() == 3, "Should have 3 choices")
	
	# Test each choice has proper structure
	for choice in decision.choices:
		assert_true(choice.has("id"), "Choice should have ID")
		assert_true(choice.has("text"), "Choice should have text")
		assert_true(choice.has("immediate_effects"), "Choice should have immediate effects")
		assert_true(choice.has("long_term_effects"), "Choice should have long term effects")
		assert_true(choice.has("narrative"), "Choice should have narrative")
	
	print("  ✓ Education vs resistance decision structure valid")
	print("  ✓ All choices properly formatted")
	
	test_results.append({"test": "education_vs_resistance_decision", "passed": true})

func test_morale_crisis_decision():
	print("\nTest: Morale Crisis Festival Decision")
	
	var decision = scarcity_system.get_allocation_decision("morale_crisis_celebration_vs_austerity")
	
	assert_true(decision.size() > 0, "Morale crisis decision should exist")
	
	# Test making different choices and their effects
	var allocation1 = scarcity_system.make_allocation_decision(
		"morale_crisis_celebration_vs_austerity",
		"hold_festival"
	)
	
	assert_true(allocation1.immediate_effects.has("morale"), "Should affect morale")
	assert_true(allocation1.immediate_effects.has("food"), "Should affect food")
	assert_true(allocation1.immediate_effects.morale > 0, "Festival should increase morale")
	assert_true(allocation1.immediate_effects.food < 0, "Festival should consume food")
	
	print("  ✓ Morale crisis decision effects validated")
	print("  ✓ Festival increases morale by: %d" % allocation1.immediate_effects.morale)
	print("  ✓ Festival consumes food: %d" % allocation1.immediate_effects.food)
	
	test_results.append({"test": "morale_crisis_decision", "passed": true})

func test_medical_triage_decision():
	print("\nTest: Medical Triage Decision")
	
	var decision = scarcity_system.get_allocation_decision("medical_triage_elder_vs_youth")
	
	assert_true(decision.size() > 0, "Medical triage decision should exist")
	assert_true(decision.has("required_conditions"), "Should have required conditions")
	
	# Check the moral weight of choices
	var elder_choice = null
	var youth_choice = null
	
	for choice in decision.choices:
		if choice.id == "prioritize_elders":
			elder_choice = choice
		elif choice.id == "prioritize_youth":
			youth_choice = choice
	
	assert_true(elder_choice != null, "Elder priority choice should exist")
	assert_true(youth_choice != null, "Youth priority choice should exist")
	
	# Verify trade-offs
	assert_true(elder_choice.immediate_effects.has("cultural_knowledge_preserved"), 
		"Elder choice preserves knowledge")
	assert_true(youth_choice.immediate_effects.has("future_population"), 
		"Youth choice affects future population")
	
	print("  ✓ Medical triage decision has proper trade-offs")
	print("  ✓ Moral weight of choices validated")
	
	test_results.append({"test": "medical_triage_decision", "passed": true})

func test_harvest_vs_resistance_decision():
	print("\nTest: Harvest vs Resistance Manpower Decision")
	
	var decision = scarcity_system.get_allocation_decision("food_production_vs_resistance_manpower")
	
	assert_true(decision.size() > 0, "Harvest decision should exist")
	
	# Test the split labor option
	var split_choice = null
	for choice in decision.choices:
		if choice.id == "split_labor":
			split_choice = choice
	
	assert_true(split_choice != null, "Split labor option should exist")
	assert_true(split_choice.immediate_effects.has("exhaustion"), 
		"Split labor should cause exhaustion")
	
	print("  ✓ Harvest vs resistance decision loaded")
	print("  ✓ Split labor option has consequences")
	
	test_results.append({"test": "harvest_vs_resistance_decision", "passed": true})

func test_resource_cache_decision():
	print("\nTest: Resource Cache Discovery Decision")
	
	var decision = scarcity_system.get_allocation_decision("resource_cache_discover_vs_share")
	
	assert_true(decision.size() > 0, "Cache decision should exist")
	
	# Test the sharing mechanics
	var hoard_choice = null
	var share_choice = null
	
	for choice in decision.choices:
		if choice.id == "keep_cache":
			hoard_choice = choice
		elif choice.id == "share_cache":
			share_choice = choice
	
	assert_true(hoard_choice != null, "Hoard option should exist")
	assert_true(share_choice != null, "Share option should exist")
	
	# Verify opposite effects
	assert_true(hoard_choice.immediate_effects.local_resources > 
		share_choice.immediate_effects.local_resources,
		"Hoarding should give more local resources")
	assert_true(share_choice.immediate_effects.inter_community_trust >
		hoard_choice.immediate_effects.inter_community_trust,
		"Sharing should build more trust")
	
	print("  ✓ Resource cache decision has proper trade-offs")
	print("  ✓ Hoarding vs sharing dynamics validated")
	
	test_results.append({"test": "resource_cache_decision", "passed": true})

func test_crisis_intensity_calculation():
	print("\nTest: Crisis Intensity Calculation")
	
	# Set all resources to crisis
	scarcity_system.active_scarcity_levels["food"] = scarcity_system.ScarcityLevel.CRISIS
	scarcity_system.active_scarcity_levels["morale"] = scarcity_system.ScarcityLevel.CRISIS
	scarcity_system.active_scarcity_levels["education"] = scarcity_system.ScarcityLevel.CRISIS
	
	var game_state = {
		"food": 5.0,
		"morale": 3.0,
		"education": 4.0
	}
	
	var intensity = scarcity_system.calculate_crisis_intensity(game_state)
	
	assert_true(intensity > 0.8, "Full crisis should have high intensity")
	print("  ✓ Crisis intensity: %.2f" % intensity)
	
	# Test moderate crisis
	scarcity_system.active_scarcity_levels["food"] = scarcity_system.ScarcityLevel.STRESSED
	scarcity_system.active_scarcity_levels["morale"] = scarcity_system.ScarcityLevel.SUFFICIENT
	scarcity_system.active_scarcity_levels["education"] = scarcity_system.ScarcityLevel.CRITICAL
	
	var intensity2 = scarcity_system.calculate_crisis_intensity(game_state)
	assert_true(intensity2 < intensity, "Moderate crisis should have lower intensity")
	print("  ✓ Moderate crisis intensity: %.2f" % intensity2)
	
	test_results.append({"test": "crisis_intensity_calculation", "passed": true})

func test_allocation_history():
	print("\nTest: Allocation History Tracking")
	
	# Make several allocations
	scarcity_system.allocation_history.clear()
	
	scarcity_system.make_allocation_decision(
		"food_crisis_military_vs_civilian",
		"prioritize_civilian"
	)
	
	scarcity_system.make_allocation_decision(
		"education_vs_resistance_funding",
		"fund_education"
	)
	
	var history = scarcity_system.get_allocation_history()
	
	assert_true(history.size() >= 2, "Should have recorded allocations")
	
	for record in history:
		assert_true(record.has("decision_id"), "Record should have decision ID")
		assert_true(record.has("choice_id"), "Record should have choice ID")
		assert_true(record.has("narrative"), "Record should have narrative")
	
	print("  ✓ Allocation history tracked: %d decisions" % history.size())
	
	test_results.append({"test": "allocation_history", "passed": true})

func test_pending_allocations():
	print("\nTest: Pending Allocations Management")
	
	scarcity_system.clear_pending_allocations()
	
	# Trigger allocation decisions
	scarcity_system.active_scarcity_levels["food"] = scarcity_system.ScarcityLevel.CRITICAL
	scarcity_system.active_scarcity_levels["morale"] = scarcity_system.ScarcityLevel.CRITICAL
	
	var game_state = {
		"food": 15.0,
		"morale": 10.0,
		"active_resistance": true,
		"colonial_stage": true,
		"resource_stress": true
	}
	
	scarcity_system.update_scarcity_status(game_state)
	
	var pending = scarcity_system.get_pending_allocations()
	
	print("  ✓ Pending allocations: %d" % pending.size())
	
	# Make a decision to clear it
	if pending.size() > 0:
		var first_decision = pending[0]
		scarcity_system.make_allocation_decision(first_decision.id, first_decision.choices[0].id)
		
		var pending_after = scarcity_system.get_pending_allocations()
		assert_true(pending_after.size() < pending.size(), 
			"Pending count should decrease after decision")
		print("  ✓ Pending cleared after decision made")
	
	test_results.append({"test": "pending_allocations", "passed": true})

func test_rationing_activation():
	print("\nTest: Rationing Activation")
	
	scarcity_system.activate_rationing("food", 0.5)
	
	assert_true(scarcity_system.active_rationing.has("food"), "Food rationing should be tracked")
	assert_true(scarcity_system.active_rationing["food"] == 0.5, "Rationing level should be 0.5")
	
	print("  ✓ Rationing activated for food at level: %.1f" % scarcity_system.active_rationing["food"])
	
	test_results.append({"test": "rationing_activation", "passed": true})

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
