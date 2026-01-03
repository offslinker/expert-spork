extends Node

# Victory Condition System
# Defines and evaluates different victory conditions:
# - Dignified Survival: Maintaining culture through oppression
# - Cultural Rebirth: Thriving cultural renaissance post-liberation
# - Global Recognition: Achieving international respect and independence

signal victory_achieved(victory_type, score)
signal defeat_triggered(reason)
signal milestone_reached(milestone)

# Victory type definitions
const VICTORY_TYPES = {
	"dignified_survival": {
		"name": "Dignified Survival",
		"description": "Your people and culture survived the colonial period with dignity intact",
		"requirements": {
			"cultural_preservation": 60,
			"population_survival": 65,
			"spiritual_practices_maintained": 2,
			"language_preservation": 50,
			"territorial_integrity": 40
		},
		"score_weight": 1.0,
		"flavor_text": "Against all odds, your culture persevered. Though scarred, your people maintained their identity and dignity through the darkest times."
	},
	"cultural_rebirth": {
		"name": "Cultural Rebirth",
		"description": "Your culture not only survived but flourished into a renaissance",
		"requirements": {
			"cultural_preservation": 80,
			"education_level": 75,
			"cultural_institutions": 3,
			"artistic_works": 5,
			"spiritual_practices_maintained": 3
		},
		"score_weight": 1.5,
		"flavor_text": "From the ashes of oppression rose a golden age. Your culture bloomed more vibrantly than ever, inspiring future generations."
	},
	"global_recognition": {
		"name": "Global Recognition",
		"description": "Your people achieved independence and international respect",
		"requirements": {
			"international_support": 75,
			"diplomatic_missions": 5,
			"global_awareness": 70,
			"independence_recognized": true
		},
		"score_weight": 1.3,
		"flavor_text": "The world now knows your story. Through diplomacy and perseverance, you earned a place among sovereign nations."
	},
	"diplomatic_autonomy": {
		"name": "Diplomatic Autonomy",
		"description": "Your people achieved sovereignty through international legitimacy and diplomatic excellence",
		"requirements": {
			"international_legitimacy": 70,
			"sovereignty_level": 60,
			"international_support": 75,
			"global_awareness": 65,
			"diplomatic_missions": 5,
			"recognition_count": 3
		},
		"score_weight": 1.4,
		"flavor_text": "Through skillful diplomacy and building international legitimacy, your nation achieved true autonomy and respect on the world stage."
	},
	"complete_liberation": {
		"name": "Complete Liberation",
		"description": "Full independence with cultural integrity and international standing",
		"requirements": {
			"cultural_preservation": 85,
			"independence_recognized": true,
			"international_support": 80,
			"education_level": 80,
			"population_morale": 85
		},
		"score_weight": 2.0,
		"flavor_text": "Total victory. Your people are free, your culture thrives, and the world respects your sovereignty. The ultimate achievement."
	}
}

# Defeat conditions
const DEFEAT_CONDITIONS = {
	"cultural_extinction": {
		"name": "Cultural Extinction",
		"check_func": "check_cultural_extinction",
		"description": "Your culture was completely eradicated"
	},
	"population_collapse": {
		"name": "Population Collapse",
		"check_func": "check_population_collapse",
		"description": "Your population was reduced below sustainable levels"
	},
	"total_assimilation": {
		"name": "Total Assimilation",
		"check_func": "check_total_assimilation",
		"description": "Your people were completely absorbed into the colonial culture"
	},
	"morale_collapse": {
		"name": "Complete Morale Collapse",
		"check_func": "check_morale_collapse",
		"description": "Your people lost all hope and the will to continue"
	},
	"resource_depletion": {
		"name": "Critical Resource Depletion",
		"check_func": "check_resource_depletion",
		"description": "Your society collapsed from lack of basic necessities"
	},
	"territorial_loss": {
		"name": "Complete Territorial Loss",
		"check_func": "check_territorial_loss",
		"description": "All territories were lost to colonial forces"
	}
}

