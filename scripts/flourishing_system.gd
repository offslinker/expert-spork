extends Node

# Cultural Flourishing System
# Manages the tension between cultural flourishing and extermination risk
# High cultural activity attracts colonial attention and suppression

signal flourishing_level_changed(new_level)
signal extermination_risk_increased(risk_level)
signal suppression_triggered(trigger_type)
signal cultural_event_occurred(event)

# Flourishing level thresholds
const FLOURISHING_LEVELS = {
	"dormant": 0,
	"emerging": 25,
	"growing": 50,
	"flourishing": 75,
	"renaissance": 90
}

# Risk calculation factors
const RISK_FACTORS = {
	"high_visibility": {
		"threshold": 70,
		"risk_multiplier": 1.5,
		"description": "High cultural visibility attracts colonial attention"
	},
	"rapid_growth": {
		"threshold": 15,  # Growth per turn
		"risk_multiplier": 1.3,
		"description": "Rapid cultural growth raises suspicions"
	},
	"public_celebrations": {
		"threshold": 60,
		"risk_multiplier": 1.4,
		"description": "Public cultural celebrations are hard to hide"
	},
	"colonial_paranoia": {
		"threshold": 50,
		"risk_multiplier": 1.6,
		"description": "Colonial authorities are highly suspicious"
	}
}

# Suppression trigger types
const SUPPRESSION_TRIGGERS = [
	{
		"type": "cultural_ban",
		"threshold": 60,
		"severity": "moderate",
		"description": "Ban specific cultural practices deemed threatening"
	},
	{
		"type": "crackdown",
		"threshold": 75,
		"severity": "severe",
		"description": "Aggressive suppression of cultural activities"
	},
	{
		"type": "extermination_attempt",
		"threshold": 90,
		"severity": "extreme",
		"description": "Systematic attempt to eradicate cultural identity"
	}
]

# Mitigation strategies
const MITIGATION_STRATEGIES = [
	{
		"name": "Underground Activities",
		"description": "Move cultural activities underground and out of sight",
		"risk_reduction": 25,
		"cost": {"morale": -10, "visibility": -30}
	},
	{
		"name": "Diplomatic Engagement",
		"description": "Engage with sympathetic colonial officials",
		"risk_reduction": 15,
		"cost": {"resources": 20, "compromise": 10}
	},
	{
		"name": "Decentralize Culture",
		"description": "Spread activities across many small groups",
		"risk_reduction": 20,
		"cost": {"coordination": -15, "efficiency": -10}
	},
	{
		"name": "International Advocacy",
		"description": "Appeal to international community for protection",
		"risk_reduction": 30,
		"cost": {"resources": 30, "time": 5}
	}
]

var current_flourishing = 0
var flourishing_history = []
var active_risks = []

func _ready():
	pass

# Calculate current flourishing level
func calculate_flourishing_level(game_state: Dictionary) -> int:
	var cultural_activity = game_state.get("cultural_activity", 0)
	var artistic_production = game_state.get("artistic_production", 0)
	var public_celebrations = game_state.get("public_celebrations", 0)
	var education_spread = game_state.get("education_spread", 0)
	
	# Weighted average of cultural indicators
	var level = int(
		cultural_activity * 0.3 +
		artistic_production * 0.25 +
		public_celebrations * 0.25 +
		education_spread * 0.2
	)
	
	level = clamp(level, 0, 100)
	
	if level != current_flourishing:
		current_flourishing = level
		emit_signal("flourishing_level_changed", level)
	
	return level

# Calculate extermination risk
func calculate_extermination_risk(game_state: Dictionary) -> Dictionary:
	var base_risk = 0.0
	var risk_factors = []
	
	var flourishing = game_state.get("flourishing_level", 0)
	var colonial_presence = game_state.get("colonial_presence", 50)
	var suppression_intensity = game_state.get("suppression_intensity", 30)
	
	# Base risk from flourishing level
	base_risk = flourishing * 0.5
	
	# Colonial presence multiplier
	var presence_mult = 1.0 + (colonial_presence / 100.0)
	base_risk *= presence_mult
	
	# Check specific risk factors
	for factor_name in RISK_FACTORS.keys():
		var factor = RISK_FACTORS[factor_name]
		var factor_active = false
		
		match factor_name:
			"high_visibility":
				var visibility = game_state.get("visibility", 0)
				if visibility >= factor.threshold:
					factor_active = true
			"rapid_growth":
				var growth_rate = _calculate_growth_rate()
				if growth_rate >= factor.threshold:
					factor_active = true
			"public_celebrations":
				var celebrations = game_state.get("public_celebrations", 0)
				if celebrations >= factor.threshold:
					factor_active = true
			"colonial_paranoia":
				if suppression_intensity >= factor.threshold:
					factor_active = true
		
		if factor_active:
			base_risk *= factor.risk_multiplier
			risk_factors.append({
				"name": factor_name,
				"description": factor.description
			})
	
	var total_risk = clamp(base_risk, 0, 100)
	
	if total_risk > 70:
		emit_signal("extermination_risk_increased", total_risk)
	
	return {
		"total_risk": int(total_risk),
		"factors": risk_factors,
		"base_risk": int(base_risk / presence_mult)
	}

