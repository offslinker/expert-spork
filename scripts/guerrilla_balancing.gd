extends Node

signal balance_calculated(tactic: String, risk: float, reward: float)
signal strategic_choice_presented(options: Array)
signal long_term_consequence_applied(consequence: Dictionary)
signal resource_cost_applied(costs: Dictionary)

enum BalanceType {
	HIGH_RISK_HIGH_REWARD,
	LOW_RISK_LOW_REWARD,
	CALCULATED_RISK,
	DESPERATE_GAMBLE,
	CONSERVATIVE_APPROACH
}

class TacticBalance:
	var tactic_name: String
	var base_success_chance: float = 0.5
	var base_risk: float = 0.5
	var potential_reward: float = 1.0
	var resource_cost: Dictionary = {}
	var preparation_value: float = 0.0
	var long_term_impact: Dictionary = {}
	
	func _init(p_name: String):
		tactic_name = p_name
	
	func calculate_expected_value() -> float:
		# Expected value = (success_chance * reward) - (failure_chance * risk_cost)
		var success_value = base_success_chance * potential_reward
		var failure_cost = (1.0 - base_success_chance) * base_risk
		return success_value - failure_cost
	
	func get_risk_reward_ratio() -> float:
		if base_risk == 0:
			return 999.0  # Very high ratio
		return potential_reward / base_risk
	
	func is_worth_preparation() -> bool:
		# Preparation is worth it if it significantly increases expected value
		return preparation_value > 0.2

class StrategicDecision:
	var decision_name: String
	var immediate_effect: Dictionary = {}
	var long_term_effect: Dictionary = {}
	var alternatives: Array = []
	var opportunity_cost: float = 0.0
	
	func _init(p_name: String):
		decision_name = p_name
	
	func evaluate() -> float:
		var score = 0.0
		
		# Weight immediate vs long-term
		for key in immediate_effect:
			score += immediate_effect[key] * 0.4
		
		for key in long_term_effect:
			score += long_term_effect[key] * 0.6
		
		# Subtract opportunity cost
		score -= opportunity_cost
		
		return score

var guerrilla_tactics
var resource_manager
var reprisal_system

var balance_factors: Dictionary = {
	"aggression_level": 0.5,  # How aggressive player has been
	"success_rate": 0.5,  # Historical success rate
	"resource_availability": 1.0,  # Current resources
	"enemy_strength": 0.5,  # Enemy military strength
	"local_support_factor": 0.5,  # Local population support
	"strategic_position": 0.5  # Overall strategic advantage
}

var tactic_costs: Dictionary = {}
var historical_results: Array = []
var strategic_decisions_made: Array = []

func _ready():
	print("Guerrilla Balancing system initialized")
	await get_tree().process_frame
	
	guerrilla_tactics = get_node_or_null("../GuerrillaTactics")
	resource_manager = get_node_or_null("../ResourceManager")
	reprisal_system = get_node_or_null("../ReprisalSystem")
	
	initialize_tactic_costs()

func initialize_tactic_costs():
	# Define resource costs for each tactic
	tactic_costs = {
		"HIT_AND_RUN": {
			"food": 10,
			"supplies": 15,
			"morale": -2,
			"preparation_time": 1
		},
		"AMBUSH": {
			"food": 15,
			"supplies": 25,
			"morale": -5,
			"preparation_time": 2
		},
		"RAID": {
			"food": 20,
			"supplies": 20,
			"morale": -3,
			"preparation_time": 1
		},
		"SABOTAGE": {
			"food": 8,
			"supplies": 30,
			"morale": -1,
			"preparation_time": 2
		},
		"INFILTRATION": {
			"food": 12,
			"supplies": 20,
			"morale": -4,
			"preparation_time": 3
		},
		"PSYCHOLOGICAL_WARFARE": {
			"food": 5,
			"supplies": 10,
			"morale": 0,
			"preparation_time": 1
		},
		"TERRAIN_EXPLOITATION": {
			"food": 8,
			"supplies": 12,
			"morale": -1,
			"preparation_time": 1
		}
	}

func balance_tactic(tactic_name: String, context: Dictionary) -> TacticBalance:
	var balance = TacticBalance.new(tactic_name)
	
	# Get base values
	balance.base_success_chance = calculate_balanced_success_chance(tactic_name, context)
	balance.base_risk = calculate_balanced_risk(tactic_name, context)
	balance.potential_reward = calculate_potential_reward(tactic_name, context)
	balance.resource_cost = get_tactic_cost(tactic_name)
	balance.preparation_value = calculate_preparation_value(tactic_name, context)
	balance.long_term_impact = calculate_long_term_impact(tactic_name, context)
	
	balance_calculated.emit(tactic_name, balance.base_risk, balance.potential_reward)
	
	return balance

