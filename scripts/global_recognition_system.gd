extends Node

# Global Recognition Metrics and Milestone System
# Tracks soft power progression and international standing
# Provides detailed metrics for cultural renaissance victory path

signal milestone_achieved(milestone_id: String, milestone_data: Dictionary)
signal metric_updated(metric_name: String, new_value: float, old_value: float)
signal recognition_tier_reached(tier_name: String)
signal soft_power_threshold_crossed(threshold_name: String)

# Recognition tiers
enum RecognitionTier {
	UNKNOWN,           # 0-20: Not on international radar
	NOTICED,           # 21-40: Beginning to be noticed
	EMERGING,          # 41-60: Emerging presence
	ESTABLISHED,       # 61-75: Established player
	RESPECTED,         # 76-90: Respected nation
	INFLUENTIAL        # 91-100: Influential global actor
}

# Milestone definitions
const MILESTONES = {
	"first_cultural_export": {
		"id": "first_cultural_export",
		"name": "Cultural Awakening",
		"description": "First cultural achievement recognized internationally",
		"recognition_value": 5,
		"soft_power_bonus": 3,
		"category": "cultural"
	},
	"international_arts_recognition": {
		"id": "international_arts_recognition",
		"name": "Artistic Renaissance",
		"description": "Native arts gain international acclaim",
		"recognition_value": 10,
		"soft_power_bonus": 8,
		"category": "cultural",
		"prerequisites": ["first_cultural_export"]
	},
	"first_embassy": {
		"id": "first_embassy",
		"name": "Diplomatic Opening",
		"description": "First foreign nation opens informal relations",
		"recognition_value": 8,
		"soft_power_bonus": 5,
		"category": "diplomatic"
	},
	"regional_conference_invitation": {
		"id": "regional_conference_invitation",
		"name": "Regional Voice",
		"description": "Invited to participate in regional conference",
		"recognition_value": 12,
		"soft_power_bonus": 10,
		"category": "diplomatic",
		"prerequisites": ["first_embassy"]
	},
	"unesco_recognition": {
		"id": "unesco_recognition",
		"name": "UNESCO Heritage Recognition",
		"description": "Cultural site or practice recognized by UNESCO",
		"recognition_value": 15,
		"soft_power_bonus": 12,
		"category": "cultural",
		"prerequisites": ["international_arts_recognition"]
	},
	"first_olympic_participation": {
		"id": "first_olympic_participation",
		"name": "Olympic Debut",
		"description": "Athletes compete under own flag at international games",
		"recognition_value": 10,
		"soft_power_bonus": 8,
		"category": "cultural"
	},
	"ngo_headquarters_established": {
		"id": "ngo_headquarters_established",
		"name": "Civil Society Hub",
		"description": "International NGO establishes regional headquarters",
		"recognition_value": 8,
		"soft_power_bonus": 6,
		"category": "humanitarian"
	},
	"humanitarian_leadership": {
		"id": "humanitarian_leadership",
		"name": "Humanitarian Leadership",
		"description": "Leading voice in regional humanitarian initiatives",
		"recognition_value": 12,
		"soft_power_bonus": 10,
		"category": "humanitarian",
		"prerequisites": ["ngo_headquarters_established"]
	},
	"media_freedom_milestone": {
		"id": "media_freedom_milestone",
		"name": "Press Freedom Achievement",
		"description": "Recognized for press freedom and transparency",
		"recognition_value": 10,
		"soft_power_bonus": 8,
		"category": "governance"
	},
	"democracy_recognition": {
		"id": "democracy_recognition",
		"name": "Democratic Institutions",
		"description": "Democratic governance recognized internationally",
		"recognition_value": 15,
		"soft_power_bonus": 12,
		"category": "governance",
		"prerequisites": ["media_freedom_milestone"]
	},
	"education_excellence": {
		"id": "education_excellence",
		"name": "Educational Excellence",
		"description": "Education system achieves international recognition",
		"recognition_value": 12,
		"soft_power_bonus": 10,
		"category": "cultural"
	},
	"language_preservation_award": {
		"id": "language_preservation_award",
		"name": "Language Preservation Award",
		"description": "Efforts to preserve native language internationally recognized",
		"recognition_value": 10,
		"soft_power_bonus": 8,
		"category": "cultural"
	},
	"regional_trade_partnership": {
		"id": "regional_trade_partnership",
		"name": "Regional Trade Partner",
		"description": "Formal trade agreements with regional partners",
		"recognition_value": 10,
		"soft_power_bonus": 7,
		"category": "economic"
	},
	"economic_development_model": {
		"id": "economic_development_model",
		"name": "Development Model",
		"description": "Economic development praised as model for others",
		"recognition_value": 15,
		"soft_power_bonus": 12,
		"category": "economic",
		"prerequisites": ["regional_trade_partnership"]
	},
	"un_observer_status": {
		"id": "un_observer_status",
		"name": "UN Observer Status",
		"description": "Granted observer status at United Nations",
		"recognition_value": 20,
		"soft_power_bonus": 15,
		"category": "diplomatic",
		"prerequisites": ["regional_conference_invitation"]
	},
	"un_full_membership": {
		"id": "un_full_membership",
		"name": "UN Full Membership",
		"description": "Achieved full United Nations membership",
		"recognition_value": 30,
		"soft_power_bonus": 25,
		"category": "diplomatic",
		"prerequisites": ["un_observer_status"]
	},
	"international_university": {
		"id": "international_university",
		"name": "International University",
		"description": "University attracts international students",
		"recognition_value": 12,
		"soft_power_bonus": 10,
		"category": "cultural",
		"prerequisites": ["education_excellence"]
	},
	"peace_prize_nomination": {
		"id": "peace_prize_nomination",
		"name": "Peace Prize Nomination",
		"description": "Leader or movement nominated for international peace prize",
		"recognition_value": 15,
		"soft_power_bonus": 13,
		"category": "humanitarian"
	},
	"climate_leadership": {
		"id": "climate_leadership",
		"name": "Environmental Leadership",
		"description": "Leadership in environmental protection recognized",
		"recognition_value": 12,
		"soft_power_bonus": 10,
		"category": "governance"
	},
	"truth_reconciliation_model": {
		"id": "truth_reconciliation_model",
		"name": "Truth and Reconciliation Model",
		"description": "Reconciliation process becomes international model",
		"recognition_value": 18,
		"soft_power_bonus": 15,
		"category": "governance"
	}
}

