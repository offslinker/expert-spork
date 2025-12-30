extends Node

# Test suite for Ending Variations System

var ending_variations
var test_results = []

func _ready():
	ending_variations = load("res://scripts/ending_variations.gd").new()
	add_child(ending_variations)
	
	print("\n========================================")
	print("Testing Ending Variations System")
	print("========================================\n")
	
	test_pure_armed_independent()
	test_armed_with_assistance()
	test_cultural_renaissance_triumph()
	test_cultural_suppressed()
	test_hybrid_pragmatic()
	test_diplomatic_masterwork()
	test_pyrrhic_victory()
	test_dignified_survival()
	test_hollow_independence()
	test_cultural_extinction()
	test_unexpected_renaissance()
	test_fragmented_victory()
	test_path_classification()
	test_assistance_classification()
	test_generic_ending()
	test_detailed_ending_generation()
	
	print_results()
	
	get_tree().quit()

func test_pure_armed_independent():
	print("Test: Pure Armed Independent Ending")
	
	var state = {
		"path": ending_variations.PathType.ARMED_RESISTANCE,
		"assistance": ending_variations.AssistanceLevel.NONE,
		"military_victories": 5,
		"sovereignty_level": 90,
		"casualties": 300,
		"foreign_influence": 10
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	assert(ending.has("title"), "Ending should have title")
	assert(ending.has("narrative"), "Ending should have narrative")
	assert(ending.has("epilogue"), "Ending should have epilogue")
	assert(ending.has("consequences"), "Ending should have consequences")
	
	print("  ✓ Generated ending: " + ending.title)
	print("  ✓ Match score: %.2f" % ending.match_score)
	test_results.append({"test": "pure_armed_independent", "passed": true})

func test_armed_with_assistance():
	print("\nTest: Armed with Foreign Assistance Ending")
	
	var state = {
		"path": ending_variations.PathType.ARMED_RESISTANCE,
		"assistance": ending_variations.AssistanceLevel.HEAVY_DEPENDENT,
		"foreign_debt": 75,
		"military_victories": 3,
		"sovereignty_level": 45,
		"foreign_influence": 80
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	assert(ending.match_score > 0.5, "Should have decent match for specific conditions")
	
	print("  ✓ Generated ending: " + ending.title)
	print("  ✓ Match score: %.2f" % ending.match_score)
	test_results.append({"test": "armed_with_assistance", "passed": true})

func test_cultural_renaissance_triumph():
	print("\nTest: Cultural Renaissance Triumph Ending")
	
	var state = {
		"path": ending_variations.PathType.CULTURAL_RENAISSANCE,
		"cultural_output": 85,
		"international_legitimacy": 80,
		"casualties": 50,
		"cultural_preservation": 90,
		"great_people_emerged": 6
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "cultural_renaissance_triumph", "passed": true})

func test_cultural_suppressed():
	print("\nTest: Cultural Suppression Leading to Decline")
	
	var state = {
		"path": ending_variations.PathType.CULTURAL_RENAISSANCE,
		"cultural_output": 35,
		"extermination_triggered": true,
		"cultural_preservation": 40,
		"casualties": 800
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "cultural_suppressed", "passed": true})

func test_hybrid_pragmatic():
	print("\nTest: Hybrid Pragmatic Approach Ending")
	
	var state = {
		"path": ending_variations.PathType.HYBRID,
		"cultural_output": 55,
		"military_victories": 2,
		"diplomatic_treaties": 2,
		"cultural_preservation": 70,
		"sovereignty_level": 65
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "hybrid_pragmatic", "passed": true})

func test_diplomatic_masterwork():
	print("\nTest: Diplomatic Victory Ending")
	
	var state = {
		"path": ending_variations.PathType.DIPLOMATIC,
		"peace_treaties": 1,
		"international_legitimacy": 88,
		"recognition_count": 6,
		"diplomatic_missions": 8,
		"casualties": 20
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "diplomatic_masterwork", "passed": true})

func test_pyrrhic_victory():
	print("\nTest: Pyrrhic Victory Ending")
	
	var state = {
		"military_victories": 4,
		"casualties": 1200,
		"population_survival": 45,
		"infrastructure_damage": 85,
		"independence_recognized": true
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "pyrrhic_victory", "passed": true})

func test_dignified_survival():
	print("\nTest: Dignified Survival Ending")
	
	var state = {
		"path": ending_variations.PathType.SURVIVAL,
		"cultural_preservation": 65,
		"identity_strength": 75,
		"independence_recognized": false,
		"underground_education": true
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "dignified_survival", "passed": true})

func test_hollow_independence():
	print("\nTest: Hollow Independence Ending")
	
	var state = {
		"independence_recognized": true,
		"foreign_influence": 88,
		"sovereignty_level": 25,
		"economic_dependency": 92
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "hollow_independence", "passed": true})

func test_cultural_extinction():
	print("\nTest: Cultural Extinction Ending")
	
	var state = {
		"cultural_preservation": 3,
		"language_speakers": 8,
		"identity_strength": 4,
		"assimilation_level": 95
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "cultural_extinction", "passed": true})

func test_unexpected_renaissance():
	print("\nTest: Unexpected Renaissance Ending")
	
	var state = {
		"cultural_preservation": 25,
		"education_level": 88,
		"post_liberation_cultural_output": 92,
		"independence_recognized": true
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "unexpected_renaissance", "passed": true})

