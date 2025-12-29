extends GutTest

var gp_system
var test_data

func before_each():
	gp_system = load("res://scripts/great_people_system.gd").new()
	add_child_autofree(gp_system)
	
	test_data = [
		{
			"id": "test_poet",
			"name": "Test Poet",
			"title": "Voice of the People",
			"description": "A test poet",
			"type": "poet",
			"stage_available": 0,
			"effects": {"resistance": 0.2, "morale": 0.1},
			"unlock_condition": {"min_turn": 5},
			"quotes": ["Test quote 1", "Test quote 2"]
		},
		{
			"id": "test_philosopher",
			"name": "Test Philosopher",
			"title": "Seeker of Truth",
			"description": "A test philosopher",
			"type": "philosopher",
			"stage_available": 0,
			"effects": {"education": 0.15},
			"unlock_condition": {"min_turn": 3, "min_education": 10},
			"quotes": ["Know thyself"]
		}
	]

func test_load_great_people():
	gp_system.load_great_people_from_data(test_data)
	assert_eq(gp_system.available_people.size(), 2, "Should load 2 great people")

func test_emergence_by_turn():
	gp_system.load_great_people_from_data(test_data)
	var emerged = gp_system.check_emergence_conditions(5, 0, {})
	assert_gt(emerged.size(), 0, "Should have emerged people at turn 5")

func test_emergence_with_stats_requirement():
	gp_system.load_great_people_from_data(test_data)
	var stats = {"education": 15}
	var emerged = gp_system.check_emergence_conditions(5, 0, stats)
	assert_true("test_philosopher" in emerged, "Philosopher should emerge with enough education")

func test_emergence_prevented_by_stats():
	gp_system.load_great_people_from_data(test_data)
	var stats = {"education": 5}
	var emerged = gp_system.check_emergence_conditions(5, 0, stats)
	assert_false("test_philosopher" in emerged, "Philosopher should not emerge without enough education")

func test_activate_person():
	gp_system.load_great_people_from_data(test_data)
	gp_system.emerge_person("test_poet")
	var success = gp_system.activate_person("test_poet")
	assert_true(success, "Should activate emerged person")
	assert_true("test_poet" in gp_system.active_people, "Person should be in active list")

func test_cannot_activate_unemerged():
	gp_system.load_great_people_from_data(test_data)
	var success = gp_system.activate_person("test_poet")
	assert_false(success, "Should not activate unemerged person")

func test_get_total_effects():
	gp_system.load_great_people_from_data(test_data)
	gp_system.emerge_person("test_poet")
	gp_system.activate_person("test_poet")
	var effects = gp_system.get_total_effects()
	assert_almost_eq(effects.get("resistance", 0.0), 0.2, 0.01, "Should get resistance bonus")
	assert_almost_eq(effects.get("morale", 0.0), 0.1, 0.01, "Should get morale bonus")

func test_detail_level_upgrade():
	var DetailLevel = load("res://scripts/great_people_system.gd").DetailLevel
	gp_system.load_great_people_from_data(test_data)
	var person = gp_system.get_person("test_poet")
	assert_eq(person.detail_level, DetailLevel.SILHOUETTE, "Should start at silhouette")
	gp_system.upgrade_person_detail("test_poet")
	assert_eq(person.detail_level, DetailLevel.BASIC, "Should upgrade to basic")

func test_get_random_quote():
	gp_system.load_great_people_from_data(test_data)
	var quote = gp_system.get_random_quote("test_poet")
	assert_ne(quote, "", "Should return a quote")

func test_emergence_signal():
	watch_signals(gp_system)
	gp_system.load_great_people_from_data(test_data)
	gp_system.emerge_person("test_poet")
	assert_signal_emitted(gp_system, "great_person_emerged")

func test_get_people_by_type():
	gp_system.load_great_people_from_data(test_data)
	var poets = gp_system.get_people_by_type("poet")
	assert_eq(poets.size(), 1, "Should find 1 poet")
	assert_eq(poets[0].name, "Test Poet", "Should be the test poet")
