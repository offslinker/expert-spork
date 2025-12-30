extends Node

# Morale Breakdown Triggers with Cascading Effects
# When morale hits critical levels, triggers cascading negative effects on population

signal breakdown_triggered(breakdown_type, severity)
signal cascade_effect_activated(effect_type, magnitude)
signal breakdown_stabilized(recovery_actions)
signal population_panic_event(panic_level)
signal mass_desertion_event(desertion_count)
signal uprising_risk_increased(risk_level)

enum BreakdownType {
	MINOR_UNREST,
	CIVIL_DISOBEDIENCE,
	MASS_DESPAIR,
	POPULATION_PANIC,
	COMPLETE_COLLAPSE
}

enum CascadeEffect {
	PRODUCTIVITY_LOSS,
	DESERTION_WAVE,
	CIVIL_DISORDER,
	COLLABORATION_INCREASE,
	CULTURAL_ABANDONMENT,
	RESISTANCE_COLLAPSE,
	POPULATION_FLIGHT,
	SUICIDE_WAVE,
	FOOD_HOARDING,
	INFRASTRUCTURE_NEGLECT
}

# Breakdown thresholds
const BREAKDOWN_THRESHOLDS = {
	BreakdownType.MINOR_UNREST: 40.0,
	BreakdownType.CIVIL_DISOBEDIENCE: 30.0,
	BreakdownType.MASS_DESPAIR: 20.0,
	BreakdownType.POPULATION_PANIC: 10.0,
	BreakdownType.COMPLETE_COLLAPSE: 5.0
}

# Cascade effect definitions
const CASCADE_EFFECTS = {
	CascadeEffect.PRODUCTIVITY_LOSS: {
		"name": "Productivity Collapse",
		"description": "Demoralized population stops working effectively",
		"triggers_at": BreakdownType.CIVIL_DISOBEDIENCE,
		"base_magnitude": 15.0,
		"effects": {
			"food_production": -20,
			"resource_gathering": -25,
			"education_effectiveness": -15,
			"cultural_output": -10
		},
		"narrative": "People go through the motions but produce little. Fields are tended halfheartedly, crafts made poorly."
	},
	CascadeEffect.DESERTION_WAVE: {
		"name": "Mass Desertion",
		"description": "Resistance fighters abandon the cause",
		"triggers_at": BreakdownType.MASS_DESPAIR,
		"base_magnitude": 25.0,
		"effects": {
			"resistance_strength": -35,
			"military_capability": -30,
			"strategic_positions_lost": 3,
			"morale": -10
		},
		"narrative": "At night, fighters slip away. By morning, positions are undermanned. Hope flees with the deserters."
	},
	CascadeEffect.CIVIL_DISORDER: {
		"name": "Civil Disorder",
		"description": "Social order breaks down as people turn on each other",
		"triggers_at": BreakdownType.MASS_DESPAIR,
		"base_magnitude": 20.0,
		"effects": {
			"internal_conflict": 30,
			"community_cohesion": -25,
			"crime_rate": 40,
			"vigilante_violence": 20,
			"morale": -15
		},
		"narrative": "Neighbors accuse neighbors. Food is stolen. Old grudges resurface. The community tears itself apart."
	},
	CascadeEffect.COLLABORATION_INCREASE: {
		"name": "Collaboration Surge",
		"description": "Desperate people collaborate with colonial powers",
		"triggers_at": BreakdownType.CIVIL_DISOBEDIENCE,
		"base_magnitude": 18.0,
		"effects": {
			"collaborators": 25,
			"resistance_betrayals": 15,
			"cultural_preservation": -20,
			"enemy_intelligence": 30
		},
		"narrative": "Some choose survival over principle. Information flows to the colonizers. Resistance plans are compromised."
	},
	CascadeEffect.CULTURAL_ABANDONMENT: {
		"name": "Cultural Abandonment",
		"description": "People abandon cultural practices out of despair",
		"triggers_at": BreakdownType.MASS_DESPAIR,
		"base_magnitude": 22.0,
		"effects": {
			"cultural_preservation": -30,
			"language_use": -25,
			"tradition_observance": -35,
			"identity_strength": -20
		},
		"narrative": "Why preserve a culture that brought only suffering? The old ways are abandoned. Assimilation seems like escape."
	},
	CascadeEffect.RESISTANCE_COLLAPSE: {
		"name": "Resistance Collapse",
		"description": "Organized resistance completely falls apart",
		"triggers_at": BreakdownType.POPULATION_PANIC,
		"base_magnitude": 40.0,
		"effects": {
			"resistance_strength": -60,
			"military_capability": -50,
			"resistance_networks": -70,
			"strategic_collapse": true
		},
		"narrative": "The resistance shatters. Communication networks fail. Leaders flee or surrender. The fight is over."
	},
	CascadeEffect.POPULATION_FLIGHT: {
		"name": "Mass Exodus",
		"description": "People flee their homeland in desperation",
		"triggers_at": BreakdownType.POPULATION_PANIC,
		"base_magnitude": 35.0,
		"effects": {
			"population_loss": 30,
			"workforce_collapse": 40,
			"cultural_centers_abandoned": 5,
			"demographic_crisis": 45
		},
		"narrative": "Families pack what they can carry. Villages empty overnight. Those who remain envy those who escape."
	},
	CascadeEffect.SUICIDE_WAVE: {
		"name": "Despair Deaths",
		"description": "Suicide rate spikes as people lose all hope",
		"triggers_at": BreakdownType.MASS_DESPAIR,
		"base_magnitude": 15.0,
		"effects": {
			"population_loss": 10,
			"community_trauma": 40,
			"morale": -25,
			"cultural_grief": 35
		},
		"narrative": "The depth of despair becomes fatal. Elders who witnessed better times choose death. Youth see no future worth living."
	},
	CascadeEffect.FOOD_HOARDING: {
		"name": "Food Hoarding Crisis",
		"description": "Panic causes hoarding, worsening shortages",
		"triggers_at": BreakdownType.CIVIL_DISOBEDIENCE,
		"base_magnitude": 12.0,
		"effects": {
			"food_availability": -25,
			"price_inflation": 60,
			"community_sharing": -30,
			"inequality": 35
		},
		"narrative": "Fear of tomorrow causes hoarding today. Those with resources hide them. Those without starve faster."
	},
	CascadeEffect.INFRASTRUCTURE_NEGLECT: {
		"name": "Infrastructure Decay",
		"description": "Demoralized population stops maintaining infrastructure",
		"triggers_at": BreakdownType.CIVIL_DISOBEDIENCE,
		"base_magnitude": 10.0,
		"effects": {
			"infrastructure_condition": -20,
			"long_term_productivity": -15,
			"public_health": -12,
			"living_conditions": -18
		},
		"narrative": "Why fix the roof for a future that won't come? Roads deteriorate. Wells go unmaintained. Decay accelerates."
	}
}

