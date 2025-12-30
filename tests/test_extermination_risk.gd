extends GutTest

var extermination_system
var flourishing_system
var suppression_system
var resource_manager

func before_each():
	extermination_system = load("res://scripts/extermination_risk.gd").new()
	add_child_autofree(extermination_system)
	
	flourishing_system = load("res://scripts/flourishing_system.gd").new()
	add_child_autofree(flourishing_system)
	
	suppression_system = load("res://scripts/suppression_system.gd").new()
	add_child_autofree(suppression_system)
	
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(resource_manager)
	
	extermination_system.flourishing_system = flourishing_system
	extermination_system.suppression_system = suppression_system
	extermination_system.resource_manager = resource_manager

func test_low_flourishing_safe():
	var game_state = {
		"flourishing_level": 20,
		"cultural_activity": 15,
		"visibility": 10
	}
	
	var risk = extermination_system.calculate_risk(game_state)
	assert_lt(risk.risk_level, 30, "Low flourishing should have low risk")

func test_high_flourishing_increases_risk():
	var game_state = {
		"flourishing_level": 85,
		"cultural_activity": 80,
		"visibility": 75
	}
	
	var risk = extermination_system.calculate_risk(game_state)
	assert_gt(risk.risk_level, 50, "High flourishing should increase risk")

func test_threshold_trigger_detection():
	var game_state = {
		"flourishing_level": 75,
		"cultural_activity": 70,
		"visibility": 65
	}
	
	var triggers = extermination_system.check_risk_thresholds(game_state)
	assert_gt(triggers.size(), 0, "Should detect risk thresholds")

func test_cultural_ban_trigger():
	var game_state = {
		"flourishing_level": 65,
		"cultural_activity": 60,
		"visibility": 70
	}
	
	var triggers = extermination_system.check_risk_thresholds(game_state)
	var has_ban = false
	for trigger in triggers:
		if trigger.type == "cultural_ban":
			has_ban = true
			break
	
	assert_true(has_ban, "Should trigger cultural ban at moderate risk")

func test_extermination_attempt_trigger():
	var game_state = {
		"flourishing_level": 92,
		"cultural_activity": 90,
		"visibility": 95,
		"public_celebrations": 85
	}
	
	var triggers = extermination_system.check_risk_thresholds(game_state)
	var has_extermination = false
	for trigger in triggers:
		if trigger.type == "extermination_attempt":
			has_extermination = true
			break
	
	assert_true(has_extermination, "Should trigger extermination at very high risk")

func test_warning_signals():
	watch_signals(extermination_system)
	
	var game_state = {
		"flourishing_level": 70,
		"cultural_activity": 65,
		"visibility": 60
	}
	
	extermination_system.evaluate_risk(game_state)
	assert_signal_emitted(extermination_system, "risk_threshold_crossed", "Should emit warning signal")

func test_critical_risk_signal():
	watch_signals(extermination_system)
	
	var game_state = {
		"flourishing_level": 90,
		"cultural_activity": 88,
		"visibility": 92
	}
	
	extermination_system.evaluate_risk(game_state)
	assert_signal_emitted(extermination_system, "critical_risk_detected", "Should emit critical risk signal")

func test_population_impact():
	var game_state = {
		"flourishing_level": 95,
		"cultural_activity": 90,
		"population": 1000
	}
	
	var impact = extermination_system.calculate_population_impact(game_state)
	assert_gt(impact.casualties_estimate, 0, "High risk should estimate casualties")

func test_mitigation_reduces_risk():
	var game_state = {
		"flourishing_level": 75,
		"cultural_activity": 70,
		"visibility": 80
	}
	
	var initial_risk = extermination_system.calculate_risk(game_state)
	
	# Apply underground activities mitigation
	extermination_system.apply_mitigation("underground_activities")
	
	var mitigated_risk = extermination_system.calculate_risk(game_state)
	assert_lt(mitigated_risk.risk_level, initial_risk.risk_level, "Mitigation should reduce risk")

func test_risk_escalation_tracking():
	# Track risk over multiple evaluations
	var states = [
		{"flourishing_level": 30, "visibility": 20},
		{"flourishing_level": 50, "visibility": 40},
		{"flourishing_level": 70, "visibility": 60},
		{"flourishing_level": 85, "visibility": 75}
	]
	
	for state in states:
		extermination_system.evaluate_risk(state)
	
	var escalation = extermination_system.get_risk_escalation_rate()
	assert_gt(escalation, 0, "Should detect escalating risk")

func test_safe_flourishing_range():
	# Test the safe range for flourishing
	var safe_range = extermination_system.get_safe_flourishing_range()
	
	assert_true(safe_range.has("min"), "Should have minimum safe level")
	assert_true(safe_range.has("max"), "Should have maximum safe level")
	assert_lt(safe_range.max, 70, "Maximum safe level should be below trigger threshold")

func test_risk_breakdown():
	var game_state = {
		"flourishing_level": 80,
		"cultural_activity": 75,
		"visibility": 70,
		"public_celebrations": 60,
		"education_spread": 65
	}
	
	var breakdown = extermination_system.get_risk_breakdown(game_state)
	
	assert_true(breakdown.has("flourishing_risk"), "Should include flourishing risk")
	assert_true(breakdown.has("visibility_risk"), "Should include visibility risk")
	assert_true(breakdown.has("combined_risk"), "Should include combined risk")

func test_suppression_intensity_multiplier():
	var game_state_low_suppression = {
		"flourishing_level": 60,
		"suppression_intensity": 20
	}
	
	var game_state_high_suppression = {
		"flourishing_level": 60,
		"suppression_intensity": 80
	}
	
	var risk_low = extermination_system.calculate_risk(game_state_low_suppression)
	var risk_high = extermination_system.calculate_risk(game_state_high_suppression)
	
	assert_gt(risk_high.risk_level, risk_low.risk_level, "High suppression should increase risk")

func test_strategic_recommendations():
	var game_state = {
		"flourishing_level": 75,
		"risk_level": 65
	}
	
	var recommendations = extermination_system.get_recommendations(game_state)
	assert_gt(recommendations.size(), 0, "Should provide recommendations at high risk")

func test_turn_based_risk_update():
	var game_state = {
		"flourishing_level": 70,
		"cultural_activity": 65
	}
	
	extermination_system.process_turn(game_state)
	
	var history = extermination_system.get_risk_history()
	assert_gt(history.size(), 0, "Should track risk history by turn")

func test_early_warning_system():
	var game_state = {
		"flourishing_level": 55,
		"cultural_activity": 50,
		"visibility": 52
	}
	
	var warnings = extermination_system.get_early_warnings(game_state)
	assert_true(warnings.has("approaching_danger"), "Should provide early warnings")

func test_grace_period_after_mitigation():
	var game_state = {
		"flourishing_level": 75,
		"visibility": 70
	}
	
	extermination_system.apply_mitigation("underground_activities")
	
	var has_grace = extermination_system.has_active_grace_period()
	assert_true(has_grace, "Should have grace period after mitigation")

func test_multiple_simultaneous_risks():
	var game_state = {
		"flourishing_level": 88,
		"cultural_activity": 85,
		"visibility": 90,
		"public_celebrations": 80,
		"rapid_growth": true,
		"international_attention": true
	}
	
	var risk = extermination_system.calculate_risk(game_state)
	var factors = risk.active_factors
	
	assert_gte(factors.size(), 3, "Should detect multiple risk factors")
