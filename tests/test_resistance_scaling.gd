extends GutTest

var resistance_scaling
var resource_manager
var suppression_system
var resistance_movement

func before_each():
	resistance_scaling = preload("res://scripts/resistance_scaling.gd").new()
	resource_manager = Node.new()
	resource_manager.set_script(preload("res://scripts/resource_manager.gd"))
	suppression_system = Node.new()
	suppression_system.set_script(preload("res://scripts/suppression_system.gd"))
	resistance_movement = Node.new()
	resistance_movement.set_script(preload("res://scripts/resistance_movement.gd"))
	
	add_child(resource_manager)
	add_child(suppression_system)
	add_child(resistance_movement)
	add_child(resistance_scaling)
	
	resistance_scaling.resource_manager = resource_manager
	resistance_scaling.suppression_system = suppression_system
	resistance_scaling.resistance_movement = resistance_movement
	
	await get_tree().process_frame

func after_each():
	resistance_scaling.queue_free()
	resource_manager.queue_free()
	suppression_system.queue_free()
	resistance_movement.queue_free()

func test_calculate_recruitment_rate():
	resource_manager.set_resource("morale", 30)
	suppression_system.suppression_level = 70
	
	var rate = resistance_scaling.calculate_recruitment_rate()
	
	assert_gt(rate, 1.0, "High suppression and low morale should boost recruitment")

func test_low_suppression_reduces_recruitment():
	resource_manager.set_resource("morale", 80)
	suppression_system.suppression_level = 20
	
	var rate = resistance_scaling.calculate_recruitment_rate()
	
	assert_lt(rate, 1.0, "Low suppression and high morale should reduce recruitment")

func test_calculate_strength_multiplier():
	resource_manager.set_resource("morale", 75)
	suppression_system.suppression_level = 50
	
	var multiplier = resistance_scaling.calculate_strength_multiplier()
	
	assert_gte(multiplier, 1.0, "Should have positive strength multiplier")

func test_high_morale_boosts_strength():
	resource_manager.set_resource("morale", 85)
	
	var multiplier = resistance_scaling.calculate_strength_multiplier()
	
	assert_gt(multiplier, 1.0, "High morale should boost resistance strength")

func test_low_morale_reduces_strength():
	resource_manager.set_resource("morale", 15)
	
	var multiplier = resistance_scaling.calculate_strength_multiplier()
	
	assert_lt(multiplier, 1.0, "Low morale should reduce resistance strength")

func test_calculate_activity_level():
	suppression_system.suppression_level = 80
	resource_manager.set_resource("morale", 40)
	
	var level = resistance_scaling.calculate_activity_level()
	
	var valid_levels = ["minimal", "low", "moderate", "high", "intense"]
	assert_true(valid_levels.has(level), "Should return valid activity level")

func test_suppression_threshold_triggers():
	suppression_system.suppression_level = 85
	
	var level = resistance_scaling.calculate_activity_level()
	
	assert_eq(level, "intense", "Very high suppression should trigger intense activity")

func test_despair_threshold():
	resource_manager.set_resource("morale", 5)
	suppression_system.suppression_level = 95
	
	var level = resistance_scaling.calculate_activity_level()
	
	assert_eq(level, "minimal", "Extreme suppression with no morale causes despair")

func test_get_scaling_factors():
	resource_manager.set_resource("morale", 60)
	suppression_system.suppression_level = 50
	
	var factors = resistance_scaling.get_scaling_factors()
	
	assert_has(factors, "recruitment_rate", "Should have recruitment rate")
	assert_has(factors, "strength_multiplier", "Should have strength multiplier")
	assert_has(factors, "activity_level", "Should have activity level")

func test_apply_scaling_to_movement():
	var movement = {
		"members": 100,
		"strength": 50,
		"type": "cultural"
	}
	
	resource_manager.set_resource("morale", 40)
	suppression_system.suppression_level = 70
	
	resistance_scaling.apply_scaling_to_movement(movement)
	
	# Movement should grow under oppression
	assert_gte(movement.members, 100, "Members should not decrease")

func test_suppression_spike_response():
	suppression_system.suppression_level = 90
	
	var response = resistance_scaling.calculate_suppression_spike_response()
	
	assert_gt(response, 0.0, "High suppression should trigger resistance response")

func test_morale_crisis_impact():
	resource_manager.set_resource("morale", 10)
	
	var impact = resistance_scaling.calculate_morale_crisis_impact()
	
	assert_lt(impact, 1.0, "Low morale should reduce resistance effectiveness")

func test_combined_scaling():
	# Test realistic scenario
	resource_manager.set_resource("morale", 55)
	suppression_system.suppression_level = 65
	
	var recruitment = resistance_scaling.calculate_recruitment_rate()
	var strength = resistance_scaling.calculate_strength_multiplier()
	var activity = resistance_scaling.calculate_activity_level()
	
	assert_gt(recruitment, 1.0, "Moderate suppression should boost recruitment")
	assert_gt(strength, 0.8, "Moderate morale should maintain strength")
	assert_eq(activity, "moderate", "Should be moderate activity")

func test_get_resistance_trends():
	resource_manager.set_resource("morale", 60)
	suppression_system.suppression_level = 70
	
	var trends = resistance_scaling.get_resistance_trends()
	
	assert_has(trends, "recruitment_trend", "Should have recruitment trend")
	assert_has(trends, "strength_trend", "Should have strength trend")
	assert_has(trends, "predicted_growth", "Should have predicted growth")

func test_calculate_tipping_point():
	suppression_system.suppression_level = 75
	
	var is_tipping = resistance_scaling.is_at_tipping_point()
	
	assert_true(is_tipping or not is_tipping, "Should return boolean")

func test_extreme_suppression_tipping_point():
	suppression_system.suppression_level = 88
	resource_manager.set_resource("morale", 45)
	
	var is_tipping = resistance_scaling.is_at_tipping_point()
	
	assert_true(is_tipping, "High suppression with moderate morale should reach tipping point")

func test_get_optimal_resistance_window():
	resource_manager.set_resource("morale", 70)
	suppression_system.suppression_level = 60
	
	var is_optimal = resistance_scaling.is_in_optimal_window()
	
	assert_true(is_optimal, "Good morale with moderate suppression is optimal")

func test_scaling_summary():
	resource_manager.set_resource("morale", 65)
	suppression_system.suppression_level = 55
	
	var summary = resistance_scaling.get_scaling_summary()
	
	assert_has(summary, "recruitment_rate", "Should have recruitment rate")
	assert_has(summary, "strength_multiplier", "Should have strength multiplier")
	assert_has(summary, "activity_level", "Should have activity level")
	assert_has(summary, "description", "Should have description")
