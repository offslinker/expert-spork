extends Node

signal tipping_point_reached
signal activity_level_changed(old_level: String, new_level: String)
signal resistance_surge_detected

var resource_manager
var suppression_system
var resistance_movement

# Activity level thresholds
const INTENSE_THRESHOLD = 80.0  # Suppression level
const HIGH_THRESHOLD = 60.0
const MODERATE_THRESHOLD = 40.0
const LOW_THRESHOLD = 20.0

# Morale thresholds
const DESPAIR_THRESHOLD = 15.0  # Below this, resistance collapses
const LOW_MORALE_THRESHOLD = 30.0
const MODERATE_MORALE_THRESHOLD = 50.0
const HIGH_MORALE_THRESHOLD = 70.0

# Scaling configuration
const RECRUITMENT_CONFIG = {
	"base_rate": 1.0,
	"suppression_bonus_multiplier": 0.015,  # +1.5% per suppression point over 50
	"morale_penalty_multiplier": 0.01       # -1% per morale point below 50
}

const STRENGTH_CONFIG = {
	"base_multiplier": 1.0,
	"morale_bonus_multiplier": 0.01,        # +1% per morale point over 50
	"morale_penalty_multiplier": 0.015,     # -1.5% per morale point below 50
	"suppression_bonus": 0.005              # +0.5% per suppression point over 70
}

var current_activity_level: String = "minimal"

func _ready():
	print("Resistance Scaling System initialized")

func calculate_recruitment_rate() -> float:
	if not resource_manager or not suppression_system:
		return 1.0
	
	var morale = resource_manager.get_resource("morale")
	var suppression = suppression_system.suppression_level
	
	var rate = RECRUITMENT_CONFIG.base_rate
	
	# High suppression drives recruitment
	if suppression > 50.0:
		var suppression_bonus = (suppression - 50.0) * RECRUITMENT_CONFIG.suppression_bonus_multiplier
		rate += suppression_bonus
	
	# Low morale reduces recruitment
	if morale < 50.0:
		var morale_penalty = (50.0 - morale) * RECRUITMENT_CONFIG.morale_penalty_multiplier
		rate -= morale_penalty
	
	# Low suppression with high morale reduces recruitment (complacency)
	if suppression < 50.0 and morale > 60.0:
		var complacency_penalty = (60.0 - suppression) * 0.01
		rate -= complacency_penalty
	
	# Extreme suppression with very low morale causes despair (reduced recruitment)
	if suppression > 90.0 and morale < DESPAIR_THRESHOLD:
		rate *= 0.3  # Despair reduces recruitment by 70%
	
	return max(0.1, rate)  # Minimum 0.1x rate

func calculate_strength_multiplier() -> float:
	if not resource_manager or not suppression_system:
		return 1.0
	
	var morale = resource_manager.get_resource("morale")
	var suppression = suppression_system.suppression_level
	
	var multiplier = STRENGTH_CONFIG.base_multiplier
	
	# High morale boosts strength
	if morale > 50.0:
		var morale_bonus = (morale - 50.0) * STRENGTH_CONFIG.morale_bonus_multiplier
		multiplier += morale_bonus
	else:
		# Low morale reduces strength
		var morale_penalty = (50.0 - morale) * STRENGTH_CONFIG.morale_penalty_multiplier
		multiplier -= morale_penalty
	
	# Very high suppression can inspire desperate resistance
	if suppression > 70.0:
		var desperation_bonus = (suppression - 70.0) * STRENGTH_CONFIG.suppression_bonus
		multiplier += desperation_bonus
	
	# Critical morale collapse
	if morale < DESPAIR_THRESHOLD:
		multiplier *= 0.4  # Severe penalty for despair
	
	return max(0.2, multiplier)  # Minimum 0.2x multiplier

func calculate_activity_level() -> String:
	if not resource_manager or not suppression_system:
		return "minimal"
	
	var morale = resource_manager.get_resource("morale")
	var suppression = suppression_system.suppression_level
	
	# Despair check - too much suppression with no morale
	if morale < DESPAIR_THRESHOLD and suppression > 90.0:
		return "minimal"  # People are too demoralized
	
	# High suppression drives activity
	if suppression >= INTENSE_THRESHOLD:
		# But only if morale is sufficient
		if morale >= LOW_MORALE_THRESHOLD:
			return "intense"
		else:
			return "moderate"  # Can't be intense without some morale
	elif suppression >= HIGH_THRESHOLD:
		if morale >= HIGH_MORALE_THRESHOLD:
			return "high"
		else:
			return "moderate"
	elif suppression >= MODERATE_THRESHOLD:
		if morale >= LOW_MORALE_THRESHOLD:
			return "moderate"
		else:
			return "low"
	elif suppression >= LOW_THRESHOLD:
		return "low"
	else:
		return "minimal"

func get_scaling_factors() -> Dictionary:
	return {
		"recruitment_rate": calculate_recruitment_rate(),
		"strength_multiplier": calculate_strength_multiplier(),
		"activity_level": calculate_activity_level(),
		"morale": resource_manager.get_resource("morale") if resource_manager else 50.0,
		"suppression": suppression_system.suppression_level if suppression_system else 0.0
	}