func calculate_balanced_success_chance(tactic_name: String, context: Dictionary) -> float:
	var base_chance = 0.5
	
	# Apply balance factors
	base_chance += (balance_factors.local_support_factor - 0.5) * 0.2
	base_chance += (balance_factors.strategic_position - 0.5) * 0.15
	base_chance -= (balance_factors.enemy_strength - 0.5) * 0.2
	base_chance += (balance_factors.success_rate - 0.5) * 0.1
	
	# Context factors
	if context.has("has_terrain_advantage"):
		base_chance += 0.15
	
	if context.has("prepared_turns"):
		var prep_bonus = min(0.2, context.prepared_turns * 0.05)
		base_chance += prep_bonus
	
	if context.has("enemy_alertness"):
		base_chance -= context.enemy_alertness * 0.25
	
	if context.has("unit_quality"):
		base_chance += (context.unit_quality - 0.5) * 0.15
	
	# Tactic-specific adjustments
	match tactic_name:
		"HIT_AND_RUN":
			base_chance += 0.1  # Easier to execute
		"INFILTRATION":
			base_chance -= 0.15  # Harder to pull off
		"PSYCHOLOGICAL_WARFARE":
			base_chance += 0.15  # Low barrier to entry
	
	return clamp(base_chance, 0.1, 0.95)

func calculate_balanced_risk(tactic_name: String, context: Dictionary) -> float:
	var base_risk = 0.5
	
	# Aggression increases risk
	base_risk += balance_factors.aggression_level * 0.2
	base_risk += balance_factors.enemy_strength * 0.25
	base_risk -= balance_factors.local_support_factor * 0.15
	
	# Context factors
	if context.has("enemy_alertness"):
		base_risk += context.enemy_alertness * 0.3
	
	if context.has("has_fortifications"):
		base_risk -= 0.1
	
	if context.has("civilian_presence"):
		base_risk += 0.2  # Higher risk of civilian casualties triggering reprisals
	
	# Tactic-specific risks
	match tactic_name:
		"HIT_AND_RUN":
			base_risk *= 0.8  # Lower risk
		"RAID":
			base_risk *= 1.2  # Higher exposure
		"INFILTRATION":
			base_risk *= 1.4  # Very high risk if caught
	
	return clamp(base_risk, 0.1, 0.9)

func calculate_potential_reward(tactic_name: String, context: Dictionary) -> float:
	var base_reward = 1.0
	
	# Strategic value multipliers
	if context.has("strategic_target"):
		base_reward *= 1.5
	
	if context.has("supply_depot"):
		base_reward *= 1.3
	
	if context.has("propaganda_value"):
		base_reward *= 1.2
	
	# Tactic-specific rewards
	match tactic_name:
		"RAID":
			base_reward *= 1.4  # High material gain
		"SABOTAGE":
			base_reward *= 1.3  # High strategic value
		"PSYCHOLOGICAL_WARFARE":
			base_reward *= 1.5  # High morale impact
		"INFILTRATION":
			base_reward *= 1.6  # Highest intelligence value
	
	# Balance with current needs
	if context.has("desperate_for_supplies"):
		if tactic_name in ["RAID", "AMBUSH"]:
			base_reward *= 1.3
	
	return base_reward

func calculate_preparation_value(tactic_name: String, context: Dictionary) -> float:
	var value = 0.0
	
	# Base preparation values
	match tactic_name:
		"AMBUSH":
			value = 0.3  # High value in preparation
		"INFILTRATION":
			value = 0.4  # Very high value
		"SABOTAGE":
			value = 0.25
		"HIT_AND_RUN":
			value = 0.1  # Lower value, speed matters
	
	# Context adjustments
	if context.has("time_pressure"):
		value *= 0.5  # Less valuable if time is critical
	
	if context.has("enemy_pattern_known"):
		value *= 1.3  # More valuable if we know enemy movements
	
	return value

