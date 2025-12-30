extends Node

# Collapse Prevention System for Stage 3
# Prevents total game-over by providing emergency recovery options
# Triggers when multiple resources hit critical levels simultaneously

signal collapse_warning_triggered(warning_level: int, resources_critical: Array)
signal emergency_option_available(option_data: Dictionary)
signal emergency_action_taken(action_id: String, consequences: Dictionary)
signal collapse_averted(recovery_actions: Array)
signal collapse_imminent(turns_until_collapse: int)
signal last_resort_activated(action_type: String)

enum CollapseLevel {
	STABLE,
	WARNING,
	DANGER,
	CRITICAL,
	IMMINENT
}

enum EmergencyActionType {
	EXTERNAL_AID,
	DESPERATE_APPEAL,
	LAST_HARVEST,
	MORALE_SACRIFICE,
	KNOWLEDGE_BARGAIN,
	POPULATION_EXODUS
}

# Collapse thresholds - multiple resources must be this low
const COLLAPSE_THRESHOLDS = {
	CollapseLevel.WARNING: {
		"critical_resources": 1,  # 1 resource below 15%
		"average_resources": 30.0  # Average of all resources below 30%
	},
	CollapseLevel.DANGER: {
		"critical_resources": 2,  # 2 resources below 15%
		"average_resources": 25.0
	},
	CollapseLevel.CRITICAL: {
		"critical_resources": 2,  # 2 resources below 10%
		"average_resources": 20.0
	},
	CollapseLevel.IMMINENT: {
		"critical_resources": 3,  # 3 resources below 10%
		"average_resources": 15.0
	}
}