func apply_scaling_to_movement(movement: Dictionary):
	var factors = get_scaling_factors()
	
	# Apply recruitment rate to member growth
	var base_growth = movement.get("members", 0) * 0.05  # 5% base growth
	var scaled_growth = base_growth * factors.recruitment_rate
	movement.members = movement.get("members", 0) + int(scaled_growth)
	
	# Apply strength multiplier
	var base_strength = movement.get("strength", 0)
	# This doesn't modify the base, but returns effective strength
	movement["effective_strength"] = base_strength * factors.strength_multiplier
	
	# Activity level affects available actions
	movement["current_activity_level"] = factors.activity_level

func calculate_suppression_spike_response() -> float:
	if not suppression_system:
		return 0.0
	
	var suppression = suppression_system.suppression_level
	
	# Suppression spikes cause resistance surges
	# Returns a multiplier for short-term recruitment
	if suppression > 85.0:
		return (suppression - 85.0) * 0.1  # Up to 1.5x boost at 100 suppression
	
	return 0.0

func calculate_morale_crisis_impact() -> float:
	if not resource_manager:
		return 1.0
	
	var morale = resource_manager.get_resource("morale")
	
	# Morale crises reduce resistance effectiveness
	if morale < LOW_MORALE_THRESHOLD:
		var crisis_severity = (LOW_MORALE_THRESHOLD - morale) / LOW_MORALE_THRESHOLD
		return 1.0 - (crisis_severity * 0.6)  # Up to 60% reduction
	
	return 1.0

func get_resistance_trends() -> Dictionary:
	var factors = get_scaling_factors()
	
	var recruitment_trend = "stable"
	if factors.recruitment_rate > 1.3:
		recruitment_trend = "surging"
	elif factors.recruitment_rate > 1.1:
		recruitment_trend = "growing"
	elif factors.recruitment_rate < 0.7:
		recruitment_trend = "declining"
	elif factors.recruitment_rate < 0.9:
		recruitment_trend = "weakening"
	
	var strength_trend = "stable"
	if factors.strength_multiplier > 1.2:
		strength_trend = "strengthening"
	elif factors.strength_multiplier > 1.0:
		strength_trend = "improving"
	elif factors.strength_multiplier < 0.7:
		strength_trend = "collapsing"
	elif factors.strength_multiplier < 0.9:
		strength_trend = "weakening"
	
	return {
		"recruitment_trend": recruitment_trend,
		"strength_trend": strength_trend,
		"predicted_growth": factors.recruitment_rate > 1.0,
		"activity_trend": factors.activity_level
	}

func is_at_tipping_point() -> bool:
	if not resource_manager or not suppression_system:
		return false
	
	var morale = resource_manager.get_resource("morale")
	var suppression = suppression_system.suppression_level
	
	# Tipping point: high suppression + moderate morale = mass resistance
	if suppression >= 75.0 and morale >= 40.0 and morale <= 70.0:
		return true
	
	return false

func is_in_optimal_window() -> bool:
	if not resource_manager or not suppression_system:
		return false
	
	var morale = resource_manager.get_resource("morale")
	var suppression = suppression_system.suppression_level
	
	# Optimal window: enough suppression to motivate, enough morale to act
	if suppression >= 50.0 and suppression <= 75.0:
		if morale >= 50.0 and morale <= 80.0:
			return true
	
	return false

func process_turn():
	var new_level = calculate_activity_level()
	if new_level != current_activity_level:
		var old_level = current_activity_level
		current_activity_level = new_level
		activity_level_changed.emit(old_level, new_level)
		print("Resistance activity level changed: %s → %s" % [old_level, new_level])
	
	# Check for tipping point
	if is_at_tipping_point():
		tipping_point_reached.emit()
		print("Resistance tipping point reached!")
	
	# Check for resistance surge
	var surge_response = calculate_suppression_spike_response()
	if surge_response > 0.5:
		resistance_surge_detected.emit()
		print("Resistance surge detected! Response: %.2f" % surge_response)

func get_scaling_summary() -> Dictionary:
	var factors = get_scaling_factors()
	var trends = get_resistance_trends()
	
	var description = _generate_description(factors, trends)
	
	return {
		"recruitment_rate": factors.recruitment_rate,
		"strength_multiplier": factors.strength_multiplier,
		"activity_level": factors.activity_level,
		"recruitment_trend": trends.recruitment_trend,
		"strength_trend": trends.strength_trend,
		"at_tipping_point": is_at_tipping_point(),
		"in_optimal_window": is_in_optimal_window(),
		"description": description
	}

func _generate_description(factors: Dictionary, trends: Dictionary) -> String:
	var desc = "Resistance Activity: %s\n" % factors.activity_level.capitalize()
	desc += "Recruitment: %s (%.1fx)\n" % [trends.recruitment_trend, factors.recruitment_rate]
	desc += "Strength: %s (%.1fx)\n" % [trends.strength_trend, factors.strength_multiplier]
	
	if is_at_tipping_point():
		desc += "\n⚠ TIPPING POINT: Mass resistance likely"
	elif is_in_optimal_window():
		desc += "\n✓ Optimal conditions for resistance"
	
	return desc

func get_save_data() -> Dictionary:
	return {
		"current_activity_level": current_activity_level
	}

func load_save_data(data: Dictionary):
	if data.has("current_activity_level"):
		current_activity_level = data.current_activity_level