# Scoring categories
const SCORE_CATEGORIES = {
	"cultural_preservation": {"weight": 18, "max": 100},
	"population_survival": {"weight": 13, "max": 100},
	"territorial_integrity": {"weight": 13, "max": 100},
	"international_legitimacy": {"weight": 14, "max": 100},
	"education_level": {"weight": 13, "max": 100},
	"international_support": {"weight": 13, "max": 100},
	"independence_status": {"weight": 10, "max": 100},
	"resistance_effectiveness": {"weight": 6, "max": 100}
}

var achieved_victories = []
var victory_score = 0
var game_ended = false

func _ready():
	pass

# Get all victory type definitions
func get_victory_types() -> Dictionary:
	return VICTORY_TYPES

# Check if a specific victory condition is met
func check_victory_condition(game_state: Dictionary, victory_type: String) -> bool:
	if not VICTORY_TYPES.has(victory_type):
		return false
	
	var victory = VICTORY_TYPES[victory_type]
	var requirements = victory.requirements
	
	for req_key in requirements.keys():
		var required_value = requirements[req_key]
		var current_value = game_state.get(req_key, 0)
		
		# Handle boolean requirements
		if typeof(required_value) == TYPE_BOOL:
			# Convert current_value to bool for comparison
			var current_bool = bool(current_value) if typeof(current_value) != TYPE_BOOL else current_value
			if current_bool != required_value:
				return false
		# Handle numeric requirements
		else:
			if current_value < required_value:
				return false
	
	return true

# Get all achieved victory conditions
func get_achieved_victories(game_state: Dictionary) -> Array:
	var victories = []
	
	for victory_type in VICTORY_TYPES.keys():
		if check_victory_condition(game_state, victory_type):
			var victory_data = VICTORY_TYPES[victory_type].duplicate()
			victory_data["type"] = victory_type
			victory_data["score_bonus"] = int(300 * victory_data.score_weight)
			victories.append(victory_data)
	
	return victories

# Calculate overall victory score
func calculate_victory_score(game_state: Dictionary) -> Dictionary:
	var total_score = 0
	var category_scores = {}
	var achievements = []
	
	# Calculate base scores from categories
	for category in SCORE_CATEGORIES.keys():
		var category_data = SCORE_CATEGORIES[category]
		var weight = category_data.weight
		var max_value = category_data.max
		var current_value = game_state.get(category, 0)
		
		# Normalize to 0-100 if needed
		var normalized_value = current_value
		if current_value > max_value:
			normalized_value = 100
		
		var category_score = int((normalized_value / 100.0) * weight * 10)
		category_scores[category] = category_score
		total_score += category_score
	
	# Add bonuses for achieved victories
	var victory_bonuses = 0
	for victory_type in VICTORY_TYPES.keys():
		if check_victory_condition(game_state, victory_type):
			var victory = VICTORY_TYPES[victory_type]
			var bonus = int(300 * victory.score_weight)
			victory_bonuses += bonus
			achievements.append({
				"name": victory.name,
				"bonus": bonus
			})
	
	total_score += victory_bonuses
	
	# Apply penalties
	var penalties = _calculate_penalties(game_state)
	total_score = max(0, total_score - penalties.total)
	
	return {
		"total_score": total_score,
		"category_scores": category_scores,
		"victory_bonuses": victory_bonuses,
		"penalties": penalties,
		"achievements": achievements,
		"rank": _get_rank(total_score)
	}

# Check if any defeat condition is met
func check_defeat_condition(game_state: Dictionary) -> bool:
	for defeat_type in DEFEAT_CONDITIONS.keys():
		var defeat = DEFEAT_CONDITIONS[defeat_type]
		var check_method = defeat.check_func
		
		if has_method(check_method):
			if call(check_method, game_state):
				defeat_triggered.emit(defeat.description)
				return true
	
	return false

# Get reason for defeat
func get_defeat_reason(game_state: Dictionary) -> String:
	for defeat_type in DEFEAT_CONDITIONS.keys():
		var defeat = DEFEAT_CONDITIONS[defeat_type]
		var check_method = defeat.check_func
		
		if has_method(check_method):
			if call(check_method, game_state):
				return defeat.description
	
	return ""