# Emergency actions that can prevent collapse
const EMERGENCY_ACTIONS = {
	"foreign_aid_request": {
		"name": "Request Foreign Humanitarian Aid",
		"description": "Appeal to international community for emergency aid. Brings immediate resources but creates dependency.",
		"type": EmergencyActionType.EXTERNAL_AID,
		"available_at": CollapseLevel.DANGER,
		"cooldown_turns": 20,
		"uses_allowed": 2,  # Can only use twice per game
		"immediate_effects": {
			"food": 40,
			"morale": 15,
			"foreign_dependency": 25
		},
		"long_term_consequences": {
			"sovereignty_loss": 15,
			"international_debt": 30,
			"aid_dependency": 20,
			"colonial_leverage": 25
		},
		"narrative": "International aid arrives with strings attached. Your people eat, but your independence becomes more complex.",
		"recovery_power": 40
	},
	"desperate_international_appeal": {
		"name": "Broadcast Desperate International Appeal",
		"description": "Publicize your suffering to generate global sympathy and pressure. Risky - may invite intervention.",
		"type": EmergencyActionType.DESPERATE_APPEAL,
		"available_at": CollapseLevel.CRITICAL,
		"cooldown_turns": 15,
		"uses_allowed": 3,
		"immediate_effects": {
			"international_attention": 50,
			"foreign_support": 30,
			"morale": -10,  # Shame at needing help
			"colonial_embarrassment": 40
		},
		"long_term_consequences": {
			"global_recognition": 35,
			"potential_intervention": 25,
			"victim_narrative": 20
		},
		"narrative": "The world sees your suffering. Help may come, but so might unwanted attention.",
		"recovery_power": 30
	},
	"emergency_harvest_acceleration": {
		"name": "Emergency Harvest - All Hands",
		"description": "Pull everyone including resistance fighters to emergency food production. Military operations pause.",
		"type": EmergencyActionType.LAST_HARVEST,
		"available_at": CollapseLevel.DANGER,
		"cooldown_turns": 10,
		"uses_allowed": -1,  # Unlimited but with cooldown
		"immediate_effects": {
			"food": 35,
			"resistance_strength": -25,
			"military_momentum": -30,
			"population_survival": 20
		},
		"long_term_consequences": {
			"lost_military_opportunity": 20,
			"short_term_survival": 30,
			"enemy_recovery": 15
		},
		"narrative": "Guns are set aside for plows. Immediate survival takes precedence over resistance.",
		"recovery_power": 35
	},
	"morale_stabilization_campaign": {
		"name": "Emergency Morale Stabilization",
		"description": "Spend precious food on cultural celebration to prevent total despair. A calculated gamble.",
		"type": EmergencyActionType.MORALE_SACRIFICE,
		"available_at": CollapseLevel.CRITICAL,
		"cooldown_turns": 8,
		"uses_allowed": -1,
		"immediate_effects": {
			"morale": 40,
			"food": -25,
			"cultural_vitality": 30,
			"unity": 20
		},
		"long_term_consequences": {
			"cultural_resilience": 25,
			"resource_gamble": 30
		},
		"narrative": "Food becomes feast, scarcity becomes celebration. A desperate bet that spirit matters more than supplies.",
		"recovery_power": 25
	},
	"knowledge_for_resources_deal": {
		"name": "Trade Cultural Knowledge for Resources",
		"description": "Sell access to cultural sites or knowledge to foreigners for emergency resources. A Faustian bargain.",
		"type": EmergencyActionType.KNOWLEDGE_BARGAIN,
		"available_at": CollapseLevel.CRITICAL,
		"cooldown_turns": 25,
		"uses_allowed": 2,
		"immediate_effects": {
			"food": 30,
			"education": -15,
			"cultural_preservation": -20,
			"foreign_currency": 40
		},
		"long_term_consequences": {
			"cultural_commodification": 35,
			"identity_erosion": 25,
			"economic_survival": 30,
			"soul_sold": 40
		},
		"narrative": "Sacred sites become tourist destinations. Traditions become commodities. Survival has a price.",
		"recovery_power": 35
	},
	"controlled_population_relocation": {
		"name": "Organize Emergency Emigration",
		"description": "Help population emigrate to safer regions. Reduces pressure but loses people and culture.",
		"type": EmergencyActionType.POPULATION_EXODUS,
		"available_at": CollapseLevel.IMMINENT,
		"cooldown_turns": 30,
		"uses_allowed": 1,
		"immediate_effects": {
			"population_loss": 30,
			"food_pressure": -40,
			"resistance_strength": -35,
			"morale": -20,
			"diaspora_created": 30
		},
		"long_term_consequences": {
			"demographic_collapse": 50,
			"diaspora_support": 25,
			"homeland_depopulation": 60,
			"cultural_dispersal": 40
		},
		"narrative": "Families leave in organized waves. Pressure eases on those who remain, but the homeland empties.",
		"recovery_power": 50
	},
	"total_austerity_measures": {
		"name": "Implement Draconian Rationing",
		"description": "Extreme resource rationing and martial law to stretch supplies. Authoritarian but effective.",
		"type": EmergencyActionType.MORALE_SACRIFICE,
		"available_at": CollapseLevel.DANGER,
		"cooldown_turns": 12,
		"uses_allowed": -1,
		"immediate_effects": {
			"food_efficiency": 25,
			"resource_conservation": 30,
			"morale": -25,
			"freedom": -30,
			"survival_time": 20
		},
		"long_term_consequences": {
			"authoritarian_tendencies": 35,
			"survival_extension": 30,
			"popular_resentment": 25
		},
		"narrative": "Every grain counted, every movement controlled. People survive, but freedom suffocates.",
		"recovery_power": 30
	}
}

var resource_manager = null
var current_collapse_level: int = CollapseLevel.STABLE
var emergency_actions_used: Dictionary = {}  # Track uses of limited actions
var action_cooldowns: Dictionary = {}  # Track cooldowns
var turns_at_collapse_level: int = 0
var collapse_history: Array = []
var warnings_issued: int = 0

func _ready():
	# Find resource manager
	await get_tree().process_frame
	resource_manager = get_node_or_null("/root/ResourceManager")
	
	_initialize_tracking()

func _initialize_tracking():
	for action_id in EMERGENCY_ACTIONS.keys():
		emergency_actions_used[action_id] = 0
		action_cooldowns[action_id] = 0

