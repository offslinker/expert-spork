extends Node

signal trait_emerged(trait_data: Dictionary)
signal trait_evolved(trait_id: String, new_level: int)
signal hybrid_trait_created(trait_id: String)
signal trait_synergy_activated(synergy_type: String)

# Dynamic cultural trait emergence based on gameplay events and pressures
# Traits emerge organically from player actions and game state

var active_traits: Dictionary = {}  # trait_id -> trait_data
var trait_templates: Dictionary = {}
var emergence_history: Array = []
var trait_experience: Dictionary = {}  # trait_id -> experience_points

const EVOLUTION_THRESHOLD = 100  # Experience needed to evolve
const MAX_ACTIVE_TRAITS = 15  # Prevent trait overflow

var game_manager
var stage_manager
var resource_manager
var cultural_identity
var suppression_system
var population_conversion
var great_people_system

func _ready():
	print("Dynamic Trait System initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	stage_manager = get_node_or_null("../StageManager")
	resource_manager = get_node_or_null("../ResourceManager")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	suppression_system = get_node_or_null("../SuppressionSystem")
	population_conversion = get_node_or_null("../PopulationConversion")
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	
	_initialize_templates()
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)

func _initialize_templates():
	trait_templates = {
		"pressure_response": {
			"underground_resilience": {
				"name": "Underground Resilience",
				"desc": "The people have learned to preserve culture in secret",
				"bonus_type": "resistance",
				"base_value": 0.1
			},
			"secret_keeper": {
				"name": "Secret Keeper Tradition",
				"desc": "Knowledge passed through hidden channels",
				"bonus_type": "education",
				"base_value": 0.12
			},
			"hidden_strength": {
				"name": "Hidden Strength",
				"desc": "Outward compliance masks inner defiance",
				"bonus_type": "morale",
				"base_value": 0.08
			}
		},
		"opportunity": {
			"cultural_flowering": {
				"name": "Cultural Flowering",
				"desc": "Arts and traditions flourish in times of peace",
				"bonus_type": "morale",
				"base_value": 0.15
			},
			"knowledge_surge": {
				"name": "Knowledge Surge",
				"desc": "Rapid advancement in learning and wisdom",
				"bonus_type": "education",
				"base_value": 0.18
			},
			"artistic_renaissance": {
				"name": "Artistic Renaissance",
				"desc": "Creative expression reaches new heights",
				"bonus_type": "morale",
				"base_value": 0.12
			}
		},
		"suppression_resistance": {
			"defiant_spirit": {
				"name": "Defiant Spirit",
				"desc": "Oppression strengthens the will to resist",
				"bonus_type": "resistance",
				"base_value": 0.15
			},
			"covert_tradition": {
				"name": "Covert Tradition",
				"desc": "Cultural practices continue in the shadows",
				"bonus_type": "identity",
				"base_value": 0.1
			},
			"memory_keeper": {
				"name": "Memory Keeper",
				"desc": "History preserved despite attempts to erase it",
				"bonus_type": "education",
				"base_value": 0.1
			}
		},
		"liberation": {
			"freedom_fervor": {
				"name": "Freedom Fervor",
				"desc": "Passionate drive toward independence",
				"bonus_type": "resistance",
				"base_value": 0.2
			},
			"revolutionary_zeal": {
				"name": "Revolutionary Zeal",
				"desc": "Unity in the struggle for liberation",
				"bonus_type": "morale",
				"base_value": 0.18
			},
			"independence_drive": {
				"name": "Independence Drive",
				"desc": "Unwavering commitment to self-determination",
				"bonus_type": "resistance",
				"base_value": 0.16
			}
		},
		"adaptation": {
			"survival_wisdom": {
				"name": "Survival Wisdom",
				"desc": "Lessons learned from hardship",
				"bonus_type": "food",
				"base_value": 0.12
			},
			"crisis_solidarity": {
				"name": "Crisis Solidarity",
				"desc": "Unity forged in difficult times",
				"bonus_type": "morale",
				"base_value": 0.14
			}
		}
	}

func _on_turn_ended():
	# Check for trait emergence opportunities each turn
	_check_trait_emergence()
	_process_trait_experience()
	_check_trait_evolutions()

func _check_trait_emergence():
	if active_traits.size() >= MAX_ACTIVE_TRAITS:
		return  # At capacity
	
	var game_state = _gather_game_state()
	
	# Check different emergence triggers
	if _should_emerge_pressure_trait(game_state):
		var pressure_trait = generate_pressure_response_trait(game_state)
		if pressure_trait != null:
			_activate_trait(pressure_trait)
	
	if _should_emerge_opportunity_trait(game_state):
		var opp_trait = generate_opportunity_trait(game_state)
		if opp_trait != null:
			_activate_trait(opp_trait)
	
	if _should_emerge_suppression_resistance(game_state):
		var sup_trait = generate_suppression_resistance_trait(game_state)
		if sup_trait != null:
			_activate_trait(sup_trait)
	
	# Liberation stage
	if game_state.stage == 2 and randf() < 0.15:
		var lib_trait = generate_liberation_trait(game_state)
		if lib_trait != null:
			_activate_trait(lib_trait)

