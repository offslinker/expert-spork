extends GutTest

var data_loader

func before_each():
	data_loader = load("res://scripts/data_loader.gd").new()
	add_child_autofree(data_loader)

func test_load_culture_data():
	var success = data_loader.load_culture_data()
	assert_true(success, "Should load culture data successfully")
	assert_gt(data_loader.get_cultural_traits().size(), 0, "Should have cultural traits")

func test_load_technology_data():
	var success = data_loader.load_technology_data()
	assert_true(success, "Should load technology data successfully")
	assert_gt(data_loader.get_technologies().size(), 0, "Should have technologies")

func test_load_events_data():
	var success = data_loader.load_events_data()
	assert_true(success, "Should load events data successfully")
	assert_gt(data_loader.get_events().size(), 0, "Should have events")

func test_load_all_data():
	data_loader.load_all_data()
	assert_gt(data_loader.get_cultural_traits().size(), 0, "Should have cultural traits")
	assert_gt(data_loader.get_technologies().size(), 0, "Should have technologies")
	assert_gt(data_loader.get_events().size(), 0, "Should have events")

func test_get_trait_by_id():
	data_loader.load_culture_data()
	var cultural_trait = data_loader.get_trait_by_id("ancestral_wisdom")
	assert_eq(cultural_trait.get("name", ""), "Ancestral Wisdom", "Should find trait by ID")

func test_get_technology_by_id():
	data_loader.load_technology_data()
	var tech = data_loader.get_technology_by_id("irrigation")
	assert_eq(tech.get("name", ""), "Basic Irrigation", "Should find technology by ID")

func test_get_event_by_id():
	data_loader.load_events_data()
	var event = data_loader.get_event_by_id("first_harvest")
	assert_eq(event.get("title", ""), "The First Harvest", "Should find event by ID")

func test_data_loaded_signal():
	watch_signals(data_loader)
	data_loader.load_all_data()
	assert_signal_emitted(data_loader, "data_loaded")

func test_trait_has_required_fields():
	data_loader.load_culture_data()
	var traits = data_loader.get_cultural_traits()
	if traits.size() > 0:
		var cultural_trait = traits[0]
		assert_true(cultural_trait.has("id"), "Trait should have id field")
		assert_true(cultural_trait.has("name"), "Trait should have name field")
		assert_true(cultural_trait.has("description"), "Trait should have description field")

func test_technology_has_required_fields():
	data_loader.load_technology_data()
	var techs = data_loader.get_technologies()
	if techs.size() > 0:
		var tech = techs[0]
		assert_true(tech.has("id"), "Technology should have id field")
		assert_true(tech.has("name"), "Technology should have name field")
		assert_true(tech.has("cost"), "Technology should have cost field")
