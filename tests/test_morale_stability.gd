extends GutTest

var morale_stability
var resource_manager
var territory_control

func before_each():
	morale_stability = preload("res://scripts/morale_stability.gd").new()
	resource_manager = Node.new()
	resource_manager.set_script(preload("res://scripts/resource_manager.gd"))
	territory_control = Node.new()
	territory_control.set_script(preload("res://scripts/territory_control.gd"))
	
	add_child(resource_manager)
	add_child(territory_control)
	add_child(morale_stability)
	
	morale_stability.resource_manager = resource_manager
	morale_stability.territory_control = territory_control
	
	await get_tree().process_frame

func after_each():
	morale_stability.queue_free()
	resource_manager.queue_free()
	territory_control.queue_free()

func test_initialize_population_happiness():
	morale_stability.initialize()
	
	var happiness = morale_stability.get_population_happiness()
	assert_between(happiness, 0.0, 100.0, "Population happiness should be within valid range")

func test_happiness_factors_from_resources():
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 70)
	resource_manager.set_resource("education", 60)
	
	var factors = morale_stability.calculate_happiness_factors()
	
	assert_has(factors, "food_satisfaction", "Should have food satisfaction factor")
	assert_has(factors, "morale_level", "Should have morale level factor")
	assert_has(factors, "education_access", "Should have education access factor")
	assert_gt(factors.food_satisfaction, 0, "Food satisfaction should be positive")

func test_update_population_happiness():
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 70)
	
	var initial_happiness = morale_stability.get_population_happiness()
	morale_stability.update_population_happiness()
	var new_happiness = morale_stability.get_population_happiness()
	
	assert_true(new_happiness > 0, "Happiness should update")

func test_low_resources_decrease_happiness():
	morale_stability.set_population_happiness(60.0)
	resource_manager.set_resource("food", 10)
	resource_manager.set_resource("morale", 15)
	
	morale_stability.update_population_happiness()
	
	var happiness = morale_stability.get_population_happiness()
	assert_lt(happiness, 60.0, "Low resources should decrease happiness")

func test_high_resources_increase_happiness():
	morale_stability.set_population_happiness(50.0)
	resource_manager.set_resource("food", 90)
	resource_manager.set_resource("morale", 85)
	resource_manager.set_resource("education", 80)
	
	morale_stability.update_population_happiness()
	
	var happiness = morale_stability.get_population_happiness()
	assert_gt(happiness, 50.0, "High resources should increase happiness")

func test_happiness_affects_morale():
	morale_stability.set_population_happiness(80.0)
	var initial_morale = resource_manager.get_resource("morale")
	
	morale_stability.apply_happiness_effects()
	
	var current_morale = resource_manager.get_resource("morale")
	assert_gte(current_morale, initial_morale, "High happiness should maintain or boost morale")

func test_unhappiness_affects_morale():
	morale_stability.set_population_happiness(20.0)
	resource_manager.set_resource("morale", 60)
	
	morale_stability.apply_happiness_effects()
	
	var current_morale = resource_manager.get_resource("morale")
	assert_lt(current_morale, 60, "Low happiness should decrease morale")

func test_stability_levels():
	morale_stability.set_population_happiness(85.0)
	var level = morale_stability.get_stability_level()
	assert_eq(level, "high", "Should be high stability")
	
	morale_stability.set_population_happiness(50.0)
	level = morale_stability.get_stability_level()
	assert_eq(level, "medium", "Should be medium stability")
	
	morale_stability.set_population_happiness(20.0)
	level = morale_stability.get_stability_level()
	assert_eq(level, "low", "Should be low stability")
	
	morale_stability.set_population_happiness(5.0)
	level = morale_stability.get_stability_level()
	assert_eq(level, "critical", "Should be critical stability")

func test_happiness_from_territory_control():
	# Create territories with different happiness
	var pos1 = Vector2i(0, 0)
	var pos2 = Vector2i(1, 0)
	
	# Make territories player-controlled by setting native loyalty high
	territory_control.update_loyalty(pos1, 100.0, 0.0)
	territory_control.update_loyalty(pos2, 100.0, 0.0)
	
	territory_control.update_happiness(pos1, 5.0)  # 80% happiness
	territory_control.update_happiness(pos2, -30.0)  # 45% happiness
	
	var avg_happiness = morale_stability.calculate_average_territory_happiness()
	assert_between(avg_happiness, 40.0, 80.0, "Average should be between territory values")

func test_events_affect_happiness():
	morale_stability.set_population_happiness(60.0)
	
	morale_stability.apply_happiness_modifier("festival", 15.0)
	assert_eq(morale_stability.get_population_happiness(), 75.0, "Event should increase happiness")
	
	morale_stability.apply_happiness_modifier("tragedy", -20.0)
	assert_eq(morale_stability.get_population_happiness(), 55.0, "Event should decrease happiness")

func test_happiness_clamped():
	morale_stability.set_population_happiness(90.0)
	morale_stability.apply_happiness_modifier("major_victory", 50.0)
	assert_eq(morale_stability.get_population_happiness(), 100.0, "Happiness should be clamped to 100")
	
	morale_stability.set_population_happiness(10.0)
	morale_stability.apply_happiness_modifier("disaster", -50.0)
	assert_eq(morale_stability.get_population_happiness(), 0.0, "Happiness should be clamped to 0")

func test_happiness_decay_over_time():
	morale_stability.set_population_happiness(80.0)
	var initial = morale_stability.get_population_happiness()
	
	morale_stability.process_turn()
	
	# Happiness should naturally decay or stabilize based on resources
	var after = morale_stability.get_population_happiness()
	assert_true(after <= 100.0 and after >= 0.0, "Happiness should remain in valid range")

func test_suppression_affects_happiness():
	morale_stability.set_population_happiness(70.0)
	
	var state = {"suppression_level": 60}
	morale_stability.apply_suppression_impact(state)
	
	assert_lt(morale_stability.get_population_happiness(), 70.0, "Suppression should decrease happiness")

func test_cultural_activities_boost_happiness():
	morale_stability.set_population_happiness(50.0)
	
	morale_stability.apply_cultural_activity_bonus({"type": "celebration", "strength": 10})
	
	assert_gt(morale_stability.get_population_happiness(), 50.0, "Cultural activities should boost happiness")

func test_get_happiness_summary():
	resource_manager.set_resource("food", 70)
	resource_manager.set_resource("morale", 65)
	resource_manager.set_resource("education", 55)
	morale_stability.set_population_happiness(60.0)
	
	var summary = morale_stability.get_happiness_summary()
	
	assert_has(summary, "overall_happiness", "Should have overall happiness")
	assert_has(summary, "stability_level", "Should have stability level")
	assert_has(summary, "factors", "Should have contributing factors")
	assert_eq(summary.overall_happiness, 60.0, "Should report correct happiness")