# Check if any suppression triggers are activated
func check_suppression_triggers(game_state: Dictionary) -> Array:
	var triggered = []
	var risk = calculate_extermination_risk(game_state)
	var total_risk = risk.total_risk
	
	for trigger in SUPPRESSION_TRIGGERS:
		if total_risk >= trigger.threshold:
			triggered.append(trigger)
			emit_signal("suppression_triggered", trigger.type)
	
	return triggered

# Get strategic recommendations for balancing flourishing and safety
func get_strategy_recommendations(game_state: Dictionary) -> Dictionary:
	var flourishing = game_state.get("flourishing_level", 0)
	var risk = calculate_extermination_risk(game_state)
	var morale = game_state.get("population_morale", 50)
	
	var recommendations = {
		"risk_level": "low",
		"can_increase_activity": true,
		"should_reduce_visibility": false,
		"suggested_actions": []
	}
	
	# Assess risk level
	if risk.total_risk > 70:
		recommendations.risk_level = "critical"
		recommendations.can_increase_activity = false
		recommendations.should_reduce_visibility = true
		recommendations.suggested_actions.append("Immediately reduce cultural visibility")
		recommendations.suggested_actions.append("Move activities underground")
	elif risk.total_risk > 50:
		recommendations.risk_level = "high"
		recommendations.can_increase_activity = false
		recommendations.should_reduce_visibility = true
		recommendations.suggested_actions.append("Limit public cultural activities")
		recommendations.suggested_actions.append("Focus on covert preservation")
	elif risk.total_risk > 30:
		recommendations.risk_level = "moderate"
		recommendations.can_increase_activity = morale < 60
		recommendations.suggested_actions.append("Proceed with caution")
		recommendations.suggested_actions.append("Balance growth with discretion")
	else:
		recommendations.risk_level = "low"
		recommendations.can_increase_activity = true
		recommendations.suggested_actions.append("Safe to expand cultural activities")
		recommendations.suggested_actions.append("Build cultural infrastructure")
	
	return recommendations

# Get possible flourishing events based on current level
func get_possible_events(game_state: Dictionary) -> Array:
	var flourishing = game_state.get("flourishing_level", 0)
	var events = []
	
	if flourishing >= 60:
		events.append({
			"name": "Cultural Festival",
			"description": "A spontaneous celebration of cultural heritage",
			"effects": {"morale": 15, "visibility": 20, "cultural_preservation": 10},
			"risk_increase": 25
		})
		events.append({
			"name": "Artistic Masterpiece",
			"description": "An artist creates a work celebrating cultural identity",
			"effects": {"cultural_preservation": 15, "international_support": 5},
			"risk_increase": 15
		})
	
	if flourishing >= 75:
		events.append({
			"name": "Cultural Renaissance",
			"description": "A golden age of cultural production and identity",
			"effects": {"morale": 25, "education": 20, "cultural_preservation": 25},
			"risk_increase": 40
		})
		events.append({
			"name": "Public Defiance",
			"description": "Open celebration of forbidden cultural practices",
			"effects": {"morale": 20, "resistance": 15, "visibility": 40},
			"risk_increase": 50
		})
	
	if flourishing >= 40:
		events.append({
			"name": "Secret Gathering",
			"description": "Underground cultural ceremony strengthens bonds",
			"effects": {"morale": 10, "unity": 10, "cultural_preservation": 8},
			"risk_increase": 5
		})
	
	return events

# Get available risk mitigation strategies
func get_mitigation_strategies(game_state: Dictionary) -> Array:
	return MITIGATION_STRATEGIES.duplicate(true)

# Apply a mitigation strategy
func apply_mitigation(game_state: Dictionary, strategy: Dictionary) -> Dictionary:
	var current_risk = calculate_extermination_risk(game_state).total_risk
	var reduction = strategy.risk_reduction
	var new_risk = max(0, current_risk - reduction)
	
	# Apply costs
	var result = {
		"new_risk": new_risk,
		"risk_reduced": current_risk - new_risk,
		"costs_applied": strategy.cost
	}
	
	return result

# Get flourishing status description
func get_flourishing_status(level: int) -> String:
	if level >= FLOURISHING_LEVELS.renaissance:
		return "Cultural Renaissance - Your culture is experiencing a golden age"
	elif level >= FLOURISHING_LEVELS.flourishing:
		return "Flourishing - Cultural practices are thriving and widespread"
	elif level >= FLOURISHING_LEVELS.growing:
		return "Growing - Cultural activities are expanding steadily"
	elif level >= FLOURISHING_LEVELS.emerging:
		return "Emerging - Cultural identity is beginning to strengthen"
	else:
		return "Dormant - Cultural practices are minimal and hidden"

# Private helper functions
func _calculate_growth_rate() -> float:
	if flourishing_history.size() < 2:
		return 0.0
	
	var recent = flourishing_history.slice(-2)
	return abs(recent[1] - recent[0])

# Update flourishing history (call each turn)
func update_history(current_level: int):
	flourishing_history.append(current_level)
	
	# Keep only last 10 turns
	if flourishing_history.size() > 10:
		flourishing_history.remove_at(0)