func _should_emerge_pressure_trait(state: Dictionary) -> bool:
	# High conversion or low resources trigger pressure traits
	return (state.conversion_rate > 0.4 or 
			state.resources.food < 40 or 
			state.resources.morale < 35) and randf() < 0.2

func _should_emerge_opportunity_trait(state: Dictionary) -> bool:
	# High resources and stability trigger opportunity traits
	var high_resources = (state.resources.morale > 70 and 
						 state.resources.education > 65)
	return high_resources and randf() < 0.15

func _should_emerge_suppression_resistance(state: Dictionary) -> bool:
	# High suppression triggers resistance traits
	return state.suppression_level > 0.6 and randf() < 0.25

func generate_pressure_response_trait(game_state: Dictionary) -> Dictionary:
	var templates = trait_templates.pressure_response
	var template_key = templates.keys()[randi() % templates.size()]
	var template = templates[template_key]
	
	# Scale bonus based on pressure level
	var pressure = _calculate_pressure_level(game_state)
	var bonus_multiplier = 1.0 + (pressure * 0.5)  # Up to 50% stronger under pressure
	
	return {
		"id": "dyn_%s_%d" % [template_key, Time.get_ticks_msec()],
		"name": template.name,
		"description": template.desc,
		"bonus_type": template.bonus_type,
		"bonus_value": template.base_value * bonus_multiplier,
		"origin": "pressure_response",
		"stage": game_state.stage,
		"level": 1,
		"experience": 0
	}

func generate_opportunity_trait(game_state: Dictionary) -> Dictionary:
	var templates = trait_templates.opportunity
	var template_key = templates.keys()[randi() % templates.size()]
	var template = templates[template_key]
	
	return {
		"id": "dyn_%s_%d" % [template_key, Time.get_ticks_msec()],
		"name": template.name,
		"description": template.desc,
		"bonus_type": template.bonus_type,
		"bonus_value": template.base_value,
		"origin": "opportunity",
		"stage": game_state.stage,
		"level": 1,
		"experience": 0
	}

func generate_suppression_resistance_trait(game_state: Dictionary) -> Dictionary:
	var templates = trait_templates.suppression_resistance
	var template_key = templates.keys()[randi() % templates.size()]
	var template = templates[template_key]
	
	# Stronger under heavy suppression
	var suppression_bonus = 1.0 + (game_state.suppression_level * 0.3)
	
	return {
		"id": "dyn_%s_%d" % [template_key, Time.get_ticks_msec()],
		"name": template.name,
		"description": template.desc,
		"bonus_type": template.bonus_type,
		"bonus_value": template.base_value * suppression_bonus,
		"origin": "suppression_resistance",
		"stage": game_state.stage,
		"level": 1,
		"experience": 0
	}

func generate_liberation_trait(game_state: Dictionary) -> Dictionary:
	var templates = trait_templates.liberation
	var template_key = templates.keys()[randi() % templates.size()]
	var template = templates[template_key]
	
	return {
		"id": "dyn_%s_%d" % [template_key, Time.get_ticks_msec()],
		"name": template.name,
		"description": template.desc,
		"bonus_type": template.bonus_type,
		"bonus_value": template.base_value,
		"origin": "liberation",
		"stage": game_state.stage,
		"level": 1,
		"experience": 0
	}

func create_hybrid_trait(trait_1: Dictionary, trait_2: Dictionary) -> Dictionary:
	return {
		"id": "hybrid_%d" % Time.get_ticks_msec(),
		"name": "Hybrid: %s & %s" % [trait_1.name.split(" ")[0], trait_2.name.split(" ")[0]],
		"description": "Combined cultural tradition",
		"bonus_type": trait_1.bonus_type,
		"bonus_value": (trait_1.bonus_value + trait_2.bonus_value) * 0.6,
		"secondary_bonus_type": trait_2.bonus_type,
		"secondary_bonus_value": trait_2.bonus_value * 0.4,
		"origin": "hybrid",
		"stage": trait_1.get("stage", 0),
		"level": 1,
		"experience": 0
	}

func _activate_trait(trait_data: Dictionary):
	if active_traits.size() >= MAX_ACTIVE_TRAITS:
		print("Cannot activate trait: at maximum capacity")
		return
	
	active_traits[trait_data.id] = trait_data
	trait_experience[trait_data.id] = 0
	emergence_history.append({
		"trait_id": trait_data.id,
		"turn": game_manager.current_turn if game_manager else 0,
		"origin": trait_data.origin
	})
	
	trait_emerged.emit(trait_data)
	print("New trait emerged: %s (%s: +%.1f%%)" % [trait_data.name, trait_data.bonus_type, trait_data.bonus_value * 100])

