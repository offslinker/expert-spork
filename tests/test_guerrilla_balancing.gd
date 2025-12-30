extends Node

var guerrilla_balancing
var test_results = []

func _ready():
	print("\n=== Testing Guerrilla Balancing System ===\n")
	
	guerrilla_balancing = load("res://scripts/guerrilla_balancing.gd").new()
	add_child(guerrilla_balancing)
	
	await get_tree().process_frame
	
	run_tests()
	print_results()
	
	get_tree().quit()

func run_tests():
	test_tactic_balance_calculation()
	test_success_chance_balancing()
	test_risk_calculation()
	test_reward_calculation()
	test_preparation_value()
	test_long_term_impact()
	test_resource_costs()
	test_can_afford_tactic()
	test_strategic_choices()
	test_expected_value()
	test_risk_reward_ratio()
	test_balance_type_classification()
	test_recommendation_system()
	test_result_recording()
	test_balance_factor_updates()

func test_tactic_balance_calculation():
	var test_name = "Tactic Balance Calculation"
	
	var context = {
		"has_terrain_advantage": true,
		"prepared_turns": 2,
		"enemy_alertness": 0.3
	}
	
	var balance = guerrilla_balancing.balance_tactic("HIT_AND_RUN", context)
	
	var passed = balance != null
	passed = passed and balance.tactic_name == "HIT_AND_RUN"
	passed = passed and balance.base_success_chance >= 0.1
	passed = passed and balance.base_success_chance <= 0.95
	passed = passed and balance.base_risk >= 0.1
	passed = passed and balance.base_risk <= 0.9
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_success_chance_balancing():
	var test_name = "Success Chance Balancing"
	
	# Test with favorable conditions
	guerrilla_balancing.balance_factors.local_support_factor = 0.8
	guerrilla_balancing.balance_factors.strategic_position = 0.7
	guerrilla_balancing.balance_factors.enemy_strength = 0.3
	
	var context_good = {
		"has_terrain_advantage": true,
		"prepared_turns": 3
	}
	
	var chance_good = guerrilla_balancing.calculate_balanced_success_chance("HIT_AND_RUN", context_good)
	
	# Test with unfavorable conditions
	guerrilla_balancing.balance_factors.local_support_factor = 0.2
	guerrilla_balancing.balance_factors.enemy_strength = 0.8
	
	var context_bad = {
		"enemy_alertness": 0.8,
		"prepared_turns": 0
	}
	
	var chance_bad = guerrilla_balancing.calculate_balanced_success_chance("HIT_AND_RUN", context_bad)
	
	var passed = chance_good > chance_bad  # Good conditions should give better chance
	passed = passed and chance_good >= 0.1 and chance_good <= 0.95
	passed = passed and chance_bad >= 0.1 and chance_bad <= 0.95
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (good: %.2f, bad: %.2f)" % [test_name, "PASS" if passed else "FAIL", chance_good, chance_bad])

func test_risk_calculation():
	var test_name = "Risk Calculation"
	
	# Low risk scenario
	guerrilla_balancing.balance_factors.aggression_level = 0.2
	guerrilla_balancing.balance_factors.enemy_strength = 0.3
	guerrilla_balancing.balance_factors.local_support_factor = 0.8
	
	var context_low_risk = {
		"enemy_alertness": 0.2,
		"has_fortifications": true
	}
	
	var risk_low = guerrilla_balancing.calculate_balanced_risk("HIT_AND_RUN", context_low_risk)
	
	# High risk scenario
	guerrilla_balancing.balance_factors.aggression_level = 0.8
	guerrilla_balancing.balance_factors.enemy_strength = 0.9
	
	var context_high_risk = {
		"enemy_alertness": 0.8,
		"civilian_presence": true
	}
	
	var risk_high = guerrilla_balancing.calculate_balanced_risk("RAID", context_high_risk)
	
	var passed = risk_high > risk_low
	passed = passed and risk_low >= 0.1 and risk_low <= 0.9
	passed = passed and risk_high >= 0.1 and risk_high <= 0.9
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (low: %.2f, high: %.2f)" % [test_name, "PASS" if passed else "FAIL", risk_low, risk_high])

