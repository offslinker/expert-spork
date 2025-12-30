extends Node

signal data_loaded

var culture_data: Dictionary = {}
var technology_data: Dictionary = {}
var events_data: Dictionary = {}
var great_people_data: Dictionary = {}
var modding_system = null

func _ready():
	print("Data Loader initialized")

func set_modding_system(mod_sys):
	modding_system = mod_sys
	print("DataLoader: ModdingSystem connected")

func load_all_data():
	load_culture_data()
	load_technology_data()
	load_events_data()
	load_great_people_data()
	_merge_mod_content()
	data_loaded.emit()
	print("All data loaded successfully")

func _merge_mod_content():
	if not modding_system:
		print("DataLoader: No modding system available, skipping mod content")
		return
	
	# Merge cultural traits from mods
	var mod_traits = modding_system.get_all_content_of_type(modding_system.ContentType.TRAIT)
	if not mod_traits.is_empty():
		if not culture_data.has("cultural_traits"):
			culture_data["cultural_traits"] = []
		culture_data["cultural_traits"].append_array(mod_traits)
		print("DataLoader: Merged %d cultural traits from mods" % mod_traits.size())
	
	# Merge spiritual practices from mods
	var mod_practices = modding_system.get_all_content_of_type(modding_system.ContentType.SPIRITUAL_PRACTICE)
	if not mod_practices.is_empty():
		if not culture_data.has("spiritual_practices"):
			culture_data["spiritual_practices"] = []
		culture_data["spiritual_practices"].append_array(mod_practices)
		print("DataLoader: Merged %d spiritual practices from mods" % mod_practices.size())
	
	# Merge technologies from mods
	var mod_techs = modding_system.get_all_content_of_type(modding_system.ContentType.TECHNOLOGY)
	if not mod_techs.is_empty():
		if not technology_data.has("technologies"):
			technology_data["technologies"] = []
		technology_data["technologies"].append_array(mod_techs)
		print("DataLoader: Merged %d technologies from mods" % mod_techs.size())
	
	# Merge events from mods
	var mod_events = modding_system.get_all_content_of_type(modding_system.ContentType.EVENT)
	if not mod_events.is_empty():
		if not events_data.has("events"):
			events_data["events"] = []
		events_data["events"].append_array(mod_events)
		print("DataLoader: Merged %d events from mods" % mod_events.size())
	
	# Merge great people from mods
	var mod_people = modding_system.get_all_content_of_type(modding_system.ContentType.GREAT_PERSON)
	if not mod_people.is_empty():
		if not great_people_data.has("great_people"):
			great_people_data["great_people"] = []
		great_people_data["great_people"].append_array(mod_people)
		print("DataLoader: Merged %d great people from mods" % mod_people.size())


func load_culture_data() -> bool:
	var path = "res://data/culture_data.json"
	culture_data = _load_json_file(path)
	if culture_data.is_empty():
		print("Failed to load culture data")
		return false
	print("Loaded %d cultural traits and %d spiritual practices" % [
		culture_data.get("cultural_traits", []).size(),
		culture_data.get("spiritual_practices", []).size()
	])
	return true

func load_technology_data() -> bool:
	var path = "res://data/technology_data.json"
	technology_data = _load_json_file(path)
	if technology_data.is_empty():
		print("Failed to load technology data")
		return false
	print("Loaded %d technologies" % technology_data.get("technologies", []).size())
	return true

func load_events_data() -> bool:
	var path = "res://data/events_data.json"
	events_data = _load_json_file(path)
	if events_data.is_empty():
		print("Failed to load events data")
		return false
	print("Loaded %d events" % events_data.get("events", []).size())
	return true

func load_great_people_data() -> bool:
	var path = "res://data/great_people_data.json"
	great_people_data = _load_json_file(path)
	if great_people_data.is_empty():
		print("Failed to load great people data")
		return false
	print("Loaded %d great people" % great_people_data.get("great_people", []).size())
	return true

func _load_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		print("File not found: ", path)
		return {}
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("Could not open file: ", path)
		return {}
	
	var content = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(content)
	
	if error != OK:
		print("JSON parse error in %s at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	
	return json.data

func get_cultural_traits() -> Array:
	return culture_data.get("cultural_traits", [])

func get_spiritual_practices() -> Array:
	return culture_data.get("spiritual_practices", [])

func get_technologies() -> Array:
	return technology_data.get("technologies", [])

func get_events() -> Array:
	return events_data.get("events", [])

func get_great_people() -> Array:
	return great_people_data.get("great_people", [])

func get_event_by_id(event_id: String) -> Dictionary:
	for event in get_events():
		if event.get("id", "") == event_id:
			return event
	return {}

func get_technology_by_id(tech_id: String) -> Dictionary:
	for tech in get_technologies():
		if tech.get("id", "") == tech_id:
			return tech
	return {}

func get_trait_by_id(trait_id: String) -> Dictionary:
	for cultural_trait in get_cultural_traits():
		if cultural_trait.get("id", "") == trait_id:
			return cultural_trait
	return {}

func get_practice_by_id(practice_id: String) -> Dictionary:
	for practice in get_spiritual_practices():
		if practice.get("id", "") == practice_id:
			return practice
	return {}

func get_great_person_by_id(person_id: String) -> Dictionary:
	for person in get_great_people():
		if person.get("id", "") == person_id:
			return person
	return {}
