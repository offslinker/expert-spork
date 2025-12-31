extends GutTest

var education_impact
var resource_manager
var culture_system
var development_system

func before_each():
	education_impact = preload("res://scripts/education_impact.gd").new()
	resource_manager = Node.new()
	resource_manager.set_script(preload("res://scripts/resource_manager.gd"))
	culture_system = Node.new()
	culture_system.set_script(preload("res://scripts/culture_system.gd"))
	development_system = Node.new()
	development_system.set_script(preload("res://scripts/development_system.gd"))
	
	add_child(resource_manager)
	add_child(culture_system)
	add_child(development_system)
	add_child(education_impact)
	
	education_impact.resource_manager = resource_manager
	education_impact.culture_system = culture_system
	education_impact.development_system = development_system
	
	await get_tree().process_frame

func after_each():
	education_impact.queue_free()
	resource_manager.queue_free()
	culture_system.queue_free()
	development_system.queue_free()

func test_calculate_cultural_output_multiplier():
	resource_manager.set_resource("education", 80)
	
	var multiplier = education_impact.calculate_cultural_output_multiplier()
	
	assert_gt(multiplier, 1.0, "High education should boost cultural output")

func test_low_education_reduces_cultural_output():
	resource_manager.set_resource("education", 20)
	
	var multiplier = education_impact.calculate_cultural_output_multiplier()
	
	assert_lt(multiplier, 1.0, "Low education should reduce cultural output")

func test_calculate_resistance_capability_multiplier():
	resource_manager.set_resource("education", 75)
	
	var multiplier = education_impact.calculate_resistance_capability_multiplier()
	
	assert_gt(multiplier, 1.0, "High education should boost resistance capability")

func test_low_education_reduces_resistance():
	resource_manager.set_resource("education", 15)
	
	var multiplier = education_impact.calculate_resistance_capability_multiplier()
	
	assert_lt(multiplier, 1.0, "Low education should reduce resistance capability")

func test_education_level_tiers():
	resource_manager.set_resource("education", 85)
	var tier = education_impact.get_education_tier()
	assert_eq(tier, "advanced", "Should be advanced tier")
	
	resource_manager.set_resource("education", 60)
	tier = education_impact.get_education_tier()
	assert_eq(tier, "moderate", "Should be moderate tier")
	
	resource_manager.set_resource("education", 35)
	tier = education_impact.get_education_tier()
	assert_eq(tier, "basic", "Should be basic tier")
	
	resource_manager.set_resource("education", 15)
	tier = education_impact.get_education_tier()
	assert_eq(tier, "minimal", "Should be minimal tier")

func test_apply_cultural_output_bonus():
	resource_manager.set_resource("education", 80)
	
	var base_output = 10.0
	var enhanced_output = education_impact.apply_cultural_output_bonus(base_output)
	
	assert_gt(enhanced_output, base_output, "Should enhance cultural output")

func test_apply_resistance_capability_bonus():
	resource_manager.set_resource("education", 70)
	
	var base_capability = 20.0
	var enhanced = education_impact.apply_resistance_capability_bonus(base_capability)
	
	assert_gt(enhanced, base_capability, "Should enhance resistance capability")

func test_education_unlocks_cultural_actions():
	resource_manager.set_resource("education", 50)
	
	var unlocked = education_impact.get_unlocked_cultural_actions()
	
	assert_true(unlocked.size() > 0, "Should unlock cultural actions")
	assert_true(unlocked.has("advanced_literature") == false, "Should not unlock advanced actions")

func test_high_education_unlocks_advanced_actions():
	resource_manager.set_resource("education", 85)
	
	var unlocked = education_impact.get_unlocked_cultural_actions()
	
	assert_true(unlocked.has("advanced_literature"), "Should unlock advanced literature")
	assert_true(unlocked.has("university"), "Should unlock university")

func test_education_unlocks_resistance_strategies():
	resource_manager.set_resource("education", 60)
	
	var strategies = education_impact.get_unlocked_resistance_strategies()
	
	assert_true(strategies.size() > 0, "Should unlock resistance strategies")

func test_advanced_education_unlocks_complex_strategies():
	resource_manager.set_resource("education", 90)
	
	var strategies = education_impact.get_unlocked_resistance_strategies()
	
	assert_true(strategies.has("psychological_warfare"), "Should unlock psychological warfare")
	assert_true(strategies.has("intelligence_networks"), "Should unlock intelligence networks")

func test_education_affects_great_people_emergence():
	resource_manager.set_resource("education", 75)
	
	var emergence_bonus = education_impact.get_great_people_emergence_bonus()
	
	assert_gt(emergence_bonus, 0.0, "High education should boost great people emergence")

func test_education_affects_cultural_preservation():
	resource_manager.set_resource("education", 80)
	
	var preservation_bonus = education_impact.get_cultural_preservation_bonus()
	
	assert_gt(preservation_bonus, 1.0, "High education should boost cultural preservation")

func test_process_turn_applies_bonuses():
	resource_manager.set_resource("education", 70)
	var initial_resistance = resource_manager.get_resource("resistance")
	
	education_impact.process_turn()
	
	# Education should have some passive effect
	var summary = education_impact.get_impact_summary()
	assert_has(summary, "cultural_output_multiplier", "Should have cultural output multiplier")
	assert_has(summary, "resistance_capability_multiplier", "Should have resistance capability multiplier")

func test_literacy_rate_calculation():
	resource_manager.set_resource("education", 60)
	
	var literacy = education_impact.calculate_literacy_rate()
	
	assert_between(literacy, 0.0, 100.0, "Literacy rate should be between 0-100")
	assert_gt(literacy, 50.0, "Education 60 should give >50% literacy")

func test_knowledge_preservation_score():
	resource_manager.set_resource("education", 75)
	
	var preservation = education_impact.calculate_knowledge_preservation()
	
	assert_between(preservation, 0.0, 100.0, "Knowledge preservation should be 0-100")

func test_get_education_effects_description():
	resource_manager.set_resource("education", 65)
	
	var description = education_impact.get_effects_description()
	
	assert_string_contains(description, "Cultural", "Should mention cultural effects")
	assert_string_contains(description, "Resistance", "Should mention resistance effects")

func test_education_synergy_with_culture():
	resource_manager.set_resource("education", 75)
	culture_system.acquire_trait("oral_storytelling")
	
	var synergy = education_impact.calculate_culture_synergy()
	
	assert_gt(synergy, 0.0, "Should detect synergy with cultural traits")

func test_education_impact_on_identity_strength():
	resource_manager.set_resource("education", 80)
	
	var identity_bonus = education_impact.get_identity_strength_bonus()
	
	assert_gt(identity_bonus, 0.0, "High education should boost identity strength")
