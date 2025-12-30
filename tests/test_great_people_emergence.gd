extends GutTest

var emergence_system
var great_people_system
var game_manager
var stage_manager
var resource_manager
var data_loader

func before_each():
	# Create mock systems
	game_manager = autofree(Node.new())
	game_manager.set_script(preload("res://scripts/game_manager.gd"))
	game_manager.current_turn = 1
	add_child_autofree(game_manager)
	
	stage_manager = autofree(preload("res://scripts/stage_manager.gd").new())
	add_child_autofree(stage_manager)
	
	resource_manager = autofree(preload("res://scripts/resource_manager.gd").new())
	add_child_autofree(resource_manager)
	
	great_people_system = autofree(preload("res://scripts/great_people_system.gd").new())
	add_child_autofree(great_people_system)
	
	data_loader = autofree(preload("res://scripts/data_loader.gd").new())
	add_child_autofree(data_loader)
	
	emergence_system = autofree(preload("res://scripts/great_people_emergence.gd").new())
	add_child_autofree(emergence_system)
	
	# Wait for ready
	await wait_frames(2)
	
	# Ensure references are set (in case node lookup didn't work in test environment)
	emergence_system.resource_manager = resource_manager
	emergence_system.game_manager = game_manager
	emergence_system.stage_manager = stage_manager
	emergence_system.great_people_system = great_people_system
	emergence_system.data_loader = data_loader

func test_initialization():
	assert_not_null(emergence_system, "Emergence system should be created")
	assert_not_null(emergence_system.great_people_system, "Should find great people system")

func test_gather_stats():
	resource_manager.set_resource("food", 100)
	resource_manager.set_resource("morale", 75)
	resource_manager.set_resource("education", 50)
	resource_manager.set_resource("resistance", 0.5)
	
	var stats = emergence_system._gather_current_stats()
	
	assert_eq(stats.food, 100, "Should gather food stat")
	assert_eq(stats.morale, 75, "Should gather morale stat")
	assert_eq(stats.education, 50, "Should gather education stat")
	assert_eq(stats.resistance, 0.5, "Should gather resistance stat")

func test_emergence_check():
	# Load test data
	var test_data = {
		"great_people": [
			{
				"id": "test_poet",
				"name": "Test Poet",
				"title": "Test Title",
				"description": "Test description",
				"type": "poet",
				"stage_available": 0,
				"effects": {"morale": 0.1},
				"unlock_condition": {
					"min_turn": 2
				},
				"quotes": ["Test quote"]
			}
		]
	}
	
	great_people_system.load_great_people_from_data(test_data.great_people)
	
	# Set turn to 2 to meet condition
	game_manager.current_turn = 2
	
	emergence_system.check_emergence_this_turn(2, 0)
	
	var emerged = great_people_system.get_emerged_people()
	assert_true("test_poet" in emerged, "Poet should emerge when conditions met")

func test_recruit_person():
	# Load and emerge a person
	var test_data = {
		"great_people": [
			{
				"id": "test_revolutionary",
				"name": "Test Revolutionary",
				"title": "Test Title",
				"description": "Test description",
				"type": "revolutionary",
				"stage_available": 0,
				"effects": {"resistance": 0.2},
				"unlock_condition": {},
				"quotes": []
			}
		]
	}
	
	great_people_system.load_great_people_from_data(test_data.great_people)
	great_people_system.emerge_person("test_revolutionary")
	
	# Set initial resistance
	resource_manager.set_resource("resistance", 0.5)
	
	var success = emergence_system.try_recruit_person("test_revolutionary")
	
	assert_true(success, "Should successfully recruit emerged person")
	var active = great_people_system.get_active_people()
	assert_true("test_revolutionary" in active, "Person should be active after recruitment")

func test_cannot_recruit_unemerged():
	# Load person but don't emerge
	var test_data = {
		"great_people": [
			{
				"id": "test_educator",
				"name": "Test Educator",
				"title": "Test Title",
				"description": "Test description",
				"type": "educator",
				"stage_available": 0,
				"effects": {"education": 0.15},
				"unlock_condition": {"min_turn": 100},
				"quotes": []
			}
		]
	}
	
	great_people_system.load_great_people_from_data(test_data.great_people)
	
	var success = emergence_system.try_recruit_person("test_educator")
	
	assert_false(success, "Should not recruit person who hasn't emerged")

func test_get_person_info():
	var test_data = {
		"great_people": [
			{
				"id": "test_philosopher",
				"name": "Test Philosopher",
				"title": "Wise One",
				"description": "Very wise",
				"type": "philosopher",
				"stage_available": 0,
				"effects": {"education": 0.2},
				"unlock_condition": {},
				"quotes": ["Wisdom quote"]
			}
		]
	}
	
	great_people_system.load_great_people_from_data(test_data.great_people)
	great_people_system.emerge_person("test_philosopher")
	
	var info = emergence_system.get_person_info("test_philosopher")
	
	assert_eq(info.name, "Test Philosopher", "Should return person name")
	assert_eq(info.title, "Wise One", "Should return person title")
	assert_eq(info.type, "philosopher", "Should return person type")

func test_people_by_type():
	var test_data = {
		"great_people": [
			{
				"id": "poet1",
				"name": "Poet One",
				"title": "First Poet",
				"description": "Description",
				"type": "poet",
				"stage_available": 0,
				"effects": {},
				"unlock_condition": {},
				"quotes": []
			},
			{
				"id": "poet2",
				"name": "Poet Two",
				"title": "Second Poet",
				"description": "Description",
				"type": "poet",
				"stage_available": 0,
				"effects": {},
				"unlock_condition": {},
				"quotes": []
			},
			{
				"id": "philosopher1",
				"name": "Philosopher",
				"title": "The Wise",
				"description": "Description",
				"type": "philosopher",
				"stage_available": 0,
				"effects": {},
				"unlock_condition": {},
				"quotes": []
			}
		]
	}
	
	great_people_system.load_great_people_from_data(test_data.great_people)
	
	var poets = emergence_system.get_people_by_type("poet")
	assert_eq(poets.size(), 2, "Should find two poets")
