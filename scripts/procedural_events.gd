extends Node

signal procedural_event_generated(event_data: Dictionary)
signal event_pool_updated(pool_size: int)

# Event generation based on current game state
# Creates dynamic events that respond to player actions and world state

var event_history: Array = []
var recent_event_types: Array = []
const MAX_RECENT_TYPES = 5

# Event templates organized by category and stage
var event_templates: Dictionary = {
	"crisis": {
		"food_shortage": {
			"stages": [0, 1, 2],
			"condition": func(state): return state.resources.food < 30,
			"severity": "high"
		},
		"morale_collapse": {
			"stages": [1, 2],
			"condition": func(state): return state.resources.morale < 25,
			"severity": "high"
		},
		"mass_conversion": {
			"stages": [1, 2],
			"condition": func(state): return state.conversion_rate > 0.5,
			"severity": "critical"
		},
		"suppression_wave": {
			"stages": [1],
			"condition": func(state): return state.suppression_level > 0.7,
			"severity": "high"
		},
		"great_person_endangered": {
			"stages": [1, 2],
			"condition": func(state): return state.great_people_unprotected > 0,
			"severity": "medium"
		}
	},
	"opportunity": {
		"village_liberation": {
			"stages": [2],
			"condition": func(state): return state.native_village_count > state.colonial_village_count,
			"benefit": "high"
		},
		"cultural_revival": {
			"stages": [1, 2],
			"condition": func(state): return state.identity_strength > 0.7,
			"benefit": "high"
		},
		"foreign_interest": {
			"stages": [1, 2],
			"condition": func(state): return state.resources.education > 70,
			"benefit": "medium"
		},
		"resistance_momentum": {
			"stages": [2],
			"condition": func(state): return state.resources.get("resistance", 0) > 60,
			"benefit": "high"
		}
	},
	"character": {
		"personal_crisis": {
			"stages": [1, 2],
			"condition": func(state): return state.great_people_count > 0,
			"impact": "character_specific"
		},
		"breakthrough": {
			"stages": [0, 1, 2],
			"condition": func(state): return state.great_people_count > 0,
			"impact": "positive"
		},
		"recruitment": {
			"stages": [1, 2],
			"condition": func(state): return state.resources.education > 50,
			"impact": "network_growth"
		}
	},
	"political": {
		"colonial_demand": {
			"stages": [1],
			"condition": func(state): return state.colonial_strength > 60,
			"pressure": "high"
		},
		"village_request": {
			"stages": [0, 1, 2],
			"condition": func(state): return state.total_villages > 0,
			"pressure": "medium"
		},
		"underground_network": {
			"stages": [1, 2],
			"condition": func(state): return state.resources.morale > 50,
			"pressure": "low"
		}
	}
}

var game_manager
var resource_manager
var stage_manager
var great_people_system
var population_conversion
var colonial_centers
var cultural_identity
var event_state_tracker