func _process_trait_experience():
	# Traits gain experience from being active
	for trait_id in active_traits:
		add_trait_experience(trait_id, 5)  # Base 5 per turn

func add_trait_experience(trait_id: String, amount: int):
	if not active_traits.has(trait_id):
		return
	
	if not trait_experience.has(trait_id):
		trait_experience[trait_id] = 0
	
	trait_experience[trait_id] += amount
	active_traits[trait_id].experience = trait_experience[trait_id]

func _check_trait_evolutions():
	for trait_id in active_traits:
		check_trait_evolution(trait_id)

func check_trait_evolution(trait_id: String) -> bool:
	if not active_traits.has(trait_id):
		return false
	
	var trait_data = active_traits[trait_id]
	var experience = trait_experience.get(trait_id, 0)
	
	if experience >= EVOLUTION_THRESHOLD:
		# Evolve the trait
		var current_level = trait_data.get("level", 1)
		var new_level = current_level + 1
		
		trait_data.level = new_level
		trait_data.bonus_value *= 1.3  # 30% stronger each level
		trait_experience[trait_id] = 0  # Reset experience
		trait_data.experience = 0
		
		trait_evolved.emit(trait_id, new_level)
		print("Trait evolved: %s (Level %d, +%.1f%%)" % [trait_data.name, new_level, trait_data.bonus_value * 100])
		return true
	
	return false

func calculate_trait_synergies() -> Dictionary:
	var synergies = {}
	var bonus_counts = {}
	
	# Count traits by bonus type
	for trait_data in active_traits.values():
		var bonus_type = trait_data.bonus_type
		if not synergies.has(bonus_type):
			synergies[bonus_type] = 0.0
			bonus_counts[bonus_type] = 0
		
		synergies[bonus_type] += trait_data.bonus_value
		bonus_counts[bonus_type] += 1
	
	# Add synergy bonuses for multiple traits of same type
	for bonus_type in synergies:
		if bonus_counts[bonus_type] >= 2:
			var synergy_bonus = 0.05 * (bonus_counts[bonus_type] - 1)  # 5% per additional trait
			synergies[bonus_type] += synergy_bonus
			
			if bonus_counts[bonus_type] >= 3:
				trait_synergy_activated.emit(bonus_type)
	
	return synergies

func get_total_bonus(bonus_type: String) -> float:
	var total = 0.0
	
	for trait_data in active_traits.values():
		if trait_data.bonus_type == bonus_type:
			total += trait_data.bonus_value
		
		# Check for secondary bonuses (hybrid traits)
		if trait_data.has("secondary_bonus_type") and trait_data.secondary_bonus_type == bonus_type:
			total += trait_data.secondary_bonus_value
	
	# Apply synergies
	var synergies = calculate_trait_synergies()
	if synergies.has(bonus_type):
		total = synergies[bonus_type]
	
	return total

func _gather_game_state() -> Dictionary:
	var state = {
		"stage": 0,
		"turn": 0,
		"resources": {"food": 50, "morale": 50, "education": 50},
		"conversion_rate": 0.0,
		"suppression_level": 0.0,
		"identity_strength": 1.0,
		"great_people_count": 0
	}
	
	if stage_manager:
		state.stage = stage_manager.get_current_stage()
	
	if game_manager:
		state.turn = game_manager.current_turn
	
	if resource_manager:
		state.resources.food = resource_manager.get_resource("food")
		state.resources.morale = resource_manager.get_resource("morale")
		state.resources.education = resource_manager.get_resource("education")
	
	if population_conversion:
		var stats = population_conversion.get_conversion_statistics()
		state.conversion_rate = stats.conversion_rate / 100.0
	
	if suppression_system:
		state.suppression_level = suppression_system.suppression_level
	
	if cultural_identity:
		state.identity_strength = cultural_identity.identity_strength
	
	if great_people_system:
		state.great_people_count = great_people_system.get_emerged_people().size()
	
	return state

func _calculate_pressure_level(state: Dictionary) -> float:
	var pressure = 0.0
	
	# Resource pressure
	if state.resources.food < 40:
		pressure += (40 - state.resources.food) / 40.0
	if state.resources.morale < 40:
		pressure += (40 - state.resources.morale) / 40.0
	
	# Conversion pressure
	pressure += state.conversion_rate
	
	# Suppression pressure
	pressure += state.suppression_level
	
	return min(pressure, 1.0)

func get_active_traits() -> Array:
	return active_traits.values()

func get_trait(trait_id: String) -> Dictionary:
	return active_traits.get(trait_id, {})

func get_emergence_history() -> Array:
	return emergence_history.duplicate()
