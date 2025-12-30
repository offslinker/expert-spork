extends Node

signal cascade_applied(cascade_data: Dictionary)
signal critical_resource_detected(resource_type: String, value: float)
signal cascade_event_triggered(event: Dictionary)
signal gameplay_modifier_applied(modifier: Dictionary)
signal cascade_chain_reaction(chain: Array)
signal positive_feedback_loop(loop_data: Dictionary)
signal negative_spiral_detected(spiral_data: Dictionary)

var resource_manager: Node = null

# Track cascade history for pattern detection
var cascade_history: Array = []
var active_modifiers: Array = []
var event_cooldowns: Dictionary = {}

# Visible gameplay impact configurations
const VISIBLE_IMPACT_EVENTS = {
	"food_crisis": {
		"threshold": 0.1,
		"cooldown_turns": 5,
		"effects": ["population_exodus", "unrest", "reduced_capacity"]
	},
	"prosperity_boom": {
		"threshold": 0.85,
		"cooldown_turns": 10,
		"effects": ["cultural_flowering", "recruitment_boost", "morale_surge"]
	},
	"education_collapse": {
		"threshold": 0.05,
		"cooldown_turns": 7,
		"effects": ["leadership_crisis", "strategic_limitations", "cultural_stagnation"]
	},
	"enlightenment_era": {
		"threshold": 0.80,
		"cooldown_turns": 15,
		"effects": ["innovation_surge", "great_people_attraction", "resistance_effectiveness"]
	},
	"morale_breakdown": {
		"threshold": 0.2,
		"cooldown_turns": 5,
		"effects": ["desertion_risk", "collaboration_increase", "effectiveness_penalty"]
	},
	"unified_spirit": {
		"threshold": 0.75,
		"cooldown_turns": 8,
		"effects": ["coordination_bonus", "sacrifice_willingness", "enemy_intimidation"]
	}
}

class CascadeModifier:
	var id: String
	var name: String
	var source_resource: String
	var affected_resources: Array = []
	var multiplier: float = 1.0
	var duration: int = 0  # -1 for permanent
	var turns_remaining: int = 0
	var visible_description: String = ""
	var gameplay_effects: Dictionary = {}
	
	func _init(p_id: String, p_name: String):
		id = p_id
		name = p_name
	
	func is_active() -> bool:
		return turns_remaining > 0 or duration == -1
	
	func tick_turn():
		if turns_remaining > 0:
			turns_remaining -= 1

class CascadeEvent:
	var event_id: String
	var resource_trigger: String
	var threshold_value: float
	var description: String
	var gameplay_impact: Dictionary
	var visual_indicators: Array = []
	
	func _init(p_id: String):
		event_id = p_id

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
	"base_effect": 0.7,      # Base points per turn
	"multiplier_scale": 1.8  # How strongly food level affects morale
}

# Morale → Education cascade configuration
const MORALE_TO_EDUCATION = {
	"base_effect": 0.4,
	"multiplier_scale": 1.4
}

