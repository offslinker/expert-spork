extends Node

signal trait_acquired(trait_id: String)
signal practice_adopted(practice_id: String)

class CulturalTrait:
	var id: String
	var name: String
	var description: String
	var bonus_type: String  # "morale", "food", "education", "resistance"
	var bonus_value: float
	var stage_available: int  # 0=Genesis, 1=Colonial, 2=Liberation
	
	func _init(p_id: String, p_name: String, p_desc: String, p_bonus_type: String, p_value: float, p_stage: int = 0):
		id = p_id
		name = p_name
		description = p_desc
		bonus_type = p_bonus_type
		bonus_value = p_value
		stage_available = p_stage

class SpiritualPractice:
	var id: String
	var name: String
	var description: String
	var effects: Dictionary  # {"morale": 0.1, "resistance": 0.05}
	var stage_available: int
	
	func _init(p_id: String, p_name: String, p_desc: String, p_effects: Dictionary, p_stage: int = 0):
		id = p_id
		name = p_name
		description = p_desc
		effects = p_effects
		stage_available = p_stage

var available_traits: Dictionary = {}
var available_practices: Dictionary = {}
var acquired_traits: Array = []
var adopted_practices: Array = []

func _ready():
	print("Culture System initialized")
	_initialize_default_content()

func _initialize_default_content():
	# Cultural Traits for Genesis stage
	register_trait(CulturalTrait.new(
		"ancestral_wisdom",
		"Ancestral Wisdom",
		"Deep knowledge passed through generations",
		"education",
		0.15,
		0
	))
	
	register_trait(CulturalTrait.new(
		"artisan_tradition",
		"Artisan Tradition",
		"Skilled craftsmanship in traditional arts",
		"morale",
		0.1,
		0
	))
	
	register_trait(CulturalTrait.new(
		"communal_farming",
		"Communal Farming",
		"Cooperative agricultural practices",
		"food",
		0.2,
		0
	))
	
	register_trait(CulturalTrait.new(
		"oral_storytelling",
		"Oral Storytelling",
		"Rich tradition of narrative preservation",
		"morale",
		0.12,
		0
	))
	
	# Spiritual Practices for Genesis stage
	register_practice(SpiritualPractice.new(
		"harvest_rituals",
		"Harvest Rituals",
		"Sacred ceremonies celebrating the land's bounty",
		{"food": 0.1, "morale": 0.05},
		0
	))
	
	register_practice(SpiritualPractice.new(
		"elder_councils",
		"Elder Councils",
		"Wisdom gatherings for community guidance",
		{"education": 0.08, "morale": 0.08},
		0
	))
	
	register_practice(SpiritualPractice.new(
		"sacred_groves",
		"Sacred Groves",
		"Protected natural spaces for spiritual connection",
		{"morale": 0.15},
		0
	))

func register_trait(p_trait: CulturalTrait):
	available_traits[p_trait.id] = p_trait

func register_practice(p_practice: SpiritualPractice):
	available_practices[p_practice.id] = p_practice

func acquire_trait(trait_id: String) -> bool:
	if not available_traits.has(trait_id):
		print("Trait not found: ", trait_id)
		return false
	
	if trait_id in acquired_traits:
		print("Trait already acquired: ", trait_id)
		return false
	
	acquired_traits.append(trait_id)
	trait_acquired.emit(trait_id)
	print("Acquired trait: ", available_traits[trait_id].name)
	return true

func adopt_practice(practice_id: String) -> bool:
	if not available_practices.has(practice_id):
		print("Practice not found: ", practice_id)
		return false
	
	if practice_id in adopted_practices:
		print("Practice already adopted: ", practice_id)
		return false
	
	adopted_practices.append(practice_id)
	practice_adopted.emit(practice_id)
	print("Adopted practice: ", available_practices[practice_id].name)
	return true

func get_total_bonus(bonus_type: String) -> float:
	var total = 0.0
	
	# Add bonuses from traits
	for trait_id in acquired_traits:
		var cultural_trait = available_traits[trait_id]
		if cultural_trait.bonus_type == bonus_type:
			total += cultural_trait.bonus_value
	
	# Add bonuses from practices
	for practice_id in adopted_practices:
		var practice = available_practices[practice_id]
		if practice.effects.has(bonus_type):
			total += practice.effects[bonus_type]
	
	return total

func get_acquired_traits() -> Array:
	return acquired_traits.duplicate()

func get_adopted_practices() -> Array:
	return adopted_practices.duplicate()

func get_available_traits_for_stage(stage: int) -> Array:
	var traits = []
	for trait_id in available_traits:
		var cultural_trait = available_traits[trait_id]
		if cultural_trait.stage_available == stage and trait_id not in acquired_traits:
			traits.append(cultural_trait)
	return traits

func get_available_practices_for_stage(stage: int) -> Array:
	var practices = []
	for practice_id in available_practices:
		var practice = available_practices[practice_id]
		if practice.stage_available == stage and practice_id not in adopted_practices:
			practices.append(practice)
	return practices

# Add trait from replayability system
func add_available_trait(trait_data: Dictionary):
	var new_trait = CulturalTrait.new(
		trait_data.get("id", ""),
		trait_data.get("name", ""),
		trait_data.get("description", ""),
		trait_data.get("bonus_type", "morale"),
		trait_data.get("bonus_value", 0.0),
		trait_data.get("stage_available", 0)
	)
	register_trait(new_trait)

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("acquired_traits"):
		acquired_traits = state.acquired_traits.duplicate()
	if state.has("adopted_practices"):
		adopted_practices = state.adopted_practices.duplicate()