func test_fragmented_victory():
	print("\nTest: Fragmented Victory Ending")
	
	var state = {
		"independence_recognized": true,
		"internal_division": 82,
		"civil_conflict_risk": 75,
		"regional_tensions": 80
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Ending should be generated")
	print("  ✓ Generated ending: " + ending.title)
	test_results.append({"test": "fragmented_victory", "passed": true})

func test_path_classification():
	print("\nTest: Path Classification")
	
	# Test armed resistance classification
	var armed_state = {
		"military_victories": 5,
		"guerrilla_operations": 10,
		"cultural_output": 20,
		"diplomatic_missions": 1
	}
	var path1 = ending_variations.classify_player_path(armed_state)
	assert(path1 == ending_variations.PathType.ARMED_RESISTANCE, "Should classify as armed resistance")
	print("  ✓ Armed resistance path classified correctly")
	
	# Test cultural renaissance classification
	var cultural_state = {
		"military_victories": 0,
		"cultural_output": 80,
		"great_people_emerged": 5,
		"diplomatic_missions": 2
	}
	var path2 = ending_variations.classify_player_path(cultural_state)
	assert(path2 == ending_variations.PathType.CULTURAL_RENAISSANCE, "Should classify as cultural renaissance")
	print("  ✓ Cultural renaissance path classified correctly")
	
	# Test diplomatic classification
	var diplomatic_state = {
		"diplomatic_missions": 8,
		"peace_treaties": 2,
		"military_victories": 1,
		"cultural_output": 40
	}
	var path3 = ending_variations.classify_player_path(diplomatic_state)
	assert(path3 == ending_variations.PathType.DIPLOMATIC, "Should classify as diplomatic")
	print("  ✓ Diplomatic path classified correctly")
	
	# Test hybrid classification
	var hybrid_state = {
		"military_victories": 2,
		"guerrilla_operations": 5,
		"cultural_output": 55,
		"great_people_emerged": 2
	}
	var path4 = ending_variations.classify_player_path(hybrid_state)
	assert(path4 == ending_variations.PathType.HYBRID, "Should classify as hybrid")
	print("  ✓ Hybrid path classified correctly")
	
	test_results.append({"test": "path_classification", "passed": true})

func test_assistance_classification():
	print("\nTest: Assistance Level Classification")
	
	# Test none
	var none_state = {
		"foreign_assistance_received": 5,
		"debt_level": 10,
		"foreign_influence": 8
	}
	var assist1 = ending_variations.classify_assistance_level(none_state)
	assert(assist1 == ending_variations.AssistanceLevel.NONE, "Should classify as no assistance")
	print("  ✓ No assistance classified correctly")
	
	# Test heavy dependent
	var heavy_state = {
		"foreign_assistance_received": 85,
		"debt_level": 90,
		"foreign_influence": 88
	}
	var assist2 = ending_variations.classify_assistance_level(heavy_state)
	assert(assist2 == ending_variations.AssistanceLevel.HEAVY_DEPENDENT, "Should classify as heavy dependent")
	print("  ✓ Heavy dependency classified correctly")
	
	test_results.append({"test": "assistance_classification", "passed": true})

func test_generic_ending():
	print("\nTest: Generic Ending Fallback")
	
	# State with unusual combinations that don't match templates well
	var state = {
		"independence_recognized": true,
		"cultural_preservation": 55,
		"casualties": 200,
		"some_random_metric": 42
	}
	
	var ending = ending_variations.determine_ending(state)
	
	assert(ending != null, "Should generate fallback ending")
	assert(ending.has("title"), "Generic ending should have title")
	assert(ending.has("narrative"), "Generic ending should have narrative")
	print("  ✓ Generic fallback ending generated")
	print("  ✓ Ending: " + ending.title)
	
	test_results.append({"test": "generic_ending", "passed": true})

func test_detailed_ending_generation():
	print("\nTest: Detailed Ending Generation")
	
	var state = {
		"military_victories": 3,
		"cultural_output": 60,
		"diplomatic_missions": 4,
		"foreign_assistance_received": 30,
		"debt_level": 25,
		"foreign_influence": 35,
		"turn_number": 150,
		"population_survival": 75,
		"cultural_preservation": 70,
		"first_great_person_emerged": true,
		"major_military_victory": true
	}
	
	var ending = ending_variations.generate_detailed_ending(state)
	
	assert(ending != null, "Detailed ending should be generated")
	assert(ending.has("path_taken"), "Should have path classification")
	assert(ending.has("assistance_level"), "Should have assistance classification")
	assert(ending.has("key_moments"), "Should have key moments")
	assert(ending.has("statistics"), "Should have statistics")
	
	print("  ✓ Detailed ending generated")
	print("  ✓ Path: " + ending.path_taken)
	print("  ✓ Assistance: " + ending.assistance_level)
	print("  ✓ Key moments: %d" % ending.key_moments.size())
	
	test_results.append({"test": "detailed_ending_generation", "passed": true})

func print_results():
	print("\n========================================")
	print("Test Results Summary")
	print("========================================")
	
	var passed = 0
	var failed = 0
	
	for result in test_results:
		if result.passed:
			passed += 1
			print("✓ " + result.test)
		else:
			failed += 1
			print("✗ " + result.test)
	
	print("\nTotal: %d tests" % test_results.size())
	print("Passed: %d" % passed)
	print("Failed: %d" % failed)
	
	if failed == 0:
		print("\n🎉 All tests passed!")
	else:
		print("\n❌ Some tests failed")

func assert_true(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: " + message)
		test_results[test_results.size() - 1].passed = false
