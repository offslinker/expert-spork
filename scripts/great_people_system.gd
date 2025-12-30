extends Node

signal great_person_emerged(person_id: String)
signal great_person_activated(person_id: String)

enum DetailLevel {
	SILHOUETTE,    # Just name and silhouette
	BASIC,         # Name, title, basic details
	DETAILED       # Full information, quotes, detailed portrait
}

class GreatPerson:
	var id: String
	var name: String
	var title: String
	var description: String
	var type: String  # poet, philosopher, revolutionary, educator
	var stage_available: int
	var effects: Dictionary
	var unlock_condition: Dictionary
	var quotes: Array
	var detail_level: DetailLevel
	var is_active: bool
	
	func _init(data: Dictionary):
		id = data.get("id", "")
		name = data.get("name", "")
		title = data.get("title", "")
		description = data.get("description", "")
		type = data.get("type", "")
		stage_available = data.get("stage_available", 0)
		effects = data.get("effects", {})
		unlock_condition = data.get("unlock_condition", {})
		quotes = data.get("quotes", [])
		detail_level = DetailLevel.SILHOUETTE
		is_active = false
	
	func upgrade_detail_level():
		if detail_level < DetailLevel.DETAILED:
			detail_level += 1

var available_people: Dictionary = {}
var emerged_people: Array = []
var active_people: Array = []

func _ready():
	print("Great People System initialized")

func load_great_people_from_data(people_data: Array):
	for person_data in people_data:
		var person = GreatPerson.new(person_data)
		available_people[person.id] = person
	print("Loaded %d great people" % available_people.size())

func check_emergence_conditions(current_turn: int, current_stage: int, stats: Dictionary) -> Array:
	if not available_people:
		return []
	
	var newly_emerged = []
	
	for person_id in available_people:
		if person_id in emerged_people:
			continue
		
		var person = available_people[person_id]
		if not person:
			continue
		
		# Check stage availability
		if person.stage_available > current_stage:
			continue
		
		# Check unlock conditions
		var conditions = person.unlock_condition
		var can_emerge = true
		
		if conditions.has("min_turn") and current_turn < conditions.min_turn:
			can_emerge = false
		
		if conditions.has("stage") and current_stage != conditions.stage:
			can_emerge = false
		
		if conditions.has("min_resistance"):
			var resistance = stats.get("resistance", 0.0)
			if resistance < conditions.min_resistance:
				can_emerge = false
		
		if conditions.has("min_education"):
			var education = stats.get("education", 0)
			if education < conditions.min_education:
				can_emerge = false
		
		if can_emerge:
			newly_emerged.append(person_id)
			emerge_person(person_id)
	
	return newly_emerged

func emerge_person(person_id: String):
	if person_id not in emerged_people:
		emerged_people.append(person_id)
		great_person_emerged.emit(person_id)
		print("Great person emerged: ", available_people[person_id].name)

func activate_person(person_id: String) -> bool:
	if person_id not in emerged_people:
		print("Person has not emerged yet: ", person_id)
		return false
	
	if person_id in active_people:
		print("Person already active: ", person_id)
		return false
	
	active_people.append(person_id)
	available_people[person_id].is_active = true
	great_person_activated.emit(person_id)
	print("Great person activated: ", available_people[person_id].name)
	return true

func upgrade_person_detail(person_id: String):
	if available_people.has(person_id):
		available_people[person_id].upgrade_detail_level()
		print("Detail level upgraded for: ", available_people[person_id].name)

func get_total_effects() -> Dictionary:
	var total_effects = {}
	
	for person_id in active_people:
		var person = available_people[person_id]
		for effect_type in person.effects:
			if not total_effects.has(effect_type):
				total_effects[effect_type] = 0.0
			total_effects[effect_type] += person.effects[effect_type]
	
	return total_effects

func get_effect_modifier(effect_type: String) -> float:
	var total = 0.0
	for person_id in active_people:
		var person = available_people[person_id]
		if person.effects.has(effect_type):
			total += person.effects[effect_type]
	return total

func get_person(person_id: String) -> GreatPerson:
	return available_people.get(person_id, null)

func get_emerged_people() -> Array:
	return emerged_people.duplicate()

func get_active_people() -> Array:
	return active_people.duplicate()

func get_random_quote(person_id: String) -> String:
	if not available_people.has(person_id):
		return ""
	
	var person = available_people[person_id]
	if person.quotes.is_empty():
		return ""
	
	return person.quotes[randi() % person.quotes.size()]

func get_people_by_type(person_type: String) -> Array:
	var filtered = []
	for person_id in available_people:
		var person = available_people[person_id]
		if person.type == person_type:
			filtered.append(person)
	return filtered

func get_people_by_stage(stage: int) -> Array:
	var filtered = []
	for person_id in available_people:
		var person = available_people[person_id]
		if person.stage_available == stage:
			filtered.append(person)
	return filtered

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("emerged_people"):
		emerged_people = state.emerged_people.duplicate()
	if state.has("available_pool"):
		# Restore pool info if needed
		pass

func get_available_pool() -> Array:
	return available_people.keys()
