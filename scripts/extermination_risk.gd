extends Node

# Colonial Extermination Risk Trigger System
# Manages the dangerous balance between cultural flourishing and colonial violence
# High cultural activity triggers increasingly severe colonial responses

signal risk_threshold_crossed(threshold_name: String, risk_level: float)
signal critical_risk_detected(risk_level: float, trigger_type: String)
signal extermination_attempt_imminent(severity: String)
signal early_warning_issued(warning_data: Dictionary)
signal mitigation_applied(mitigation_type: String, risk_reduction: float)

var flourishing_system: Node = null
var suppression_system: Node = null
var resource_manager: Node = null

# Risk thresholds and their consequences
const RISK_THRESHOLDS = {
	"safe": {"max": 30, "description": "Cultural activity is below colonial radar"},
	"monitored": {"max": 50, "description": "Colonial authorities are watching"},
	"warning": {"max": 65, "description": "Increased patrols and surveillance"},
	"danger": {"max": 80, "description": "Crackdown preparations underway"},
	"critical": {"max": 95, "description": "Extermination forces being mobilized"},
	"catastrophic": {"max": 100, "description": "Active extermination campaign"}
}

# Trigger types based on risk level
const TRIGGER_TYPES = [
	{
		"type": "cultural_ban",
		"threshold": 50,
		"severity": "low",
		"description": "Specific cultural practices banned",
		"effects": {"morale": -10, "cultural_preservation": -5},
		"population_impact": 0
	},
	{
		"type": "mass_arrests",
		"threshold": 65,
		"severity": "moderate",
		"description": "Mass arrests of cultural leaders",
		"effects": {"morale": -20, "cultural_preservation": -15, "education": -10},
		"population_impact": 50  # People arrested
	},
	{
		"type": "violent_crackdown",
		"threshold": 75,
		"severity": "high",
		"description": "Violent suppression of cultural activities",
		"effects": {"morale": -30, "cultural_preservation": -25, "education": -20},
		"population_impact": 200  # Casualties
	},
	{
		"type": "cultural_genocide",
		"threshold": 85,
		"severity": "severe",
		"description": "Systematic destruction of cultural infrastructure",
		"effects": {"morale": -40, "cultural_preservation": -40, "education": -30},
		"population_impact": 500
	},
	{
		"type": "extermination_attempt",
		"threshold": 92,
		"severity": "extreme",
		"description": "Active attempt to eliminate cultural identity",
		"effects": {"morale": -50, "cultural_preservation": -60, "education": -40},
		"population_impact": 1500  # Major casualties
	}
]

# Risk calculation factors
const RISK_FACTORS = {
	"high_flourishing": {"weight": 1.5, "threshold": 70},
	"high_visibility": {"weight": 1.3, "threshold": 60},
	"rapid_growth": {"weight": 1.4, "threshold": 15},  # Growth per turn
	"public_defiance": {"weight": 1.6, "threshold": 50},
	"international_attention": {"weight": 1.2, "threshold": 40},
	"colonial_paranoia": {"weight": 1.5, "threshold": 60}
}

# Mitigation strategies
const MITIGATIONS = {
	"underground_activities": {
		"risk_reduction": 25,
		"duration": 5,  # Turns
		"cost": {"morale": -10},
		"description": "Move cultural activities underground"
	},
	"diplomatic_engagement": {
		"risk_reduction": 15,
		"duration": 3,
		"cost": {"resources": 20},
		"description": "Engage sympathetic colonial officials"
	},
	"reduce_visibility": {
		"risk_reduction": 30,
		"duration": 4,
		"cost": {"cultural_preservation": -10},
		"description": "Temporarily reduce cultural visibility"
	},
	"international_appeal": {
		"risk_reduction": 35,
		"duration": 6,
		"cost": {"resources": 30, "time": 5},
		"description": "Appeal to international community"
	}
}

var current_risk_level: float = 0.0
var risk_history: Array = []
var active_mitigations: Array = []
var grace_period_remaining: int = 0

func _ready():
	print("Extermination Risk System initialized")

