extends GutTest

var dev_system

func before_each():
	dev_system = load("res://scripts/development_system.gd").new()
	add_child_autofree(dev_system)

func test_initialization():
	assert_gt(dev_system.available_technologies.size(), 0, "Should have technologies")
	assert_gt(dev_system.active_bonuses.size(), 0, "Should have starting bonuses")

func test_research_basic_tech():
	dev_system.add_research_points(20)
	var success = dev_system.research_technology("irrigation")
	assert_true(success, "Should research irrigation")
	assert_true("irrigation" in dev_system.researched_technologies, "Irrigation should be researched")

func test_insufficient_research_points():
	dev_system.research_points = 5
	var success = dev_system.research_technology("irrigation")
	assert_false(success, "Should not research without enough points")

func test_prerequisite_check():
	dev_system.add_research_points(100)
	var can_research = dev_system.can_research("advanced_farming")
	assert_false(can_research, "Cannot research without prerequisite")
	
	dev_system.research_technology("irrigation")
	can_research = dev_system.can_research("advanced_farming")
	assert_true(can_research, "Can research with prerequisite")

func test_technology_bonuses_applied():
	dev_system.add_research_points(20)
	dev_system.research_technology("irrigation")
	var food_bonus = dev_system.get_total_modifier("food")
	assert_almost_eq(food_bonus, 0.15, 0.01, "Should get food bonus from irrigation")

func test_multiple_bonuses():
	dev_system.add_research_points(50)
	dev_system.research_technology("herbal_medicine")
	var morale = dev_system.get_total_modifier("morale")
	var education = dev_system.get_total_modifier("education")
	assert_gt(morale, 0, "Should have morale bonus")
	assert_gt(education, 0, "Should have education bonus")

func test_foundational_bonus():
	var starting_education = dev_system.get_total_modifier("education")
	assert_gt(starting_education, 0, "Should have ancestral legacy education bonus")

func test_research_signal():
	watch_signals(dev_system)
	dev_system.add_research_points(20)
	dev_system.research_technology("pottery")
	assert_signal_emitted(dev_system, "technology_researched")

func test_get_researchable_technologies():
	dev_system.add_research_points(20)
	var researchable = dev_system.get_researchable_technologies()
	assert_gt(researchable.size(), 0, "Should have researchable technologies")

func test_duplicate_research_prevented():
	dev_system.add_research_points(30)
	dev_system.research_technology("pottery")
	var success = dev_system.research_technology("pottery")
	assert_false(success, "Should not research same tech twice")

func test_research_points_consumed():
	dev_system.add_research_points(20)
	var initial_points = dev_system.research_points
	dev_system.research_technology("irrigation")
	assert_lt(dev_system.research_points, initial_points, "Research points should be consumed")
