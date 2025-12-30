extends Node

# Ending Variations System
# Generates unique narrative endings based on player choices and paths
# Tracks: armed vs cultural paths, foreign assistance levels, key decisions

signal ending_generated(ending_data)

# Path classifications
enum PathType {
	ARMED_RESISTANCE,
	CULTURAL_RENAISSANCE,
	HYBRID,
	DIPLOMATIC,
	SURVIVAL
}

enum AssistanceLevel {
	NONE,
	MINIMAL,
	MODERATE,
	HEAVY_DEPENDENT
}

# Ending variation templates
const ENDING_VARIATIONS = {
	"pure_armed_independent": {
		"title": "Liberation Through Fire",
		"conditions": {
			"path": PathType.ARMED_RESISTANCE,
			"assistance": AssistanceLevel.NONE,
			"military_victories": 3,
			"sovereignty_level": 70
		},
		"narrative": "Through blood and sacrifice, your people won their freedom with their own hands. No foreign power can claim ownership of your victory. The scars of war are many, but sovereignty is absolute.",
		"epilogue": "Generations later, songs tell of the uprising that shook empires. Your children's children know they owe their freedom to no one but their ancestors.",
		"long_term_consequences": {
			"sovereignty": 100,
			"war_trauma": 80,
			"international_respect": 90,
			"economic_recovery_time": 20
		}
	},
	"armed_with_assistance": {
		"title": "Liberation with Strings Attached",
		"conditions": {
			"path": PathType.ARMED_RESISTANCE,
			"assistance": AssistanceLevel.HEAVY_DEPENDENT,
			"foreign_debt": 60
		},
		"narrative": "Victory came, but at a price measured in sovereignty. Foreign advisors and military aid brought liberation, yet now they sit in government offices, their flags beside yours.",
		"epilogue": "Independence Day celebrations ring hollow when foreign dignitaries take the podium first. Freedom was won, but true autonomy remains a distant dream.",
		"long_term_consequences": {
			"sovereignty": 40,
			"foreign_influence": 80,
			"military_capability": 70,
			"economic_dependency": 75
		}
	},
	"cultural_renaissance_triumph": {
		"title": "Renaissance Without Bloodshed",
		"conditions": {
			"path": PathType.CULTURAL_RENAISSANCE,
			"cultural_output": 80,
			"international_legitimacy": 75,
			"casualties": 100  # max (few casualties)
		},
		"narrative": "Your poets shamed empires. Your artists captured the world's conscience. Through culture and moral authority, you achieved what armies could not - freedom with dignity intact.",
		"epilogue": "The world's universities study your renaissance. Your cultural exports inspire oppressed peoples everywhere. Liberation through beauty proved more powerful than conquest.",
		"long_term_consequences": {
			"sovereignty": 85,
			"cultural_prestige": 100,
			"soft_power": 95,
			"economic_prosperity": 70
		}
	},
	"cultural_suppressed": {
		"title": "The Long Silence",
		"conditions": {
			"path": PathType.CULTURAL_RENAISSANCE,
			"cultural_output": 40,
			"extermination_triggered": true
		},
		"narrative": "The flourishing drew too much attention. When your culture burned brightest, the colonial powers struck hardest. What remains exists only in whispers and hidden gatherings.",
		"epilogue": "Decades pass before the world learns what was lost. Your renaissance became a cautionary tale - the price of visibility under occupation.",
		"long_term_consequences": {
			"cultural_preservation": 30,
			"trauma_depth": 90,
			"historical_memory": 100,
			"international_guilt": 85
		}
	},
	"hybrid_pragmatic": {
		"title": "The Middle Path",
		"conditions": {
			"path": PathType.HYBRID,
			"cultural_output": 50,
			"military_victories": 1,
			"diplomatic_treaties": 2
		},
		"narrative": "Neither pure warrior nor pure artist, your people blended resistance with renaissance. Guerrilla actions bought time for cultural preservation. Diplomacy turned victories into lasting peace.",
		"epilogue": "History will debate which mattered more - the battles or the poems. Your people know the truth: both were necessary, neither sufficient alone.",
		"long_term_consequences": {
			"sovereignty": 70,
			"cultural_preservation": 75,
			"balanced_development": 85,
			"national_unity": 80
		}
	},
	"diplomatic_masterwork": {
		"title": "Victory Through Words",
		"conditions": {
			"path": PathType.DIPLOMATIC,
			"peace_treaties": 1,
			"international_legitimacy": 85,
			"recognition_count": 5
		},
		"narrative": "While others fought, your diplomats maneuvered. Every international forum became a battlefield where words were weapons. Colonial powers found their justifications eroded by moral clarity.",
		"epilogue": "The treaty signing ceremony made history. No shots fired, yet freedom won. Diplomacy proved that the pen can indeed surpass the sword.",
		"long_term_consequences": {
			"sovereignty": 90,
			"international_standing": 95,
			"diplomatic_expertise": 100,
			"military_readiness": 40
		}
	},
	"pyrrhic_victory": {
		"title": "Freedom's Heavy Price",
		"conditions": {
			"military_victories": 3,
			"casualties": 1000,
			"population_survival": 50,
			"infrastructure_damage": 80
		},
		"narrative": "The flag flies free, but over ruins. So many died for this moment that victory tastes of ashes. The colonial power withdrew, but your land bears scars that will outlive generations.",
		"epilogue": "Children play in bomb craters grown over with grass. Freedom was won, but the cost haunts every celebration. Was there another way? History cannot answer.",
		"long_term_consequences": {
			"sovereignty": 95,
			"population_trauma": 95,
			"reconstruction_decades": 4,
			"generational_grief": 90
		}
	},
	"dignified_survival": {
		"title": "The Unbroken Spirit",
		"conditions": {
			"path": PathType.SURVIVAL,
			"cultural_preservation": 60,
			"identity_strength": 70,
			"independence_recognized": false
		},
		"narrative": "No grand victory came. Colonial rule continues, yet something crucial endured. Your language lives in secret schools. Your traditions survive in hidden ceremonies. The spirit remains unbroken.",
		"epilogue": "Perhaps your children will see liberation. Perhaps their children. But they will know who they are, and from where they came. That knowledge, preserved through dark times, is its own form of victory.",
		"long_term_consequences": {
			"cultural_continuity": 85,
			"hope_for_future": 75,
			"resistance_potential": 80,
			"current_freedom": 20
		}
	},
	"hollow_independence": {
		"title": "Independence in Name Only",
		"conditions": {
			"independence_recognized": true,
			"foreign_influence": 85,
			"sovereignty_level": 30,
			"economic_dependency": 90
		},
		"narrative": "The colonial flag came down. Your flag went up. Yet foreign corporations own your resources. Foreign advisors control your government. Independence proved to be a change of masters, not freedom from them.",
		"epilogue": "Political independence without economic sovereignty creates a new form of colony. The chains are harder to see but no less binding. True liberation remains a goal, not an achievement.",
		"long_term_consequences": {
			"formal_sovereignty": 100,
			"actual_sovereignty": 25,
			"economic_exploitation": 85,
			"neocolonial_status": 90
		}
	},
	"cultural_extinction": {
		"title": "The Final Erasure",
		"conditions": {
			"cultural_preservation": 5,
			"language_speakers": 10,
			"identity_strength": 5
		},
		"narrative": "Within two generations, the language died. The old ways became museum exhibits. What was once a living culture became anthropology. Assimilation completed what conquest began.",
		"epilogue": "Grandchildren bear your people's faces but speak only the colonizer's tongue. They know they lost something but cannot name what. The erasure is nearly complete.",
		"long_term_consequences": {
			"cultural_death": 95,
			"assimilation_complete": 90,
			"historical_void": 85,
			"disconnected_descendants": 95
		}
	},
	"unexpected_renaissance": {
		"title": "Phoenix from Ashes",
		"conditions": {
			"cultural_preservation": 30,
			"education_level": 85,
			"post_liberation_cultural_output": 90
		},
		"narrative": "What seemed lost was merely dormant. Liberation sparked a cultural explosion. Youth rediscovered suppressed traditions, fused them with new forms. From near-extinction came vibrant rebirth.",
		"epilogue": "Elders weep at ceremonies they thought forgotten. The young create new traditions honoring old ways. Culture proves resilient beyond any projection. The phoenix soars.",
		"long_term_consequences": {
			"cultural_vitality": 95,
			"generational_healing": 80,
			"innovative_synthesis": 90,
			"global_cultural_influence": 75
		}
	},
	"fragmented_victory": {
		"title": "Unity Shattered",
		"conditions": {
			"independence_recognized": true,
			"internal_division": 80,
			"civil_conflict_risk": 70
		},
		"narrative": "The colonial power left, but unity left with them. Those who collaborated versus those who resisted. Those who compromised versus those who fought. Liberation revealed fractures occupation had hidden.",
		"epilogue": "Independence Day has competing celebrations in different regions. The common enemy gone, old grievances resurface. Freedom brought self-determination, but also the freedom to turn on each other.",
		"long_term_consequences": {
			"national_unity": 30,
			"regional_tensions": 85,
			"civil_instability": 75,
			"reconciliation_needed": 90
		}
	}
}

