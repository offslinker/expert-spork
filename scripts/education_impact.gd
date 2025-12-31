extends Node

signal education_tier_changed(old_tier: String, new_tier: String)
signal cultural_action_unlocked(action: String)
signal resistance_strategy_unlocked(strategy: String)

var resource_manager
var culture_system
var development_system

# Education tier thresholds
const ADVANCED_THRESHOLD = 75.0
const MODERATE_THRESHOLD = 50.0
const BASIC_THRESHOLD = 25.0

# Multiplier configurations
const CULTURAL_OUTPUT_CONFIG = {
	"base_multiplier": 1.0,
	"high_education_bonus": 0.8,  # +80% at 100 education
	"low_education_penalty": 0.6   # -60% at 0 education
}

const RESISTANCE_CAPABILITY_CONFIG = {
	"base_multiplier": 1.0,
	"high_education_bonus": 0.6,  # +60% at 100 education
	"low_education_penalty": 0.5   # -50% at 0 education
}

# Track current tier
var current_tier: String = "basic"

func _ready():
	print("Education Impact System initialized")

func calculate_cultural_output_multiplier() -> float:
	if not resource_manager:
		return 1.0
	
	var education = resource_manager.get_resource("education")
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Calculate multiplier based on education level
	# 0% education = 0.4x, 50% = 1.0x, 100% = 1.8x
	var multiplier = CULTURAL_OUTPUT_CONFIG.base_multiplier
	
	if education_pct > 0.5:
		# Above average - bonus
		var bonus = (education_pct - 0.5) * 2.0 * CULTURAL_OUTPUT_CONFIG.high_education_bonus
		multiplier += bonus
	else:
		# Below average - penalty
		var penalty = (0.5 - education_pct) * 2.0 * CULTURAL_OUTPUT_CONFIG.low_education_penalty
		multiplier -= penalty
	
	return max(0.2, multiplier)  # Minimum 0.2x multiplier

func calculate_resistance_capability_multiplier() -> float:
	if not resource_manager:
		return 1.0
	
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Calculate multiplier for resistance capability
	# 0% education = 0.5x, 50% = 1.0x, 100% = 1.6x
	var multiplier = RESISTANCE_CAPABILITY_CONFIG.base_multiplier
	
	if education_pct > 0.5:
		var bonus = (education_pct - 0.5) * 2.0 * RESISTANCE_CAPABILITY_CONFIG.high_education_bonus
		multiplier += bonus
	else:
		var penalty = (0.5 - education_pct) * 2.0 * RESISTANCE_CAPABILITY_CONFIG.low_education_penalty
		multiplier -= penalty
	
	return max(0.3, multiplier)  # Minimum 0.3x multiplier

func get_education_tier() -> String:
	if not resource_manager:
		return "basic"
	
	var education = resource_manager.get_resource("education")
	
	if education >= ADVANCED_THRESHOLD:
		return "advanced"
	elif education >= MODERATE_THRESHOLD:
		return "moderate"
	elif education >= BASIC_THRESHOLD:
		return "basic"
	else:
		return "minimal"

func apply_cultural_output_bonus(base_output: float) -> float:
	var multiplier = calculate_cultural_output_multiplier()
	return base_output * multiplier

func apply_resistance_capability_bonus(base_capability: float) -> float:
	var multiplier = calculate_resistance_capability_multiplier()
	return base_capability * multiplier

func get_unlocked_cultural_actions() -> Dictionary:
	var tier = get_education_tier()
	var unlocked = {}
	
	# Basic tier (25+)
	unlocked["oral_storytelling"] = {
		"description": "Share stories to preserve culture",
		"min_education": 25
	}
	unlocked["traditional_songs"] = {
		"description": "Teach traditional songs",
		"min_education": 25
	}
	
	# Moderate tier (50+)
	if tier in ["moderate", "advanced"]:
		unlocked["written_literature"] = {
			"description": "Create written works",
			"min_education": 50
		}
		unlocked["cultural_schools"] = {
			"description": "Establish cultural schools",
			"min_education": 50
		}
		unlocked["historical_documentation"] = {
			"description": "Document history systematically",
			"min_education": 50
		}
	
	# Advanced tier (75+)
	if tier == "advanced":
		unlocked["advanced_literature"] = {
			"description": "Produce sophisticated literature",
			"min_education": 75
		}
		unlocked["university"] = {
			"description": "Establish higher education",
			"min_education": 75
		}
		unlocked["scholarly_research"] = {
			"description": "Conduct cultural research",
			"min_education": 75
		}
	
	return unlocked

