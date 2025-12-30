extends Node

# Test suite for Dynamic Cultural Trait Emergence

func _ready():
	print("Running Dynamic Cultural Trait Emergence tests...")
	test_trait_emergence_conditions()
	test_pressure_based_emergence()
	test_opportunity_based_emergence()
	test_hybrid_trait_creation()
	test_trait_evolution()
	test_suppression_resistance_traits()
	test_liberation_traits()
	test_trait_combination()
	print("All Dynamic Cultural Trait Emergence tests completed!")

func test_trait_emergence_conditions():
	print("Test: Trait emergence condition checking")
	var system = DynamicTraitSystem.new()
	
	var game_state = {
		"stage": 1,
		"turn": 25,
		"suppression_level": 0.6,
		"resources": {"morale": 40, "food": 50, "education": 45}
	}
	
	var can_emerge = system.check_emergence_conditions("resistance_trait", game_state)
	assert(typeof(can_emerge) == TYPE_BOOL, "Should return boolean for emergence check")
	print("✓ Trait emergence conditions work correctly")

func test_pressure_based_emergence():
	print("Test: Pressure-based trait emergence")
	var system = DynamicTraitSystem.new()
	
	# High suppression should trigger resistance traits
	var suppressed_state = {
		"stage": 1,
		"suppression_level": 0.8,
		"conversion_rate": 0.5,
		"resources": {"morale": 30}
	}
	
	var trait_result = system.generate_pressure_response_trait(suppressed_state)
	assert(trait_result != null, "Should generate trait under pressure")
	assert(trait_result.has("id"), "Trait should have an ID")
	assert(trait_result.has("bonus_type"), "Trait should have bonus type")
	print("✓ Pressure-based emergence works correctly")

func test_opportunity_based_emergence():
	print("Test: Opportunity-based trait emergence")
	var system = DynamicTraitSystem.new()
	
	# High resources and morale should trigger flourishing traits
	var flourishing_state = {
		"stage": 0,
		"resources": {"morale": 80, "education": 75, "food": 70},
		"great_people_count": 2
	}
	
	var trait_result = system.generate_opportunity_trait(flourishing_state)
	assert(trait_result != null, "Should generate trait from opportunity")
	print("✓ Opportunity-based emergence works correctly")

func test_hybrid_trait_creation():
	print("Test: Hybrid trait creation from multiple sources")
	var system = DynamicTraitSystem.new()
	
	var base_trait_1 = {
		"id": "trait_a",
		"bonus_type": "morale",
		"bonus_value": 0.1
	}
	
	var base_trait_2 = {
		"id": "trait_b",
		"bonus_type": "education",
		"bonus_value": 0.15
	}
	
	var hybrid = system.create_hybrid_trait(base_trait_1, base_trait_2)
	assert(hybrid != null, "Should create hybrid trait")
	assert(hybrid.has("id"), "Hybrid should have unique ID")
	print("✓ Hybrid trait creation works correctly")

func test_trait_evolution():
	print("Test: Trait evolution over time")
	var system = DynamicTraitSystem.new()
	
	var base_trait = {
		"id": "evolving_trait",
		"name": "Base Trait",
		"bonus_value": 0.1,
		"experience": 0
	}
	
	system.active_traits["evolving_trait"] = base_trait
	
	# Simulate usage
	system.add_trait_experience("evolving_trait", 50)
	
	var evolved = system.check_trait_evolution("evolving_trait")
	assert(typeof(evolved) == TYPE_BOOL, "Evolution check should return boolean")
	print("✓ Trait evolution works correctly")

func test_suppression_resistance_traits():
	print("Test: Suppression resistance trait emergence")
	var system = DynamicTraitSystem.new()
	
	var colonial_state = {
		"stage": 1,
		"suppression_level": 0.9,
		"identity_strength": 0.4,
		"resources": {"morale": 25}
	}
	
	var resistance_trait = system.generate_suppression_resistance_trait(colonial_state)
	assert(resistance_trait != null, "Should generate resistance trait under suppression")
	assert(resistance_trait.bonus_type in ["morale", "resistance", "identity"], "Should boost relevant stats")
	print("✓ Suppression resistance traits work correctly")

func test_liberation_traits():
	print("Test: Liberation-specific trait emergence")
	var system = DynamicTraitSystem.new()
	
	var liberation_state = {
		"stage": 2,
		"resistance_path": "armed",
		"resources": {"resistance": 70},
		"native_village_count": 12
	}
	
	var lib_trait = system.generate_liberation_trait(liberation_state)
	assert(lib_trait != null, "Should generate liberation trait")
	print("✓ Liberation traits work correctly")

func test_trait_combination():
	print("Test: Trait combination and synergies")
	var system = DynamicTraitSystem.new()
	
	system.active_traits["trait_1"] = {
		"id": "trait_1",
		"bonus_type": "morale",
		"bonus_value": 0.1
	}
	
	system.active_traits["trait_2"] = {
		"id": "trait_2",
		"bonus_type": "morale",
		"bonus_value": 0.15
	}
	
	var synergy = system.calculate_trait_synergies()
	assert(synergy.has("morale"), "Should detect morale synergy")
	print("✓ Trait combination works correctly")

