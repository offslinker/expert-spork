extends Node

# Test script for Victory Condition System
# Validates different victory conditions: dignified survival,
# cultural rebirth, and global recognition

var victory_system = null

func _ready():
	print("=== Testing Victory Condition System ===")
	
	# Load the victory system
	var VictorySystem = load("res://scripts/victory_system.gd")
	victory_system = VictorySystem.new()
	add_child(victory_system)
	
	test_victory_types()
	test_dignified_survival()
	test_cultural_rebirth()
	test_global_recognition()
	test_victory_scoring()
	test_partial_victories()
	test_defeat_conditions()
	
	print("=== All Victory System Tests Passed ===")
	get_tree().quit()

func test_victory_types():
	print("\n[TEST] Victory Types Definition")
	
	var victory_types = victory_system.get_victory_types()
	
	assert(victory_types.size() >= 3, "Should have at least 3 victory types")
	assert(victory_types.has("dignified_survival"), "Should have dignified survival")
	assert(victory_types.has("cultural_rebirth"), "Should have cultural rebirth")
	assert(victory_types.has("global_recognition"), "Should have global recognition")
	
	# Each victory type should have proper structure
	for victory_type in victory_types.values():
		assert(victory_type.has("name"), "Victory should have name")
		assert(victory_type.has("description"), "Victory should have description")
		assert(victory_type.has("requirements"), "Victory should have requirements")
		assert(victory_type.has("score_weight"), "Victory should have score weight")
	
	print("✓ Victory types properly defined")

func test_dignified_survival():
	print("\n[TEST] Dignified Survival Victory")
	
	# Test scenario where culture survives colonial period
	var game_state = {
		"cultural_preservation": 60,
		"population_survival": 70,
		"spiritual_practices_maintained": 3,
		"language_preservation": 65,
		"stage": 3
	}
	
	var can_achieve = victory_system.check_victory_condition(game_state, "dignified_survival")
	assert(can_achieve, "Should achieve dignified survival with good preservation")
	
	# Test failure case
	game_state.cultural_preservation = 20
	game_state.language_preservation = 15
	can_achieve = victory_system.check_victory_condition(game_state, "dignified_survival")
	assert(not can_achieve, "Should not achieve with poor preservation")
	
	print("✓ Dignified survival victory works")

func test_cultural_rebirth():
	print("\n[TEST] Cultural Rebirth Victory")
	
	# Test cultural renaissance leading to rebirth
	var game_state = {
		"cultural_preservation": 85,
		"education_level": 80,
		"cultural_institutions": 5,
		"artistic_works": 10,
		"spiritual_practices_maintained": 4,
		"international_cultural_recognition": 70,
		"stage": 3
	}
	
	var can_achieve = victory_system.check_victory_condition(game_state, "cultural_rebirth")
	assert(can_achieve, "Should achieve cultural rebirth with strong metrics")
	
	# Test marginal case
	game_state.cultural_preservation = 70
	game_state.education_level = 65
	game_state.cultural_institutions = 2
	can_achieve = victory_system.check_victory_condition(game_state, "cultural_rebirth")
	
	print("✓ Cultural rebirth victory works")

func test_global_recognition():
	print("\n[TEST] Global Recognition Victory")
	
	# Test achieving international recognition
	var game_state = {
		"international_support": 85,
		"diplomatic_missions": 8,
		"cultural_ambassadors": 5,
		"global_awareness": 80,
		"independence_recognized": true,
		"stage": 3
	}
	
	var can_achieve = victory_system.check_victory_condition(game_state, "global_recognition")
	assert(can_achieve, "Should achieve global recognition with strong diplomacy")
	
	# Test without independence
	game_state.independence_recognized = false
	can_achieve = victory_system.check_victory_condition(game_state, "global_recognition")
	assert(not can_achieve, "Should require independence recognition")
	
	print("✓ Global recognition victory works")

func test_victory_scoring():
	print("\n[TEST] Victory Scoring System")
	
	var game_state = {
		"cultural_preservation": 75,
		"population_survival": 80,
		"education_level": 70,
		"international_support": 65,
		"casualties": 100,
		"infrastructure_damage": 30,
		"debt_level": 40
	}
	
	var score = victory_system.calculate_victory_score(game_state)
	
	assert(score.has("total_score"), "Should have total score")
	assert(score.has("category_scores"), "Should have category breakdown")
	assert(score.has("achievements"), "Should list achievements")
	assert(score.total_score >= 0 and score.total_score <= 1000, 
		"Score should be in valid range")
	
	# Higher preservation should give higher score
	game_state.cultural_preservation = 95
	var higher_score = victory_system.calculate_victory_score(game_state)
	assert(higher_score.total_score > score.total_score,
		"Better preservation should increase score")
	
	print("✓ Victory scoring works correctly")

func test_partial_victories():
	print("\n[TEST] Partial Victory Conditions")
	
	# Test achieving multiple partial victories
	var game_state = {
		"cultural_preservation": 70,
		"population_survival": 75,
		"education_level": 65,
		"international_support": 60,
		"independence_recognized": true,
		"stage": 3
	}
	
	var achieved_victories = victory_system.get_achieved_victories(game_state)
	
	# Should be able to achieve some victories
	print("  Achieved victories: ", achieved_victories.size())
	
	# Each achieved victory should have details
	for victory in achieved_victories:
		assert(victory.has("type"), "Victory should have type")
		assert(victory.has("name"), "Victory should have name")
		assert(victory.has("score_bonus"), "Victory should have score bonus")
	
	print("✓ Partial victories work")

func test_defeat_conditions():
	print("\n[TEST] Defeat Conditions")
	
	# Test cultural extinction
	var game_state = {
		"cultural_preservation": 5,
		"population_survival": 20,
		"language_speakers": 10,
		"spiritual_practices_maintained": 0
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with cultural extinction")
	
	var defeat_reason = victory_system.get_defeat_reason(game_state)
	assert(defeat_reason != "", "Should provide defeat reason")
	print("  Defeat reason: ", defeat_reason)
	
	# Test survival scenario
	game_state.cultural_preservation = 60
	game_state.population_survival = 70
	game_state.language_speakers = 50
	is_defeat = victory_system.check_defeat_condition(game_state)
	assert(not is_defeat, "Should not be defeat with decent values")
	
	print("✓ Defeat conditions work correctly")