func get_unlocked_resistance_strategies() -> Dictionary:
	var tier = get_education_tier()
	var unlocked = {}
	
	# Basic tier
	unlocked["passive_resistance"] = {
		"description": "Non-cooperation strategies",
		"min_education": 25
	}
	
	# Moderate tier
	if tier in ["moderate", "advanced"]:
		unlocked["organized_networks"] = {
			"description": "Create resistance networks",
			"min_education": 50
		}
		unlocked["propaganda_creation"] = {
			"description": "Create counter-propaganda",
			"min_education": 50
		}
		unlocked["strategic_planning"] = {
			"description": "Plan coordinated actions",
			"min_education": 50
		}
	
	# Advanced tier
	if tier == "advanced":
		unlocked["psychological_warfare"] = {
			"description": "Advanced psychological tactics",
			"min_education": 75
		}
		unlocked["intelligence_networks"] = {
			"description": "Gather and analyze intelligence",
			"min_education": 75
		}
		unlocked["diplomatic_advocacy"] = {
			"description": "Sophisticated diplomatic campaigns",
			"min_education": 75
		}
	
	return unlocked

func get_great_people_emergence_bonus() -> float:
	if not resource_manager:
		return 0.0
	
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# High education increases chance of great people emerging
	# 0% = 0, 50% = 0.05, 100% = 0.15
	return education_pct * 0.15

func get_cultural_preservation_bonus() -> float:
	if not resource_manager:
		return 1.0
	
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Education helps preserve culture
	# 0% = 0.5x, 50% = 1.0x, 100% = 1.5x
	return 0.5 + (education_pct * 1.0)

func calculate_literacy_rate() -> float:
	if not resource_manager:
		return 0.0
	
	var education = resource_manager.get_resource("education")
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Literacy correlates with education but isn't 1:1
	# Uses a curve: 0% edu = 10% literacy, 50% = 60%, 100% = 95%
	return 10.0 + (education_pct * 85.0)

func calculate_knowledge_preservation() -> float:
	if not resource_manager:
		return 50.0
	
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Knowledge preservation score
	# Factor in cultural synergy
	var base_preservation = education_pct * 100.0
	var synergy = calculate_culture_synergy()
	
	return min(100.0, base_preservation + synergy)

func calculate_culture_synergy() -> float:
	if not culture_system:
		return 0.0
	
	var synergy = 0.0
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Check for cultural traits that synergize with education
	var traits = culture_system.get_acquired_traits()
	for trait_id in traits:
		if trait_id in ["oral_storytelling", "artisan_tradition", "ancestral_wisdom"]:
			synergy += 5.0 * education_pct
	
	return synergy

func get_identity_strength_bonus() -> float:
	if not resource_manager:
		return 0.0
	
	var education_pct = resource_manager.get_resource_percentage("education")
	
	# Education strengthens cultural identity through knowledge
	# 0% = 0, 50% = 5, 100% = 12
	return education_pct * 12.0

func process_turn():
	# Check for tier changes
	var new_tier = get_education_tier()
	if new_tier != current_tier:
		var old_tier = current_tier
		current_tier = new_tier
		education_tier_changed.emit(old_tier, new_tier)
		print("Education tier changed: %s → %s" % [old_tier, new_tier])
		
		# Check for newly unlocked actions
		_check_newly_unlocked()

func _check_newly_unlocked():
	# This would check what was just unlocked and emit signals
	# For now, just log
	var actions = get_unlocked_cultural_actions()
	var strategies = get_unlocked_resistance_strategies()
	
	print("Unlocked %d cultural actions and %d resistance strategies" % [
		actions.size(),
		strategies.size()
	])

func get_impact_summary() -> Dictionary:
	return {
		"education_tier": get_education_tier(),
		"literacy_rate": calculate_literacy_rate(),
		"cultural_output_multiplier": calculate_cultural_output_multiplier(),
		"resistance_capability_multiplier": calculate_resistance_capability_multiplier(),
		"great_people_emergence_bonus": get_great_people_emergence_bonus(),
		"cultural_preservation_bonus": get_cultural_preservation_bonus(),
		"knowledge_preservation": calculate_knowledge_preservation(),
		"identity_strength_bonus": get_identity_strength_bonus(),
		"unlocked_actions_count": get_unlocked_cultural_actions().size(),
		"unlocked_strategies_count": get_unlocked_resistance_strategies().size()
	}

func get_effects_description() -> String:
	var summary = get_impact_summary()
	var tier = summary.education_tier
	
	var desc = "Education Level: %s\n" % tier.capitalize()
	desc += "Literacy Rate: %.0f%%\n" % summary.literacy_rate
	desc += "Cultural Output: %.0f%% of base\n" % (summary.cultural_output_multiplier * 100.0)
	desc += "Resistance Capability: %.0f%% of base\n" % (summary.resistance_capability_multiplier * 100.0)
	desc += "Cultural Preservation: %.0f%%\n" % summary.knowledge_preservation
	
	return desc

func get_save_data() -> Dictionary:
	return {
		"current_tier": current_tier
	}

func load_save_data(data: Dictionary):
	if data.has("current_tier"):
		current_tier = data.current_tier