# Main function called each turn to check collapse status
func check_collapse_status(game_state: Dictionary):
	var resources = _extract_resources(game_state)
	var new_collapse_level = _calculate_collapse_level(resources)
	
	# Track time at danger level
	if new_collapse_level >= CollapseLevel.DANGER:
		turns_at_collapse_level += 1
	else:
		turns_at_collapse_level = 0
	
	# Level changed - emit warnings
	if new_collapse_level != current_collapse_level:
		_handle_collapse_level_change(current_collapse_level, new_collapse_level, resources)
	
	current_collapse_level = new_collapse_level
	
	# Check for imminent collapse
	if current_collapse_level == CollapseLevel.IMMINENT:
		var turns_until = _calculate_turns_until_collapse(resources)
		emit_signal("collapse_imminent", turns_until)
	
	# Tick down cooldowns
	_update_cooldowns()
	
	# Record in history
	_record_collapse_check(resources, new_collapse_level)
	
	return new_collapse_level

# Calculate current collapse level based on resources
func _calculate_collapse_level(resources: Dictionary) -> int:
	var critical_count = 0
	var total_percentage = 0.0
	var resource_count = 0
	
	for resource_name in resources.keys():
		var percentage = resources[resource_name]
		total_percentage += percentage
		resource_count += 1
		
		if percentage < 10.0:
			critical_count += 1
	
	var average = total_percentage / resource_count if resource_count > 0 else 50.0
	
	# Check imminent collapse
	var imminent_threshold = COLLAPSE_THRESHOLDS[CollapseLevel.IMMINENT]
	if critical_count >= imminent_threshold.critical_resources and average < imminent_threshold.average_resources:
		return CollapseLevel.IMMINENT
	
	# Check critical
	var critical_threshold = COLLAPSE_THRESHOLDS[CollapseLevel.CRITICAL]
	if critical_count >= critical_threshold.critical_resources and average < critical_threshold.average_resources:
		return CollapseLevel.CRITICAL
	
	# Check danger
	var danger_threshold = COLLAPSE_THRESHOLDS[CollapseLevel.DANGER]
	if critical_count >= danger_threshold.critical_resources and average < danger_threshold.average_resources:
		return CollapseLevel.DANGER
	
	# Check warning
	var warning_threshold = COLLAPSE_THRESHOLDS[CollapseLevel.WARNING]
	if critical_count >= warning_threshold.critical_resources or average < warning_threshold.average_resources:
		return CollapseLevel.WARNING
	
	return CollapseLevel.STABLE

# Extract resource percentages from game state
func _extract_resources(game_state: Dictionary) -> Dictionary:
	var resources = {}
	
	if resource_manager:
		resources["food"] = resource_manager.get_resource_percentage("food") * 100.0
		resources["morale"] = resource_manager.get_resource_percentage("morale") * 100.0
		resources["education"] = resource_manager.get_resource_percentage("education") * 100.0
		resources["resistance"] = resource_manager.get_resource_percentage("resistance") * 100.0
	else:
		# Fallback to game_state values
		for key in ["food", "morale", "education", "resistance"]:
			resources[key] = game_state.get(key, 50.0)
	
	return resources

# Handle collapse level changes
func _handle_collapse_level_change(old_level: int, new_level: int, resources: Dictionary):
	var critical_resources = _get_critical_resources(resources)
	
	emit_signal("collapse_warning_triggered", new_level, critical_resources)
	warnings_issued += 1
	
	# Check for available emergency options
	var available_actions = get_available_emergency_actions(new_level)
	for action in available_actions:
		emit_signal("emergency_option_available", action)
	
	print("COLLAPSE WARNING: Level changed from %d to %d" % [old_level, new_level])
	print("Critical resources: ", critical_resources)

# Get list of critical resources
func _get_critical_resources(resources: Dictionary) -> Array:
	var critical = []
	for resource_name in resources.keys():
		if resources[resource_name] < 15.0:
			critical.append(resource_name)
	return critical