var game_state: Dictionary = {}

func _ready():
	pass

# Determine which ending variation to use based on game state
func determine_ending(state: Dictionary) -> Dictionary:
	game_state = state
	
	var best_match = null
	var highest_match_score = 0
	
	for ending_id in ENDING_VARIATIONS.keys():
		var ending = ENDING_VARIATIONS[ending_id]
		var match_score = _calculate_match_score(ending.conditions, state)
		
		if match_score > highest_match_score:
			highest_match_score = match_score
			best_match = {
				"id": ending_id,
				"title": ending.title,
				"narrative": ending.narrative,
				"epilogue": ending.epilogue,
				"consequences": ending.long_term_consequences,
				"match_score": match_score
			}
	
	if best_match:
		emit_signal("ending_generated", best_match)
		return best_match
	else:
		# Fallback generic ending
		return _generate_generic_ending(state)

# Calculate how well an ending matches current game state
func _calculate_match_score(conditions: Dictionary, state: Dictionary) -> float:
	var total_conditions = conditions.size()
	if total_conditions == 0:
		return 0.0
	
	var matched_conditions = 0.0
	
	for condition_key in conditions.keys():
		var required_value = conditions[condition_key]
		var actual_value = state.get(condition_key, null)
		
		if actual_value == null:
			continue
		
		# Handle different types of conditions
		if typeof(required_value) == TYPE_INT or typeof(required_value) == TYPE_FLOAT:
			# Numeric conditions - check if actual is within 20% of required
			var difference = abs(actual_value - required_value)
			var tolerance = required_value * 0.2
			if difference <= tolerance:
				matched_conditions += 1.0
			elif difference <= tolerance * 2:
				matched_conditions += 0.5
		elif typeof(required_value) == TYPE_BOOL:
			# Boolean conditions - exact match
			if actual_value == required_value:
				matched_conditions += 1.0
		else:
			# Enum or other type - exact match
			if actual_value == required_value:
				matched_conditions += 1.0
	
	return matched_conditions / total_conditions

