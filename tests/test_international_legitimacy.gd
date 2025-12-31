extends GutTest

# Test International Legitimacy System for Diplomatic Autonomy Victory

var international_legitimacy
var diplomatic_system
var game_manager
var resource_manager
var stage_manager
var victory_system
var territorial_integrity

func before_each():
	international_legitimacy = load("res://scripts/international_legitimacy.gd").new()
	diplomatic_system = load("res://scripts/diplomatic_system.gd").new()
	game_manager = load("res://scripts/game_manager.gd").new()
	resource_manager = load("res://scripts/resource_manager.gd").new()
	stage_manager = load("res://scripts/stage_manager.gd").new()
	victory_system = load("res://scripts/victory_system.gd").new()
	territorial_integrity = load("res://scripts/territorial_integrity.gd").new()
	
	add_child(international_legitimacy)
	add_child(diplomatic_system)
	add_child(game_manager)
	add_child(resource_manager)
	add_child(stage_manager)
	add_child(victory_system)
	add_child(territorial_integrity)
	
	international_legitimacy.diplomatic_system = diplomatic_system
	international_legitimacy.game_manager = game_manager
	international_legitimacy.resource_manager = resource_manager
	international_legitimacy.stage_manager = stage_manager
	international_legitimacy.victory_system = victory_system
	international_legitimacy.territorial_integrity = territorial_integrity

func after_each():
	international_legitimacy.queue_free()
	diplomatic_system.queue_free()
	game_manager.queue_free()
	resource_manager.queue_free()
	stage_manager.queue_free()
	victory_system.queue_free()
	territorial_integrity.queue_free()

func test_international_legitimacy_initialization():
	assert_not_null(international_legitimacy, "International legitimacy should be created")
	assert_has_method(international_legitimacy, "calculate_legitimacy")
	assert_has_method(international_legitimacy, "get_legitimacy_status")
	assert_has_method(international_legitimacy, "check_autonomy_victory_eligibility")

func test_calculate_legitimacy_high_support():
	# Setup high international support
	diplomatic_system.international_support = 85.0
	diplomatic_system.global_awareness = 80.0
	diplomatic_system.sovereignty_level = 90
	
	var legitimacy = international_legitimacy.calculate_legitimacy()
	assert_gt(legitimacy, 75.0, "High support should give high legitimacy")

func test_calculate_legitimacy_low_support():
	# Setup low international support
	diplomatic_system.international_support = 20.0
	diplomatic_system.global_awareness = 25.0
	diplomatic_system.sovereignty_level = 40
	
	var legitimacy = international_legitimacy.calculate_legitimacy()
	assert_lt(legitimacy, 40.0, "Low support should give low legitimacy")

func test_legitimacy_status_classification():
	# Test different legitimacy levels
	var status_high = international_legitimacy.get_legitimacy_status(85.0)
	assert_eq(status_high, "recognized", "High legitimacy should be recognized")
	
	var status_mid = international_legitimacy.get_legitimacy_status(60.0)
	assert_eq(status_mid, "emerging", "Medium legitimacy should be emerging")
	
	var status_low = international_legitimacy.get_legitimacy_status(35.0)
	assert_eq(status_low, "contested", "Low legitimacy should be contested")
	
	var status_very_low = international_legitimacy.get_legitimacy_status(15.0)
	assert_eq(status_very_low, "unrecognized", "Very low legitimacy should be unrecognized")

func test_recognition_from_major_powers():
	# Test that recognition from major powers increases legitimacy
	diplomatic_system.add_recognition("United States")
	diplomatic_system.add_recognition("France")
	diplomatic_system.add_recognition("United Kingdom")
	
	var legitimacy = international_legitimacy.calculate_legitimacy()
	assert_gt(legitimacy, 30.0, "Multiple recognitions should boost legitimacy")

func test_sovereignty_affects_legitimacy():
	# Test that high sovereignty increases legitimacy
	diplomatic_system.sovereignty_level = 95
	diplomatic_system.international_support = 50.0
	
	var legitimacy_high_sovereignty = international_legitimacy.calculate_legitimacy()
	
	# Compare with low sovereignty
	diplomatic_system.sovereignty_level = 30
	var legitimacy_low_sovereignty = international_legitimacy.calculate_legitimacy()
	
	assert_gt(legitimacy_high_sovereignty, legitimacy_low_sovereignty, 
		"High sovereignty should give higher legitimacy")

func test_diplomatic_missions_boost_legitimacy():
	# Complete several diplomatic missions
	diplomatic_system.completed_missions_count = 8
	diplomatic_system.international_support = 60.0
	
	var legitimacy = international_legitimacy.calculate_legitimacy()
	assert_gt(legitimacy, 50.0, "Many completed missions should boost legitimacy")

func test_check_autonomy_victory_eligibility():
	# Setup scenario eligible for autonomy victory
	diplomatic_system.international_support = 80.0
	diplomatic_system.global_awareness = 75.0
	diplomatic_system.sovereignty_level = 85
	diplomatic_system.completed_missions_count = 6
	diplomatic_system.recognized_by = ["Nation1", "Nation2", "Nation3"]  # Need at least 3
	resource_manager.resources = {"morale": 70, "food": 60, "education": 65}
	
	var eligible = international_legitimacy.check_autonomy_victory_eligibility()
	assert_true(eligible, "Should be eligible for diplomatic autonomy victory")

