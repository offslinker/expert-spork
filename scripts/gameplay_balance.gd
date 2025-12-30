extends Node

# Gameplay Balance System
# Ensures all three stages have appropriate difficulty curves and resource flows

signal balance_adjusted(stage: int, adjustment_type: String)

var resource_manager
var stage_manager

# Balance constants for each stage
const GENESIS_BALANCE = {
	"food_generation": 10.0,
	"food_consumption": 5.0,
	"morale_baseline": 60.0,
	"morale_decay": 0.5,
	"education_growth": 2.0,
	"technology_cost_multiplier": 1.0
}

const COLONIAL_BALANCE = {
	"food_generation": 8.0,
	"food_consumption": 7.0,
	"morale_baseline": 40.0,
	"morale_decay": 1.5,
	"education_growth": 1.0,
	"suppression_intensity": 1.0,
	"resistance_growth": 0.5
}

const LIBERATION_BALANCE = {
	"food_generation": 12.0,
	"food_consumption": 10.0,
	"morale_baseline": 50.0,
	"morale_decay": 1.0,
	"education_growth": 1.5,
	"resistance_growth": 2.0,
	"military_effectiveness": 1.0,
	"diplomatic_effectiveness": 1.0
}

# Dynamic difficulty adjustment based on player performance
var difficulty_modifier: float = 1.0
var player_performance_history: Array = []
const PERFORMANCE_WINDOW_SIZE = 10

func _ready():
	print("Gameplay Balance System initialized")

func setup(p_resource_manager, p_stage_manager):
	resource_manager = p_resource_manager
	stage_manager = p_stage_manager

func apply_stage_balance(stage: int):
	if not resource_manager:
		return
	
	var balance_config = get_stage_balance(stage)
	
	# Apply baseline adjustments
	match stage:
		0: # GENESIS
			_apply_genesis_balance(balance_config)
		1: # COLONIAL
			_apply_colonial_balance(balance_config)
		2: # LIBERATION
			_apply_liberation_balance(balance_config)
	
	balance_adjusted.emit(stage, "stage_transition")
	print("Applied balance for stage ", stage)

func _apply_genesis_balance(config: Dictionary):
	# Set up peaceful development conditions
	_adjust_resource_modifiers("food", config.food_generation, -config.food_consumption)
	
	# Encourage cultural growth
	if resource_manager.get_resource("morale") < config.morale_baseline:
		resource_manager.add_resource("morale", config.morale_baseline - resource_manager.get_resource("morale"))
	
	# Boost education in peaceful times
	_add_modifier("education", "genesis_learning", config.education_growth)

func _apply_colonial_balance(config: Dictionary):
	# Harder to maintain food production
	_adjust_resource_modifiers("food", config.food_generation, -config.food_consumption)
	
	# Morale suffers under oppression
	_add_modifier("morale", "colonial_oppression", -config.morale_decay)
	
	# Education becomes harder but possible through underground means
	_add_modifier("education", "colonial_restrictions", -0.5)
	_add_modifier("education", "underground_teaching", config.education_growth)
	
	# Resistance begins to grow
	_add_modifier("resistance", "colonial_anger", config.resistance_growth)

func _apply_liberation_balance(config: Dictionary):
	# Increased food production from organized resistance
	_adjust_resource_modifiers("food", config.food_generation, -config.food_consumption)
	
	# Morale stabilizes with hope of freedom
	if resource_manager.get_resource("morale") < config.morale_baseline:
		resource_manager.add_resource("morale", 5.0)
	
	# Education becomes a weapon
	_add_modifier("education", "liberation_education", config.education_growth)
	
	# Resistance grows significantly
	_add_modifier("resistance", "liberation_fervor", config.resistance_growth)

func _adjust_resource_modifiers(resource_type: String, generation: float, consumption: float):
	# Remove old modifiers
	resource_manager.remove_modifier(resource_type, "stage_generation")
	resource_manager.remove_modifier(resource_type, "stage_consumption")
	
	# Add new modifiers
	if generation > 0:
		var gen_mod = resource_manager.ResourceModifier.new("stage_generation", generation, false, "gameplay_balance")
		resource_manager.add_modifier(resource_type, gen_mod)
	
	if consumption != 0:
		var con_mod = resource_manager.ResourceModifier.new("stage_consumption", consumption, false, "gameplay_balance")
		resource_manager.add_modifier(resource_type, con_mod)

func _add_modifier(resource_type: String, modifier_id: String, value: float):
	resource_manager.remove_modifier(resource_type, modifier_id)
	var mod = resource_manager.ResourceModifier.new(modifier_id, value, false, "gameplay_balance")
	resource_manager.add_modifier(resource_type, mod)

