extends Node

signal person_available(person_id: String)
signal person_emerged(person_id: String, person_data: Dictionary)

var game_manager
var stage_manager
var resource_manager
var great_people_system
var data_loader

var emergence_queue: Array = []
var last_check_turn: int = 0

func _ready():
	print("GreatPeopleEmergence initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	stage_manager = get_node_or_null("../StageManager")
	resource_manager = get_node_or_null("../ResourceManager")
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	data_loader = get_node_or_null("../DataLoader")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if data_loader:
		_load_great_people()

func _load_great_people():
	if great_people_system and data_loader.great_people_data.has("great_people"):
		great_people_system.load_great_people_from_data(data_loader.great_people_data.great_people)
		print("Great People loaded for emergence system")

func _on_turn_ended():
	if not great_people_system or not game_manager or not stage_manager:
		return
	
	var current_turn = game_manager.get_current_turn()
	var current_stage = stage_manager.get_current_stage()
	
	# Check every turn
	check_emergence_this_turn(current_turn, current_stage)

func check_emergence_this_turn(current_turn: int, current_stage: int):
	if not great_people_system:
		return
	
	var stats = _gather_current_stats()
	
	var newly_emerged = great_people_system.check_emergence_conditions(
		current_turn,
		current_stage,
		stats
	)
	
	for person_id in newly_emerged:
		_handle_emergence(person_id)

func _gather_current_stats() -> Dictionary:
	var stats = {}
	
	if resource_manager:
		stats["food"] = resource_manager.get_resource("food")
		stats["morale"] = resource_manager.get_resource("morale")
		stats["education"] = resource_manager.get_resource("education")
		stats["resistance"] = resource_manager.get_resource("resistance")
	
	return stats

func _handle_emergence(person_id: String):
	var person = great_people_system.get_person(person_id)
	if not person:
		return
	
	var person_data = {
		"id": person.id,
		"name": person.name,
		"title": person.title,
		"description": person.description,
		"type": person.type,
		"effects": person.effects
	}
	
	person_available.emit(person_id)
	person_emerged.emit(person_id, person_data)
	
	print("Great Person emerged: %s - %s" % [person.name, person.title])

func try_recruit_person(person_id: String) -> bool:
	if not great_people_system:
		return false
	
	var person = great_people_system.get_person(person_id)
	if not person:
		return false
	
	# Check if person has emerged
	if person_id not in great_people_system.get_emerged_people():
		print("Cannot recruit person who hasn't emerged yet")
		return false
	
	# Activate the person
	if great_people_system.activate_person(person_id):
		_apply_person_effects(person_id)
		print("Successfully recruited: %s" % person.name)
		return true
	
	return false

func _apply_person_effects(person_id: String):
	var person = great_people_system.get_person(person_id)
	if not person or not resource_manager:
		return
	
	# Apply immediate effects
	for effect_type in person.effects:
		var value = person.effects[effect_type]
		
		# Convert percentage bonuses to absolute values based on current resources
		match effect_type:
			"resistance":
				var current = resource_manager.get_resource("resistance")
				resource_manager.add_resource("resistance", current * value)
			"morale":
				var current = resource_manager.get_resource("morale")
				resource_manager.add_resource("morale", current * value)
			"education":
				var current = resource_manager.get_resource("education")
				resource_manager.add_resource("education", current * value)

func get_available_people() -> Array:
	if not great_people_system:
		return []
	
	return great_people_system.get_emerged_people()

func get_active_people() -> Array:
	if not great_people_system:
		return []
	
	return great_people_system.get_active_people()

func get_people_by_type(person_type: String) -> Array:
	if not great_people_system:
		return []
	
	return great_people_system.get_people_by_type(person_type)

func get_person_info(person_id: String) -> Dictionary:
	if not great_people_system:
		return {}
	
	var person = great_people_system.get_person(person_id)
	if not person:
		return {}
	
	return {
		"id": person.id,
		"name": person.name,
		"title": person.title,
		"description": person.description,
		"type": person.type,
		"effects": person.effects,
		"is_active": person.is_active,
		"detail_level": person.detail_level,
		"quotes": person.quotes
	}

func upgrade_person_detail(person_id: String):
	if great_people_system:
		great_people_system.upgrade_person_detail(person_id)
