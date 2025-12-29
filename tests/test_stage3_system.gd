extends Node

# Test script for Stage 3 Choice System
# Validates the Liberation stage choice mechanics between
# armed resistance and cultural renaissance paths

var stage3_system = null

func _ready():
	print("=== Testing Stage 3 Choice System ===")
	
	# Load the Stage 3 system
	var Stage3System = load("res://scripts/stage3_system.gd")
	stage3_system = Stage3System.new()
	add_child(stage3_system)
	
	test_path_availability()
	test_armed_resistance_path()
	test_cultural_renaissance_path()
	test_path_consequences()
	test_path_progression()
	test_hybrid_approach()
	
	print("=== All Stage 3 Choice Tests Passed ===")
	get_tree().quit()

func test_path_availability():
	print("\n[TEST] Path Availability Check")
	
	# Check which paths are available based on game state
	var game_state = {
		"resistance_strength": 60,
		"cultural_preservation": 70,
		"military_support": 40,
		"international_support": 50,
		"population_morale": 65
	}
	
	var available_paths = stage3_system.get_available_paths(game_state)
	
	assert(available_paths.size() > 0, "At least one path should be available")
	assert(available_paths.has("armed_resistance") or available_paths.has("cultural_renaissance"),
		"Should have at least one main path")
	
	# Test with low military but high cultural values
	game_state.resistance_strength = 20
	game_state.military_support = 10
	game_state.cultural_preservation = 90
	
	available_paths = stage3_system.get_available_paths(game_state)
	assert(available_paths.has("cultural_renaissance"), 
		"Cultural renaissance should be available with high preservation")
	
	print("✓ Path availability works correctly")

func test_armed_resistance_path():
	print("\n[TEST] Armed Resistance Path")
	
	var path = stage3_system.get_path_details("armed_resistance")
	
	assert(path != null, "Armed resistance path should exist")
	assert(path.has("name"), "Path should have a name")
	assert(path.has("requirements"), "Path should have requirements")
	assert(path.has("stages"), "Path should have stages")
	assert(path.has("consequences"), "Path should have consequences")
	
	# Test requirements
	var game_state = {
		"resistance_strength": 70,
		"military_support": 50,
		"population_morale": 60
	}
	
	var can_pursue = stage3_system.check_path_requirements(game_state, "armed_resistance")
	assert(can_pursue, "Should be able to pursue armed resistance with good stats")
	
	# Test with insufficient strength
	game_state.resistance_strength = 30
	can_pursue = stage3_system.check_path_requirements(game_state, "armed_resistance")
	assert(not can_pursue, "Should not pursue armed resistance with low strength")
	
	print("✓ Armed resistance path works")

func test_cultural_renaissance_path():
	print("\n[TEST] Cultural Renaissance Path")
	
	var path = stage3_system.get_path_details("cultural_renaissance")
	
	assert(path != null, "Cultural renaissance path should exist")
	assert(path.has("name"), "Path should have a name")
	assert(path.has("requirements"), "Path should have requirements")
	assert(path.has("stages"), "Path should have stages")
	
	# Test requirements
	var game_state = {
		"cultural_preservation": 80,
		"education_level": 70,
		"international_support": 60
	}
	
	var can_pursue = stage3_system.check_path_requirements(game_state, "cultural_renaissance")
	assert(can_pursue, "Should be able to pursue cultural renaissance with good stats")
	
	print("✓ Cultural renaissance path works")

func test_path_consequences():
	print("\n[TEST] Path Consequences")
	
	# Test armed resistance consequences
	var armed_consequences = stage3_system.get_path_consequences("armed_resistance")
	
	assert(armed_consequences.has("short_term"), "Should have short-term consequences")
	assert(armed_consequences.has("long_term"), "Should have long-term consequences")
	assert(armed_consequences.has("risks"), "Should have risks")
	
	# Test cultural renaissance consequences
	var cultural_consequences = stage3_system.get_path_consequences("cultural_renaissance")
	
	assert(cultural_consequences.has("short_term"), "Should have short-term consequences")
	assert(cultural_consequences.has("long_term"), "Should have long-term consequences")
	
	# Consequences should be different
	assert(armed_consequences.long_term != cultural_consequences.long_term,
		"Different paths should have different long-term consequences")
	
	print("✓ Path consequences are properly defined")

func test_path_progression():
	print("\n[TEST] Path Progression")
	
	# Initialize a path
	var game_state = {
		"resistance_strength": 70,
		"cultural_preservation": 60
	}
	
	stage3_system.initialize_path(game_state, "armed_resistance")
	
	var progress = stage3_system.get_path_progress("armed_resistance")
	assert(progress != null, "Progress should be tracked")
	assert(progress.has("current_stage"), "Should track current stage")
	assert(progress.has("completion"), "Should track completion percentage")
	
	# Advance the path
	stage3_system.advance_path("armed_resistance", {"battle_won": true})
	
	var new_progress = stage3_system.get_path_progress("armed_resistance")
	assert(new_progress.completion > progress.completion or 
		   new_progress.current_stage > progress.current_stage,
		   "Progress should advance")
	
	print("✓ Path progression works")

func test_hybrid_approach():
	print("\n[TEST] Hybrid Approach")
	
	# Test ability to balance both paths
	var game_state = {
		"resistance_strength": 60,
		"cultural_preservation": 70,
		"military_support": 45,
		"international_support": 55,
		"education_level": 65
	}
	
	var hybrid_possible = stage3_system.check_hybrid_approach(game_state)
	
	# Should be possible with balanced stats
	assert(hybrid_possible, "Hybrid approach should be possible with balanced stats")
	
	# Get hybrid consequences
	var hybrid_consequences = stage3_system.get_hybrid_consequences(game_state)
	assert(hybrid_consequences != null, "Should have hybrid consequences")
	
	print("✓ Hybrid approach mechanics work")