func get_stage_balance(stage: int) -> Dictionary:
	match stage:
		0:
			return GENESIS_BALANCE.duplicate()
		1:
			return COLONIAL_BALANCE.duplicate()
		2:
			return LIBERATION_BALANCE.duplicate()
		_:
			return {}

func track_player_performance(turn: int):
	if not resource_manager:
		return
	
	# Calculate performance score based on resources
	var food_pct = resource_manager.get_resource_percentage("food")
	var morale_pct = resource_manager.get_resource_percentage("morale")
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Weighted performance score (0-100)
	var performance = (food_pct * 40.0) + (morale_pct * 30.0) + (education_pct * 30.0)
	performance *= 100.0
	
	player_performance_history.append(performance)
	
	# Keep only recent history
	if player_performance_history.size() > PERFORMANCE_WINDOW_SIZE:
		player_performance_history.pop_front()
	
	# Adjust difficulty based on average performance
	_adjust_difficulty()

func _adjust_difficulty():
	if player_performance_history.size() < 3:
		return
	
	var avg_performance = 0.0
	for perf in player_performance_history:
		avg_performance += perf
	avg_performance /= player_performance_history.size()
	
	# If player is struggling (performance < 40), ease up slightly
	if avg_performance < 40.0:
		difficulty_modifier = max(0.7, difficulty_modifier - 0.05)
		print("Difficulty eased: ", difficulty_modifier)
	# If player is dominating (performance > 80), increase challenge
	elif avg_performance > 80.0:
		difficulty_modifier = min(1.5, difficulty_modifier + 0.05)
		print("Difficulty increased: ", difficulty_modifier)
	# Otherwise, trend toward normal
	else:
		difficulty_modifier = lerp(difficulty_modifier, 1.0, 0.1)

func get_difficulty_modifier() -> float:
	return difficulty_modifier

func get_balanced_value(base_value: float) -> float:
	return base_value * difficulty_modifier

func reset_balance():
	difficulty_modifier = 1.0
	player_performance_history.clear()
	print("Balance system reset")

func get_performance_summary() -> Dictionary:
	var summary = {
		"current_difficulty": difficulty_modifier,
		"average_performance": 0.0,
		"trend": "stable"
	}
	
	if player_performance_history.size() == 0:
		return summary
	
	var total = 0.0
	for perf in player_performance_history:
		total += perf
	summary.average_performance = total / player_performance_history.size()
	
	# Determine trend
	if player_performance_history.size() >= 3:
		var recent = player_performance_history[player_performance_history.size() - 1]
		var older = player_performance_history[0]
		
		if recent > older + 10:
			summary.trend = "improving"
		elif recent < older - 10:
			summary.trend = "declining"
	
	return summary

func validate_resource_economy() -> Dictionary:
	if not resource_manager:
		return {"valid": false, "errors": ["Resource manager not available"]}
	
	var validation = {
		"valid": true,
		"warnings": [],
		"suggestions": []
	}
	
	# Check if resources are in healthy ranges
	for resource in ["food", "morale", "education"]:
		var pct = resource_manager.get_resource_percentage(resource)
		
		if pct < 0.2:
			validation.warnings.append("%s critically low (%.1f%%)" % [resource, pct * 100])
			validation.suggestions.append("Consider adding %s generation modifiers" % resource)
		elif pct > 0.9:
			validation.warnings.append("%s very high (%.1f%%) - may need caps" % [resource, pct * 100])
	
	# Check modifier balance
	for resource in ["food", "morale", "education"]:
		var total_mod = resource_manager.get_total_modifier(resource)
		if total_mod < -10.0:
			validation.warnings.append("%s has severe negative modifiers (%.1f)" % [resource, total_mod])
	
	if validation.warnings.size() > 0:
		validation.valid = false
	
	return validation

# Advanced resource balance features
const RESOURCE_GENERATION_CONFIGS = {
	"food": {
		"base_rate": 10.0,
		"population_factor": 0.5,
		"seasonal_variance": 0.2,
		"min_generation": 2.0,
		"max_generation": 50.0
	},
	"morale": {
		"base_rate": 5.0,
		"event_factor": 1.5,
		"stress_decay": -0.8,
		"min_generation": -5.0,
		"max_generation": 15.0
	},
	"education": {
		"base_rate": 3.0,
		"teacher_factor": 0.7,
		"suppression_penalty": -2.0,
		"min_generation": 0.5,
		"max_generation": 20.0
	},
	"resistance": {
		"base_rate": 1.0,
		"oppression_factor": 1.2,
		"success_bonus": 0.5,
		"min_generation": 0.0,
		"max_generation": 25.0
	}
}

