extends Node

# Population Stability and Cascading Effects System
# Tracks how resource levels cascade into population behavior, cultural output, and resistance
# Provides clear feedback on how resource management affects gameplay outcomes

signal stability_changed(old_level: int, new_level: int)
signal population_event_triggered(event_type: String, data: Dictionary)
signal capability_modifier_applied(capability: String, modifier: float)
signal death_spiral_warning(severity: int)
signal golden_age_triggered(bonuses: Dictionary)

enum StabilityLevel {
	COLLAPSING,
	UNSTABLE,
	FRAGILE,
	STABLE,
	PROSPEROUS,
	GOLDEN_AGE
}

# Stability thresholds based on combined resource health
const STABILITY_THRESHOLDS = {
	StabilityLevel.GOLDEN_AGE: 85.0,  # Exceptional conditions
	StabilityLevel.PROSPEROUS: 70.0,  # Good conditions
	StabilityLevel.STABLE: 50.0,      # Sustainable
	StabilityLevel.FRAGILE: 35.0,     # Concerning
	StabilityLevel.UNSTABLE: 20.0,    # Critical
	StabilityLevel.COLLAPSING: 0.0    # Emergency
}

# Cascade effects on different capabilities
const CASCADE_EFFECTS = {
	StabilityLevel.GOLDEN_AGE: {
		"cultural_output_multiplier": 2.0,
		"resistance_effectiveness": 1.5,
		"recruitment_rate": 1.8,
		"research_speed": 1.6,
		"morale_regeneration": 3.0,
		"food_production": 1.3,
		"population_growth": 1.5,
		"great_people_chance": 2.5
	},
	StabilityLevel.PROSPEROUS: {
		"cultural_output_multiplier": 1.5,
		"resistance_effectiveness": 1.25,
		"recruitment_rate": 1.4,
		"research_speed": 1.3,
		"morale_regeneration": 1.5,
		"food_production": 1.15,
		"population_growth": 1.2,
		"great_people_chance": 1.5
	},
	StabilityLevel.STABLE: {
		"cultural_output_multiplier": 1.0,
		"resistance_effectiveness": 1.0,
		"recruitment_rate": 1.0,
		"research_speed": 1.0,
		"morale_regeneration": 1.0,
		"food_production": 1.0,
		"population_growth": 1.0,
		"great_people_chance": 1.0
	},
	StabilityLevel.FRAGILE: {
		"cultural_output_multiplier": 0.7,
		"resistance_effectiveness": 0.8,
		"recruitment_rate": 0.6,
		"research_speed": 0.7,
		"morale_regeneration": 0.5,
		"food_production": 0.85,
		"population_growth": 0.5,
		"great_people_chance": 0.6
	},
	StabilityLevel.UNSTABLE: {
		"cultural_output_multiplier": 0.4,
		"resistance_effectiveness": 0.5,
		"recruitment_rate": 0.3,
		"research_speed": 0.4,
		"morale_regeneration": 0.2,
		"food_production": 0.6,
		"population_growth": 0.2,
		"great_people_chance": 0.3
	},
	StabilityLevel.COLLAPSING: {
		"cultural_output_multiplier": 0.1,
		"resistance_effectiveness": 0.2,
		"recruitment_rate": 0.1,
		"research_speed": 0.1,
		"morale_regeneration": 0.05,
		"food_production": 0.3,
		"population_growth": 0.0,
		"great_people_chance": 0.05
	}
}

