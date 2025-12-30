extends GutTest

var dependency_system

func before_each():
	dependency_system = load("res://scripts/dependency_system.gd").new()
	add_child_autofree(dependency_system)

func test_track_dependency_across_stages():
	# Stage 1: Accept aid in Liberation stage
	dependency_system.accept_aid_agreement("foreign_power", "military_support")
	
	var initial_dep = dependency_system.get_total_dependency()
	assert_gt(initial_dep, 0, "Should track dependency after accepting aid")
	
	# Simulate stage persistence
	var saved_state = dependency_system.get_dependency_state()
	
	# Create new instance (simulating stage transition)
	var new_system = load("res://scripts/dependency_system.gd").new()
	add_child_autofree(new_system)
	new_system.load_dependency_state(saved_state)
	
	assert_eq(new_system.get_total_dependency(), initial_dep, "Should persist dependency across stages")

func test_consequence_timeline_tracking():
	# Accept aid and track when consequences appear
	dependency_system.accept_aid_agreement("power_a", "weapons")
	dependency_system.accept_aid_agreement("power_a", "military_support")
	
	var timeline = dependency_system.get_consequence_timeline()
	
	assert_true(timeline.has("current_turn"), "Should track current turn")
	assert_true(timeline.has("future_consequences"), "Should predict future consequences")
	assert_gt(timeline.future_consequences.size(), 0, "Should have predicted consequences")

func test_dependency_decay_over_time():
	# Set initial dependency
	dependency_system.accept_aid_agreement("foreign_power", "weapons")
	
	var initial_dep = dependency_system.get_total_dependency()
	
	# Process multiple turns with decay enabled
	for i in range(10):
		dependency_system.process_turn_decay()
	
	var decayed_dep = dependency_system.get_total_dependency()
	assert_lt(decayed_dep, initial_dep, "Dependency should decay over time if not renewed")

func test_multiple_provider_tracking():
	# Accept aid from multiple foreign powers
	dependency_system.accept_aid_agreement("power_a", "weapons")
	dependency_system.accept_aid_agreement("power_b", "military_training")
	dependency_system.accept_aid_agreement("power_c", "intelligence")
	
	var breakdown = dependency_system.get_dependency_breakdown()
	
	assert_eq(breakdown.size(), 3, "Should track 3 different providers")
	assert_true(breakdown.has("power_a"), "Should track power_a")
	assert_true(breakdown.has("power_b"), "Should track power_b")
	assert_true(breakdown.has("power_c"), "Should track power_c")

func test_consequence_severity_progression():
	# Test that consequences get worse with higher dependency
	var low_dep_state = {"military_dependency": 30, "economic_dependency": 20}
	var high_dep_state = {"military_dependency": 80, "economic_dependency": 70}
	
	var low_consequences = dependency_system.calculate_consequences(low_dep_state)
	var high_consequences = dependency_system.calculate_consequences(high_dep_state)
	
	assert_gt(high_consequences.size(), low_consequences.size(), "Higher dependency should trigger more consequences")

func test_debt_interest_accumulation():
	# Accept aid that creates debt
	dependency_system.accept_aid_agreement("creditor_nation", "military_support")
	
	var initial_debt = dependency_system.get_total_debt()
	
	# Process turns to accumulate interest
	for i in range(5):
		dependency_system.process_debt_interest()
	
	var accumulated_debt = dependency_system.get_total_debt()
	assert_gt(accumulated_debt, initial_debt, "Debt should accumulate interest over time")

func test_dependency_warning_thresholds():
	# Test warning system for approaching dangerous thresholds
	dependency_system.accept_aid_agreement("foreign_power", "weapons")
	
	var warnings = dependency_system.get_dependency_warnings()
	
	assert_true(warnings.has("approaching_threshold"), "Should check threshold proximity")
	assert_true(warnings.has("risk_level"), "Should assess risk level")

func test_historical_dependency_tracking():
	# Track dependency changes over time
	dependency_system.accept_aid_agreement("power_a", "weapons")
	dependency_system.record_historical_snapshot(1)
	
	dependency_system.accept_aid_agreement("power_a", "military_support")
	dependency_system.record_historical_snapshot(2)
	
	var history = dependency_system.get_dependency_history()
	
	assert_eq(history.size(), 2, "Should have 2 historical snapshots")
	assert_lt(history[0].total_dependency, history[1].total_dependency, "Should show increasing dependency")