# Get available emergency actions for current collapse level
func get_available_emergency_actions(collapse_level: int = -1) -> Array:
	if collapse_level == -1:
		collapse_level = current_collapse_level
	
	var available = []
	
	for action_id in EMERGENCY_ACTIONS.keys():
		var action = EMERGENCY_ACTIONS[action_id]
		
		# Check if collapse level is high enough
		if collapse_level < action.available_at:
			continue
		
		# Check if on cooldown
		if action_cooldowns.get(action_id, 0) > 0:
			continue
		
		# Check if uses exhausted
		if action.uses_allowed > 0:
			if emergency_actions_used.get(action_id, 0) >= action.uses_allowed:
				continue
		
		var action_data = action.duplicate(true)
		action_data["id"] = action_id
		action_data["uses_remaining"] = action.uses_allowed - emergency_actions_used.get(action_id, 0) if action.uses_allowed > 0 else -1
		available.append(action_data)
	
	return available

# Execute an emergency action
func execute_emergency_action(action_id: String, game_state: Dictionary) -> Dictionary:
	if not EMERGENCY_ACTIONS.has(action_id):
		return {"error": "Unknown emergency action"}
	
	# Check if available
	var available_actions = get_available_emergency_actions()
	var is_available = false
	for action in available_actions:
		if action.id == action_id:
			is_available = true
			break
	
	if not is_available:
		return {"error": "Emergency action not available"}
	
	var action = EMERGENCY_ACTIONS[action_id]
	
	# Apply immediate effects
	var effects_applied = {}
	if resource_manager:
		for effect_key in action.immediate_effects.keys():
			var effect_value = action.immediate_effects[effect_key]
			
			# Handle resource effects
			if effect_key in ["food", "morale", "education", "resistance"]:
				resource_manager.add_resource(effect_key, effect_value)
				effects_applied[effect_key] = effect_value
			else:
				# Store other effects in game state
				effects_applied[effect_key] = effect_value
	
	# Record usage
	emergency_actions_used[action_id] = emergency_actions_used.get(action_id, 0) + 1
	action_cooldowns[action_id] = action.cooldown_turns
	
	# Build result
	var result = {
		"action_id": action_id,
		"action_name": action.name,
		"immediate_effects": effects_applied,
		"long_term_consequences": action.long_term_consequences,
		"narrative": action.narrative,
		"recovery_power": action.recovery_power
	}
	
	emit_signal("emergency_action_taken", action_id, result)
	
	# Check if collapse was averted
	var new_level = check_collapse_status(game_state)
	if new_level < CollapseLevel.CRITICAL and current_collapse_level >= CollapseLevel.CRITICAL:
		emit_signal("collapse_averted", [action_id])
	
	# Emit last resort signal for severe actions
	if action.available_at >= CollapseLevel.CRITICAL:
		emit_signal("last_resort_activated", action.type)
	
	return result

# Calculate turns until total collapse
func _calculate_turns_until_collapse(resources: Dictionary) -> int:
	# Simple projection based on current resource depletion rates
	var min_turns = 999
	
	for resource_name in resources.keys():
		var current = resources[resource_name]
		if current > 0 and current < 20.0:
			# Assume average depletion of 2% per turn if at critical levels
			var turns_to_zero = int(current / 2.0)
			min_turns = min(min_turns, turns_to_zero)
	
	return max(1, min_turns)

# Update action cooldowns
func _update_cooldowns():
	for action_id in action_cooldowns.keys():
		if action_cooldowns[action_id] > 0:
			action_cooldowns[action_id] -= 1

# Record collapse check in history
func _record_collapse_check(resources: Dictionary, level: int):
	collapse_history.append({
		"turn": get_tree().get_frame(),
		"resources": resources.duplicate(),
		"collapse_level": level,
		"actions_available": get_available_emergency_actions(level).size()
	})
	
	# Keep only recent history
	if collapse_history.size() > 30:
		collapse_history.remove_at(0)