func _ready():
	print("Procedural Event Generator initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	population_conversion = get_node_or_null("../PopulationConversion")
	colonial_centers = get_node_or_null("../ColonialCenters")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	event_state_tracker = get_node_or_null("../EventStateTracker")

func generate_event(force_type: String = "") -> Dictionary:
	var game_state = _gather_game_state()
	var current_stage = game_state.stage
	
	# Record state snapshot if tracker available
	if event_state_tracker:
		event_state_tracker.record_state_snapshot(game_state)
	
	# Get suggestions from state tracker
	var suggested_type = force_type
	if suggested_type == "" and event_state_tracker:
		var recommended = event_state_tracker.get_recommended_event_type()
		if recommended != "":
			suggested_type = recommended
	
	# Determine what type of event to generate
	var event_type = suggested_type
	if event_type == "":
		event_type = _determine_event_type(game_state)
	
	# Find suitable templates for this type and stage
	var suitable_templates = _find_suitable_templates(event_type, game_state)
	
	if suitable_templates.is_empty():
		print("No suitable templates found for type: ", event_type)
		return {}
	
	# Select a template (avoid recent duplicates)
	var template_key = _select_template(suitable_templates)
	var template = suitable_templates[template_key]
	
	# Generate the event from template
	var event = _build_event_from_template(template_key, template, game_state)
	
	# Track for variety
	_track_event_generation(template_key)
	
	procedural_event_generated.emit(event)
	return event

func generate_crisis_event(game_state: Dictionary = {}) -> Dictionary:
	if game_state.is_empty():
		game_state = _gather_game_state()
	
	var crisis_type = _identify_crisis_type(game_state)
	var template = event_templates.crisis.get(crisis_type, {})
	
	if template.is_empty():
		return {}
	
	var event = _build_event_from_template(crisis_type, template, game_state)
	event.crisis_type = crisis_type
	event.is_crisis = true
	
	return event

func generate_opportunity_event(game_state: Dictionary = {}) -> Dictionary:
	if game_state.is_empty():
		game_state = _gather_game_state()
	
	var opportunities = _find_suitable_templates("opportunity", game_state)
	if opportunities.is_empty():
		return {}
	
	var opp_key = opportunities.keys()[randi() % opportunities.size()]
	var template = opportunities[opp_key]
	
	var event = _build_event_from_template(opp_key, template, game_state)
	event.is_opportunity = true
	
	return event

func generate_character_event(game_state: Dictionary = {}) -> Dictionary:
	if game_state.is_empty():
		game_state = _gather_game_state()
	
	if game_state.great_people_count == 0:
		return {}
	
	var characters = _find_suitable_templates("character", game_state)
	if characters.is_empty():
		return {}
	
	var char_key = characters.keys()[randi() % characters.size()]
	var template = characters[char_key]
	
	# Pick a specific character
	var character = _select_random_character(game_state)
	
	var event = _build_event_from_template(char_key, template, game_state)
	event.character_id = character.get("id", "")
	event.character_name = character.get("name", "Unknown")
	event.character_type = character.get("type", "")
	
	return event

func _gather_game_state() -> Dictionary:
	var state = {
		"stage": 0,
		"turn": 0,
		"resources": {"food": 50, "morale": 50, "education": 50},
		"great_people_count": 0,
		"great_people_unprotected": 0,
		"total_villages": 0,
		"native_village_count": 0,
		"colonial_village_count": 0,
		"conversion_rate": 0.0,
		"colonial_strength": 0.0,
		"suppression_level": 0.0,
		"identity_strength": 1.0
	}
	
	if stage_manager:
		state.stage = stage_manager.get_current_stage()
	
	if game_manager:
		state.turn = game_manager.current_turn
	
	if resource_manager:
		state.resources.food = resource_manager.get_resource("food")
		state.resources.morale = resource_manager.get_resource("morale")
		state.resources.education = resource_manager.get_resource("education")
		state.resources["resistance"] = resource_manager.get_resource("resistance")
	
	if great_people_system:
		state.great_people_count = great_people_system.get_emerged_people().size()
	
	if population_conversion:
		var stats = population_conversion.get_conversion_statistics()
		state.total_villages = stats.total_villages
		state.native_village_count = stats.native_villages
		state.colonial_village_count = stats.colonial_villages
		state.conversion_rate = stats.conversion_rate / 100.0
	
	if colonial_centers:
		var centers = colonial_centers.get_all_centers()
		if not centers.is_empty():
			var total_strength = 0.0
			for center in centers:
				total_strength += center.strength
			state.colonial_strength = total_strength / centers.size()
	
	if cultural_identity:
		state.identity_strength = cultural_identity.identity_strength
	
	return state

func _determine_event_type(game_state: Dictionary) -> String:
	# Crisis events take priority
	if _is_crisis_state(game_state):
		return "crisis"
	
	# Opportunity events when things are going well
	if _is_opportunity_state(game_state):
		if randf() < 0.6:  # 60% chance
			return "opportunity"
	
	# Character events if we have great people
	if game_state.great_people_count > 0 and randf() < 0.3:
		return "character"
	
	# Default to political/general events
	return "political"

func _is_crisis_state(game_state: Dictionary) -> bool:
	var resources = game_state.resources
	
	# Any critical resource below 30
	if resources.food < 30 or resources.morale < 25:
		return true
	
	# High conversion rate
	if game_state.conversion_rate > 0.5:
		return true
	
	# High suppression
	if game_state.suppression_level > 0.7:
		return true
	
	return false

func _is_opportunity_state(game_state: Dictionary) -> bool:
	var resources = game_state.resources
	
	# Multiple resources above 70
	var high_count = 0
	for resource in resources.values():
		if resource > 70:
			high_count += 1
	
	return high_count >= 2 or game_state.identity_strength > 0.8

func _identify_crisis_type(game_state: Dictionary) -> String:
	var resources = game_state.resources
	
	if resources.food < 30:
		return "food_shortage"
	elif resources.morale < 25:
		return "morale_collapse"
	elif game_state.conversion_rate > 0.5:
		return "mass_conversion"
	elif game_state.suppression_level > 0.7:
		return "suppression_wave"
	elif game_state.great_people_unprotected > 0:
		return "great_person_endangered"
	
	return "food_shortage"  # Default

func _find_suitable_templates(event_type: String, game_state: Dictionary) -> Dictionary:
	var suitable = {}
	var templates = event_templates.get(event_type, {})
	var current_stage = game_state.stage
	
	for template_key in templates:
		var template = templates[template_key]
		
		# Check if template is for current stage
		if not current_stage in template.stages:
			continue
		
		# Check condition if present
		if template.has("condition"):
			var condition_func = template.condition
			if not condition_func.call(game_state):
				continue
		
		suitable[template_key] = template
	
	return suitable

func _select_template(templates: Dictionary) -> String:
	# Get avoidance list from state tracker if available
	var avoid_list = []
	if event_state_tracker:
		avoid_list = event_state_tracker.get_template_avoidance_list()
	else:
		# Fallback to recent types
		avoid_list = recent_event_types
	
	# Avoid templates on avoidance list
	var available = []
	for key in templates:
		if key not in avoid_list:
			available.append(key)
	
	# If all are recent, just pick any
	if available.is_empty():
		available = templates.keys()
	
	return available[randi() % available.size()]

func _select_random_character(game_state: Dictionary) -> Dictionary:
	if not great_people_system:
		return {}
	
	var emerged = great_people_system.get_emerged_people()
	if emerged.is_empty():
		return {}
	
	var person_id = emerged[randi() % emerged.size()]
	var person = great_people_system.get_person(person_id)
	
	return {
		"id": person_id,
		"name": person.name,
		"type": person.type
	}

func _build_event_from_template(template_key: String, template: Dictionary, game_state: Dictionary) -> Dictionary:
	var event_id = "proc_%s_%d" % [template_key, Time.get_ticks_msec()]
	
	# Determine event type/tags
	var tags = []
	for template_type in event_templates:
		if template_key in event_templates[template_type]:
			tags.append(template_type)
			break
	
	var event = {
		"id": event_id,
		"title": _generate_title(template_key, game_state),
		"description": _generate_description(template_key, template, game_state),
		"choices": generate_contextual_choices(game_state, template_key, template),
		"template": template_key,
		"stage": game_state.stage,
		"turn_generated": game_state.turn,
		"tags": tags
	}
	
	return event

func _generate_title(template_key: String, game_state: Dictionary) -> String:
	var base_title = template_key.replace("_", " ").capitalize()
	
	# Add context based on stage
	match game_state.stage:
		0:
			return "Genesis: " + base_title
		1:
			return "Colonial Crisis: " + base_title if "crisis" in template_key else "Colonial Event: " + base_title
		2:
			return "Liberation: " + base_title
	
	return base_title

func _generate_description(template_key: String, template: Dictionary, game_state: Dictionary) -> String:
	# Context-aware descriptions
	var desc = ""
	
	match template_key:
		"food_shortage":
			desc = "Food reserves have fallen to critical levels (%d). Villages are struggling to feed their people." % game_state.resources.food
		"morale_collapse":
			desc = "Morale among the people has plummeted (%d). Despair spreads through the villages." % game_state.resources.morale
		"mass_conversion":
			desc = "Colonial influence is overwhelming. %.0f%% of villages show loyalty to colonial powers." % (game_state.conversion_rate * 100)
		"village_liberation":
			desc = "With %d villages loyal to the native cause, an opportunity for liberation presents itself." % game_state.native_village_count
		"cultural_revival":
			desc = "Cultural identity remains strong at %.0f%%. The people's spirit endures." % (game_state.identity_strength * 100)
		_:
			desc = "A %s situation has developed that requires your attention." % template_key.replace("_", " ")
	
	return desc

func generate_contextual_choices(game_state: Dictionary, template_key: String, template: Dictionary) -> Array:
	var choices = []
	var num_choices = randi_range(2, 3)
	
	# Generate choices based on template and game state
	match template_key:
		"food_shortage":
			choices = [
				{"text": "Ration food strictly (-10 morale, stabilize food)", "effects": {"morale": -10, "food": 5}},
				{"text": "Request aid from villages (-5 food each village, +15 food)", "effects": {"food": 15, "morale": -5}},
				{"text": "Organize hunting parties (-10 education, +20 food)", "effects": {"food": 20, "education": -10}}
			]
		"morale_collapse":
			choices = [
				{"text": "Hold cultural gathering (+15 morale, -5 suppression risk)", "effects": {"morale": 15, "suppression_risk": 5}},
				{"text": "Distribute resources (-15 food, +20 morale)", "effects": {"food": -15, "morale": 20}},
				{"text": "Tell stories of hope (+10 morale, +5 education)", "effects": {"morale": 10, "education": 5}}
			]
		_:
			# Generic choices
			for i in range(num_choices):
				choices.append({
					"text": "Option %d" % (i + 1),
					"effects": _generate_choice_effects(game_state, i)
				})
	
	return choices

func _generate_choice_effects(game_state: Dictionary, choice_index: int) -> Dictionary:
	var effects = {}
	var resources = ["food", "morale", "education"]
	
	# Generate 1-3 effects
	for i in range(randi_range(1, 3)):
		var resource = resources[randi() % resources.size()]
		if resource not in effects:  # Avoid duplicates
			effects[resource] = randi_range(-15, 15)
	
	return effects

func _track_event_generation(template_key: String):
	recent_event_types.append(template_key)
	
	# Keep only recent ones
	if recent_event_types.size() > MAX_RECENT_TYPES:
		recent_event_types.pop_front()

func track_consequence(event_id: String, choice_index: int, effects: Dictionary):
	event_history.append({
		"event_id": event_id,
		"choice": choice_index,
		"effects": effects,
		"turn": game_manager.current_turn if game_manager else 0
	})
	
	# Also track in state tracker if available
	if event_state_tracker:
		# Find the event data by ID
		var event_data = {}
		for template_type in event_templates:
			for template_key in event_templates[template_type]:
				var full_key = "proc_%s" % template_key
				if event_id.begins_with(full_key):
					event_data = {
						"id": event_id,
						"template": template_key,
						"stage": stage_manager.get_current_stage() if stage_manager else 0,
						"turn_generated": game_manager.current_turn if game_manager else 0,
						"tags": [template_type]
					}
					break
		
		if not event_data.is_empty():
			event_state_tracker.record_event(event_data, choice_index, effects)

func get_event_history() -> Array:
	return event_history.duplicate()

func get_recent_event_types() -> Array:
	return recent_event_types.duplicate()
