extends Node

# Test script for Defeat Conditions
# Validates that the game can be lost through various failure states

var victory_system = null

func _ready():
	print("=== Testing Defeat Conditions ===")
	
	# Load the victory system
	var VictorySystem = load("res://scripts/victory_system.gd")
	victory_system = VictorySystem.new()
	add_child(victory_system)
	
	test_cultural_extinction()
	test_population_collapse()
	test_total_assimilation()
	test_morale_collapse()
	test_resource_depletion()
	test_territorial_loss()
	test_near_defeat_survival()
	
	print("=== All Defeat Condition Tests Passed ===")
	get_tree().quit()

func test_cultural_extinction():
	print("\n[TEST] Cultural Extinction Defeat")
	
	var game_state = {
		"cultural_preservation": 5,
		"language_speakers": 10,
		"spiritual_practices_maintained": 0
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with cultural extinction")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason == "Your culture was completely eradicated", "Should have correct defeat reason")
	
	print("✓ Cultural extinction defeat works")

func test_population_collapse():
	print("\n[TEST] Population Collapse Defeat")
	
	var game_state = {
		"population_survival": 15,
		"cultural_preservation": 50
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with population collapse")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason == "Your population was reduced below sustainable levels", "Should have correct defeat reason")
	
	print("✓ Population collapse defeat works")

func test_total_assimilation():
	print("\n[TEST] Total Assimilation Defeat")
	
	var game_state = {
		"cultural_preservation": 3,
		"language_preservation": 2,
		"identity_strength": 5
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with total assimilation")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason == "Your people were completely absorbed into the colonial culture", "Should have correct defeat reason")
	
	print("✓ Total assimilation defeat works")

func test_morale_collapse():
	print("\n[TEST] Morale Collapse Defeat")
	
	var game_state = {
		"morale": 2,
		"population_survival": 50,
		"cultural_preservation": 40
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with complete morale collapse")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason != "", "Should have defeat reason")
	
	print("✓ Morale collapse defeat works")

func test_resource_depletion():
	print("\n[TEST] Resource Depletion Defeat")
	
	var game_state = {
		"food": 2,
		"morale": 8,
		"education_level": 5,
		"population_survival": 50
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with critical resource depletion")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason != "", "Should have defeat reason")
	
	print("✓ Resource depletion defeat works")

func test_territorial_loss():
	print("\n[TEST] Territorial Loss Defeat")
	
	var game_state = {
		"territorial_integrity": 5,
		"population_survival": 50,
		"current_stage": 2  # Liberation stage
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(is_defeat, "Should be defeat with complete territorial loss in Liberation stage")
	
	var reason = victory_system.get_defeat_reason(game_state)
	assert(reason != "", "Should have defeat reason")
	
	print("✓ Territorial loss defeat works")

func test_near_defeat_survival():
	print("\n[TEST] Near-Defeat Survival (No False Positives)")
	
	# Test values just above defeat thresholds
	var game_state = {
		"cultural_preservation": 25,
		"population_survival": 25,
		"language_preservation": 25,
		"identity_strength": 25,
		"morale": 15,
		"food": 15,
		"territorial_integrity": 25
	}
	
	var is_defeat = victory_system.check_defeat_condition(game_state)
	assert(not is_defeat, "Should NOT be defeat with marginal values above thresholds")
	
	print("✓ Near-defeat survival works (no false positives)")