const DEPLETION_CONFIGS = {
	"food": {
		"base_consumption": 8.0,
		"population_factor": 0.6,
		"efficiency_modifier": 0.8
	},
	"morale": {
		"natural_decay": 1.0,
		"crisis_multiplier": 2.0,
		"stability_threshold": 30.0
	},
	"education": {
		"knowledge_erosion": 0.5,
		"conflict_impact": 1.5
	}
}

var current_turn: int = 0
var seasonal_cycle: float = 0.0
var resource_multipliers: Dictionary = {}
var emergency_adjustments_active: bool = false

func calculate_dynamic_generation(resource_type: String, game_state: Dictionary) -> float:
	if not RESOURCE_GENERATION_CONFIGS.has(resource_type):
		return 0.0
	
	var config = RESOURCE_GENERATION_CONFIGS[resource_type]
	var base = config.base_rate
	
	# Apply difficulty modifier
	var generation = base * difficulty_modifier
	
	# Resource-specific calculations
	match resource_type:
		"food":
			generation += _calculate_food_generation(config, game_state)
		"morale":
			generation += _calculate_morale_generation(config, game_state)
		"education":
			generation += _calculate_education_generation(config, game_state)
		"resistance":
			generation += _calculate_resistance_generation(config, game_state)
	
	# Apply seasonal variance for food
	if resource_type == "food" and config.has("seasonal_variance"):
		var seasonal_mod = sin(seasonal_cycle) * config.seasonal_variance * base
		generation += seasonal_mod
	
	# Clamp to valid range
	generation = clamp(generation, config.min_generation, config.max_generation)
	
	return generation

func _calculate_food_generation(config: Dictionary, game_state: Dictionary) -> float:
	var bonus = 0.0
	
	# Population increases food needs but also production capacity
	if game_state.has("population"):
		var pop_factor = config.get("population_factor", 0.5)
		bonus += game_state.population * pop_factor * 0.01
	
	# Territory control affects food production
	if game_state.has("territory_count"):
		bonus += game_state.territory_count * 0.3
	
	# Technology/development bonuses
	if game_state.has("farming_tech_level"):
		bonus += game_state.farming_tech_level * 2.0
	
	return bonus

func _calculate_morale_generation(config: Dictionary, game_state: Dictionary) -> float:
	var bonus = 0.0
	
	# Recent victories boost morale
	if game_state.has("recent_victories"):
		bonus += game_state.recent_victories * config.get("event_factor", 1.5)
	
	# Cultural events provide morale
	if game_state.has("cultural_events"):
		bonus += game_state.cultural_events * 0.8
	
	# Suppression reduces morale generation
	if game_state.has("suppression_level"):
		var suppression_penalty = game_state.suppression_level * config.get("stress_decay", -0.8)
		bonus += suppression_penalty
	
	return bonus

func _calculate_education_generation(config: Dictionary, game_state: Dictionary) -> float:
	var bonus = 0.0
	
	# Teachers/educated population increases education
	if game_state.has("educated_population_pct"):
		bonus += game_state.educated_population_pct * config.get("teacher_factor", 0.7)
	
	# Infrastructure affects education
	if game_state.has("schools_count"):
		bonus += game_state.schools_count * 0.5
	
	# Suppression can restrict education
	if game_state.has("suppression_level"):
		if game_state.suppression_level > 0.5:
			bonus += config.get("suppression_penalty", -2.0)
	
	return bonus

func _calculate_resistance_generation(config: Dictionary, game_state: Dictionary) -> float:
	var bonus = 0.0
	
	# Oppression fuels resistance
	if game_state.has("oppression_level"):
		bonus += game_state.oppression_level * config.get("oppression_factor", 1.2)
	
	# Successful resistance actions build momentum
	if game_state.has("resistance_successes"):
		bonus += game_state.resistance_successes * config.get("success_bonus", 0.5)
	
	# Low morale can reduce resistance
	if game_state.has("morale"):
		if game_state.morale < 20.0:
			bonus -= 1.0
	
	return bonus

func calculate_dynamic_depletion(resource_type: String, game_state: Dictionary) -> float:
	if not DEPLETION_CONFIGS.has(resource_type):
		return 0.0
	
	var config = DEPLETION_CONFIGS[resource_type]
	var depletion = 0.0
	
	match resource_type:
		"food":
			depletion = config.base_consumption
			if game_state.has("population"):
				depletion += game_state.population * config.get("population_factor", 0.6) * 0.01
			# Efficiency tech reduces consumption
			if game_state.has("efficiency_level"):
				depletion *= (1.0 - game_state.efficiency_level * config.get("efficiency_modifier", 0.8) * 0.1)
		"morale":
			depletion = config.natural_decay
			if game_state.has("in_crisis") and game_state.in_crisis:
				depletion *= config.get("crisis_multiplier", 2.0)
		"education":
			depletion = config.knowledge_erosion
			if game_state.has("conflict_intensity"):
				depletion += game_state.conflict_intensity * config.get("conflict_impact", 1.5)
	
	return -depletion  # Negative because it's depletion

