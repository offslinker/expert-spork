extends GutTest

var resource_manager
var cascading_system

func before_each():
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(resource_manager)
	cascading_system = load("res://scripts/resource_cascading.gd").new()
	add_child_autofree(cascading_system)
	cascading_system.resource_manager = resource_manager

func test_food_to_morale_cascade():
	# High food should boost morale
	resource_manager.set_resource("food", 800)
	resource_manager.set_resource("morale", 50)
	cascading_system.apply_cascading_effects()
	
	assert_gt(resource_manager.get_resource("morale"), 50, "High food should boost morale")

func test_low_food_morale_penalty():
	# Low food should decrease morale
	resource_manager.set_resource("food", 50)
	resource_manager.set_resource("morale", 50)
	cascading_system.apply_cascading_effects()
	
	assert_lt(resource_manager.get_resource("morale"), 50, "Low food should decrease morale")

func test_morale_to_education_cascade():
	# High morale should boost education effectiveness
	resource_manager.set_resource("morale", 90)
	resource_manager.set_resource("education", 30)
	cascading_system.apply_cascading_effects()
	
	assert_gt(resource_manager.get_resource("education"), 30, "High morale should boost education")

func test_low_morale_education_penalty():
	# Low morale should decrease education
	resource_manager.set_resource("morale", 10)
	resource_manager.set_resource("education", 30)
	cascading_system.apply_cascading_effects()
	
	assert_lt(resource_manager.get_resource("education"), 30, "Low morale should decrease education")

func test_education_to_resistance_cascade():
	# High education should boost resistance effectiveness
	resource_manager.set_resource("education", 80)
	resource_manager.set_resource("resistance", 20)
	cascading_system.apply_cascading_effects()
	
	assert_gt(resource_manager.get_resource("resistance"), 20, "High education should boost resistance")

func test_critical_food_cascade():
	# Critical food should have severe morale penalty
	resource_manager.set_resource("food", 10)
	resource_manager.set_resource("morale", 50)
	cascading_system.apply_cascading_effects()
	
	var morale_loss = 50 - resource_manager.get_resource("morale")
	assert_gt(morale_loss, 2, "Critical food should cause significant morale loss")

func test_full_cascade_chain():
	# Test full chain: food → morale → education → resistance
	resource_manager.set_resource("food", 900)
	resource_manager.set_resource("morale", 50)
	resource_manager.set_resource("education", 20)
	resource_manager.set_resource("resistance", 10)
	
	cascading_system.apply_cascading_effects()
	
	# All should increase with high food
	assert_gt(resource_manager.get_resource("morale"), 50, "Morale should increase")
	assert_gt(resource_manager.get_resource("education"), 20, "Education should increase")
	assert_gt(resource_manager.get_resource("resistance"), 10, "Resistance should increase")

func test_negative_cascade_chain():
	# Test full negative chain
	resource_manager.set_resource("food", 30)
	resource_manager.set_resource("morale", 50)
	resource_manager.set_resource("education", 50)
	resource_manager.set_resource("resistance", 50)
	
	cascading_system.apply_cascading_effects()
	
	# All should decrease with low food
	assert_lt(resource_manager.get_resource("morale"), 50, "Morale should decrease")
	assert_lt(resource_manager.get_resource("education"), 50, "Education should decrease")
	assert_lt(resource_manager.get_resource("resistance"), 50, "Resistance should decrease")

func test_get_cascade_multiplier():
	# Test multiplier calculation for high resource
	var multiplier = cascading_system.get_cascade_multiplier("food", 800)
	assert_gt(multiplier, 1.0, "High food should have positive multiplier")
	
	# Test multiplier for low resource
	multiplier = cascading_system.get_cascade_multiplier("food", 50)
	assert_lt(multiplier, 1.0, "Low food should have negative multiplier")

func test_cascade_thresholds():
	# Test that thresholds work correctly
	var thresholds = cascading_system.get_cascade_thresholds()
	assert_true(thresholds.has("critical"), "Should have critical threshold")
	assert_true(thresholds.has("low"), "Should have low threshold")
	assert_true(thresholds.has("medium"), "Should have medium threshold")
	assert_true(thresholds.has("high"), "Should have high threshold")
	assert_true(thresholds.has("abundant"), "Should have abundant threshold")

func test_resistance_boost_from_education():
	# High education should significantly boost resistance effectiveness
	resource_manager.set_resource("education", 95)
	resource_manager.set_resource("resistance", 30)
	
	var initial_resistance = resource_manager.get_resource("resistance")
	cascading_system.apply_cascading_effects()
	
	var boost = resource_manager.get_resource("resistance") - initial_resistance
	assert_gt(boost, 1.0, "High education should provide significant resistance boost")

func test_starvation_effects():
	# Near-zero food should have catastrophic effects
	resource_manager.set_resource("food", 5)
	resource_manager.set_resource("morale", 80)
	resource_manager.set_resource("education", 60)
	
	cascading_system.apply_cascading_effects()
	
	# Morale should drop significantly
	assert_lt(resource_manager.get_resource("morale"), 70, "Starvation should drastically reduce morale")

func test_prosperity_effects():
	# Abundant food should boost everything
	resource_manager.set_resource("food", 950)
	resource_manager.set_resource("morale", 40)
	resource_manager.set_resource("education", 30)
	resource_manager.set_resource("resistance", 20)
	
	cascading_system.apply_cascading_effects()
	
	# All resources should benefit from prosperity
	assert_gt(resource_manager.get_resource("morale"), 42, "Prosperity should boost morale")
	assert_gt(resource_manager.get_resource("education"), 30, "Prosperity should boost education")

func test_cascade_signals():
	# Test that cascade events emit appropriate signals
	watch_signals(cascading_system)
	
	resource_manager.set_resource("food", 900)
	cascading_system.apply_cascading_effects()
	
	assert_signal_emitted(cascading_system, "cascade_applied", "Should emit cascade signal")

func test_education_culture_output():
	# High education should boost cultural output (if culture system is integrated)
	resource_manager.set_resource("education", 85)
	
	var output_multiplier = cascading_system.get_cultural_output_multiplier()
	assert_gt(output_multiplier, 1.0, "High education should boost cultural output")
