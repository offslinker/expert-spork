extends Node

signal technology_researched(tech_id: String)
signal bonus_applied(bonus_id: String)

class Technology:
	var id: String
	var name: String
	var description: String
	var cost: int
	var prerequisites: Array  # Array of tech IDs
	var bonuses: Dictionary  # {"food": 0.1, "morale": 0.05}
	var stage_available: int
	
	func _init(p_id: String, p_name: String, p_desc: String, p_cost: int, p_bonuses: Dictionary, p_prereqs: Array = [], p_stage: int = 0):
		id = p_id
		name = p_name
		description = p_desc
		cost = p_cost
		bonuses = p_bonuses
		prerequisites = p_prereqs
		stage_available = p_stage

class FoundationalBonus:
	var id: String
	var name: String
	var description: String
	var effects: Dictionary
	var is_permanent: bool
	var source: String  # "trait", "practice", "technology", "event"
	
	func _init(p_id: String, p_name: String, p_desc: String, p_effects: Dictionary, p_permanent: bool = true, p_source: String = ""):
		id = p_id
		name = p_name
		description = p_desc
		effects = p_effects
		is_permanent = p_permanent
		source = p_source

var available_technologies: Dictionary = {}
var researched_technologies: Array = []
var active_bonuses: Dictionary = {}
var research_points: int = 0

func _ready():
	print("Development System initialized")
	_initialize_technologies()
	_initialize_bonuses()

func _initialize_technologies():
	# Genesis stage technologies
	register_technology(Technology.new(
		"irrigation",
		"Basic Irrigation",
		"Simple water management for crops",
		10,
		{"food": 0.15},
		[],
		0
	))
	
	register_technology(Technology.new(
		"pottery",
		"Pottery Making",
		"Clay vessels for storage and trade",
		8,
		{"morale": 0.1},
		[],
		0
	))
	
	register_technology(Technology.new(
		"herbal_medicine",
		"Herbal Medicine",
		"Traditional healing practices",
		12,
		{"morale": 0.08, "education": 0.05},
		[],
		0
	))
	
	register_technology(Technology.new(
		"advanced_farming",
		"Advanced Farming",
		"Improved agricultural techniques",
		20,
		{"food": 0.25},
		["irrigation"],
		0
	))
	
	register_technology(Technology.new(
		"textile_weaving",
		"Textile Weaving",
		"Creation of fabrics and patterns",
		15,
		{"morale": 0.12},
		["pottery"],
		0
	))
	
	# Colonial stage technologies
	register_technology(Technology.new(
		"underground_printing",
		"Underground Printing",
		"Secret distribution of written materials",
		25,
		{"resistance": 0.15, "education": 0.1},
		[],
		1
	))
	
	register_technology(Technology.new(
		"hidden_schools",
		"Hidden Schools",
		"Clandestine education networks",
		30,
		{"education": 0.2, "resistance": 0.1},
		[],
		1
	))

func _initialize_bonuses():
	# Starting foundational bonuses
	apply_bonus(FoundationalBonus.new(
		"ancestral_legacy",
		"Ancestral Legacy",
		"The wisdom of those who came before",
		{"education": 0.05, "morale": 0.05},
		true,
		"starting"
	))

func register_technology(tech: Technology):
	available_technologies[tech.id] = tech

func apply_bonus(bonus: FoundationalBonus):
	active_bonuses[bonus.id] = bonus
	bonus_applied.emit(bonus.id)
	print("Bonus applied: ", bonus.name)

func remove_bonus(bonus_id: String):
	if active_bonuses.has(bonus_id):
		active_bonuses.erase(bonus_id)
		print("Bonus removed: ", bonus_id)

func can_research(tech_id: String) -> bool:
	if not available_technologies.has(tech_id):
		return false
	
	if tech_id in researched_technologies:
		return false
	
	var tech = available_technologies[tech_id]
	
	# Check if we have enough research points
	if research_points < tech.cost:
		return false
	
	# Check prerequisites
	for prereq in tech.prerequisites:
		if prereq not in researched_technologies:
			return false
	
	return true

func research_technology(tech_id: String) -> bool:
	if not can_research(tech_id):
		print("Cannot research: ", tech_id)
		return false
	
	var tech = available_technologies[tech_id]
	research_points -= tech.cost
	researched_technologies.append(tech_id)
	
	# Apply technology bonuses
	var bonus = FoundationalBonus.new(
		"tech_" + tech_id,
		tech.name + " Bonus",
		"Benefits from " + tech.name,
		tech.bonuses,
		true,
		"technology"
	)
	apply_bonus(bonus)
	
	technology_researched.emit(tech_id)
	print("Researched: ", tech.name)
	return true

func add_research_points(amount: int):
	research_points += amount
	print("Research points: ", research_points)

func get_total_modifier(modifier_type: String) -> float:
	var total = 0.0
	
	for bonus_id in active_bonuses:
		var bonus = active_bonuses[bonus_id]
		if bonus.effects.has(modifier_type):
			total += bonus.effects[modifier_type]
	
	return total

func get_available_technologies_for_stage(stage: int) -> Array:
	var techs = []
	for tech_id in available_technologies:
		var tech = available_technologies[tech_id]
		if tech.stage_available == stage and tech_id not in researched_technologies:
			techs.append(tech)
	return techs

func get_researchable_technologies() -> Array:
	var techs = []
	for tech_id in available_technologies:
		if can_research(tech_id):
			techs.append(available_technologies[tech_id])
	return techs

func get_researched_count() -> int:
	return researched_technologies.size()

func get_active_bonus_count() -> int:
	return active_bonuses.size()

# Add technology option from replayability system
func add_technology_option(tech_data: Dictionary):
	var new_tech = Technology.new(
		tech_data.get("id", ""),
		tech_data.get("name", ""),
		tech_data.get("description", ""),
		tech_data.get("cost", 10),
		tech_data.get("bonuses", {}),
		tech_data.get("prerequisites", []),
		tech_data.get("available_stage", 0)
	)
	register_technology(new_tech)

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("researched_technologies"):
		researched_technologies = state.researched_technologies.duplicate()
	if state.has("available_technologies"):
		for tech_id in state.available_technologies:
			if not available_technologies.has(tech_id):
				available_technologies[tech_id] = null

func get_researched_technologies() -> Array:
	return researched_technologies.duplicate()

func get_available_technologies() -> Array:
	return available_technologies.keys()
