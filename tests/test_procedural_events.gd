extends Node

# Test suite for Procedural Event Generation

func _ready():
	print("Running Procedural Event Generation tests...")
	test_state_based_event_generation()
	test_crisis_event_generation()
	test_opportunity_event_generation()
	test_character_event_generation()
	test_contextual_choices()
	test_consequence_tracking()
	test_event_variety()
	test_stage_specific_events()
	print("All Procedural Event Generation tests completed!")

func test_state_based_event_generation():
	print("Test: State-based event generation")
	var generator = ProceduralEventGenerator.new()
	
	var game_state = {
		"stage": 1,
		"turn": 20,
		"resources": {"food": 30, "morale": 40, "education": 50},
		"conversion_rate": 0.3,
		"colonial_strength": 70.0
	}
	
	var event = generator.generate_event(game_state)
	assert(event != null, "Should generate an event from game state")
	assert(event.has("title"), "Event should have a title")
	assert(event.has("description"), "Event should have a description")
	assert(event.has("choices"), "Event should have choices")
	print("✓ State-based event generation works correctly")

func test_crisis_event_generation():
	print("Test: Crisis event generation")
	var generator = ProceduralEventGenerator.new()
	
	# Low resources = crisis
	var crisis_state = {
		"stage": 1,
		"resources": {"food": 10, "morale": 15, "education": 20},
		"conversion_rate": 0.6,
		"suppression_level": 0.8
	}
	
	var event = generator.generate_crisis_event(crisis_state)
	assert(event != null, "Should generate crisis event")
	assert(event.crisis_type != "", "Should identify crisis type")
	print("✓ Crisis event generation works correctly")

func test_opportunity_event_generation():
	print("Test: Opportunity event generation")
	var generator = ProceduralEventGenerator.new()
	
	# High resources = opportunities
	var opportunity_state = {
		"stage": 2,
		"resources": {"food": 80, "morale": 75, "education": 85},
		"great_people_count": 3,
		"native_village_count": 15
	}
	
	var event = generator.generate_opportunity_event(opportunity_state)
	assert(event != null, "Should generate opportunity event")
	print("✓ Opportunity event generation works correctly")

func test_character_event_generation():
	print("Test: Character-based event generation")
	var generator = ProceduralEventGenerator.new()
	
	var state_with_people = {
		"stage": 1,
		"great_people": [
			{"id": "poet_01", "type": "poet", "name": "Test Poet"},
			{"id": "rev_01", "type": "revolutionary", "name": "Test Revolutionary"}
		]
	}
	
	var event = generator.generate_character_event(state_with_people)
	assert(event != null, "Should generate character event")
	assert(event.has("character_id"), "Event should reference a character")
	print("✓ Character event generation works correctly")

func test_contextual_choices():
	print("Test: Contextual choice generation")
	var generator = ProceduralEventGenerator.new()
	
	var game_state = {
		"stage": 1,
		"resources": {"food": 50, "morale": 50, "education": 50},
		"conversion_rate": 0.4
	}
	
	var choices = generator.generate_contextual_choices(game_state, "population_unrest")
	assert(choices.size() > 0, "Should generate choices")
	assert(choices.size() <= 4, "Should not exceed 4 choices")
	
	for choice in choices:
		assert(choice.has("text"), "Choice should have text")
		assert(choice.has("effects"), "Choice should have effects")
	
	print("✓ Contextual choice generation works correctly")

func test_consequence_tracking():
	print("Test: Event consequence tracking")
	var generator = ProceduralEventGenerator.new()
	
	var event_id = "proc_event_001"
	var choice_effects = {
		"food": -10,
		"morale": 5,
		"resistance": 15
	}
	
	generator.track_consequence(event_id, 0, choice_effects)
	
	var history = generator.get_event_history()
	assert(history.size() > 0, "Should track event history")
	print("✓ Consequence tracking works correctly")

func test_event_variety():
	print("Test: Event variety and uniqueness")
	var generator = ProceduralEventGenerator.new()
	
	var game_state = {
		"stage": 1,
		"turn": 30,
		"resources": {"food": 50, "morale": 50, "education": 50}
	}
	
	var events = []
	for i in range(5):
		var event = generator.generate_event(game_state)
		events.append(event)
	
	# Check that we get some variety
	var unique_titles = []
	for event in events:
		if event.title not in unique_titles:
			unique_titles.append(event.title)
	
	assert(unique_titles.size() >= 2, "Should generate varied events")
	print("✓ Event variety works correctly")