func test_sovereignty_impact_breakdown():
	# Test detailed sovereignty impact analysis
	var game_state = {
		"military_dependency": 70,
		"foreign_bases": 2,
		"treaty_obligations": 3,
		"economic_dependency": 50
	}
	
	var impact = dependency_system.get_sovereignty_impact_breakdown(game_state)
	
	assert_true(impact.has("military_impact"), "Should break down military impact")
	assert_true(impact.has("economic_impact"), "Should break down economic impact")
	assert_true(impact.has("total_sovereignty_loss"), "Should calculate total loss")

func test_conditional_consequences():
	# Test consequences that only trigger under specific conditions
	var game_state = {
		"military_dependency": 65,
		"has_natural_resources": true,
		"international_visibility": 30
	}
	
	var consequences = dependency_system.calculate_conditional_consequences(game_state)
	
	# Should include resource-specific consequences
	var has_resource_consequence = false
	for consequence in consequences:
		if "resource" in consequence.type or "economic" in consequence.type:
			has_resource_consequence = true
			break
	
	assert_true(has_resource_consequence, "Should have resource-related consequences")

func test_mitigation_effectiveness_tracking():
	# Accept high dependency
	dependency_system.accept_aid_agreement("power_a", "military_support")
	dependency_system.accept_aid_agreement("power_a", "logistics")
	
	var initial_dep = dependency_system.get_total_dependency()
	
	# Apply mitigation strategy
	var game_state = {"economic_strength": 70, "time": 25}
	var result = dependency_system.attempt_exit_strategy(game_state, {
		"name": "Economic Development",
		"duration": 20,
		"success_chance": 100,  # Force success for test
		"dependency_reduction": 50
	})
	
	if result.success:
		var reduced_dep = dependency_system.get_total_dependency()
		assert_lt(reduced_dep, initial_dep, "Successful mitigation should reduce dependency")

func test_dependency_signals():
	# Test that system emits appropriate signals
	watch_signals(dependency_system)
	
	dependency_system.accept_aid_agreement("foreign_power", "weapons")
	
	assert_signal_emitted(dependency_system, "aid_accepted", "Should emit aid accepted signal")
	assert_signal_emitted(dependency_system, "dependency_increased", "Should emit dependency increased signal")

func test_cross_stage_consequence_tracking():
	# Accept aid with long-term consequences
	dependency_system.accept_aid_agreement("foreign_power", "military_support")
	
	# Mark as Liberation stage
	dependency_system.mark_stage_event("liberation", 1)
	
	# Simulate victory/post-liberation
	dependency_system.mark_stage_event("post_liberation", 50)
	
	var post_lib_consequences = dependency_system.get_post_liberation_consequences()
	
	assert_gt(post_lib_consequences.size(), 0, "Should track consequences into post-liberation")

func test_debt_repayment_tracking():
	# Create debt
	dependency_system.accept_aid_agreement("creditor", "military_support")
	
	var initial_debts = dependency_system.get_active_debts()
	var debt = initial_debts[0]
	
	# Attempt partial repayment
	dependency_system.repay_debt(debt.id, 20)
	
	var updated_debts = dependency_system.get_active_debts()
	var updated_debt = null
	for d in updated_debts:
		if d.id == debt.id:
			updated_debt = d
			break
	
	assert_lt(updated_debt.amount, debt.amount, "Partial repayment should reduce debt")

func test_dependency_trend_analysis():
	# Build dependency over time
	dependency_system.record_historical_snapshot(1)
	dependency_system.accept_aid_agreement("power_a", "weapons")
	dependency_system.record_historical_snapshot(2)
	dependency_system.accept_aid_agreement("power_a", "military_training")
	dependency_system.record_historical_snapshot(3)
	
	var trend = dependency_system.analyze_dependency_trend()
	
	assert_true(trend.has("direction"), "Should analyze trend direction")
	assert_eq(trend.direction, "increasing", "Should detect increasing trend")

func test_provider_influence_level():
	# Accept multiple agreements from same provider
	dependency_system.accept_aid_agreement("major_power", "weapons")
	dependency_system.accept_aid_agreement("major_power", "military_training")
	dependency_system.accept_aid_agreement("major_power", "intelligence")
	
	var influence = dependency_system.get_provider_influence_level("major_power")
	
	assert_gt(influence, 50, "Multiple agreements should give provider high influence")

func test_emergency_aid_consequences():
	# Accept emergency aid (higher costs)
	var emergency_aid = dependency_system.create_emergency_aid_package("desperate_situation", "military_support")
	
	assert_true(emergency_aid.has("emergency_multiplier"), "Emergency aid should have higher costs")
	assert_gt(emergency_aid.emergency_multiplier, 1.0, "Emergency multiplier should increase costs")