# Population events that trigger at different stability levels
const POPULATION_EVENTS = {
	"golden_age_festival": {
		"stability_required": StabilityLevel.GOLDEN_AGE,
		"description": "The people spontaneously organize grand celebrations of culture and resistance",
		"effects": {
			"cultural_influence": 50,
			"international_recognition": 30,
			"morale_boost": 20
		}
	},
	"cultural_renaissance": {
		"stability_required": StabilityLevel.PROSPEROUS,
		"description": "Artists and scholars produce exceptional works without prompting",
		"effects": {
			"cultural_output": 30,
			"education_boost": 15
		}
	},
	"volunteer_surge": {
		"stability_required": StabilityLevel.PROSPEROUS,
		"description": "Inspired by prosperity, citizens volunteer for resistance in droves",
		"effects": {
			"resistance_strength": 25,
			"recruitment_bonus": 20
		}
	},
	"brain_drain": {
		"stability_required": StabilityLevel.UNSTABLE,
		"description": "Educated citizens flee to safer regions, taking knowledge with them",
		"effects": {
			"education": -20,
			"cultural_preservation": -15,
			"population_loss": 10
		}
	},
	"mass_desertion": {
		"stability_required": StabilityLevel.UNSTABLE,
		"description": "Resistance fighters abandon posts as conditions deteriorate",
		"effects": {
			"resistance_strength": -30,
			"military_capability": -25
		}
	},
	"cultural_abandonment": {
		"stability_required": StabilityLevel.COLLAPSING,
		"description": "People abandon cultural practices to focus on bare survival",
		"effects": {
			"cultural_preservation": -40,
			"identity_strength": -35,
			"cultural_output": -50
		}
	},
	"total_breakdown": {
		"stability_required": StabilityLevel.COLLAPSING,
		"description": "Social order collapses as desperation takes over",
		"effects": {
			"resistance_strength": -50,
			"morale": -30,
			"population_loss": 20,
			"game_over_risk": 80
		}
	}
}

var resource_manager = null
var current_stability_level: int = StabilityLevel.STABLE
var stability_history: Array = []
var active_capability_modifiers: Dictionary = {}
var triggered_events_this_turn: Array = []
var event_cooldowns: Dictionary = {}
var turns_in_current_stability: int = 0
var death_spiral_counter: int = 0

func _ready():
	await get_tree().process_frame
	resource_manager = get_node_or_null("/root/ResourceManager")
	_initialize_modifiers()

func _initialize_modifiers():
	for capability in CASCADE_EFFECTS[StabilityLevel.STABLE].keys():
		active_capability_modifiers[capability] = 1.0

# Main update function called each turn
func update_population_stability(game_state: Dictionary):
	triggered_events_this_turn.clear()
	
	# Calculate current stability
	var new_stability = _calculate_stability_level()
	
	# Track stability changes
	if new_stability != current_stability_level:
		_handle_stability_change(current_stability_level, new_stability)
		turns_in_current_stability = 0
	else:
		turns_in_current_stability += 1
	
	current_stability_level = new_stability
	
	# Update capability modifiers based on stability
	_update_capability_modifiers()
	
	# Check for stability-triggered events
	_check_population_events()
	
	# Monitor death spiral
	_monitor_death_spiral()
	
	# Record in history
	_record_stability_check()
	
	# Tick down event cooldowns
	_update_event_cooldowns()

# Calculate stability level from resource health
func _calculate_stability_level() -> int:
	if not resource_manager:
		return StabilityLevel.STABLE
	
	# Get resource percentages
	var food = resource_manager.get_resource_percentage("food") * 100.0
	var morale = resource_manager.get_resource_percentage("morale") * 100.0
	var education = resource_manager.get_resource_percentage("education") * 100.0
	
	# Calculate weighted average (food most important, then morale, then education)
	var stability_score = (food * 0.4) + (morale * 0.35) + (education * 0.25)
	
	# Determine stability level
	for level in [
		StabilityLevel.GOLDEN_AGE,
		StabilityLevel.PROSPEROUS,
		StabilityLevel.STABLE,
		StabilityLevel.FRAGILE,
		StabilityLevel.UNSTABLE,
		StabilityLevel.COLLAPSING
	]:
		if stability_score >= STABILITY_THRESHOLDS[level]:
			return level
	
	return StabilityLevel.COLLAPSING