# Generate a generic ending when no specific template matches well
func _generate_generic_ending(state: Dictionary) -> Dictionary:
	var independence = state.get("independence_recognized", false)
	var cultural_preservation = state.get("cultural_preservation", 50)
	var casualties = state.get("casualties", 0)
	
	var narrative = ""
	var epilogue = ""
	var title = ""
	
	if independence:
		if cultural_preservation > 70:
			title = "Liberation Achieved"
			narrative = "Against all odds, your people won both freedom and preserved their culture. The path was unique, shaped by countless choices that defied simple categorization."
			epilogue = "History books will struggle to classify your revolution. It was neither purely armed nor purely cultural, but something distinctly your own."
		else:
			title = "Freedom's Complex Legacy"
			narrative = "Independence came, but at significant cultural cost. The struggle for political freedom meant some traditions were sacrificed along the way."
			epilogue = "Your descendants live free, yet work to reconnect with roots partially severed by the liberation struggle itself."
	else:
		title = "The Ongoing Struggle"
		narrative = "Full liberation remains unfulfilled, yet your people persist. Every day of continued existence is an act of resistance, every preserved tradition a small victory."
		epilogue = "The story is not over. Future generations will carry this struggle forward, building on the foundation you laid."
	
	return {
		"id": "generic",
		"title": title,
		"narrative": narrative,
		"epilogue": epilogue,
		"consequences": _estimate_consequences(state),
		"match_score": 0.3
	}

# Estimate long-term consequences from game state
func _estimate_consequences(state: Dictionary) -> Dictionary:
	return {
		"sovereignty": state.get("sovereignty_level", 50),
		"cultural_preservation": state.get("cultural_preservation", 50),
		"population_wellbeing": state.get("population_morale", 50),
		"international_standing": state.get("international_legitimacy", 50)
	}

# Get all possible endings (for preview/encyclopedia)
func get_all_ending_variations() -> Dictionary:
	return ENDING_VARIATIONS

# Get ending based on specific path taken
func get_path_based_ending(path_type: int, state: Dictionary) -> Dictionary:
	var filtered_endings = {}
	
	for ending_id in ENDING_VARIATIONS.keys():
		var ending = ENDING_VARIATIONS[ending_id]
		if ending.conditions.has("path") and ending.conditions.path == path_type:
			filtered_endings[ending_id] = ending
	
	# From filtered set, find best match
	var temp_state = state.duplicate()
	temp_state["path"] = path_type
	
	return determine_ending(temp_state)