func calculate_risk(game_state: Dictionary) -> Dictionary:
	var base_risk = 0.0
	var active_factors = []
	
	# Base risk from flourishing level
	var flourishing = game_state.get("flourishing_level", 0)
	base_risk = flourishing * 0.6
	
	# Check each risk factor
	if flourishing >= RISK_FACTORS.high_flourishing.threshold:
		base_risk *= RISK_FACTORS.high_flourishing.weight
		active_factors.append("high_flourishing")
	
	var visibility = game_state.get("visibility", 0)
	if visibility >= RISK_FACTORS.high_visibility.threshold:
		base_risk *= RISK_FACTORS.high_visibility.weight
		active_factors.append("high_visibility")
	
	var growth_rate = _calculate_growth_rate()
	if growth_rate >= RISK_FACTORS.rapid_growth.threshold:
		base_risk *= RISK_FACTORS.rapid_growth.weight
		active_factors.append("rapid_growth")
	
	var public_celebrations = game_state.get("public_celebrations", 0)
	if public_celebrations >= RISK_FACTORS.public_defiance.threshold:
		base_risk *= RISK_FACTORS.public_defiance.weight
		active_factors.append("public_defiance")
	
	var international_support = game_state.get("international_support", 0)
	if international_support >= RISK_FACTORS.international_attention.threshold:
		base_risk *= RISK_FACTORS.international_attention.weight
		active_factors.append("international_attention")
	
	var suppression_intensity = game_state.get("suppression_intensity", 0)
	if suppression_intensity >= RISK_FACTORS.colonial_paranoia.threshold:
		base_risk *= RISK_FACTORS.colonial_paranoia.weight
		active_factors.append("colonial_paranoia")
	
	# Apply active mitigations
	var mitigation_reduction = _calculate_active_mitigation_reduction()
	var final_risk = max(0, base_risk - mitigation_reduction)
	
	# Clamp to 0-100
	final_risk = clamp(final_risk, 0, 100)
	
	current_risk_level = final_risk
	
	return {
		"risk_level": final_risk,
		"active_factors": active_factors,
		"mitigation_active": active_mitigations.size() > 0,
		"threshold_level": _get_threshold_name(final_risk)
	}

func check_risk_thresholds(game_state: Dictionary) -> Array:
	var risk_data = calculate_risk(game_state)
	var risk_level = risk_data.risk_level
	var triggered = []
	
	for trigger in TRIGGER_TYPES:
		if risk_level >= trigger.threshold:
			triggered.append(trigger)
	
	return triggered

func evaluate_risk(game_state: Dictionary):
	var risk_data = calculate_risk(game_state)
	var risk_level = risk_data.risk_level
	var threshold_name = risk_data.threshold_level
	
	# Check if we've crossed into a new threshold BEFORE updating history
	var previous_threshold = _get_threshold_name(_get_previous_risk())
	if threshold_name != previous_threshold:
		risk_threshold_crossed.emit(threshold_name, risk_level)
	
	# Update current risk level
	current_risk_level = risk_level
	
	# Update risk history (for tracking escalation)
	risk_history.append(current_risk_level)
	if risk_history.size() > 20:
		risk_history.remove_at(0)
	
	# Check for critical risk
	if risk_level >= RISK_THRESHOLDS.critical.max:
		critical_risk_detected.emit(risk_level, "extermination_attempt")
		extermination_attempt_imminent.emit("extreme")
	elif risk_level >= RISK_THRESHOLDS.danger.max:
		critical_risk_detected.emit(risk_level, "violent_crackdown")
	
	# Issue early warnings
	if risk_level >= RISK_THRESHOLDS.warning.max and risk_level < RISK_THRESHOLDS.danger.max:
		var warning_data = {
			"risk_level": risk_level,
			"message": "Colonial authorities are preparing aggressive action",
			"recommended_actions": ["Reduce visibility", "Move activities underground"]
		}
		early_warning_issued.emit(warning_data)

func calculate_population_impact(game_state: Dictionary) -> Dictionary:
	var risk_data = calculate_risk(game_state)
	var triggers = check_risk_thresholds(game_state)
	
	var total_casualties = 0
	var total_arrests = 0
	var infrastructure_damage = 0
	
	for trigger in triggers:
		total_casualties += trigger.population_impact
		
		# Additional calculations based on severity
		if trigger.severity == "extreme":
			infrastructure_damage = 80
			total_arrests = 500
		elif trigger.severity == "severe":
			infrastructure_damage = 60
			total_arrests = 300
		elif trigger.severity == "high":
			infrastructure_damage = 40
			total_arrests = 150
		elif trigger.severity == "moderate":
			infrastructure_damage = 20
			total_arrests = 100
	
	return {
		"casualties_estimate": total_casualties,
		"arrests_estimate": total_arrests,
		"infrastructure_damage": infrastructure_damage,
		"severity": _get_highest_severity(triggers)
	}

func apply_mitigation(mitigation_type: String) -> bool:
	if not MITIGATIONS.has(mitigation_type):
		push_error("Unknown mitigation type: " + mitigation_type)
		return false
	
	var mitigation = MITIGATIONS[mitigation_type]
	
	# Add to active mitigations
	active_mitigations.append({
		"type": mitigation_type,
		"remaining_duration": mitigation.duration,
		"risk_reduction": mitigation.risk_reduction
	})
	
	# Apply costs
	if resource_manager:
		for resource_type in mitigation.cost.keys():
			if resource_type in ["morale", "education", "food", "resistance"]:
				resource_manager.add_resource(resource_type, mitigation.cost[resource_type])
	
	# Set grace period
	grace_period_remaining = mitigation.duration
	
	mitigation_applied.emit(mitigation_type, mitigation.risk_reduction)
	print("Applied mitigation: %s (-%d%% risk for %d turns)" % [
		mitigation_type, mitigation.risk_reduction, mitigation.duration
	])
	
	return true