func test_reward_calculation():
	var test_name = "Reward Calculation"
	
	var context_basic = {}
	var reward_basic = guerrilla_balancing.calculate_potential_reward("HIT_AND_RUN", context_basic)
	
	var context_strategic = {
		"strategic_target": true,
		"supply_depot": true,
		"propaganda_value": true
	}
	var reward_strategic = guerrilla_balancing.calculate_potential_reward("RAID", context_strategic)
	
	var passed = reward_strategic > reward_basic
	passed = passed and reward_basic > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (basic: %.2f, strategic: %.2f)" % [test_name, "PASS" if passed else "FAIL", reward_basic, reward_strategic])

func test_preparation_value():
	var test_name = "Preparation Value"
	
	var context_normal = {}
	var value_ambush = guerrilla_balancing.calculate_preparation_value("AMBUSH", context_normal)
	var value_hit_run = guerrilla_balancing.calculate_preparation_value("HIT_AND_RUN", context_normal)
	
	var passed = value_ambush > value_hit_run  # Ambush benefits more from prep
	
	# Test time pressure reduces value
	var context_urgent = {"time_pressure": true}
	var value_urgent = guerrilla_balancing.calculate_preparation_value("AMBUSH", context_urgent)
	
	passed = passed and value_urgent < value_ambush
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_long_term_impact():
	var test_name = "Long Term Impact"
	
	var context = {}
	var impact = guerrilla_balancing.calculate_long_term_impact("RAID", context)
	
	var passed = impact.has("reputation_change")
	passed = passed and impact.has("enemy_response_severity")
	passed = passed and impact.has("local_support_drift")
	passed = passed and impact.has("strategic_advantage")
	
	# Raid should have higher enemy response than hit-and-run
	var impact_hit_run = guerrilla_balancing.calculate_long_term_impact("HIT_AND_RUN", context)
	passed = passed and impact.enemy_response_severity > impact_hit_run.enemy_response_severity
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_resource_costs():
	var test_name = "Resource Costs"
	
	var cost_hit_run = guerrilla_balancing.get_tactic_cost("HIT_AND_RUN")
	var cost_raid = guerrilla_balancing.get_tactic_cost("RAID")
	
	var passed = cost_hit_run.has("food")
	passed = passed and cost_hit_run.has("supplies")
	passed = passed and cost_raid.has("food")
	passed = passed and cost_raid.food > 0
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_can_afford_tactic():
	var test_name = "Can Afford Tactic"
	
	# Without resource manager, should always return true
	var can_afford = guerrilla_balancing.can_afford_tactic("HIT_AND_RUN")
	
	var passed = can_afford == true
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_strategic_choices():
	var test_name = "Strategic Choices"
	
	var situation = {
		"has_terrain_advantage": true,
		"unit_quality": 0.7
	}
	
	var choices = guerrilla_balancing.create_strategic_choices(situation)
	
	var passed = choices.size() > 0
	
	if choices.size() > 0:
		var first_choice = choices[0]
		passed = passed and first_choice.has("tactic")
		passed = passed and first_choice.has("balance")
		passed = passed and first_choice.has("expected_value")
		passed = passed and first_choice.has("risk_reward_ratio")
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (%d choices)" % [test_name, "PASS" if passed else "FAIL", choices.size()])

func test_expected_value():
	var test_name = "Expected Value Calculation"
	
	var balance = guerrilla_balancing.TacticBalance.new("TEST")
	balance.base_success_chance = 0.7
	balance.potential_reward = 2.0
	balance.base_risk = 0.5
	
	var ev = balance.calculate_expected_value()
	
	# EV = (0.7 * 2.0) - (0.3 * 0.5) = 1.4 - 0.15 = 1.25
	var expected_ev = (0.7 * 2.0) - (0.3 * 0.5)
	
	var passed = is_equal_approx(ev, expected_ev)
	passed = passed and ev > 0  # Should be positive
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (EV: %.2f)" % [test_name, "PASS" if passed else "FAIL", ev])

