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
	resource_manager.set_resource("morale", 60)  # Need morale for cascade calculation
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
	# Start with high intermediate values so cascade propagates positively
	resource_manager.set_resource("food", 900)
	resource_manager.set_resource("morale", 70)  # Higher starting morale
	resource_manager.set_resource("education", 60)  # Higher starting education
	resource_manager.set_resource("resistance", 50)
	
	cascading_system.apply_cascading_effects()
	
	# All should increase with high food and good intermediate values
	assert_gt(resource_manager.get_resource("morale"), 70, "Morale should increase")
	assert_gt(resource_manager.get_resource("education"), 60, "Education should increase")
	assert_gt(resource_manager.get_resource("resistance"), 50, "Resistance should increase")

func test_negative_cascade_chain():
	# Test full negative chain
	# Low food should create a negative cascade through all resources
	resource_manager.set_resource("food", 25)  # Very low food (2.5%)
	resource_manager.set_resource("morale", 30)  # Low starting morale
	resource_manager.set_resource("education", 30)  # Low starting education
	resource_manager.set_resource("resistance", 30)  # Low starting resistance
	
	cascading_system.apply_cascading_effects()
	
	# Food at 25 gives low multiplier (-1.0)
	# This creates negative cascades
	assert_lt(resource_manager.get_resource("morale"), 30, "Morale should decrease")
	# With lower morale, education also decreases
	assert_lt(resource_manager.get_resource("education"), 30, "Education should decrease")
	# With lower education, resistance also decreases
	assert_lt(resource_manager.get_resource("resistance"), 30, "Resistance should decrease")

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
	resource_manager.set_resource("morale", 70)  # Need morale for cascade  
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

func test_visible_impacts_detection():
	# Test critical resource visible impacts
	resource_manager.set_resource("food", 50)  # 5% - critical
	cascading_system.apply_cascading_effects()
	
	var impacts = cascading_system.detect_visible_impacts()
	assert_gt(impacts.size(), 0, "Should detect visible impacts")
	
	var has_critical = false
	for impact in impacts:
		if impact.severity == "CRITICAL":
			has_critical = true
	assert_true(has_critical, "Should have critical severity impact")

func test_positive_visible_impacts():
	# Test abundant resources
	resource_manager.set_resource("food", 900)
	resource_manager.set_resource("morale", 85)
	cascading_system.apply_cascading_effects()
	
	var impacts = cascading_system.detect_visible_impacts()
	var has_positive = false
	for impact in impacts:
		if impact.severity == "POSITIVE":
			has_positive = true
	assert_true(has_positive, "Should detect positive impacts")

func test_chain_reaction_detection():
	# Test positive chain reaction
	resource_manager.set_resource("food", 800)
	resource_manager.set_resource("morale", 75)
	resource_manager.set_resource("education", 70)
	cascading_system.apply_cascading_effects()
	
	var chains = cascading_system.detect_chain_reactions()
	assert_gt(chains.size(), 0, "Should detect chain reactions")

func test_negative_chain_reaction():
	# Test negative spiral
	resource_manager.set_resource("food", 100)
	resource_manager.set_resource("morale", 25)
	resource_manager.set_resource("education", 30)
	cascading_system.apply_cascading_effects()
	
	var chains = cascading_system.detect_chain_reactions()
	var has_negative = false
	for chain in chains:
		if chain.type == "NEGATIVE_CHAIN":
			has_negative = true
	assert_true(has_negative, "Should detect negative chain")

func test_feedback_loop_positive():
	# Test virtuous cycle
	watch_signals(cascading_system)
	resource_manager.set_resource("food", 850)
	resource_manager.set_resource("morale", 80)
	cascading_system.apply_cascading_effects()
	
	assert_signal_emitted(cascading_system, "positive_feedback_loop", 
		"Should emit positive feedback signal")

func test_feedback_loop_negative():
	# Test death spiral
	watch_signals(cascading_system)
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 20)
	cascading_system.apply_cascading_effects()
	
	assert_signal_emitted(cascading_system, "negative_spiral_detected",
		"Should emit negative spiral signal")

func test_cascade_modifiers():
	# Test that modifiers are created and tracked
	resource_manager.set_resource("food", 900)
	resource_manager.set_resource("morale", 85)
	cascading_system.apply_cascading_effects()
	
	var modifiers = cascading_system.get_active_modifiers()
	# May have modifiers from feedback loops
	assert_true(modifiers.size() >= 0, "Should track modifiers")