func process_turn(game_state: Dictionary):
	# Evaluate current risk
	evaluate_risk(game_state)
	
	# Update active mitigations
	for i in range(active_mitigations.size() - 1, -1, -1):
		active_mitigations[i].remaining_duration -= 1
		if active_mitigations[i].remaining_duration <= 0:
			print("Mitigation expired: ", active_mitigations[i].type)
			active_mitigations.remove_at(i)
	
	# Update grace period
	if grace_period_remaining > 0:
		grace_period_remaining -= 1

func get_risk_escalation_rate() -> float:
	if risk_history.size() < 2:
		return 0.0
	
	var recent = risk_history.slice(-5) if risk_history.size() >= 5 else risk_history
	if recent.size() < 2:
		return 0.0
	
	var total_change = 0.0
	for i in range(1, recent.size()):
		total_change += recent[i] - recent[i-1]
	
	return total_change / (recent.size() - 1)

func get_safe_flourishing_range() -> Dictionary:
	return {
		"min": 0,
		"max": 60,  # Above this, risk starts escalating quickly
		"optimal": 40  # Sweet spot for growth without too much risk
	}

func get_risk_breakdown(game_state: Dictionary) -> Dictionary:
	var flourishing = game_state.get("flourishing_level", 0)
	var visibility = game_state.get("visibility", 0)
	
	var flourishing_risk = flourishing * 0.6
	var visibility_risk = visibility * 0.4
	var combined_risk = current_risk_level
	
	return {
		"flourishing_risk": flourishing_risk,
		"visibility_risk": visibility_risk,
		"combined_risk": combined_risk,
		"mitigation_effect": _calculate_active_mitigation_reduction()
	}

func get_recommendations(game_state: Dictionary) -> Array:
	var risk_data = calculate_risk(game_state)
	var risk_level = risk_data.risk_level
	var recommendations = []
	
	if risk_level >= RISK_THRESHOLDS.critical.max:
		recommendations.append("URGENT: Immediately cease all public cultural activities")
		recommendations.append("Move all activities completely underground")
		recommendations.append("Apply all available mitigations")
	elif risk_level >= RISK_THRESHOLDS.danger.max:
		recommendations.append("Reduce cultural visibility immediately")
		recommendations.append("Suspend public celebrations")
		recommendations.append("Consider diplomatic engagement")
	elif risk_level >= RISK_THRESHOLDS.warning.max:
		recommendations.append("Moderate cultural activities")
		recommendations.append("Increase discretion in public spaces")
		recommendations.append("Prepare contingency plans")
	else:
		recommendations.append("Current activity level is sustainable")
		recommendations.append("Continue monitoring risk factors")
	
	return recommendations

func get_risk_history() -> Array:
	return risk_history.duplicate()

func get_early_warnings(game_state: Dictionary) -> Dictionary:
	var risk_data = calculate_risk(game_state)
	var risk_level = risk_data.risk_level
	var escalation = get_risk_escalation_rate()
	
	var warnings = {
		"approaching_danger": false,
		"rapid_escalation": false,
		"threshold_near": "",
		"turns_to_danger": 0
	}
	
	# Check if approaching danger zone
	if risk_level >= 55 and risk_level < RISK_THRESHOLDS.danger.max:
		warnings.approaching_danger = true
		warnings.threshold_near = "danger"
		if escalation > 0:
			warnings.turns_to_danger = int((RISK_THRESHOLDS.danger.max - risk_level) / escalation)
	
	# Check for rapid escalation
	if escalation > 10:
		warnings.rapid_escalation = true
	
	return warnings

func has_active_grace_period() -> bool:
	return grace_period_remaining > 0

# Private helper functions
func _calculate_growth_rate() -> float:
	if risk_history.size() < 2:
		return 0.0
	
	var recent = risk_history.slice(-3) if risk_history.size() >= 3 else risk_history
	if recent.size() < 2:
		return 0.0
	
	return abs(recent[-1] - recent[-2])

func _calculate_active_mitigation_reduction() -> float:
	var total_reduction = 0.0
	for mitigation in active_mitigations:
		total_reduction += mitigation.risk_reduction
	return total_reduction

func _get_threshold_name(risk_level: float) -> String:
	if risk_level >= RISK_THRESHOLDS.catastrophic.max:
		return "catastrophic"
	elif risk_level >= RISK_THRESHOLDS.critical.max:
		return "critical"
	elif risk_level >= RISK_THRESHOLDS.danger.max:
		return "danger"
	elif risk_level >= RISK_THRESHOLDS.warning.max:
		return "warning"
	elif risk_level >= RISK_THRESHOLDS.monitored.max:
		return "monitored"
	else:
		return "safe"

func _get_previous_risk() -> float:
	if risk_history.size() == 0:
		return 0.0
	return risk_history[-1]

func _get_highest_severity(triggers: Array) -> String:
	if triggers.is_empty():
		return "none"
	
	var max_severity = ""
	var severity_order = ["low", "moderate", "high", "severe", "extreme"]
	var max_index = -1
	
	for trigger in triggers:
		var index = severity_order.find(trigger.severity)
		if index > max_index:
			max_index = index
			max_severity = trigger.severity
	
	return max_severity
