extends Node

# Resource Scarcity and Allocation Decision System
# Manages resource shortages and forces player to make hard allocation choices

signal scarcity_event_triggered(resource_type, severity)
signal allocation_decision_required(decision_data)
signal allocation_made(choice, consequences)
signal crisis_escalated(crisis_type, level)
signal rationing_activated(resource_type, rationing_level)

enum ScarcityLevel {
	ABUNDANT,
	SUFFICIENT,
	STRESSED,
	CRITICAL,
	CRISIS
}

enum AllocationType {
	FOOD_DISTRIBUTION,
	EDUCATION_FUNDING,
	RESISTANCE_SUPPORT,
	MORALE_PROGRAMS
}

# Scarcity thresholds for each resource
const SCARCITY_THRESHOLDS = {
	"food": {
		ScarcityLevel.ABUNDANT: 80.0,
		ScarcityLevel.SUFFICIENT: 60.0,
		ScarcityLevel.STRESSED: 40.0,
		ScarcityLevel.CRITICAL: 20.0,
		ScarcityLevel.CRISIS: 10.0
	},
	"morale": {
		ScarcityLevel.ABUNDANT: 75.0,
		ScarcityLevel.SUFFICIENT: 55.0,
		ScarcityLevel.STRESSED: 35.0,
		ScarcityLevel.CRITICAL: 15.0,
		ScarcityLevel.CRISIS: 5.0
	},
	"education": {
		ScarcityLevel.ABUNDANT: 70.0,
		ScarcityLevel.SUFFICIENT: 50.0,
		ScarcityLevel.STRESSED: 30.0,
		ScarcityLevel.CRITICAL: 15.0,
		ScarcityLevel.CRISIS: 5.0
	}
}