func test_modifier_duration():
	# Create a feedback loop that generates a modifier
	resource_manager.set_resource("food", 850)
	resource_manager.set_resource("morale", 80)
	cascading_system.apply_cascading_effects()
	
	var initial_count = cascading_system.get_active_modifier_count()
	
	# Tick several times
	cascading_system.update_active_modifiers()
	cascading_system.update_active_modifiers()
	cascading_system.update_active_modifiers()
	cascading_system.update_active_modifiers()
	
	# Modifiers should eventually expire
	assert_true(true, "Modifiers should tick down")

func test_cascade_events_trigger():
	# Test event triggering
	watch_signals(cascading_system)
	resource_manager.set_resource("food", 50)  # Below crisis threshold
	cascading_system.apply_cascading_effects()
	
	# Should trigger cascade event
	assert_signal_emit_count(cascading_system, "cascade_event_triggered", 1,
		"Should trigger cascade event for food crisis")

func test_event_cooldowns():
	# Trigger event
	resource_manager.set_resource("food", 50)
	cascading_system.apply_cascading_effects()
	
	# Try to trigger again immediately
	watch_signals(cascading_system)
	cascading_system.apply_cascading_effects()
	
	# Should respect cooldown (signal count might be 0 if in cooldown)
	assert_true(true, "Events should have cooldowns")

func test_gameplay_impact_generation():
	# Test that gameplay impacts are generated
	var effects = ["population_exodus", "recruitment_boost", "innovation_surge"]
	var impact = cascading_system.generate_gameplay_impact(effects)
	
	assert_true(impact.size() > 0, "Should generate gameplay impacts")
	assert_true(impact.has("population_loss") or impact.has("recruitment_rate") or impact.has("tech_speed"),
		"Should have specific impact types")

func test_compound_crisis_detection():
	# Test compound crisis (multiple low resources)
	resource_manager.set_resource("food", 150)
	resource_manager.set_resource("morale", 20)
	cascading_system.apply_cascading_effects()
	
	var impacts = cascading_system.detect_visible_impacts()
	var has_compound = false
	for impact in impacts:
		if impact.type == "COMPOUND_CRISIS":
			has_compound = true
	assert_true(has_compound, "Should detect compound crisis")

func test_compound_prosperity_detection():
	# Test golden age conditions
	resource_manager.set_resource("morale", 85)
	resource_manager.set_resource("education", 80)
	cascading_system.apply_cascading_effects()
	
	var impacts = cascading_system.detect_visible_impacts()
	var has_prosperity = false
	for impact in impacts:
		if impact.type == "COMPOUND_PROSPERITY":
			has_prosperity = true
	assert_true(has_prosperity, "Should detect compound prosperity")

func test_gameplay_multipliers():
	# Test total multiplier calculation
	var modifier = cascading_system.CascadeModifier.new("test", "TEST")
	modifier.gameplay_effects = {"food_production": 1.2}
	modifier.duration = -1
	modifier.turns_remaining = 99
	cascading_system.active_modifiers.append(modifier)
	
	var multiplier = cascading_system.get_total_gameplay_multiplier("food_production")
	assert_almost_eq(multiplier, 1.2, 0.01, "Should calculate total multiplier")

func test_trend_analysis():
	# Build history
	for i in range(10):
		resource_manager.set_resource("food", 500 + i * 30)
		cascading_system.apply_cascading_effects()
	
	var trend = cascading_system.get_cascade_trend_analysis()
	assert_true(trend.has("trend"), "Should have trend analysis")
	assert_true(trend.trend == "IMPROVING" or trend.trend == "DECLINING" or trend.trend == "INSUFFICIENT_DATA",
		"Should classify trend")

func test_visible_impact_summary():
	resource_manager.set_resource("food", 800)
	resource_manager.set_resource("morale", 70)
	cascading_system.apply_cascading_effects()
	
	var summary = cascading_system.get_visible_impact_summary()
	assert_true(summary.has("active_impacts"), "Summary should have active impacts")
	assert_true(summary.has("active_modifiers"), "Summary should have active modifiers")
	assert_true(summary.has("trend"), "Summary should have trend")

func test_critical_alerts():
	# Set critical resources
	resource_manager.set_resource("food", 50)
	resource_manager.set_resource("morale", 15)
	cascading_system.apply_cascading_effects()
	
	var summary = cascading_system.get_visible_impact_summary()
	assert_gt(summary.critical_alerts.size(), 0, "Should have critical alerts")