# Core metrics
var global_recognition: float = 0.0      # Overall recognition score (0-100)
var soft_power: float = 0.0              # Soft power influence (0-100)
var cultural_influence: float = 0.0      # Cultural reach (0-100)
var diplomatic_standing: float = 0.0     # Diplomatic weight (0-100)
var humanitarian_reputation: float = 0.0 # Humanitarian standing (0-100)
var governance_credibility: float = 0.0  # Governance reputation (0-100)
var economic_respect: float = 0.0        # Economic standing (0-100)

# Milestone tracking
var achieved_milestones: Array[String] = []
var milestone_progress: Dictionary = {}  # milestone_id -> progress (0-100)
var current_tier: RecognitionTier = RecognitionTier.UNKNOWN

# Historical tracking
var recognition_history: Array[Dictionary] = []
var tier_progression: Array[Dictionary] = []

# References
var international_legitimacy
var cultural_renaissance
var diplomatic_system
var game_manager

func _ready():
	print("Global Recognition Metrics System initialized")
	await get_tree().process_frame
	
	international_legitimacy = get_node_or_null("../InternationalLegitimacy")
	cultural_renaissance = get_node_or_null("../CulturalRenaissance")
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	game_manager = get_node_or_null("../GameManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	_initialize_milestone_progress()

func _initialize_milestone_progress():
	for milestone_id in MILESTONES.keys():
		milestone_progress[milestone_id] = 0.0

func calculate_global_recognition() -> float:
	# Weighted average of different recognition metrics
	var recognition = 0.0
	
	recognition += cultural_influence * 0.25
	recognition += diplomatic_standing * 0.25
	recognition += soft_power * 0.20
	recognition += humanitarian_reputation * 0.15
	recognition += governance_credibility * 0.10
	recognition += economic_respect * 0.05
	
	# Milestone bonus
	var milestone_bonus = min(achieved_milestones.size() * 2.0, 20.0)
	recognition += milestone_bonus
	
	return clampf(recognition, 0.0, 100.0)

func update_metrics(game_state: Dictionary):
	# Update cultural influence
	var old_cultural = cultural_influence
	cultural_influence = _calculate_cultural_influence(game_state)
	if cultural_influence != old_cultural:
		metric_updated.emit("cultural_influence", cultural_influence, old_cultural)
	
	# Update diplomatic standing
	var old_diplomatic = diplomatic_standing
	diplomatic_standing = _calculate_diplomatic_standing(game_state)
	if diplomatic_standing != old_diplomatic:
		metric_updated.emit("diplomatic_standing", diplomatic_standing, old_diplomatic)
	
	# Update soft power
	var old_soft_power = soft_power
	soft_power = _calculate_soft_power(game_state)
	if soft_power != old_soft_power:
		metric_updated.emit("soft_power", soft_power, old_soft_power)
	
	# Update humanitarian reputation
	var old_humanitarian = humanitarian_reputation
	humanitarian_reputation = _calculate_humanitarian_reputation(game_state)
	if humanitarian_reputation != old_humanitarian:
		metric_updated.emit("humanitarian_reputation", humanitarian_reputation, old_humanitarian)
	
	# Update governance credibility
	var old_governance = governance_credibility
	governance_credibility = _calculate_governance_credibility(game_state)
	if governance_credibility != old_governance:
		metric_updated.emit("governance_credibility", governance_credibility, old_governance)
	
	# Update economic respect
	var old_economic = economic_respect
	economic_respect = _calculate_economic_respect(game_state)
	if economic_respect != old_economic:
		metric_updated.emit("economic_respect", economic_respect, old_economic)
	
	# Update overall recognition
	var old_recognition = global_recognition
	global_recognition = calculate_global_recognition()
	if global_recognition != old_recognition:
		metric_updated.emit("global_recognition", global_recognition, old_recognition)
		_check_tier_progression()

func _calculate_cultural_influence(game_state: Dictionary) -> float:
	var influence = 0.0
	
	# Cultural preservation strength
	influence += game_state.get("cultural_preservation", 0) * 0.4
	
	# Education level
	influence += game_state.get("education_level", 0) * 0.3
	
	# Great people influence
	var great_people_count = game_state.get("great_people_count", 0)
	influence += min(great_people_count * 5.0, 30.0)
	
	return clampf(influence, 0.0, 100.0)

func _calculate_diplomatic_standing(game_state: Dictionary) -> float:
	var standing = 0.0
	
	if diplomatic_system:
		var intl_support = 0.0
		var recognized = []
		var missions = 0
		
		# Try to get from metadata first, then from properties
		if diplomatic_system.has_meta("international_support"):
			intl_support = diplomatic_system.get_meta("international_support")
		elif "international_support" in diplomatic_system:
			intl_support = diplomatic_system.international_support
			
		if diplomatic_system.has_meta("recognized_by"):
			recognized = diplomatic_system.get_meta("recognized_by")
		elif "recognized_by" in diplomatic_system:
			recognized = diplomatic_system.recognized_by
			
		if diplomatic_system.has_meta("completed_missions_count"):
			missions = diplomatic_system.get_meta("completed_missions_count")
		elif "completed_missions_count" in diplomatic_system:
			missions = diplomatic_system.completed_missions_count
		
		standing += float(intl_support) * 0.5
		standing += float(recognized.size()) * 5.0
		standing += float(missions) * 2.0
	
	# Recognition from established nations carries weight
	var recognitions = game_state.get("diplomatic_recognitions", 0)
	standing += recognitions * 8.0
	
	return clampf(standing, 0.0, 100.0)

func _calculate_soft_power(game_state: Dictionary) -> float:
	var power = 0.0
	
	# Combination of cultural and diplomatic influence
	power += cultural_influence * 0.4
	power += diplomatic_standing * 0.3
	power += humanitarian_reputation * 0.2
	power += governance_credibility * 0.1
	
	# Milestone achievements boost soft power
	for milestone_id in achieved_milestones:
		if MILESTONES.has(milestone_id):
			power += MILESTONES[milestone_id].soft_power_bonus * 0.5
	
	return clampf(power, 0.0, 100.0)

func _calculate_humanitarian_reputation(game_state: Dictionary) -> float:
	var reputation = 50.0  # Start at neutral
	
	# Morale and population welfare
	var morale = game_state.get("morale", 50)
	reputation += (morale - 50) * 0.5
	
	# Peaceful resistance vs violent conflict
	var civilian_casualties = game_state.get("civilian_casualties", 0)
	reputation -= min(civilian_casualties * 2.0, 30.0)
	
	# Humanitarian initiatives
	var humanitarian_actions = game_state.get("humanitarian_actions", 0)
	reputation += min(humanitarian_actions * 5.0, 25.0)
	
	return clampf(reputation, 0.0, 100.0)

func _calculate_governance_credibility(game_state: Dictionary) -> float:
	var credibility = 0.0
	
	# Democratic institutions
	var democracy_level = game_state.get("democracy_level", 0)
	credibility += democracy_level * 0.4
	
	# Transparency and accountability
	var transparency = game_state.get("transparency", 50)
	credibility += transparency * 0.3
	
	# Rule of law
	var rule_of_law = game_state.get("rule_of_law", 50)
	credibility += rule_of_law * 0.3
	
	return clampf(credibility, 0.0, 100.0)

func _calculate_economic_respect(game_state: Dictionary) -> float:
	var respect = 0.0
	
	# Economic development level
	var economic_strength = game_state.get("economic_strength", 0)
	respect += economic_strength * 0.5
	
	# Trade partnerships
	var trade_partners = game_state.get("trade_partners", 0)
	respect += min(trade_partners * 10.0, 30.0)
	
	# Economic independence
	var economic_independence = game_state.get("economic_independence", 50)
	respect += economic_independence * 0.2
	
	return clampf(respect, 0.0, 100.0)

func check_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	if not MILESTONES.has(milestone_id):
		return false
	
	# Already achieved
	if milestone_id in achieved_milestones:
		return false
	
	var milestone = MILESTONES[milestone_id]
	
	# Check prerequisites
	if milestone.has("prerequisites"):
		for prereq in milestone.prerequisites:
			if not prereq in achieved_milestones:
				return false
	
	# Category-specific checks
	match milestone.category:
		"cultural":
			return _check_cultural_milestone_eligibility(milestone_id, game_state)
		"diplomatic":
			return _check_diplomatic_milestone_eligibility(milestone_id, game_state)
		"humanitarian":
			return _check_humanitarian_milestone_eligibility(milestone_id, game_state)
		"governance":
			return _check_governance_milestone_eligibility(milestone_id, game_state)
		"economic":
			return _check_economic_milestone_eligibility(milestone_id, game_state)
	
	return false

func _check_cultural_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	match milestone_id:
		"first_cultural_export":
			return cultural_influence >= 20
		"international_arts_recognition":
			return cultural_influence >= 40
		"unesco_recognition":
			return cultural_influence >= 60 and game_state.get("cultural_preservation", 0) >= 70
		"first_olympic_participation":
			return diplomatic_standing >= 30
		"education_excellence":
			return game_state.get("education_level", 0) >= 70
		"language_preservation_award":
			return game_state.get("cultural_preservation", 0) >= 65
		"international_university":
			return game_state.get("education_level", 0) >= 75
	
	return false

func _check_diplomatic_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	if not diplomatic_system:
		return false
	
	var recognized = []
	if diplomatic_system.has_meta("recognized_by"):
		recognized = diplomatic_system.get_meta("recognized_by")
	elif "recognized_by" in diplomatic_system:
		recognized = diplomatic_system.recognized_by
	
	match milestone_id:
		"first_embassy":
			return recognized.size() >= 1
		"regional_conference_invitation":
			return diplomatic_standing >= 40
		"un_observer_status":
			return diplomatic_standing >= 60 and recognized.size() >= 3
		"un_full_membership":
			return diplomatic_standing >= 80 and recognized.size() >= 5
	
	return false

func _check_humanitarian_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	match milestone_id:
		"ngo_headquarters_established":
			return humanitarian_reputation >= 50
		"humanitarian_leadership":
			return humanitarian_reputation >= 70
		"peace_prize_nomination":
			return humanitarian_reputation >= 80 and game_state.get("peaceful_resistance", false)
	
	return false

func _check_governance_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	match milestone_id:
		"media_freedom_milestone":
			return governance_credibility >= 50
		"democracy_recognition":
			return governance_credibility >= 70
		"climate_leadership":
			return governance_credibility >= 60 and game_state.get("environmental_actions", 0) >= 5
		"truth_reconciliation_model":
			return governance_credibility >= 75 and game_state.get("post_conflict_reconciliation", false)
	
	return false

func _check_economic_milestone_eligibility(milestone_id: String, game_state: Dictionary) -> bool:
	match milestone_id:
		"regional_trade_partnership":
			return economic_respect >= 40
		"economic_development_model":
			return economic_respect >= 70 and game_state.get("economic_independence", 0) >= 65
	
	return false

func achieve_milestone(milestone_id: String):
	if milestone_id in achieved_milestones:
		return
	
	if not MILESTONES.has(milestone_id):
		return
	
	var milestone = MILESTONES[milestone_id]
	achieved_milestones.append(milestone_id)
	
	# Apply bonuses
	global_recognition += milestone.recognition_value
	soft_power += milestone.soft_power_bonus
	
	# Emit signal
	milestone_achieved.emit(milestone_id, milestone)
	
	print("Milestone achieved: %s" % milestone.name)

func get_next_available_milestones(game_state: Dictionary) -> Array[String]:
	var available: Array[String] = []
	
	for milestone_id in MILESTONES.keys():
		if check_milestone_eligibility(milestone_id, game_state):
			available.append(milestone_id)
	
	return available

func get_recognition_tier() -> RecognitionTier:
	if global_recognition >= 91:
		return RecognitionTier.INFLUENTIAL
	elif global_recognition >= 76:
		return RecognitionTier.RESPECTED
	elif global_recognition >= 61:
		return RecognitionTier.ESTABLISHED
	elif global_recognition >= 41:
		return RecognitionTier.EMERGING
	elif global_recognition >= 21:
		return RecognitionTier.NOTICED
	else:
		return RecognitionTier.UNKNOWN

func get_tier_name(tier: RecognitionTier) -> String:
	match tier:
		RecognitionTier.UNKNOWN:
			return "Unknown"
		RecognitionTier.NOTICED:
			return "Noticed"
		RecognitionTier.EMERGING:
			return "Emerging"
		RecognitionTier.ESTABLISHED:
			return "Established"
		RecognitionTier.RESPECTED:
			return "Respected"
		RecognitionTier.INFLUENTIAL:
			return "Influential"
		_:
			return "Unknown"

func _check_tier_progression():
	var new_tier = get_recognition_tier()
	
	if new_tier != current_tier:
		var old_tier = current_tier
		current_tier = new_tier
		
		var current_turn_val = 0
		if game_manager:
			if game_manager.has_meta("current_turn"):
				current_turn_val = game_manager.get_meta("current_turn")
			elif "current_turn" in game_manager:
				current_turn_val = game_manager.current_turn
		
		tier_progression.append({
			"turn": current_turn_val,
			"old_tier": get_tier_name(old_tier),
			"new_tier": get_tier_name(new_tier),
			"recognition_value": global_recognition
		})
		
		recognition_tier_reached.emit(get_tier_name(new_tier))
		print("Recognition tier reached: %s" % get_tier_name(new_tier))

func _on_turn_ended(turn: int):
	# Record historical snapshot
	var current_turn_val = turn
	if game_manager:
		if game_manager.has_meta("current_turn"):
			current_turn_val = game_manager.get_meta("current_turn")
		elif "current_turn" in game_manager:
			current_turn_val = game_manager.current_turn
	
	recognition_history.append({
		"turn": current_turn_val,
		"global_recognition": global_recognition,
		"soft_power": soft_power,
		"cultural_influence": cultural_influence,
		"diplomatic_standing": diplomatic_standing,
		"tier": get_tier_name(current_tier),
		"milestones_count": achieved_milestones.size()
	})
	
	# Keep last 100 turns
	if recognition_history.size() > 100:
		recognition_history.pop_front()

func get_metrics_summary() -> Dictionary:
	return {
		"global_recognition": global_recognition,
		"soft_power": soft_power,
		"cultural_influence": cultural_influence,
		"diplomatic_standing": diplomatic_standing,
		"humanitarian_reputation": humanitarian_reputation,
		"governance_credibility": governance_credibility,
		"economic_respect": economic_respect,
		"current_tier": get_tier_name(current_tier),
		"milestones_achieved": achieved_milestones.size(),
		"total_milestones": MILESTONES.size()
	}

func get_progress_to_next_tier() -> Dictionary:
	var current_value = global_recognition
	var next_threshold = 0.0
	var tier_name = ""
	
	match current_tier:
		RecognitionTier.UNKNOWN:
			next_threshold = 21.0
			tier_name = "Noticed"
		RecognitionTier.NOTICED:
			next_threshold = 41.0
			tier_name = "Emerging"
		RecognitionTier.EMERGING:
			next_threshold = 61.0
			tier_name = "Established"
		RecognitionTier.ESTABLISHED:
			next_threshold = 76.0
			tier_name = "Respected"
		RecognitionTier.RESPECTED:
			next_threshold = 91.0
			tier_name = "Influential"
		RecognitionTier.INFLUENTIAL:
			return {
				"at_max": true,
				"progress": 100.0,
				"next_tier": "Maximum"
			}
	
	var progress = ((current_value - (next_threshold - 20.0)) / 20.0) * 100.0
	
	return {
		"at_max": false,
		"progress": clampf(progress, 0.0, 100.0),
		"next_tier": tier_name,
		"current_value": current_value,
		"threshold": next_threshold,
		"points_needed": max(0.0, next_threshold - current_value)
	}

func get_save_state() -> Dictionary:
	return {
		"global_recognition": global_recognition,
		"soft_power": soft_power,
		"cultural_influence": cultural_influence,
		"diplomatic_standing": diplomatic_standing,
		"humanitarian_reputation": humanitarian_reputation,
		"governance_credibility": governance_credibility,
		"economic_respect": economic_respect,
		"achieved_milestones": achieved_milestones.duplicate(),
		"milestone_progress": milestone_progress.duplicate(),
		"current_tier": current_tier,
		"recognition_history": recognition_history.duplicate(true),
		"tier_progression": tier_progression.duplicate(true)
	}

func load_save_state(state: Dictionary):
	global_recognition = state.get("global_recognition", 0.0)
	soft_power = state.get("soft_power", 0.0)
	cultural_influence = state.get("cultural_influence", 0.0)
	diplomatic_standing = state.get("diplomatic_standing", 0.0)
	humanitarian_reputation = state.get("humanitarian_reputation", 0.0)
	governance_credibility = state.get("governance_credibility", 0.0)
	economic_respect = state.get("economic_respect", 0.0)
	achieved_milestones = state.get("achieved_milestones", [])
	milestone_progress = state.get("milestone_progress", {})
	current_tier = state.get("current_tier", RecognitionTier.UNKNOWN)
	recognition_history = state.get("recognition_history", [])
	tier_progression = state.get("tier_progression", [])