# Allocation decision templates
const ALLOCATION_DECISIONS = {
	"food_crisis_military_vs_civilian": {
		"title": "Starvation Looms: Feed the Fighters or the Families?",
		"description": "Food stores are dangerously low. The resistance fighters need sustenance to continue operations, but civilians are starving. Every grain of rice is precious.",
		"required_conditions": {
			"food_level": ScarcityLevel.CRITICAL,
			"active_resistance": true
		},
		"choices": [
			{
				"id": "prioritize_military",
				"text": "Feed the resistance first - they protect us all",
				"immediate_effects": {
					"resistance_strength": 10,
					"military_morale": 15,
					"civilian_morale": -25,
					"population_loyalty": -15,
					"civilian_deaths": 50
				},
				"long_term_effects": {
					"resistance_effectiveness": 20,
					"population_resentment": 30,
					"moral_cost": 40
				},
				"narrative": "The fighters eat while families watch. Military strength grows, but at the cost of civilian trust."
			},
			{
				"id": "prioritize_civilian",
				"text": "Families first - we fight for them, not the other way around",
				"immediate_effects": {
					"civilian_morale": 15,
					"population_loyalty": 20,
					"resistance_strength": -20,
					"military_morale": -15,
					"military_desertions": 10
				},
				"long_term_effects": {
					"popular_support": 25,
					"resistance_capability": -15
				},
				"narrative": "Civilians eat while fighters weaken. Popular support grows, but military effectiveness suffers."
			},
			{
				"id": "equal_rationing",
				"text": "Strict equal rationing - we share suffering together",
				"immediate_effects": {
					"food": -5,
					"morale": -5,
					"national_unity": 15,
					"everyone_hungry": true
				},
				"long_term_effects": {
					"social_cohesion": 20,
					"overall_effectiveness": -10
				},
				"narrative": "Everyone suffers equally. Unity is preserved, but everyone grows weaker together."
			}
		]
	},
	"education_vs_resistance_funding": {
		"title": "Limited Resources: Schools or Weapons?",
		"description": "Resources can either fund underground schools to preserve culture, or acquire weapons for the resistance. Not enough for both.",
		"required_conditions": {
			"resource_stress": true,
			"colonial_stage": true
		},
		"choices": [
			{
				"id": "fund_education",
				"text": "Invest in education - culture survives through knowledge",
				"immediate_effects": {
					"education": 15,
					"cultural_preservation": 20,
					"resistance_strength": -10,
					"military_capability": -15
				},
				"long_term_effects": {
					"cultural_identity": 30,
					"future_leadership": 25,
					"immediate_military_weakness": 20
				},
				"narrative": "Schools flourish while arsenals empty. The long game is chosen over immediate action."
			},
			{
				"id": "fund_resistance",
				"text": "Buy weapons - can't preserve culture if we're all dead",
				"immediate_effects": {
					"resistance_strength": 20,
					"military_capability": 15,
					"education": -15,
					"cultural_preservation": -10
				},
				"long_term_effects": {
					"military_effectiveness": 25,
					"cultural_erosion": 15,
					"short_term_power": 20
				},
				"narrative": "Weapons are purchased while schools close. Immediate power grows, but cultural transmission suffers."
			},
			{
				"id": "split_resources",
				"text": "Split resources - do both poorly rather than one well",
				"immediate_effects": {
					"education": 5,
					"resistance_strength": 5,
					"efficiency_loss": 20
				},
				"long_term_effects": {
					"balanced_weakness": 15,
					"no_clear_advantage": 10
				},
				"narrative": "Resources spread thin. Neither schools nor resistance get what they need. Compromise achieves mediocrity."
			}
		]
	},
	"morale_crisis_celebration_vs_austerity": {
		"title": "Morale Collapse: Festival or Austerity?",
		"description": "The people are despondent. A cultural festival could restore spirits but will consume precious resources. Or save resources through continued austerity.",
		"required_conditions": {
			"morale_level": ScarcityLevel.CRITICAL,
			"food_level": ScarcityLevel.STRESSED
		},
		"choices": [
			{
				"id": "hold_festival",
				"text": "Hold the festival - spirits matter as much as supplies",
				"immediate_effects": {
					"morale": 35,
					"food": -15,
					"cultural_vitality": 20,
					"short_term_joy": 30
				},
				"long_term_effects": {
					"cultural_resilience": 25,
					"resource_shortage_worsens": 15
				},
				"narrative": "Music and dance fill the air. For one night, people remember who they are. But supplies dwindle faster."
			},
			{
				"id": "enforce_austerity",
				"text": "Cancel festival - we can't afford luxuries during crisis",
				"immediate_effects": {
					"morale": -15,
					"food": 10,
					"practical_savings": 20,
					"cultural_disappointment": 25
				},
				"long_term_effects": {
					"resources_preserved": 20,
					"spirit_erosion": 20
				},
				"narrative": "The festival is canceled. Resources are saved, but the light in people's eyes dims further."
			},
			{
				"id": "small_gathering",
				"text": "Small gathering - symbolic celebration with minimal cost",
				"immediate_effects": {
					"morale": 15,
					"food": -5,
					"cultural_vitality": 10,
					"compromise_satisfaction": 15
				},
				"long_term_effects": {
					"moderate_preservation": 15,
					"balanced_approach": 10
				},
				"narrative": "A modest celebration. Not the grand festival hoped for, but enough to remind people of their heritage."
			}
		]
	},
	"medical_triage_elder_vs_youth": {
		"title": "Medical Crisis: Save the Elders or the Young?",
		"description": "Disease spreads. Limited medicine forces a choice: treat elders who hold cultural knowledge, or youth who represent the future.",
		"required_conditions": {
			"health_crisis": true,
			"medicine_scarce": true
		},
		"choices": [
			{
				"id": "prioritize_elders",
				"text": "Treat elders - they carry irreplaceable knowledge",
				"immediate_effects": {
					"cultural_knowledge_preserved": 30,
					"youth_mortality": 25,
					"elder_survival": 20,
					"future_population": -15
				},
				"long_term_effects": {
					"traditional_knowledge": 35,
					"generational_gap": 20,
					"demographic_crisis": 25
				},
				"narrative": "The old are saved, the young die. Cultural knowledge endures, but the future grows smaller."
			},
			{
				"id": "prioritize_youth",
				"text": "Treat youth - the future depends on them",
				"immediate_effects": {
					"elder_mortality": 30,
					"youth_survival": 25,
					"cultural_knowledge_lost": 25,
					"future_population": 15
				},
				"long_term_effects": {
					"population_recovery": 30,
					"cultural_continuity": -25,
					"knowledge_void": 30
				},
				"narrative": "The young survive, the elders pass. The future is secured, but at the cost of invaluable wisdom."
			},
			{
				"id": "natural_triage",
				"text": "Treat whoever has best chance of survival",
				"immediate_effects": {
					"mixed_mortality": 20,
					"practical_approach": 15,
					"moral_ambiguity": 25
				},
				"long_term_effects": {
					"survival_rate_optimized": 20,
					"cultural_lottery": 15
				},
				"narrative": "Medical need, not age, determines treatment. Practical but cold. Some knowledge is lost, some youth die."
			}
		]
	},
	"food_production_vs_resistance_manpower": {
		"title": "Harvest vs Resistance: Who Works the Fields?",
		"description": "Harvest season arrives during intensified resistance. Farmers can either tend crops or join the fight. Cannot do both effectively.",
		"required_conditions": {
			"harvest_season": true,
			"resistance_campaign": true
		},
		"choices": [
			{
				"id": "prioritize_harvest",
				"text": "Pull fighters back for harvest - can't fight on empty stomachs",
				"immediate_effects": {
					"food_production": 40,
					"resistance_momentum": -25,
					"military_operations": -20,
					"enemy_breathing_room": 15
				},
				"long_term_effects": {
					"food_security": 35,
					"lost_military_initiative": 20
				},
				"narrative": "Fighters become farmers again. Granaries fill as military pressure eases. The enemy recovers."
			},
			{
				"id": "prioritize_resistance",
				"text": "Keep fighting - this opportunity won't come again",
				"immediate_effects": {
					"resistance_momentum": 30,
					"military_success": 25,
					"food_production": -40,
					"future_hunger": 30
				},
				"long_term_effects": {
					"military_advantage": 30,
					"food_crisis_incoming": 35
				},
				"narrative": "Fields lie unplanted as battles rage. Military gains mount, but next year's hunger is guaranteed."
			},
			{
				"id": "split_labor",
				"text": "Split the labor - half farm, half fight",
				"immediate_effects": {
					"food_production": 15,
					"resistance_momentum": 10,
					"neither_optimal": true,
					"exhaustion": 20
				},
				"long_term_effects": {
					"moderate_outcomes": 10,
					"overwork_casualties": 15
				},
				"narrative": "People work both fields and battles. Exhaustion takes its toll. Neither task receives full attention."
			}
		]
	},
	"resource_cache_discover_vs_share": {
		"title": "Hidden Cache: Hoard or Share?",
		"description": "A hidden pre-war resource cache is discovered. Enough to save your immediate community or help many communities barely.",
		"required_conditions": {
			"resource_discovery": true,
			"multiple_communities": true
		},
		"choices": [
			{
				"id": "keep_cache",
				"text": "Keep it for ourselves - we found it, we need it",
				"immediate_effects": {
					"local_resources": 60,
					"other_communities_resentment": 40,
					"inter_community_trust": -30,
					"local_survival": 40
				},
				"long_term_effects": {
					"isolation": 35,
					"local_prosperity": 30,
					"wider_network_weakness": 25
				},
				"narrative": "The cache stays hidden in your village. Your people thrive while neighbors struggle. Unity fractures."
			},
			{
				"id": "share_cache",
				"text": "Distribute to all communities - we survive together or not at all",
				"immediate_effects": {
					"local_resources": 15,
					"other_communities_gratitude": 50,
					"inter_community_trust": 40,
					"network_strength": 35
				},
				"long_term_effects": {
					"strong_alliance": 45,
					"individual_hardship": 20,
					"collective_resilience": 40
				},
				"narrative": "The cache is divided among all. No one thrives, but no one is abandoned. The network strengthens."
			},
			{
				"id": "controlled_distribution",
				"text": "Strategic distribution - keep most, share some for goodwill",
				"immediate_effects": {
					"local_resources": 40,
					"other_communities_gratitude": 20,
					"inter_community_trust": 10,
					"political_maneuvering": 25
				},
				"long_term_effects": {
					"pragmatic_approach": 25,
					"complex_relationships": 20
				},
				"narrative": "Most stays, some is shared. Practical but calculated. Relationships remain transactional."
			}
		]
	}
}