# Handle stability level changes
func _handle_stability_change(old_level: int, new_level: int):
	emit_signal("stability_changed", old_level, new_level)
	
	print("POPULATION STABILITY: %s → %s" % [
		get_stability_name(old_level),
		get_stability_name(new_level)
	])
	
	# Special handling for entering golden age
	if new_level == StabilityLevel.GOLDEN_AGE:
		_trigger_golden_age()
	
	# Warning for entering unstable/collapsing
	if new_level <= StabilityLevel.UNSTABLE and old_level > StabilityLevel.UNSTABLE:
		var severity = 3 if new_level == StabilityLevel.COLLAPSING else 2
		emit_signal("death_spiral_warning", severity)

# Update all capability modifiers based on current stability
func _update_capability_modifiers():
	var effects = CASCADE_EFFECTS[current_stability_level]
	
	for capability in effects.keys():
		var new_modifier = effects[capability]
		var old_modifier = active_capability_modifiers.get(capability, 1.0)
		
		if new_modifier != old_modifier:
			active_capability_modifiers[capability] = new_modifier
			emit_signal("capability_modifier_applied", capability, new_modifier)

# Check and trigger population events
func _check_population_events():
	for event_id in POPULATION_EVENTS.keys():
		# Skip if on cooldown
		if event_cooldowns.get(event_id, 0) > 0:
			continue
		
		var event = POPULATION_EVENTS[event_id]
		
		# Check if stability level matches
		if current_stability_level == event.stability_required:
			# Additional chance check for some events
			if randf() < 0.3:  # 30% chance per turn when conditions met
				_trigger_population_event(event_id, event)

# Trigger a population event
func _trigger_population_event(event_id: String, event: Dictionary):
	triggered_events_this_turn.append(event_id)
	
	var event_data = {
		"id": event_id,
		"description": event.description,
		"effects": event.effects.duplicate(),
		"stability_level": current_stability_level
	}
	
	# Apply effects if resource manager available
	if resource_manager:
		for effect_key in event.effects.keys():
			if effect_key in ["food", "morale", "education", "resistance"]:
				resource_manager.add_resource(effect_key, event.effects[effect_key])
	
	# Set cooldown
	event_cooldowns[event_id] = 10  # 10 turn cooldown
	
	emit_signal("population_event_triggered", event_id, event_data)
	
	print("POPULATION EVENT: %s - %s" % [event_id, event.description])

# Trigger golden age bonuses
func _trigger_golden_age():
	var bonuses = CASCADE_EFFECTS[StabilityLevel.GOLDEN_AGE].duplicate()
	emit_signal("golden_age_triggered", bonuses)
	print("GOLDEN AGE ACHIEVED! All capabilities significantly boosted.")

# Monitor for death spiral conditions
func _monitor_death_spiral():
	if current_stability_level <= StabilityLevel.UNSTABLE:
		death_spiral_counter += 1
		
		if death_spiral_counter >= 5:
			emit_signal("death_spiral_warning", 3)
			print("WARNING: Population in prolonged crisis - death spiral risk!")
	else:
		death_spiral_counter = 0

# Get current modifier for a capability
func get_capability_modifier(capability: String) -> float:
	return active_capability_modifiers.get(capability, 1.0)

# Get all current modifiers
func get_all_modifiers() -> Dictionary:
	return active_capability_modifiers.duplicate()

# Get stability level name
func get_stability_name(level: int = -1) -> String:
	if level == -1:
		level = current_stability_level
	
	match level:
		StabilityLevel.GOLDEN_AGE:
			return "Golden Age"
		StabilityLevel.PROSPEROUS:
			return "Prosperous"
		StabilityLevel.STABLE:
			return "Stable"
		StabilityLevel.FRAGILE:
			return "Fragile"
		StabilityLevel.UNSTABLE:
			return "Unstable"
		StabilityLevel.COLLAPSING:
			return "Collapsing"
		_:
			return "Unknown"

