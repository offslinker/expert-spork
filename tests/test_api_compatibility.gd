extends GutTest

# Integration test to verify API compatibility across systems
# This prevents runtime errors from calling non-existent functions

var resource_manager
var great_people_system
var population_conversion
var territory_control
var audio_manager

func before_each():
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(resource_manager)
	
	great_people_system = load("res://scripts/great_people_system.gd").new()
	add_child_autofree(great_people_system)
	
	population_conversion = load("res://scripts/population_conversion.gd").new()
	add_child_autofree(population_conversion)
	
	territory_control = load("res://scripts/territory_control.gd").new()
	add_child_autofree(territory_control)
	
	audio_manager = load("res://scripts/audio_manager.gd").new()
	add_child_autofree(audio_manager)

# ResourceManager API Tests
func test_resource_manager_has_get_resource():
	assert_has_method(resource_manager, "get_resource", "ResourceManager should have get_resource() method")

func test_resource_manager_get_resource_accepts_string():
	# Should not crash
	var food = resource_manager.get_resource("food")
	assert_typeof(food, TYPE_FLOAT, "get_resource should return float")

func test_resource_manager_no_get_food():
	assert_does_not_have(resource_manager, "get_food", "ResourceManager should NOT have get_food() - use get_resource('food') instead")

func test_resource_manager_no_get_morale():
	assert_does_not_have(resource_manager, "get_morale", "ResourceManager should NOT have get_morale() - use get_resource('morale') instead")

func test_resource_manager_no_get_education():
	assert_does_not_have(resource_manager, "get_education", "ResourceManager should NOT have get_education() - use get_resource('education') instead")

# GreatPeopleSystem API Tests
func test_great_people_has_get_active_people():
	assert_has_method(great_people_system, "get_active_people", "GreatPeopleSystem should have get_active_people() method")

func test_great_people_no_get_active_great_people():
	assert_does_not_have(great_people_system, "get_active_great_people", "Use get_active_people() instead")

func test_great_people_has_get_person():
	assert_has_method(great_people_system, "get_person", "GreatPeopleSystem should have get_person() method")

func test_great_people_get_person_returns_null_or_object():
	var person = great_people_system.get_person("nonexistent")
	assert_true(person == null, "get_person should return null for non-existent person")

# PopulationConversion API Tests
func test_population_conversion_has_get_unconverted_percentage():
	assert_has_method(population_conversion, "get_unconverted_percentage", "PopulationConversion should have get_unconverted_percentage() method")

func test_population_conversion_get_unconverted_percentage_returns_float():
	var pct = population_conversion.get_unconverted_percentage()
	assert_typeof(pct, TYPE_FLOAT, "get_unconverted_percentage should return float")
	assert_gte(pct, 0.0, "Percentage should be >= 0")
	assert_lte(pct, 100.0, "Percentage should be <= 100")

# TerritoryControl API Tests
func test_territory_control_has_get_territory():
	assert_has_method(territory_control, "get_territory", "TerritoryControl should have get_territory() method")

# AudioManager API Tests
func test_audio_manager_has_play_sfx():
	assert_has_method(audio_manager, "play_sfx", "AudioManager should have play_sfx() method")

# Map API Tests
func test_map_script_loads():
	var MapScript = load("res://scripts/map.gd")
	assert_not_null(MapScript, "Map script should exist and load")

# Helper assertions
func assert_has_method(obj, method_name: String, message: String = ""):
	assert_true(obj.has_method(method_name), message if message else "Object should have method: " + method_name)

func assert_does_not_have(obj, method_name: String, message: String = ""):
	assert_false(obj.has_method(method_name), message if message else "Object should NOT have method: " + method_name)