var resource_manager = null
var active_scarcity_levels: Dictionary = {}
var active_rationing: Dictionary = {}
var pending_allocations: Array = []
var allocation_history: Array = []
var crisis_intensity: float = 0.0

func _ready():
	# Find resource manager
	await get_tree().process_frame
	resource_manager = get_node_or_null("/root/ResourceManager")
	
	if resource_manager:
		resource_manager.resource_changed.connect(_on_resource_changed)
	
	# Initialize scarcity tracking
	_initialize_scarcity_tracking()

func _initialize_scarcity_tracking():
	for resource in ["food", "morale", "education"]:
		active_scarcity_levels[resource] = ScarcityLevel.SUFFICIENT
		active_rationing[resource] = 0.0

# Check and update scarcity levels each turn
func update_scarcity_status(game_state: Dictionary):
	for resource in SCARCITY_THRESHOLDS.keys():
		var current_level = game_state.get(resource, 50.0)
		var new_scarcity = _calculate_scarcity_level(resource, current_level)
		var old_scarcity = active_scarcity_levels.get(resource, ScarcityLevel.SUFFICIENT)
		
		if new_scarcity != old_scarcity:
			active_scarcity_levels[resource] = new_scarcity
			emit_signal("scarcity_event_triggered", resource, new_scarcity)
			
			# Trigger allocation decisions at critical levels
			if new_scarcity >= ScarcityLevel.CRITICAL:
				_check_allocation_decisions(game_state)