# Get detailed status report
func get_stability_report() -> Dictionary:
	var food_pct = 50.0
	var morale_pct = 50.0
	var edu_pct = 50.0
	
	if resource_manager:
		food_pct = resource_manager.get_resource_percentage("food") * 100.0
		morale_pct = resource_manager.get_resource_percentage("morale") * 100.0
		edu_pct = resource_manager.get_resource_percentage("education") * 100.0
	
	var stability_score = (food_pct * 0.4) + (morale_pct * 0.35) + (edu_pct * 0.25)
	
	return {
		"stability_level": current_stability_level,
		"stability_name": get_stability_name(),
		"stability_score": stability_score,
		"turns_in_level": turns_in_current_stability,
		"death_spiral_risk": death_spiral_counter > 0,
		"death_spiral_turns": death_spiral_counter,
		"resource_breakdown": {
			"food": food_pct,
			"morale": morale_pct,
			"education": edu_pct
		},
		"capability_modifiers": active_capability_modifiers.duplicate(),
		"recent_events": triggered_events_this_turn.duplicate()
	}

# Get impact summary for player
func get_impact_summary() -> Dictionary:
	var modifiers = active_capability_modifiers
	
	return {
		"cultural_output": "%+d%%" % int((modifiers.cultural_output_multiplier - 1.0) * 100),
		"resistance_effectiveness": "%+d%%" % int((modifiers.resistance_effectiveness - 1.0) * 100),
		"recruitment_rate": "%+d%%" % int((modifiers.recruitment_rate - 1.0) * 100),
		"research_speed": "%+d%%" % int((modifiers.research_speed - 1.0) * 100),
		"morale_regeneration": "%+d%%" % int((modifiers.morale_regeneration - 1.0) * 100),
		"food_production": "%+d%%" % int((modifiers.food_production - 1.0) * 100)
	}

# Record stability check in history
func _record_stability_check():
	stability_history.append({
		"turn": get_tree().get_frame(),
		"stability_level": current_stability_level,
		"modifiers": active_capability_modifiers.duplicate(),
		"events": triggered_events_this_turn.duplicate()
	})
	
	# Keep only recent history
	if stability_history.size() > 30:
		stability_history.remove_at(0)

# Update event cooldowns
func _update_event_cooldowns():
	for event_id in event_cooldowns.keys():
		if event_cooldowns[event_id] > 0:
			event_cooldowns[event_id] -= 1

# Get stability trend over time
func get_stability_trend() -> String:
	if stability_history.size() < 3:
		return "INSUFFICIENT_DATA"
	
	var recent = stability_history.slice(stability_history.size() - 3, stability_history.size())
	var trend = 0
	
	for i in range(1, recent.size()):
		trend += recent[i].stability_level - recent[i-1].stability_level
	
	if trend > 0:
		return "IMPROVING"
	elif trend < 0:
		return "DECLINING"
	else:
		return "STABLE"

# Save/Load support
func get_save_state() -> Dictionary:
	return {
		"current_stability_level": current_stability_level,
		"active_capability_modifiers": active_capability_modifiers.duplicate(),
		"event_cooldowns": event_cooldowns.duplicate(),
		"turns_in_current_stability": turns_in_current_stability,
		"death_spiral_counter": death_spiral_counter
	}

func restore_save_state(state: Dictionary):
	current_stability_level = state.get("current_stability_level", StabilityLevel.STABLE)
	active_capability_modifiers = state.get("active_capability_modifiers", {}).duplicate()
	event_cooldowns = state.get("event_cooldowns", {}).duplicate()
	turns_in_current_stability = state.get("turns_in_current_stability", 0)
	death_spiral_counter = state.get("death_spiral_counter", 0)

# Reset for new game
func reset():
	current_stability_level = StabilityLevel.STABLE
	turns_in_current_stability = 0
	death_spiral_counter = 0
	stability_history.clear()
	event_cooldowns.clear()
	_initialize_modifiers()