# Get collapse level name
func get_collapse_level_name(level: int = -1) -> String:
	if level == -1:
		level = current_collapse_level
	
	match level:
		CollapseLevel.STABLE:
			return "Stable"
		CollapseLevel.WARNING:
			return "Warning"
		CollapseLevel.DANGER:
			return "Danger"
		CollapseLevel.CRITICAL:
			return "Critical"
		CollapseLevel.IMMINENT:
			return "Imminent Collapse"
		_:
			return "Unknown"

# Get detailed status report
func get_collapse_status_report(game_state: Dictionary) -> Dictionary:
	var resources = _extract_resources(game_state)
	var critical_resources = _get_critical_resources(resources)
	var available_actions = get_available_emergency_actions()
	
	return {
		"collapse_level": current_collapse_level,
		"level_name": get_collapse_level_name(),
		"critical_resources": critical_resources,
		"turns_at_danger": turns_at_collapse_level,
		"available_emergency_actions": available_actions.size(),
		"warnings_issued": warnings_issued,
		"can_prevent_collapse": available_actions.size() > 0,
		"recommended_action": _get_recommended_action(available_actions, resources)
	}

# Get AI recommendation for emergency action
func _get_recommended_action(available_actions: Array, resources: Dictionary) -> String:
	if available_actions.is_empty():
		return "none"
	
	# Prioritize by recovery power and resource needs
	var best_action = null
	var best_score = -999
	
	for action in available_actions:
		var score = action.recovery_power
		
		# Bonus for matching critical resource needs
		for resource_name in resources.keys():
			if resources[resource_name] < 15.0:
				if action.immediate_effects.has(resource_name):
					if action.immediate_effects[resource_name] > 0:
						score += 20
		
		# Penalty for severe consequences
		if action.long_term_consequences.has("sovereignty_loss"):
			score -= action.long_term_consequences.sovereignty_loss / 2.0
		
		if score > best_score:
			best_score = score
			best_action = action.id
	
	return best_action if best_action else "none"

# Get statistics about emergency action usage
func get_emergency_action_stats() -> Dictionary:
	return {
		"actions_taken": _count_total_actions_taken(),
		"actions_by_type": emergency_actions_used.duplicate(),
		"most_used_action": _get_most_used_action(),
		"last_resort_count": _count_last_resort_actions()
	}

func _count_total_actions_taken() -> int:
	var total = 0
	for count in emergency_actions_used.values():
		total += count
	return total

func _get_most_used_action() -> String:
	var max_uses = 0
	var most_used = "none"
	
	for action_id in emergency_actions_used.keys():
		if emergency_actions_used[action_id] > max_uses:
			max_uses = emergency_actions_used[action_id]
			most_used = action_id
	
	return most_used

func _count_last_resort_actions() -> int:
	var count = 0
	for action_id in emergency_actions_used.keys():
		var action = EMERGENCY_ACTIONS[action_id]
		if action.available_at >= CollapseLevel.CRITICAL:
			count += emergency_actions_used[action_id]
	return count

# Save/Load support
func get_save_state() -> Dictionary:
	return {
		"current_collapse_level": current_collapse_level,
		"emergency_actions_used": emergency_actions_used.duplicate(),
		"action_cooldowns": action_cooldowns.duplicate(),
		"turns_at_collapse_level": turns_at_collapse_level,
		"warnings_issued": warnings_issued
	}

func restore_save_state(state: Dictionary):
	current_collapse_level = state.get("current_collapse_level", CollapseLevel.STABLE)
	emergency_actions_used = state.get("emergency_actions_used", {}).duplicate()
	action_cooldowns = state.get("action_cooldowns", {}).duplicate()
	turns_at_collapse_level = state.get("turns_at_collapse_level", 0)
	warnings_issued = state.get("warnings_issued", 0)

# Reset system for new game
func reset():
	current_collapse_level = CollapseLevel.STABLE
	turns_at_collapse_level = 0
	warnings_issued = 0
	collapse_history.clear()
	_initialize_tracking()