# Calculate scarcity level for a resource
func _calculate_scarcity_level(resource: String, current_value: float) -> int:
	if not SCARCITY_THRESHOLDS.has(resource):
		return ScarcityLevel.SUFFICIENT
	
	var thresholds = SCARCITY_THRESHOLDS[resource]
	
	if current_value >= thresholds[ScarcityLevel.ABUNDANT]:
		return ScarcityLevel.ABUNDANT
	elif current_value >= thresholds[ScarcityLevel.SUFFICIENT]:
		return ScarcityLevel.SUFFICIENT
	elif current_value >= thresholds[ScarcityLevel.STRESSED]:
		return ScarcityLevel.STRESSED
	elif current_value >= thresholds[ScarcityLevel.CRITICAL]:
		return ScarcityLevel.CRITICAL
	else:
		return ScarcityLevel.CRISIS

# Check if any allocation decisions should be triggered
func _check_allocation_decisions(game_state: Dictionary):
	for decision_id in ALLOCATION_DECISIONS.keys():
		var decision = ALLOCATION_DECISIONS[decision_id]
		
		# Check if already in pending allocations
		var already_pending = false
		for pending in pending_allocations:
			if pending.id == decision_id:
				already_pending = true
				break
		
		if already_pending:
			continue
		
		# Check if conditions are met
		if _check_decision_conditions(decision.required_conditions, game_state):
			var decision_data = decision.duplicate(true)
			decision_data["id"] = decision_id
			pending_allocations.append(decision_data)
			emit_signal("allocation_decision_required", decision_data)

# Check if decision conditions are met
func _check_decision_conditions(conditions: Dictionary, game_state: Dictionary) -> bool:
	for condition_key in conditions.keys():
		var required_value = conditions[condition_key]
		
		# Special handling for scarcity level conditions
		if condition_key.ends_with("_level"):
			var resource = condition_key.replace("_level", "")
			var current_scarcity = active_scarcity_levels.get(resource, ScarcityLevel.SUFFICIENT)
			if current_scarcity < required_value:
				return false
		# Boolean conditions
		elif typeof(required_value) == TYPE_BOOL:
			if game_state.get(condition_key, false) != required_value:
				return false
		# Numeric conditions
		elif typeof(required_value) == TYPE_INT or typeof(required_value) == TYPE_FLOAT:
			if game_state.get(condition_key, 0) < required_value:
				return false
	
	return true