# Breakdown recovery actions
const RECOVERY_ACTIONS = {
	"emergency_rations": {
		"name": "Emergency Food Distribution",
		"morale_recovery": 15,
		"cost": {"food": 30},
		"effectiveness_at_panic": 0.5
	},
	"inspirational_speech": {
		"name": "Leader's Inspirational Address",
		"morale_recovery": 20,
		"requires": "charismatic_leader",
		"effectiveness_at_panic": 0.7
	},
	"cultural_ceremony": {
		"name": "Emergency Cultural Ceremony",
		"morale_recovery": 18,
		"cultural_boost": 12,
		"requires": "preserved_traditions"
	},
	"victory_announcement": {
		"name": "Announce Military Victory",
		"morale_recovery": 25,
		"requires": "recent_victory",
		"effectiveness_at_panic": 0.8
	},
	"resource_redistribution": {
		"name": "Redistribute Hoarded Resources",
		"morale_recovery": 12,
		"equality_boost": 20,
		"elite_resentment": 15
	}
}

var morale_stability = null
var resource_manager = null

var current_breakdown_level: int = -1
var active_cascade_effects: Array = []
var breakdown_history: Array = []
var cascade_multiplier: float = 1.0  # Increases with each breakdown
var time_since_last_breakdown: int = 0
var recovery_difficulty: float = 1.0

func _ready():
	await get_tree().process_frame
	morale_stability = get_node_or_null("/root/MoraleStability")
	resource_manager = get_node_or_null("/root/ResourceManager")
	
	if morale_stability:
		morale_stability.critical_unhappiness_detected.connect(_on_critical_morale)

func check_breakdown_triggers(morale_level: float, game_state: Dictionary):
	"""Check if morale level triggers any breakdown"""
	var triggered_breakdown = _determine_breakdown_level(morale_level)
	
	if triggered_breakdown >= 0 and triggered_breakdown != current_breakdown_level:
		_trigger_breakdown(triggered_breakdown, game_state)