# Evaluate final game outcome
func evaluate_game_outcome(game_state: Dictionary) -> Dictionary:
	# Check for defeat first
	if check_defeat_condition(game_state):
		var reason = get_defeat_reason(game_state)
		emit_signal("defeat_triggered", reason)
		return {
			"outcome": "defeat",
			"reason": reason,
			"score": calculate_victory_score(game_state)
		}
	
	# Calculate victories and score
	var victories = get_achieved_victories(game_state)
	var score = calculate_victory_score(game_state)
	
	# Determine primary victory type (highest weight achieved)
	var primary_victory = null
	var highest_weight = 0
	
	for victory in victories:
		if victory.score_weight > highest_weight:
			highest_weight = victory.score_weight
			primary_victory = victory
	
	if primary_victory:
		emit_signal("victory_achieved", primary_victory.type, score.total_score)
		return {
			"outcome": "victory",
			"primary_victory": primary_victory,
			"victories": victories,
			"score": score
		}
	else:
		# Survived but no clear victory
		return {
			"outcome": "survived",
			"message": "Your people survived, but at great cost",
			"victories": victories,
			"score": score
		}

# Defeat condition checks
func check_cultural_extinction(game_state: Dictionary) -> bool:
	var cultural_preservation = game_state.get("cultural_preservation", 0)
	var language_speakers = game_state.get("language_speakers", 100)
	var spiritual_practices = game_state.get("spiritual_practices_maintained", 0)
	
	return (cultural_preservation < 10 and 
			language_speakers < 15 and 
			spiritual_practices == 0)

func check_population_collapse(game_state: Dictionary) -> bool:
	var population_survival = game_state.get("population_survival", 100)
	return population_survival < 20

func check_total_assimilation(game_state: Dictionary) -> bool:
	var current_stage = game_state.get("current_stage", 0)
	if (current_stage < 1):
		return false
	var cultural_preservation = game_state.get("cultural_preservation", 0)
	var language_preservation = game_state.get("language_preservation", 0)
	var identity_strength = game_state.get("identity_strength", 1.0)  # 0.0-1.0 scale
	
	return (cultural_preservation < 0.05 and 
			language_preservation < 0.05 and 
			identity_strength < 0.1)  # Less than 10% identity remaining

func check_morale_collapse(game_state: Dictionary) -> bool:
	var current_stage = game_state.get("current_stage", 0)
	if (current_stage < 1):
		return false
	var morale = game_state.get("morale", 100)
	return morale < 5

func check_resource_depletion(game_state: Dictionary) -> bool:
	var food = game_state.get("food", 100)
	var morale = game_state.get("morale", 100)
	var education_level = game_state.get("education_level", 100)
	
	# Defeat if multiple critical resources are depleted
	var critical_count = 0
	if food < 10:
		critical_count += 1
	if morale < 10:
		critical_count += 1
	if education_level < 10:
		critical_count += 1
	
	return critical_count >= 2

func check_territorial_loss(game_state: Dictionary) -> bool:
	var territorial_integrity = game_state.get("territorial_integrity", 100)
	var current_stage = game_state.get("current_stage", 0)
	
	# Only applies in Liberation stage (stage 2)
	# Complete territorial loss means defeat
	return current_stage >= 2 and territorial_integrity < 10

# Private helper functions
func _calculate_penalties(game_state: Dictionary) -> Dictionary:
	var penalties = {
		"casualties": 0,
		"infrastructure": 0,
		"debt": 0,
		"total": 0
	}
	
	# Penalty for high casualties
	var casualties = game_state.get("casualties", 0)
	if casualties > 500:
		penalties.casualties = int((casualties - 500) / 10)
	
	# Penalty for infrastructure damage
	var infrastructure_damage = game_state.get("infrastructure_damage", 0)
	if infrastructure_damage > 50:
		penalties.infrastructure = int(infrastructure_damage - 50)
	
	# Penalty for foreign debt
	var debt_level = game_state.get("debt_level", 0)
	if debt_level > 60:
		penalties.debt = int((debt_level - 60) * 2)
	
	penalties.total = penalties.casualties + penalties.infrastructure + penalties.debt
	
	return penalties

func _get_rank(score: int) -> String:
	if score >= 900:
		return "Legendary"
	elif score >= 750:
		return "Triumphant"
	elif score >= 600:
		return "Heroic"
	elif score >= 450:
		return "Victory"
	elif score >= 300:
		return "Pyrrhic"
	else:
		return "Survival"