# Player makes an allocation decision
func make_allocation_decision(decision_id: String, choice_id: String) -> Dictionary:
	# Find the decision
	var decision = null
	for pending in pending_allocations:
		if pending.id == decision_id:
			decision = pending
			break
	
	if not decision:
		# Try to get from templates
		decision = ALLOCATION_DECISIONS.get(decision_id, null)
		if not decision:
			return {}
	
	# Find the choice
	var chosen_option = null
	for choice in decision.choices:
		if choice.id == choice_id:
			chosen_option = choice
			break
	
	if not chosen_option:
		return {}
	
	# Record the allocation
	var allocation_record = {
		"turn": 0,  # Should be set by caller
		"decision_id": decision_id,
		"choice_id": choice_id,
		"immediate_effects": chosen_option.immediate_effects,
		"long_term_effects": chosen_option.long_term_effects,
		"narrative": chosen_option.narrative
	}
	
	allocation_history.append(allocation_record)
	
	# Remove from pending
	for i in range(pending_allocations.size() - 1, -1, -1):
		if pending_allocations[i].id == decision_id:
			pending_allocations.remove_at(i)
	
	emit_signal("allocation_made", chosen_option, allocation_record)
	
	return allocation_record

# Activate rationing for a resource
func activate_rationing(resource: String, rationing_level: float):
	active_rationing[resource] = rationing_level
	emit_signal("rationing_activated", resource, rationing_level)

# Get current scarcity level for resource
func get_scarcity_level(resource: String) -> int:
	return active_scarcity_levels.get(resource, ScarcityLevel.SUFFICIENT)

# Get scarcity level name
func get_scarcity_level_name(level: int) -> String:
	match level:
		ScarcityLevel.ABUNDANT:
			return "Abundant"
		ScarcityLevel.SUFFICIENT:
			return "Sufficient"
		ScarcityLevel.STRESSED:
			return "Stressed"
		ScarcityLevel.CRITICAL:
			return "Critical"
		ScarcityLevel.CRISIS:
			return "Crisis"
		_:
			return "Unknown"

# Get all pending allocation decisions
func get_pending_allocations() -> Array:
	return pending_allocations

# Get allocation history
func get_allocation_history() -> Array:
	return allocation_history

# Calculate crisis intensity (0.0 to 1.0)
func calculate_crisis_intensity(game_state: Dictionary) -> float:
	var total_severity = 0.0
	var resource_count = 0
	
	for resource in SCARCITY_THRESHOLDS.keys():
		var scarcity = active_scarcity_levels.get(resource, ScarcityLevel.SUFFICIENT)
		total_severity += float(scarcity) / float(ScarcityLevel.CRISIS)
		resource_count += 1
	
	crisis_intensity = total_severity / resource_count if resource_count > 0 else 0.0
	
	# Emit escalation events
	if crisis_intensity > 0.8:
		emit_signal("crisis_escalated", "multiple_resource_collapse", 3)
	elif crisis_intensity > 0.6:
		emit_signal("crisis_escalated", "severe_shortage", 2)
	elif crisis_intensity > 0.4:
		emit_signal("crisis_escalated", "moderate_stress", 1)
	
	return crisis_intensity

# Get available allocation decisions based on current state
func get_available_decisions(game_state: Dictionary) -> Array:
	var available = []
	
	for decision_id in ALLOCATION_DECISIONS.keys():
		var decision = ALLOCATION_DECISIONS[decision_id]
		if _check_decision_conditions(decision.required_conditions, game_state):
			var decision_data = decision.duplicate(true)
			decision_data["id"] = decision_id
			available.append(decision_data)
	
	return available

# Resource manager signal handler
func _on_resource_changed(resource_type: String, old_value: float, new_value: float):
	# Update scarcity level
	var new_scarcity = _calculate_scarcity_level(resource_type, new_value)
	var old_scarcity = active_scarcity_levels.get(resource_type, ScarcityLevel.SUFFICIENT)
	
	if new_scarcity != old_scarcity:
		active_scarcity_levels[resource_type] = new_scarcity
		emit_signal("scarcity_event_triggered", resource_type, new_scarcity)

# Get allocation decision by ID
func get_allocation_decision(decision_id: String) -> Dictionary:
	return ALLOCATION_DECISIONS.get(decision_id, {})

# Clear pending allocations (for new game/load)
func clear_pending_allocations():
	pending_allocations.clear()

# Reset allocation system
func reset():
	pending_allocations.clear()
	allocation_history.clear()
	crisis_intensity = 0.0
	_initialize_scarcity_tracking()