func test_risk_reward_ratio():
	var test_name = "Risk-Reward Ratio"
	
	var balance = guerrilla_balancing.TacticBalance.new("TEST")
	balance.potential_reward = 3.0
	balance.base_risk = 0.5
	
	var ratio = balance.get_risk_reward_ratio()
	
	# Ratio = 3.0 / 0.5 = 6.0
	var passed = is_equal_approx(ratio, 6.0)
	
	# Test zero risk case
	balance.base_risk = 0.0
	var ratio_zero_risk = balance.get_risk_reward_ratio()
	passed = passed and ratio_zero_risk > 100  # Very high ratio
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (ratio: %.2f)" % [test_name, "PASS" if passed else "FAIL", ratio])

func test_balance_type_classification():
	var test_name = "Balance Type Classification"
	
	# High risk, high reward
	var balance_hr = guerrilla_balancing.TacticBalance.new("TEST")
	balance_hr.base_risk = 0.8
	balance_hr.potential_reward = 2.0
	balance_hr.base_success_chance = 0.5
	
	var type_hr = guerrilla_balancing.classify_balance_type(balance_hr)
	var passed = type_hr == guerrilla_balancing.BalanceType.HIGH_RISK_HIGH_REWARD
	
	# Low risk, low reward
	var balance_lr = guerrilla_balancing.TacticBalance.new("TEST")
	balance_lr.base_risk = 0.2
	balance_lr.potential_reward = 1.0
	balance_lr.base_success_chance = 0.7
	
	var type_lr = guerrilla_balancing.classify_balance_type(balance_lr)
	passed = passed and type_lr == guerrilla_balancing.BalanceType.LOW_RISK_LOW_REWARD
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_recommendation_system():
	var test_name = "Recommendation System"
	
	var situation = {
		"has_terrain_advantage": true,
		"unit_quality": 0.8
	}
	
	var recommendation = guerrilla_balancing.get_balance_recommendation(situation)
	
	var passed = recommendation.has("recommended_tactic")
	passed = passed and recommendation.has("balance_type")
	passed = passed and recommendation.has("expected_value")
	passed = passed and recommendation.has("reasoning")
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s (recommended: %s)" % [test_name, "PASS" if passed else "FAIL", 
		recommendation.get("recommended_tactic", "NONE")])

func test_result_recording():
	var test_name = "Result Recording"
	
	var initial_count = guerrilla_balancing.historical_results.size()
	
	var outcome = {
		"casualties": 5,
		"gains": {"food": 50}
	}
	
	guerrilla_balancing.record_tactic_result("HIT_AND_RUN", true, outcome)
	
	var passed = guerrilla_balancing.historical_results.size() == initial_count + 1
	
	var recent = guerrilla_balancing.get_recent_results(1)
	passed = passed and recent.size() == 1
	passed = passed and recent[0].tactic == "HIT_AND_RUN"
	passed = passed and recent[0].success == true
	
	test_results.append({"name": test_name, "passed": passed})
	print("%s: %s" % [test_name, "PASS" if passed else "FAIL"])

func test_balance_factor_updates():
	var test_name = "Balance Factor Updates"
	
	var initial_success_rate = guerrilla_balancing.balance_factors.success_rate
	var initial_aggression = guerrilla_balancing.balance_factors.aggression_level
	
	# Record successful aggressive operation
	guerrilla_balancing.record_tactic_result("RAID", true, {})
	
	var passed = guerrilla_balancing.balance_factors.aggression_level >= initial_aggression
	
	# Record failed operation
	guerrilla_balancing.record_tactic_result("HIT_AND_RUN", false, {})
	
	# Strategic position should change
	passed = passed and guerrilla_balancing.balance_factors.has("strategic_position")
	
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