func _determine_breakdown_level(morale: float) -> int:
	"""Determine which breakdown level morale has reached"""
	if morale <= BREAKDOWN_THRESHOLDS[BreakdownType.COMPLETE_COLLAPSE]:
		return BreakdownType.COMPLETE_COLLAPSE
	elif morale <= BREAKDOWN_THRESHOLDS[BreakdownType.POPULATION_PANIC]:
		return BreakdownType.POPULATION_PANIC
	elif morale <= BREAKDOWN_THRESHOLDS[BreakdownType.MASS_DESPAIR]:
		return BreakdownType.MASS_DESPAIR
	elif morale <= BREAKDOWN_THRESHOLDS[BreakdownType.CIVIL_DISOBEDIENCE]:
		return BreakdownType.CIVIL_DISOBEDIENCE
	elif morale <= BREAKDOWN_THRESHOLDS[BreakdownType.MINOR_UNREST]:
		return BreakdownType.MINOR_UNREST
	else:
		return -1

func _trigger_breakdown(breakdown_type: int, game_state: Dictionary):
	"""Trigger a morale breakdown with cascading effects"""
	current_breakdown_level = breakdown_type
	
	var breakdown_name = _get_breakdown_name(breakdown_type)
	emit_signal("breakdown_triggered", breakdown_name, breakdown_type)
	
	# Record breakdown
	var breakdown_record = {
		"turn": game_state.get("turn_number", 0),
		"type": breakdown_type,
		"type_name": breakdown_name,
		"morale_level": game_state.get("morale", 0),
		"triggered_cascades": []
	}
	
	# Trigger appropriate cascade effects
	var triggered_effects = _activate_cascade_effects(breakdown_type, game_state)
	breakdown_record.triggered_cascades = triggered_effects
	
	breakdown_history.append(breakdown_record)
	
	# Increase difficulty for next recovery
	cascade_multiplier += 0.2
	recovery_difficulty += 0.15
	time_since_last_breakdown = 0

func _activate_cascade_effects(breakdown_type: int, game_state: Dictionary) -> Array:
	"""Activate cascade effects appropriate for this breakdown level"""
	var triggered = []
	
	for effect_id in CASCADE_EFFECTS.keys():
		var effect = CASCADE_EFFECTS[effect_id]
		
		# Check if this effect should trigger at this breakdown level
		if effect.triggers_at <= breakdown_type:
			# Apply the effect
			var magnitude = effect.base_magnitude * cascade_multiplier
			_apply_cascade_effect(effect_id, magnitude, game_state)
			
			triggered.append({
				"effect": effect_id,
				"name": effect.name,
				"magnitude": magnitude,
				"narrative": effect.narrative
			})
			
			emit_signal("cascade_effect_activated", effect.name, magnitude)
	
	active_cascade_effects = triggered
	return triggered

func _apply_cascade_effect(effect_id: int, magnitude: float, game_state: Dictionary):
	"""Apply the specific cascade effect to game state"""
	var effect = CASCADE_EFFECTS[effect_id]
	
	# Apply each effect component
	for effect_key in effect.effects.keys():
		var effect_value = effect.effects[effect_key]
		
		# Handle numeric effects
		if typeof(effect_value) == TYPE_INT or typeof(effect_value) == TYPE_FLOAT:
			var scaled_value = effect_value * (magnitude / effect.base_magnitude)
			_apply_effect_to_game_state(effect_key, scaled_value, game_state)
		# Handle boolean effects
		elif typeof(effect_value) == TYPE_BOOL and effect_value:
			game_state[effect_key] = true

func _apply_effect_to_game_state(effect_key: String, value: float, game_state: Dictionary):
	"""Apply a specific effect to the game state"""
	# Update game state
	if game_state.has(effect_key):
		game_state[effect_key] += value
	else:
		game_state[effect_key] = value
	
	# Update resource manager if applicable
	if resource_manager and effect_key in ["food", "morale", "education", "resistance"]:
		resource_manager.add_resource(effect_key, value)