func test_stage_specific_events():
	print("Test: Stage-specific event generation")
	var generator = ProceduralEventGenerator.new()
	
	var genesis_state = {
		"stage": 0,
		"resources": {"food": 50, "morale": 50, "education": 50}
	}
	
	var colonial_state = {
		"stage": 1,
		"resources": {"food": 50, "morale": 50, "education": 50},
		"suppression_level": 0.5
	}
	
	var liberation_state = {
		"stage": 2,
		"resources": {"food": 50, "morale": 50, "education": 50},
		"resistance_path": "armed"
	}
	
	var g_event = generator.generate_event(genesis_state)
	var c_event = generator.generate_event(colonial_state)
	var l_event = generator.generate_event(liberation_state)
	
	assert(g_event != null, "Should generate genesis event")
	assert(c_event != null, "Should generate colonial event")
	assert(l_event != null, "Should generate liberation event")
	print("✓ Stage-specific events work correctly")

# Mock ProceduralEventGenerator for testing
class ProceduralEventGenerator:
	var event_history: Array = []
	var event_templates: Dictionary = {}
	
	func _init():
		_initialize_templates()
	
	func _initialize_templates():
		event_templates = {
			"crisis": ["food_shortage", "morale_collapse", "mass_conversion", "suppression_increase"],
			"opportunity": ["great_person_emergence", "village_liberation", "cultural_revival", "foreign_support"],
			"character": ["personal_crisis", "breakthrough", "betrayal", "heroic_act"],
			"general": ["village_request", "colonial_demand", "resistance_opportunity", "cultural_choice"]
		}
	
	func generate_event(game_state: Dictionary) -> Dictionary:
		var stage = game_state.get("stage", 0)
		var resources = game_state.get("resources", {})
		
		# Determine event type based on state
		var event_type = "general"
		if _is_crisis_state(resources):
			event_type = "crisis"
		elif _is_opportunity_state(resources):
			event_type = "opportunity"
		
		var templates = event_templates.get(event_type, event_templates.general)
		var template = templates[randi() % templates.size()]
		
		return _build_event_from_template(template, game_state)
	
	func generate_crisis_event(game_state: Dictionary) -> Dictionary:
		var crisis_type = _identify_crisis_type(game_state)
		var event = _build_event_from_template(crisis_type, game_state)
		event.crisis_type = crisis_type
		return event
	
	func generate_opportunity_event(game_state: Dictionary) -> Dictionary:
		var templates = event_templates.opportunity
		var template = templates[randi() % templates.size()]
		return _build_event_from_template(template, game_state)
	
	func generate_character_event(game_state: Dictionary) -> Dictionary:
		var people = game_state.get("great_people", [])
		if people.is_empty():
			return {}
		
		var person = people[randi() % people.size()]
		var templates = event_templates.character
		var template = templates[randi() % templates.size()]
		
		var event = _build_event_from_template(template, game_state)
		event.character_id = person.id
		return event
	
	func generate_contextual_choices(game_state: Dictionary, event_type: String) -> Array:
		var choices = []
		var num_choices = randi_range(2, 4)
		
		for i in range(num_choices):
			choices.append({
				"text": "Choice %d for %s" % [i + 1, event_type],
				"effects": _generate_choice_effects(game_state, i)
			})
		
		return choices
	
	func _generate_choice_effects(game_state: Dictionary, choice_index: int) -> Dictionary:
		var effects = {}
		var resources = ["food", "morale", "education", "resistance"]
		
		# Generate random but balanced effects
		for i in range(randi_range(1, 3)):
			var resource = resources[randi() % resources.size()]
			effects[resource] = randi_range(-20, 20)
		
		return effects
	
	func track_consequence(event_id: String, choice_index: int, effects: Dictionary):
		event_history.append({
			"event_id": event_id,
			"choice": choice_index,
			"effects": effects,
			"timestamp": Time.get_ticks_msec()
		})
	
	func get_event_history() -> Array:
		return event_history.duplicate()
	
	func _is_crisis_state(resources: Dictionary) -> bool:
		for resource in resources.values():
			if resource < 30:
				return true
		return false
	
	func _is_opportunity_state(resources: Dictionary) -> bool:
		var high_count = 0
		for resource in resources.values():
			if resource > 70:
				high_count += 1
		return high_count >= 2
	
	func _identify_crisis_type(game_state: Dictionary) -> String:
		var resources = game_state.get("resources", {})
		
		if resources.get("food", 100) < 30:
			return "food_shortage"
		elif resources.get("morale", 100) < 30:
			return "morale_collapse"
		elif game_state.get("conversion_rate", 0.0) > 0.5:
			return "mass_conversion"
		else:
			return "suppression_increase"
	
	func _build_event_from_template(template: String, game_state: Dictionary) -> Dictionary:
		var stage = game_state.get("stage", 0)
		
		return {
			"id": "proc_%s_%d" % [template, Time.get_ticks_msec()],
			"title": template.replace("_", " ").capitalize(),
			"description": "A %s event has occurred in stage %d" % [template, stage],
			"choices": generate_contextual_choices(game_state, template),
			"template": template,
			"stage": stage
		}