func apply_resource_interdependencies(game_state: Dictionary):
	if not resource_manager:
		return
	
	# High education boosts morale
	var education_pct = resource_manager.get_resource_percentage("education")
	if education_pct > 0.6:
		var morale_bonus = (education_pct - 0.6) * 5.0
		_add_modifier("morale", "education_inspiration", morale_bonus)
	
	# Low food reduces morale and education
	var food_pct = resource_manager.get_resource_percentage("food")
	if food_pct < 0.3:
		var penalty = (0.3 - food_pct) * 10.0
		_add_modifier("morale", "food_shortage_stress", -penalty)
		_add_modifier("education", "food_shortage_distraction", -penalty * 0.5)
	
	# High morale boosts resistance
	var morale_pct = resource_manager.get_resource_percentage("morale")
	if morale_pct > 0.5:
		var resistance_bonus = (morale_pct - 0.5) * 3.0
		_add_modifier("resistance", "high_morale_courage", resistance_bonus)
	
	# High resistance can strain food (active fighters need resources)
	if game_state.has("resistance"):
		var resistance = game_state.resistance
		if resistance > 50.0:
			var food_strain = (resistance - 50.0) * 0.1
			_add_modifier("food", "resistance_consumption", -food_strain)

func check_and_apply_emergency_adjustments():
	if not resource_manager:
		return
	
	emergency_adjustments_active = false
	
	# Check for critical resource states
	for resource in ["food", "morale"]:
		var value = resource_manager.get_resource(resource)
		var pct = resource_manager.get_resource_percentage(resource)
		
		if pct < 0.15:  # Critical threshold
			# Apply emergency boost
			var emergency_boost = 10.0 * (1.0 - pct)
			resource_manager.add_resource(resource, emergency_boost)
			emergency_adjustments_active = true
			print("Emergency adjustment applied to %s: +%.1f" % [resource, emergency_boost])

func update_seasonal_cycle(turn: int):
	current_turn = turn
	# 12-turn seasonal cycle
	seasonal_cycle = (turn % 12) * PI / 6.0

func apply_advanced_balance(game_state: Dictionary, turn: int):
	if not resource_manager:
		return
	
	update_seasonal_cycle(turn)
	
	# Calculate and apply dynamic generation rates
	for resource in ["food", "morale", "education", "resistance"]:
		var generation = calculate_dynamic_generation(resource, game_state)
		var depletion = calculate_dynamic_depletion(resource, game_state)
		
		# Remove old dynamic modifiers
		resource_manager.remove_modifier(resource, "dynamic_generation")
		resource_manager.remove_modifier(resource, "dynamic_depletion")
		
		# Apply new ones
		if generation != 0:
			var gen_mod = resource_manager.ResourceModifier.new("dynamic_generation", generation, false, "advanced_balance")
			resource_manager.add_modifier(resource, gen_mod)
		
		if depletion != 0:
			var dep_mod = resource_manager.ResourceModifier.new("dynamic_depletion", depletion, false, "advanced_balance")
			resource_manager.add_modifier(resource, dep_mod)
	
	# Apply resource interdependencies
	apply_resource_interdependencies(game_state)
	
	# Check for emergency adjustments
	check_and_apply_emergency_adjustments()
	
	balance_adjusted.emit(-1, "advanced_balance_applied")

func get_resource_flow_report() -> Dictionary:
	var report = {
		"resources": {},
		"warnings": [],
		"recommendations": []
	}
	
	if not resource_manager:
		return report
	
	for resource in ["food", "morale", "education", "resistance"]:
		var total_mod = resource_manager.get_total_modifier(resource)
		var current = resource_manager.get_resource(resource)
		var pct = resource_manager.get_resource_percentage(resource)
		
		report.resources[resource] = {
			"current": current,
			"percentage": pct * 100.0,
			"flow_rate": total_mod,
			"trend": "stable" if abs(total_mod) < 1.0 else ("increasing" if total_mod > 0 else "decreasing")
		}
		
		# Generate warnings
		if pct < 0.2:
			report.warnings.append("%s critically low - immediate action needed" % resource)
		if total_mod < -5.0:
			report.warnings.append("%s depleting rapidly (%.1f/turn)" % [resource, total_mod])
	
	# Generate recommendations
	if report.warnings.size() > 0:
		report.recommendations.append("Consider adjusting difficulty or applying emergency measures")
	
	return report