func attempt_recovery(action_id: String, game_state: Dictionary) -> Dictionary:
	"""Attempt to recover from breakdown using specified action"""
	if not RECOVERY_ACTIONS.has(action_id):
		return {"success": false, "message": "Unknown recovery action"}
	
	var action = RECOVERY_ACTIONS[action_id]
	
	# Check requirements
	if action.has("requires"):
		var requirement = action.requires
		if not game_state.get(requirement, false):
			return {
				"success": false,
				"message": "Requirement not met: " + requirement
			}
	
	# Check costs
	if action.has("cost"):
		for resource in action.cost.keys():
			var cost = action.cost[resource]
			if resource_manager:
				var available = resource_manager.get_resource(resource)
				if available < cost:
					return {
						"success": false,
						"message": "Insufficient " + resource
					}
	
	# Calculate effectiveness based on breakdown level
	var effectiveness = 1.0
	if action.has("effectiveness_at_panic") and current_breakdown_level >= BreakdownType.POPULATION_PANIC:
		effectiveness = action.effectiveness_at_panic
	
	effectiveness /= recovery_difficulty
	
	# Pay costs
	if action.has("cost"):
		for resource in action.cost.keys():
			if resource_manager:
				resource_manager.add_resource(resource, -action.cost[resource])
	
	# Apply recovery
	var recovery_amount = action.morale_recovery * effectiveness
	if resource_manager:
		resource_manager.add_resource("morale", recovery_amount)
	
	# Apply additional effects
	if action.has("cultural_boost"):
		if resource_manager:
			resource_manager.add_resource("cultural_preservation", action.cultural_boost)
	
	if action.has("equality_boost"):
		game_state["equality"] = game_state.get("equality", 50) + action.equality_boost
	
	# Check if breakdown is stabilized
	var new_morale = resource_manager.get_resource("morale") if resource_manager else 50
	var stabilized = new_morale > BREAKDOWN_THRESHOLDS[BreakdownType.MINOR_UNREST]
	
	if stabilized:
		_stabilize_breakdown()
		emit_signal("breakdown_stabilized", action_id)
	
	return {
		"success": true,
		"recovery_amount": recovery_amount,
		"effectiveness": effectiveness,
		"stabilized": stabilized,
		"message": "Recovery action successful"
	}

func _stabilize_breakdown():
	"""Stabilize after successful recovery"""
	current_breakdown_level = -1
	active_cascade_effects.clear()
	
	# Reduce cascade multiplier slightly
	cascade_multiplier = max(1.0, cascade_multiplier - 0.1)
	recovery_difficulty = max(1.0, recovery_difficulty - 0.1)

func process_turn():
	"""Process breakdown effects each turn"""
	time_since_last_breakdown += 1
	
	# Natural recovery over time (very slow)
	if current_breakdown_level < 0 and time_since_last_breakdown > 5:
		cascade_multiplier = max(1.0, cascade_multiplier - 0.02)
		recovery_difficulty = max(1.0, recovery_difficulty - 0.02)

func get_active_cascade_effects() -> Array:
	"""Get currently active cascade effects"""
	return active_cascade_effects

func get_breakdown_status() -> Dictionary:
	"""Get current breakdown status"""
	return {
		"current_level": current_breakdown_level,
		"level_name": _get_breakdown_name(current_breakdown_level),
		"active_effects": active_cascade_effects.size(),
		"cascade_multiplier": cascade_multiplier,
		"recovery_difficulty": recovery_difficulty,
		"time_since_last": time_since_last_breakdown
	}

func get_breakdown_history() -> Array:
	"""Get history of all breakdowns"""
	return breakdown_history

func _get_breakdown_name(breakdown_type: int) -> String:
	match breakdown_type:
		BreakdownType.MINOR_UNREST:
			return "Minor Unrest"
		BreakdownType.CIVIL_DISOBEDIENCE:
			return "Civil Disobedience"
		BreakdownType.MASS_DESPAIR:
			return "Mass Despair"
		BreakdownType.POPULATION_PANIC:
			return "Population Panic"
		BreakdownType.COMPLETE_COLLAPSE:
			return "Complete Collapse"
		_:
			return "Stable"

func get_available_recovery_actions(game_state: Dictionary) -> Array:
	"""Get recovery actions available based on current state"""
	var available = []
	
	for action_id in RECOVERY_ACTIONS.keys():
		var action = RECOVERY_ACTIONS[action_id]
		var can_use = true
		
		# Check requirements
		if action.has("requires"):
			if not game_state.get(action.requires, false):
				can_use = false
		
		# Check costs
		if action.has("cost") and resource_manager:
			for resource in action.cost.keys():
				if resource_manager.get_resource(resource) < action.cost[resource]:
					can_use = false
		
		if can_use:
			available.append({
				"id": action_id,
				"name": action.name,
				"recovery": action.morale_recovery,
				"cost": action.get("cost", {}),
				"requires": action.get("requires", "")
			})
	
	return available

func _on_critical_morale():
	"""Handle critical morale signal from morale stability system"""
	emit_signal("population_panic_event", 3)

func get_cascade_effect_details(effect_id: int) -> Dictionary:
	"""Get details for a specific cascade effect"""
	return CASCADE_EFFECTS.get(effect_id, {})

func reset():
	"""Reset breakdown system"""
	current_breakdown_level = -1
	active_cascade_effects.clear()
	breakdown_history.clear()
	cascade_multiplier = 1.0
	recovery_difficulty = 1.0
	time_since_last_breakdown = 0