# Classify the path player took
func classify_player_path(state: Dictionary) -> int:
	var military_score = state.get("military_victories", 0) * 10
	military_score += state.get("guerrilla_operations", 0) * 5
	
	var cultural_score = state.get("cultural_output", 0)
	cultural_score += state.get("great_people_emerged", 0) * 10
	
	var diplomatic_score = state.get("diplomatic_missions", 0) * 15
	diplomatic_score += state.get("peace_treaties", 0) * 25
	
	var independence = state.get("independence_recognized", false)
	
	# Determine dominant path
	if diplomatic_score > military_score and diplomatic_score > cultural_score:
		return PathType.DIPLOMATIC
	elif military_score > cultural_score * 1.5:
		return PathType.ARMED_RESISTANCE
	elif cultural_score > military_score * 1.5:
		return PathType.CULTURAL_RENAISSANCE
	elif abs(military_score - cultural_score) < 20:
		return PathType.HYBRID
	else:
		return PathType.SURVIVAL

# Get assistance level classification
func classify_assistance_level(state: Dictionary) -> int:
	var foreign_assistance = state.get("foreign_assistance_received", 0)
	var foreign_debt = state.get("debt_level", 0)
	var foreign_influence = state.get("foreign_influence", 0)
	
	var dependency_score = (foreign_assistance + foreign_debt + foreign_influence) / 3.0
	
	if dependency_score >= 75:
		return AssistanceLevel.HEAVY_DEPENDENT
	elif dependency_score >= 50:
		return AssistanceLevel.MODERATE
	elif dependency_score >= 20:
		return AssistanceLevel.MINIMAL
	else:
		return AssistanceLevel.NONE

# Generate ending with contextual details
func generate_detailed_ending(state: Dictionary) -> Dictionary:
	var path = classify_player_path(state)
	var assistance = classify_assistance_level(state)
	
	# Add classifications to state for matching
	var enhanced_state = state.duplicate()
	enhanced_state["path"] = path
	enhanced_state["assistance"] = assistance
	
	var ending = determine_ending(enhanced_state)
	
	# Add contextual details
	ending["path_taken"] = _get_path_name(path)
	ending["assistance_level"] = _get_assistance_name(assistance)
	ending["key_moments"] = _extract_key_moments(state)
	ending["statistics"] = _compile_ending_statistics(state)
	
	return ending

# Helper: Get human-readable path name
func _get_path_name(path: int) -> String:
	match path:
		PathType.ARMED_RESISTANCE:
			return "Armed Resistance"
		PathType.CULTURAL_RENAISSANCE:
			return "Cultural Renaissance"
		PathType.HYBRID:
			return "Hybrid Approach"
		PathType.DIPLOMATIC:
			return "Diplomatic Excellence"
		PathType.SURVIVAL:
			return "Endurance & Survival"
		_:
			return "Unknown Path"

# Helper: Get human-readable assistance name
func _get_assistance_name(assistance: int) -> String:
	match assistance:
		AssistanceLevel.NONE:
			return "Self-Reliant"
		AssistanceLevel.MINIMAL:
			return "Limited Support"
		AssistanceLevel.MODERATE:
			return "Significant Assistance"
		AssistanceLevel.HEAVY_DEPENDENT:
			return "Heavy Dependency"
		_:
			return "Unknown"

# Extract key moments from game state
func _extract_key_moments(state: Dictionary) -> Array:
	var moments = []
	
	if state.get("first_great_person_emerged", false):
		moments.append("First Great Person emerged, inspiring the nation")
	
	if state.get("major_military_victory", false):
		moments.append("Decisive military victory shifted the balance of power")
	
	if state.get("cultural_suppression_event", false):
		moments.append("Cultural suppression sparked widespread resistance")
	
	if state.get("peace_treaty_signed", false):
		moments.append("Historic peace treaty secured autonomy")
	
	if state.get("extermination_risk_triggered", false):
		moments.append("Cultural flourishing drew dangerous attention")
	
	return moments

# Compile statistics for ending screen
func _compile_ending_statistics(state: Dictionary) -> Dictionary:
	return {
		"turns_played": state.get("turn_number", 0),
		"population_remaining": state.get("population_survival", 100),
		"cultural_preservation": state.get("cultural_preservation", 0),
		"territories_held": state.get("territories_held", 0),
		"great_people_emerged": state.get("great_people_emerged", 0),
		"military_victories": state.get("military_victories", 0),
		"diplomatic_agreements": state.get("peace_treaties", 0) + state.get("diplomatic_missions", 0),
		"casualties_suffered": state.get("casualties", 0)
	}