func test_autonomy_victory_requires_minimum_legitimacy():
	# Test that low legitimacy prevents autonomy victory
	diplomatic_system.international_support = 30.0
	diplomatic_system.global_awareness = 25.0
	diplomatic_system.sovereignty_level = 40
	resource_manager.resources = {"morale": 70, "food": 60, "education": 65}
	
	var eligible = international_legitimacy.check_autonomy_victory_eligibility()
	assert_false(eligible, "Low legitimacy should prevent autonomy victory")

func test_autonomy_victory_requires_sovereignty():
	# Test that low sovereignty prevents autonomy victory
	diplomatic_system.international_support = 80.0
	diplomatic_system.global_awareness = 75.0
	diplomatic_system.sovereignty_level = 35  # Too low
	resource_manager.resources = {"morale": 70, "food": 60, "education": 65}
	
	var eligible = international_legitimacy.check_autonomy_victory_eligibility()
	assert_false(eligible, "Low sovereignty should prevent autonomy victory")

func test_legitimacy_tracking_over_time():
	# Test tracking legitimacy changes
	game_manager.current_turn = 1
	diplomatic_system.international_support = 50.0
	var legitimacy_1 = international_legitimacy.calculate_legitimacy()
	international_legitimacy.record_legitimacy_snapshot(legitimacy_1)
	
	# Improve support on a later turn
	game_manager.current_turn = 5
	diplomatic_system.international_support = 70.0
	var legitimacy_2 = international_legitimacy.calculate_legitimacy()
	international_legitimacy.record_legitimacy_snapshot(legitimacy_2)
	
	var improvement_rate = international_legitimacy.get_legitimacy_improvement_rate()
	assert_gt(improvement_rate, 0.0, "Should detect legitimacy improvement")

func test_treaty_obligations_affect_legitimacy():
	# Test that treaty obligations impact legitimacy
	international_legitimacy.add_treaty_obligation("Trade Agreement", 50)
	international_legitimacy.add_treaty_obligation("Non-Aggression Pact", 70)
	
	var treaty_score = international_legitimacy.calculate_treaty_compliance()
	assert_gt(treaty_score, 0.0, "Treaty obligations should contribute to legitimacy")

func test_international_incidents_affect_legitimacy():
	# Test that incidents can harm legitimacy
	international_legitimacy.record_incident("border_skirmish", -5.0)
	international_legitimacy.record_incident("treaty_violation", -10.0)
	
	var penalty = international_legitimacy.get_incident_penalty()
	assert_lt(penalty, 0.0, "Negative incidents should reduce legitimacy")

func test_cultural_diplomacy_bonus():
	# Test that cultural achievements boost legitimacy
	international_legitimacy.record_cultural_achievement("international_exhibition", 8.0)
	international_legitimacy.record_cultural_achievement("academic_exchange", 5.0)
	
	var cultural_bonus = international_legitimacy.get_cultural_diplomacy_bonus()
	assert_gt(cultural_bonus, 0.0, "Cultural achievements should boost legitimacy")

func test_legitimacy_signals():
	# Test signal emissions
	watch_signals(international_legitimacy)
	
	# Trigger legitimacy change
	diplomatic_system.international_support = 85.0
	international_legitimacy.update_legitimacy()
	
	# Should emit appropriate signals

func test_regional_recognition_vs_global():
	# Test that regional recognition is weighted differently
	var regional_legitimacy = international_legitimacy.calculate_regional_legitimacy()
	var global_legitimacy = international_legitimacy.calculate_global_legitimacy()
	
	# Both should contribute to overall legitimacy
	assert_true(regional_legitimacy >= 0.0 and regional_legitimacy <= 100.0, 
		"Regional legitimacy should be in valid range")
	assert_true(global_legitimacy >= 0.0 and global_legitimacy <= 100.0, 
		"Global legitimacy should be in valid range")

func test_un_membership_eligibility():
	# Test UN membership threshold
	diplomatic_system.international_support = 85.0
	diplomatic_system.global_awareness = 85.0  # Need this too
	diplomatic_system.sovereignty_level = 90
	diplomatic_system.recognized_by = ["Nation1", "Nation2", "Nation3", "Nation4", "Nation5"]
	
	var eligible = international_legitimacy.check_un_membership_eligibility()
	assert_true(eligible, "High legitimacy should qualify for UN membership")

func test_bilateral_relations_tracking():
	# Test tracking bilateral relations
	international_legitimacy.set_bilateral_relation("France", 75.0)
	international_legitimacy.set_bilateral_relation("Japan", 60.0)
	international_legitimacy.set_bilateral_relation("Brazil", 50.0)
	
	var avg_relations = international_legitimacy.get_average_bilateral_relations()
	assert_gt(avg_relations, 50.0, "Should calculate average bilateral relations")

func test_legitimacy_affects_diplomatic_options():
	# Test that high legitimacy unlocks more options
	diplomatic_system.international_support = 80.0
	var legitimacy = international_legitimacy.calculate_legitimacy()
	international_legitimacy.update_legitimacy()
	
	var available_actions = international_legitimacy.get_available_diplomatic_actions()
	assert_gt(available_actions.size(), 0, "High legitimacy should unlock diplomatic actions")

func test_autonomy_victory_scoring():
	# Test scoring calculation for autonomy victory
	diplomatic_system.international_support = 85.0
	diplomatic_system.sovereignty_level = 90
	diplomatic_system.global_awareness = 80.0
	
	var score = international_legitimacy.calculate_autonomy_victory_score()
	assert_gt(score, 70.0, "Strong diplomatic position should give high score")
