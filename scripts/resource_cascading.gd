extends Node

signal cascade_applied(cascade_data: Dictionary)
signal critical_resource_detected(resource_type: String, value: float)

var resource_manager: Node = null

# Cascade thresholds for different resource levels
const THRESHOLDS = {
	"critical": 0.1,    # 0-10%
	"low": 0.3,         # 10-30%
	"medium": 0.6,      # 30-60%
	"high": 0.8,        # 60-80%
	"abundant": 1.0     # 80-100%
}

# Cascade multipliers based on resource levels
const CASCADE_MULTIPLIERS = {
	"critical": -3.0,   # Severe negative impact
	"low": -1.5,        # Moderate negative impact
	"medium": 0.0,      # Neutral
	"high": 1.0,        # Positive impact
	"abundant": 2.0     # Strong positive impact
}

# Food → Morale cascade configuration
const FOOD_TO_MORALE = {
	"base_effect": 0.5,      # Base points per turn
	"multiplier_scale": 1.5  # How strongly food level affects morale
}

# Morale → Education cascade configuration
const MORALE_TO_EDUCATION = {
	"base_effect": 0.3,
	"multiplier_scale": 1.2
}

# Education → Resistance cascade configuration
const EDUCATION_TO_RESISTANCE = {
	"base_effect": 0.4,
	"multiplier_scale": 1.0
}

# Education → Cultural Output multiplier
const EDUCATION_TO_CULTURE = {
	"min_multiplier": 0.5,
	"max_multiplier": 2.0
}

func _ready():
	print("Resource Cascading System initialized")

func apply_cascading_effects():
	if not resource_manager:
		push_error("Resource manager not set for cascading system")
		return
	
	var cascade_data = {}
	
	# Apply food → morale cascade
	var food_effect = calculate_food_to_morale_cascade()
	resource_manager.add_resource("morale", food_effect)
	cascade_data["food_to_morale"] = food_effect
	
	# Apply morale → education cascade
	var morale_effect = calculate_morale_to_education_cascade()
	resource_manager.add_resource("education", morale_effect)
	cascade_data["morale_to_education"] = morale_effect
	
	# Apply education → resistance cascade
	var education_effect = calculate_education_to_resistance_cascade()
	resource_manager.add_resource("resistance", education_effect)
	cascade_data["education_to_resistance"] = education_effect
	
	# Check for critical resources
	check_critical_resources()
	
	# Emit signal with cascade data
	cascade_applied.emit(cascade_data)
	
	print("Cascading effects applied: ", cascade_data)

func calculate_food_to_morale_cascade() -> float:
	var food = resource_manager.get_resource("food")
	var food_percentage = resource_manager.get_resource_percentage("food")
	var multiplier = get_cascade_multiplier("food", food)
	
	var effect = FOOD_TO_MORALE.base_effect * multiplier * FOOD_TO_MORALE.multiplier_scale
	
	# Extra penalty for critical food levels
	if food_percentage < THRESHOLDS.critical:
		effect -= 2.0  # Catastrophic morale loss
	
	return effect

func calculate_morale_to_education_cascade() -> float:
	var morale = resource_manager.get_resource("morale")
	var morale_percentage = resource_manager.get_resource_percentage("morale")
	var multiplier = get_cascade_multiplier("morale", morale)
	
	var effect = MORALE_TO_EDUCATION.base_effect * multiplier * MORALE_TO_EDUCATION.multiplier_scale
	
	# Extra penalty for critically low morale
	if morale_percentage < THRESHOLDS.critical:
		effect -= 1.0
	
	return effect

func calculate_education_to_resistance_cascade() -> float:
	var education = resource_manager.get_resource("education")
	var education_percentage = resource_manager.get_resource_percentage("education")
	var multiplier = get_cascade_multiplier("education", education)
	
	var effect = EDUCATION_TO_RESISTANCE.base_effect * multiplier * EDUCATION_TO_RESISTANCE.multiplier_scale
	
	# Bonus for high education
	if education_percentage > THRESHOLDS.high:
		effect += 0.5
	
	return effect

func get_cascade_multiplier(resource_type: String, value: float = -1.0) -> float:
	var resource_value = value
	if value < 0:
		resource_value = resource_manager.get_resource(resource_type)
	
	var percentage = 0.0
	if resource_manager:
		var limits = resource_manager.resource_limits[resource_type]
		var range_size = limits.max - limits.min
		if range_size > 0:
			percentage = (resource_value - limits.min) / range_size
	
	# Determine threshold level and return corresponding multiplier
	if percentage < THRESHOLDS.critical:
		return CASCADE_MULTIPLIERS.critical
	elif percentage < THRESHOLDS.low:
		return CASCADE_MULTIPLIERS.low
	elif percentage < THRESHOLDS.medium:
		return CASCADE_MULTIPLIERS.medium
	elif percentage < THRESHOLDS.high:
		return CASCADE_MULTIPLIERS.high
	else:
		return CASCADE_MULTIPLIERS.abundant

func get_cascade_thresholds() -> Dictionary:
	return THRESHOLDS.duplicate()

func get_cultural_output_multiplier() -> float:
	if not resource_manager:
		return 1.0
	
	var education_percentage = resource_manager.get_resource_percentage("education")
	
	# Linear interpolation between min and max multipliers
	var multiplier_range = EDUCATION_TO_CULTURE.max_multiplier - EDUCATION_TO_CULTURE.min_multiplier
	var multiplier = EDUCATION_TO_CULTURE.min_multiplier + (education_percentage * multiplier_range)
	
	return multiplier

func check_critical_resources():
	if not resource_manager:
		return
	
	for resource_type in resource_manager.resources.keys():
		var percentage = resource_manager.get_resource_percentage(resource_type)
		if percentage < THRESHOLDS.critical:
			var value = resource_manager.get_resource(resource_type)
			critical_resource_detected.emit(resource_type, value)
			print("WARNING: Critical resource level - %s: %.2f" % [resource_type, value])

func get_cascade_summary() -> Dictionary:
	if not resource_manager:
		return {}
	
	var summary = {}
	
	# Food cascade status
	var food_mult = get_cascade_multiplier("food")
	summary["food_impact"] = get_impact_description(food_mult)
	
	# Morale cascade status
	var morale_mult = get_cascade_multiplier("morale")
	summary["morale_impact"] = get_impact_description(morale_mult)
	
	# Education cascade status
	var education_mult = get_cascade_multiplier("education")
	summary["education_impact"] = get_impact_description(education_mult)
	
	# Overall health
	summary["overall_health"] = calculate_overall_health()
	
	return summary

func get_impact_description(multiplier: float) -> String:
	if multiplier <= CASCADE_MULTIPLIERS.critical:
		return "Critical"
	elif multiplier <= CASCADE_MULTIPLIERS.low:
		return "Poor"
	elif multiplier <= CASCADE_MULTIPLIERS.medium:
		return "Neutral"
	elif multiplier <= CASCADE_MULTIPLIERS.high:
		return "Good"
	else:
		return "Excellent"

func calculate_overall_health() -> float:
	if not resource_manager:
		return 0.0
	
	var food_health = resource_manager.get_resource_percentage("food")
	var morale_health = resource_manager.get_resource_percentage("morale")
	var education_health = resource_manager.get_resource_percentage("education")
	
	# Weighted average (food is most critical)
	var overall = (food_health * 0.4) + (morale_health * 0.3) + (education_health * 0.3)
	
	return overall