# Education → Resistance cascade configuration
const EDUCATION_TO_RESISTANCE = {
	"base_effect": 0.6,
	"multiplier_scale": 1.2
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
	
	# Add visible impact data
	cascade_data["visible_impacts"] = detect_visible_impacts()
	cascade_data["active_modifiers"] = get_active_modifier_count()
	cascade_data["chain_reactions"] = detect_chain_reactions()
	
	# Record in history
	record_cascade_history(cascade_data)
	
	# Check for critical resources
	check_critical_resources()
	
	# Detect and apply feedback loops
	detect_feedback_loops()
	
	# Trigger cascade events
	trigger_cascade_events()
	
	# Update active modifiers
	update_active_modifiers()
	
	# Emit signal with cascade data
	cascade_applied.emit(cascade_data)
	
	print("Cascading effects applied with visible impact: ", cascade_data.visible_impacts)

func calculate_food_to_morale_cascade() -> float:
	var food = resource_manager.get_resource("food")
	var food_percentage = resource_manager.get_resource_percentage("food")
	var multiplier = get_cascade_multiplier("food", food)
	
	var effect = FOOD_TO_MORALE.base_effect * multiplier * FOOD_TO_MORALE.multiplier_scale
	
	# Extra penalty for critical food levels
	if food_percentage < THRESHOLDS.critical:
		effect -= 4.0  # Catastrophic morale loss
	
	return effect

func calculate_morale_to_education_cascade() -> float:
	var morale = resource_manager.get_resource("morale")
	var food = resource_manager.get_resource("food")
	var food_percentage = resource_manager.get_resource_percentage("food")
	var multiplier = get_cascade_multiplier("food", food)
	
	var effect = MORALE_TO_EDUCATION.base_effect * multiplier * MORALE_TO_EDUCATION.multiplier_scale
	
	# Extra penalty for critically low morale
	var morale_percentage = resource_manager.get_resource_percentage("morale")
	if morale_percentage < THRESHOLDS.critical:
		effect -= 1.0
	
	return effect

func calculate_education_to_resistance_cascade() -> float:
	var education = resource_manager.get_resource("education")
	var morale = resource_manager.get_resource("morale")
	var morale_percentage = resource_manager.get_resource_percentage("morale")
	var multiplier = get_cascade_multiplier("morale", morale)
	
	var effect = EDUCATION_TO_RESISTANCE.base_effect * multiplier * EDUCATION_TO_RESISTANCE.multiplier_scale
	
	# Bonus for high education
	var education_percentage = resource_manager.get_resource_percentage("education")
	if education_percentage > THRESHOLDS.high:
		effect += 1.0  # Significant bonus for high education
	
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

func detect_visible_impacts() -> Array:
	var impacts = []
	
	# Check food impact
	var food_pct = resource_manager.get_resource_percentage("food")
	if food_pct < 0.2:
		impacts.append({
			"type": "STARVATION_VISIBLE",
			"description": "Population showing signs of malnutrition",
			"severity": "CRITICAL",
			"gameplay_effect": "reduced_work_capacity"
		})
	elif food_pct > 0.8:
		impacts.append({
			"type": "ABUNDANCE_VISIBLE",
			"description": "Well-fed population working efficiently",
			"severity": "POSITIVE",
			"gameplay_effect": "productivity_bonus"
		})
	
	# Check morale impact
	var morale_pct = resource_manager.get_resource_percentage("morale")
	if morale_pct < 0.25:
		impacts.append({
			"type": "DESPAIR_VISIBLE",
			"description": "Widespread despair and resignation",
			"severity": "CRITICAL",
			"gameplay_effect": "reduced_resistance_recruitment"
		})
	elif morale_pct > 0.75:
		impacts.append({
			"type": "HOPE_VISIBLE",
			"description": "Spirit of defiance spreads",
			"severity": "POSITIVE",
			"gameplay_effect": "increased_effectiveness"
		})
	
	# Check education impact
	var edu_pct = resource_manager.get_resource_percentage("education")
	if edu_pct < 0.2:
		impacts.append({
			"type": "IGNORANCE_VISIBLE",
			"description": "Cultural knowledge being lost",
			"severity": "CRITICAL",
			"gameplay_effect": "limited_strategic_options"
		})
	elif edu_pct > 0.8:
		impacts.append({
			"type": "ENLIGHTENMENT_VISIBLE",
			"description": "Cultural renaissance emerging",
			"severity": "POSITIVE",
			"gameplay_effect": "strategic_depth_unlocked"
		})
	
	# Check for compound effects
	if morale_pct < 0.3 and food_pct < 0.3:
		impacts.append({
			"type": "COMPOUND_CRISIS",
			"description": "Multiple cascading failures",
			"severity": "CATASTROPHIC",
			"gameplay_effect": "death_spiral_risk"
		})
	
	if morale_pct > 0.7 and edu_pct > 0.7:
		impacts.append({
			"type": "COMPOUND_PROSPERITY",
			"description": "Golden age conditions",
			"severity": "EXCEPTIONAL",
			"gameplay_effect": "victory_path_acceleration"
		})
	
	return impacts

func detect_chain_reactions() -> Array:
	var chains = []
	
	# Positive chain: Food → Morale → Education → Resistance
	var food_pct = resource_manager.get_resource_percentage("food")
	var morale_pct = resource_manager.get_resource_percentage("morale")
	var edu_pct = resource_manager.get_resource_percentage("education")
	
	if food_pct > 0.7 and morale_pct > 0.6 and edu_pct > 0.5:
		var chain = {
			"type": "POSITIVE_CHAIN",
			"resources": ["food", "morale", "education"],
			"strength": (food_pct + morale_pct + edu_pct) / 3.0,
			"effect": "All systems reinforcing each other"
		}
		chains.append(chain)
		cascade_chain_reaction.emit([chain])
	
	# Negative chain: Low food → Low morale → Low education
	if food_pct < 0.3 and morale_pct < 0.4 and edu_pct < 0.5:
		var chain = {
			"type": "NEGATIVE_CHAIN",
			"resources": ["food", "morale", "education"],
			"strength": 1.0 - ((food_pct + morale_pct + edu_pct) / 3.0),
			"effect": "Downward spiral in progress"
		}
		chains.append(chain)
		cascade_chain_reaction.emit([chain])
	
	return chains

func detect_feedback_loops():
	var food_pct = resource_manager.get_resource_percentage("food")
	var morale_pct = resource_manager.get_resource_percentage("morale")
	var edu_pct = resource_manager.get_resource_percentage("education")
	
	# Positive feedback loop
	if food_pct > 0.75 and morale_pct > 0.7:
		var loop_data = {
			"type": "VIRTUOUS_CYCLE",
			"strength": (food_pct + morale_pct) / 2.0,
			"amplification": 1.2,
			"description": "High morale increases work efficiency, improving food production"
		}
		apply_feedback_loop_modifier(loop_data, true)
		positive_feedback_loop.emit(loop_data)
	
	# Negative feedback spiral
	if food_pct < 0.25 and morale_pct < 0.3:
		var spiral_data = {
			"type": "DEATH_SPIRAL",
			"strength": 1.0 - ((food_pct + morale_pct) / 2.0),
			"amplification": 0.8,
			"description": "Low food causes despair, reducing productivity further"
		}
		apply_feedback_loop_modifier(spiral_data, false)
		negative_spiral_detected.emit(spiral_data)

func apply_feedback_loop_modifier(loop_data: Dictionary, is_positive: bool):
	var modifier = CascadeModifier.new(
		"feedback_loop_" + str(Time.get_ticks_msec()),
		loop_data.type
	)
	modifier.multiplier = loop_data.amplification
	modifier.duration = 3  # Lasts 3 turns
	modifier.turns_remaining = 3
	modifier.visible_description = loop_data.description
	
	if is_positive:
		modifier.gameplay_effects = {
			"food_production": 1.15,
			"morale_gain": 1.1,
			"effectiveness": 1.1
		}
	else:
		modifier.gameplay_effects = {
			"food_production": 0.85,
			"morale_gain": 0.9,
			"effectiveness": 0.9
		}
	
	active_modifiers.append(modifier)
	gameplay_modifier_applied.emit({
		"modifier": modifier.name,
		"effects": modifier.gameplay_effects
	})

func trigger_cascade_events():
	for event_key in VISIBLE_IMPACT_EVENTS:
		# Check cooldown
		if event_cooldowns.has(event_key) and event_cooldowns[event_key] > 0:
			continue
		
		var event_config = VISIBLE_IMPACT_EVENTS[event_key]
		var should_trigger = false
		var resource_value = 0.0
		
		# Determine which resource to check based on event type
		if "food" in event_key:
			resource_value = resource_manager.get_resource_percentage("food")
		elif "education" in event_key:
			resource_value = resource_manager.get_resource_percentage("education")
		elif "morale" in event_key:
			resource_value = resource_manager.get_resource_percentage("morale")
		
		# Check threshold
		if "crisis" in event_key or "collapse" in event_key or "breakdown" in event_key:
			should_trigger = resource_value < event_config.threshold
		elif "boom" in event_key or "era" in event_key or "spirit" in event_key:
			should_trigger = resource_value > event_config.threshold
		
		if should_trigger:
			trigger_event(event_key, event_config, resource_value)

func trigger_event(event_key: String, config: Dictionary, resource_value: float):
	var event = CascadeEvent.new(event_key)
	event.description = generate_event_description(event_key, resource_value)
	event.gameplay_impact = generate_gameplay_impact(config.effects)
	event.visual_indicators = config.effects.duplicate()
	
	# Set cooldown
	event_cooldowns[event_key] = config.cooldown_turns
	
	cascade_event_triggered.emit({
		"event_id": event_key,
		"description": event.description,
		"impact": event.gameplay_impact,
		"indicators": event.visual_indicators
	})
	
	print("CASCADE EVENT: %s - %s" % [event_key, event.description])

func generate_event_description(event_key: String, value: float) -> String:
	var descriptions = {
		"food_crisis": "Widespread hunger threatens the population. Food stores at %.1f%%" % (value * 100),
		"prosperity_boom": "Abundance brings renewed hope. Resources plentiful at %.1f%%" % (value * 100),
		"education_collapse": "Knowledge and culture degrading rapidly. Education at %.1f%%" % (value * 100),
		"enlightenment_era": "Cultural renaissance underway. Education thriving at %.1f%%" % (value * 100),
		"morale_breakdown": "Despair spreading through the population. Morale at %.1f%%" % (value * 100),
		"unified_spirit": "Unified resistance spirit emerging. Morale soaring at %.1f%%" % (value * 100)
	}
	return descriptions.get(event_key, "Resource cascade event")

func generate_gameplay_impact(effects: Array) -> Dictionary:
	var impact = {}
	
	for effect in effects:
		match effect:
			"population_exodus":
				impact["population_loss"] = -5
			"unrest":
				impact["rebellion_chance"] = 0.2
			"reduced_capacity":
				impact["production_multiplier"] = 0.7
			"cultural_flowering":
				impact["cultural_output"] = 1.5
			"recruitment_boost":
				impact["recruitment_rate"] = 1.3
			"morale_surge":
				impact["morale_per_turn"] = 2
			"leadership_crisis":
				impact["strategy_options"] = 0.6
			"strategic_limitations":
				impact["available_tactics"] = 0.7
			"cultural_stagnation":
				impact["cultural_progress"] = 0.5
			"innovation_surge":
				impact["tech_speed"] = 1.5
			"great_people_attraction":
				impact["great_people_chance"] = 1.4
			"resistance_effectiveness":
				impact["combat_effectiveness"] = 1.2
			"desertion_risk":
				impact["unit_stability"] = 0.8
			"collaboration_increase":
				impact["enemy_intelligence"] = 1.3
			"effectiveness_penalty":
				impact["all_actions"] = 0.85
			"coordination_bonus":
				impact["multi_action_synergy"] = 1.25
			"sacrifice_willingness":
				impact["risky_action_success"] = 1.15
			"enemy_intimidation":
				impact["enemy_morale"] = 0.9
	
	return impact

func update_active_modifiers():
	# Tick down and remove expired modifiers
	var expired_indices = []
	
	for i in range(active_modifiers.size()):
		active_modifiers[i].tick_turn()
		if not active_modifiers[i].is_active():
			expired_indices.append(i)
	
	# Remove in reverse order to maintain indices
	expired_indices.reverse()
	for idx in expired_indices:
		active_modifiers.remove_at(idx)
	
	# Tick down event cooldowns
	for event_key in event_cooldowns.keys():
		if event_cooldowns[event_key] > 0:
			event_cooldowns[event_key] -= 1

func record_cascade_history(cascade_data: Dictionary):
	cascade_history.append({
		"turn": get_tree().get_frame(),
		"data": cascade_data
	})
	
	# Keep only recent history
	if cascade_history.size() > 50:
		cascade_history.remove_at(0)

func get_active_modifier_count() -> int:
	return active_modifiers.size()

func get_active_modifiers() -> Array:
	return active_modifiers.duplicate()

func get_total_gameplay_multiplier(effect_type: String) -> float:
	var total_multiplier = 1.0
	
	for modifier in active_modifiers:
		if modifier.gameplay_effects.has(effect_type):
			total_multiplier *= modifier.gameplay_effects[effect_type]
	
	return total_multiplier

func get_cascade_trend_analysis() -> Dictionary:
	if cascade_history.size() < 5:
		return {"trend": "INSUFFICIENT_DATA"}
	
	var recent = cascade_history.slice(cascade_history.size() - 5, cascade_history.size())
	var food_trend = 0.0
	var morale_trend = 0.0
	var edu_trend = 0.0
	
	# Simple trend calculation
	for i in range(1, recent.size()):
		var prev = recent[i-1].data
		var curr = recent[i].data
		
		if prev.has("food_to_morale") and curr.has("food_to_morale"):
			food_trend += sign(curr.food_to_morale - prev.food_to_morale)
		if prev.has("morale_to_education") and curr.has("morale_to_education"):
			morale_trend += sign(curr.morale_to_education - prev.morale_to_education)
	
	return {
		"trend": "IMPROVING" if (food_trend + morale_trend) > 0 else "DECLINING",
		"food_direction": "UP" if food_trend > 0 else "DOWN",
		"morale_direction": "UP" if morale_trend > 0 else "DOWN",
		"stability": "STABLE" if abs(food_trend) < 2 else "VOLATILE"
	}

func get_visible_impact_summary() -> Dictionary:
	return {
		"active_impacts": detect_visible_impacts().size(),
		"active_modifiers": active_modifiers.size(),
		"recent_events": get_recent_events(3),
		"trend": get_cascade_trend_analysis(),
		"critical_alerts": get_critical_alerts()
	}

func get_recent_events(count: int) -> Array:
	var events = []
	for key in event_cooldowns:
		if event_cooldowns[key] > 0:
			events.append({
				"event": key,
				"cooldown": event_cooldowns[key]
			})
	return events.slice(0, min(count, events.size()))

func get_critical_alerts() -> Array:
	var alerts = []
	var impacts = detect_visible_impacts()
	
	for impact in impacts:
		if impact.severity in ["CRITICAL", "CATASTROPHIC"]:
			alerts.append(impact.description)
	
	return alerts