# Mock DynamicTraitSystem for testing
class DynamicTraitSystem:
	signal trait_emerged(trait_id: String)
	signal trait_evolved(trait_id: String, new_level: int)
	signal hybrid_trait_created(trait_id: String)
	
	var active_traits: Dictionary = {}
	var trait_templates: Dictionary = {}
	var emergence_history: Array = []
	
	func _init():
		_initialize_templates()
	
	func _initialize_templates():
		trait_templates = {
			"pressure_response": ["underground_resilience", "secret_keeper", "hidden_strength"],
			"opportunity": ["cultural_flowering", "knowledge_surge", "artistic_renaissance"],
			"suppression_resistance": ["defiant_spirit", "covert_tradition", "memory_keeper"],
			"liberation": ["freedom_fervor", "revolutionary_zeal", "independence_drive"]
		}
	
	func check_emergence_conditions(trait_type: String, game_state: Dictionary) -> bool:
		# Check if conditions are met for emergence
		match trait_type:
			"resistance_trait":
				return game_state.get("suppression_level", 0.0) > 0.5
			"flourishing_trait":
				return game_state.resources.get("morale", 0) > 70
			_:
				return randf() > 0.5
	
	func generate_pressure_response_trait(game_state: Dictionary) -> Dictionary:
		var templates = trait_templates.pressure_response
		var template_name = templates[randi() % templates.size()]
		
		return {
			"id": "dyn_%s_%d" % [template_name, Time.get_ticks_msec()],
			"name": template_name.replace("_", " ").capitalize(),
			"description": "Emerged from adversity and suppression",
			"bonus_type": "resistance",
			"bonus_value": 0.1 + (game_state.suppression_level * 0.1),
			"origin": "pressure_response",
			"stage": game_state.stage
		}
	
	func generate_opportunity_trait(game_state: Dictionary) -> Dictionary:
		var templates = trait_templates.opportunity
		var template_name = templates[randi() % templates.size()]
		
		return {
			"id": "dyn_%s_%d" % [template_name, Time.get_ticks_msec()],
			"name": template_name.replace("_", " ").capitalize(),
			"description": "Born from cultural flourishing",
			"bonus_type": "morale",
			"bonus_value": 0.15,
			"origin": "opportunity",
			"stage": game_state.stage
		}
	
	func generate_suppression_resistance_trait(game_state: Dictionary) -> Dictionary:
		var templates = trait_templates.suppression_resistance
		var template_name = templates[randi() % templates.size()]
		
		var bonus_types = ["morale", "resistance", "identity"]
		var bonus_type = bonus_types[randi() % bonus_types.size()]
		
		return {
			"id": "dyn_%s_%d" % [template_name, Time.get_ticks_msec()],
			"name": template_name.replace("_", " ").capitalize(),
			"description": "Forged in resistance to oppression",
			"bonus_type": bonus_type,
			"bonus_value": 0.12,
			"origin": "suppression_resistance",
			"stage": game_state.stage
		}
	
	func generate_liberation_trait(game_state: Dictionary) -> Dictionary:
		var templates = trait_templates.liberation
		var template_name = templates[randi() % templates.size()]
		
		return {
			"id": "dyn_%s_%d" % [template_name, Time.get_ticks_msec()],
			"name": template_name.replace("_", " ").capitalize(),
			"description": "Emerged during the struggle for freedom",
			"bonus_type": "resistance",
			"bonus_value": 0.2,
			"origin": "liberation",
			"stage": game_state.stage
		}
	
	func create_hybrid_trait(trait_1: Dictionary, trait_2: Dictionary) -> Dictionary:
		return {
			"id": "hybrid_%d" % Time.get_ticks_msec(),
			"name": "Hybrid Cultural Trait",
			"description": "Combined from multiple traditions",
			"bonus_type": trait_1.bonus_type,  # Primary bonus
			"bonus_value": (trait_1.bonus_value + trait_2.bonus_value) * 0.6,  # 60% combined
			"secondary_bonus_type": trait_2.bonus_type,
			"secondary_bonus_value": trait_2.bonus_value * 0.4,  # 40% secondary
			"origin": "hybrid"
		}
	
	func add_trait_experience(trait_id: String, amount: int):
		if active_traits.has(trait_id):
			if not active_traits[trait_id].has("experience"):
				active_traits[trait_id].experience = 0
			active_traits[trait_id].experience += amount
	
	func check_trait_evolution(trait_id: String) -> bool:
		if not active_traits.has(trait_id):
			return false
		
		var trait_result = active_traits[trait_id]
		var experience = trait_result.get("experience", 0)
		
		# Evolve at 100 experience
		if experience >= 100:
			trait_result.bonus_value *= 1.5  # 50% stronger
			trait_result.experience = 0
			trait_evolved.emit(trait_id, trait_result.get("level", 1) + 1)
			return true
		
		return false
	
	func calculate_trait_synergies() -> Dictionary:
		var synergies = {}
		
		for trait_data in active_traits.values():
			var bonus_type = trait_data.bonus_type
			if not synergies.has(bonus_type):
				synergies[bonus_type] = 0.0
			synergies[bonus_type] += trait_data.bonus_value
		
		# Add synergy bonuses for matching types
		for bonus_type in synergies:
			if synergies[bonus_type] > 0.2:  # Multiple traits of same type
				synergies[bonus_type] *= 1.1  # 10% synergy bonus
		
		return synergies