func calculate_long_term_impact(tactic_name: String, context: Dictionary) -> Dictionary:
	var impact = {
		"reputation_change": 0.0,
		"enemy_response_severity": 0.0,
		"local_support_drift": 0.0,
		"strategic_advantage": 0.0
	}
	
	match tactic_name:
		"HIT_AND_RUN":
			impact.reputation_change = 0.05
			impact.enemy_response_severity = 0.1
			impact.local_support_drift = 0.02
		
		"RAID":
			impact.reputation_change = 0.1
			impact.enemy_response_severity = 0.3
			impact.local_support_drift = 0.05
			impact.strategic_advantage = 0.1
		
		"SABOTAGE":
			impact.reputation_change = 0.08
			impact.enemy_response_severity = 0.4
			impact.strategic_advantage = 0.2
		
		"INFILTRATION":
			impact.enemy_response_severity = 0.15
			impact.strategic_advantage = 0.3
		
		"PSYCHOLOGICAL_WARFARE":
			impact.reputation_change = 0.15
			impact.local_support_drift = 0.1
			impact.enemy_response_severity = 0.05
	
	# Context modifiers
	if context.has("civilian_casualties_risk") and context.civilian_casualties_risk > 0.5:
		impact.local_support_drift -= 0.15
		impact.enemy_response_severity += 0.3
	
	return impact

func get_tactic_cost(tactic_name: String) -> Dictionary:
	return tactic_costs.get(tactic_name, {})

func can_afford_tactic(tactic_name: String) -> bool:
	if not resource_manager:
		return true
	
	var costs = get_tactic_cost(tactic_name)
	
	for resource in costs:
		if resource == "preparation_time":
			continue
		
		var available = resource_manager.get_resource(resource)
		if available < costs[resource]:
			return false
	
	return true

func apply_tactic_cost(tactic_name: String) -> bool:
	if not can_afford_tactic(tactic_name):
		return false
	
	var costs = get_tactic_cost(tactic_name)
	var applied_costs = {}
	
	for resource in costs:
		if resource == "preparation_time":
			continue
		
		if resource_manager:
			resource_manager.add_resource(resource, -costs[resource])
			applied_costs[resource] = costs[resource]
	
	resource_cost_applied.emit(applied_costs)
	return true

func create_strategic_choices(situation: Dictionary) -> Array:
	var choices = []
	
	# Analyze situation and create meaningful choices
	var available_tactics = get_available_tactics()
	
	for tactic_name in available_tactics:
		var context = build_tactic_context(tactic_name, situation)
		var balance = balance_tactic(tactic_name, context)
		
		if can_afford_tactic(tactic_name):
			var decision = StrategicDecision.new(tactic_name)
			decision.immediate_effect = calculate_immediate_effect(balance)
			decision.long_term_effect = balance.long_term_impact
			decision.opportunity_cost = calculate_opportunity_cost(tactic_name, situation)
			decision.alternatives = available_tactics.filter(func(t): return t != tactic_name)
			
			choices.append({
				"tactic": tactic_name,
				"balance": balance,
				"decision": decision,
				"expected_value": balance.calculate_expected_value(),
				"risk_reward_ratio": balance.get_risk_reward_ratio()
			})
	
	# Sort by expected value
	choices.sort_custom(func(a, b): return a.expected_value > b.expected_value)
	
	strategic_choice_presented.emit(choices)
	return choices

func get_available_tactics() -> Array:
	return [
		"HIT_AND_RUN",
		"AMBUSH",
		"RAID",
		"SABOTAGE",
		"INFILTRATION",
		"PSYCHOLOGICAL_WARFARE",
		"TERRAIN_EXPLOITATION"
	]

func build_tactic_context(tactic_name: String, situation: Dictionary) -> Dictionary:
	var context = situation.duplicate()
	
	# Add current state
	if guerrilla_tactics:
		context.enemy_alertness = guerrilla_tactics.enemy_alertness
		context.local_support = guerrilla_tactics.local_support
	
	# Add resource availability
	if resource_manager:
		context.available_food = resource_manager.get_resource("food")
		context.available_supplies = resource_manager.get_resource("supplies")
		context.current_morale = resource_manager.get_resource("morale")
	
	return context

func calculate_immediate_effect(balance: TacticBalance) -> Dictionary:
	return {
		"success_chance": balance.base_success_chance,
		"casualty_risk": balance.base_risk,
		"resource_gain": balance.potential_reward
	}

func calculate_opportunity_cost(tactic_name: String, situation: Dictionary) -> float:
	var cost = 0.0
	
	# Preparation time is opportunity cost
	var prep_time = tactic_costs.get(tactic_name, {}).get("preparation_time", 0)
	cost += prep_time * 0.1
	
	# Aggressive tactics increase enemy response
	if tactic_name in ["RAID", "SABOTAGE"]:
		cost += 0.15
	
	# If resources are low, expensive tactics have higher opportunity cost
	if resource_manager:
		var food = resource_manager.get_resource("food")
		if food < 50:
			var tactic_food_cost = tactic_costs.get(tactic_name, {}).get("food", 0)
			cost += tactic_food_cost * 0.01
	
	return cost

func record_tactic_result(tactic_name: String, success: bool, outcome: Dictionary):
	historical_results.append({
		"tactic": tactic_name,
		"success": success,
		"outcome": outcome,
		"turn": get_tree().get_frame()
	})
	
	# Update balance factors
	update_balance_factors(tactic_name, success, outcome)
	
	# Apply long-term consequences
	apply_long_term_consequences(tactic_name, success, outcome)

func update_balance_factors(tactic_name: String, success: bool, outcome: Dictionary):
	# Update success rate
	var recent_results = get_recent_results(10)
	var success_count = recent_results.filter(func(r): return r.success).size()
	balance_factors.success_rate = float(success_count) / max(1, recent_results.size())
	
	# Update aggression level
	if tactic_name in ["RAID", "SABOTAGE"]:
		balance_factors.aggression_level = min(1.0, balance_factors.aggression_level + 0.05)
	else:
		balance_factors.aggression_level = max(0.0, balance_factors.aggression_level - 0.02)
	
	# Update strategic position
	if success:
		balance_factors.strategic_position = min(1.0, balance_factors.strategic_position + 0.03)
	else:
		balance_factors.strategic_position = max(0.0, balance_factors.strategic_position - 0.05)

func apply_long_term_consequences(tactic_name: String, success: bool, outcome: Dictionary):
	var context = build_tactic_context(tactic_name, {})
	var impact = calculate_long_term_impact(tactic_name, context)
	
	var consequence = {
		"tactic": tactic_name,
		"impact": impact,
		"applied_turn": get_tree().get_frame()
	}
	
	# Apply reputation changes
	if impact.has("reputation_change") and guerrilla_tactics:
		guerrilla_tactics.increase_local_support(impact.reputation_change)
	
	# Trigger enemy response
	if impact.has("enemy_response_severity") and reprisal_system:
		if randf() < impact.enemy_response_severity:
			# Enemy launches reprisal
			var severity = int(impact.enemy_response_severity * 10)
			consequence.triggered_reprisal = severity
	
	long_term_consequence_applied.emit(consequence)

func get_recent_results(count: int) -> Array:
	var start_index = max(0, historical_results.size() - count)
	return historical_results.slice(start_index)

func get_balance_recommendation(situation: Dictionary) -> Dictionary:
	var choices = create_strategic_choices(situation)
	
	if choices.is_empty():
		return {"recommendation": "NONE", "reason": "No affordable tactics"}
	
	var best_choice = choices[0]
	var balance_type = classify_balance_type(best_choice.balance)
	
	return {
		"recommended_tactic": best_choice.tactic,
		"balance_type": BalanceType.keys()[balance_type],
		"expected_value": best_choice.expected_value,
		"risk_reward_ratio": best_choice.risk_reward_ratio,
		"reasoning": generate_recommendation_reasoning(best_choice, balance_type)
	}

func classify_balance_type(balance: TacticBalance) -> BalanceType:
	var ev = balance.calculate_expected_value()
	var ratio = balance.get_risk_reward_ratio()
	
	if balance.base_risk > 0.7 and balance.potential_reward > 1.5:
		return BalanceType.HIGH_RISK_HIGH_REWARD
	elif balance.base_risk < 0.3 and balance.potential_reward < 1.2:
		return BalanceType.LOW_RISK_LOW_REWARD
	elif ev > 0.3 and ratio > 2.0:
		return BalanceType.CALCULATED_RISK
	elif balance.base_success_chance < 0.4:
		return BalanceType.DESPERATE_GAMBLE
	else:
		return BalanceType.CONSERVATIVE_APPROACH

func generate_recommendation_reasoning(choice: Dictionary, balance_type: BalanceType) -> String:
	var reasons = []
	
	match balance_type:
		BalanceType.HIGH_RISK_HIGH_REWARD:
			reasons.append("High potential rewards but significant risk")
		BalanceType.LOW_RISK_LOW_REWARD:
			reasons.append("Safe option with modest gains")
		BalanceType.CALCULATED_RISK:
			reasons.append("Good risk-reward ratio")
		BalanceType.DESPERATE_GAMBLE:
			reasons.append("Low success chance - only if desperate")
		BalanceType.CONSERVATIVE_APPROACH:
			reasons.append("Balanced approach")
	
	if choice.balance.is_worth_preparation():
		reasons.append("Preparation recommended")
	
	return ", ".join(reasons)

func get_status() -> Dictionary:
	return {
		"balance_factors": balance_factors,
		"recent_success_rate": balance_factors.success_rate,
		"aggression_level": balance_factors.aggression_level,
		"strategic_position": balance_factors.strategic_position,
		"historical_operations": historical_results.size()
	}
