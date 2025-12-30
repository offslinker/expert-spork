extends GutTest

# Comprehensive Victory Conditions Test Suite
# Tests all victory conditions across different game scenarios

var victory_system
var territorial_integrity
var international_legitimacy
var cultural_identity
var resource_manager

func before_each():
	victory_system = load("res://scripts/victory_system.gd").new()
	add_child_autofree(victory_system)
	
	# Create mock systems for testing
	territorial_integrity = load("res://scripts/territorial_integrity.gd").new()
	add_child_autofree(territorial_integrity)
	
	international_legitimacy = load("res://scripts/international_legitimacy.gd").new()
	add_child_autofree(international_legitimacy)
	
	cultural_identity = load("res://scripts/cultural_identity.gd").new()
	add_child_autofree(cultural_identity)
	
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(resource_manager)

# ========== DIGNIFIED SURVIVAL TESTS ==========

func test_dignified_survival_minimum_requirements():
	var game_state = {
		"cultural_preservation": 60,
		"population_survival": 65,
		"spiritual_practices_maintained": 2,
		"language_preservation": 50,
		"territorial_integrity": 40
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should achieve with minimum requirements"
	)

func test_dignified_survival_high_culture():
	var game_state = {
		"cultural_preservation": 90,
		"population_survival": 80,
		"spiritual_practices_maintained": 5,
		"language_preservation": 85,
		"territorial_integrity": 70
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should achieve with high culture preservation"
	)

func test_dignified_survival_fail_low_culture():
	var game_state = {
		"cultural_preservation": 30,
		"population_survival": 70,
		"spiritual_practices_maintained": 1,
		"language_preservation": 25,
		"territorial_integrity": 50
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should fail with low cultural preservation"
	)

func test_dignified_survival_fail_population():
	var game_state = {
		"cultural_preservation": 80,
		"population_survival": 40,
		"spiritual_practices_maintained": 3,
		"language_preservation": 70,
		"territorial_integrity": 50
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should fail with low population survival"
	)

func test_dignified_survival_borderline():
	var game_state = {
		"cultural_preservation": 59,
		"population_survival": 65,
		"spiritual_practices_maintained": 2,
		"language_preservation": 50,
		"territorial_integrity": 40
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should fail just below cultural threshold"
	)

# ========== CULTURAL REBIRTH TESTS ==========

func test_cultural_rebirth_full_renaissance():
	var game_state = {
		"cultural_preservation": 95,
		"education_level": 90,
		"cultural_institutions": 6,
		"artistic_works": 10,
		"spiritual_practices_maintained": 5
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "cultural_rebirth"),
		"Should achieve with full renaissance"
	)

func test_cultural_rebirth_minimum_requirements():
	var game_state = {
		"cultural_preservation": 80,
		"education_level": 75,
		"cultural_institutions": 3,
		"artistic_works": 5,
		"spiritual_practices_maintained": 3
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "cultural_rebirth"),
		"Should achieve with minimum requirements"
	)

func test_cultural_rebirth_fail_low_education():
	var game_state = {
		"cultural_preservation": 90,
		"education_level": 50,
		"cultural_institutions": 5,
		"artistic_works": 8,
		"spiritual_practices_maintained": 4
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "cultural_rebirth"),
		"Should fail with low education"
	)

func test_cultural_rebirth_fail_few_institutions():
	var game_state = {
		"cultural_preservation": 90,
		"education_level": 80,
		"cultural_institutions": 1,
		"artistic_works": 8,
		"spiritual_practices_maintained": 4
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "cultural_rebirth"),
		"Should fail with too few institutions"
	)

func test_cultural_rebirth_fail_few_artworks():
	var game_state = {
		"cultural_preservation": 85,
		"education_level": 78,
		"cultural_institutions": 4,
		"artistic_works": 2,
		"spiritual_practices_maintained": 3
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "cultural_rebirth"),
		"Should fail with too few artistic works"
	)

# ========== GLOBAL RECOGNITION TESTS ==========

func test_global_recognition_diplomatic_success():
	var game_state = {
		"international_support": 85,
		"diplomatic_missions": 8,
		"global_awareness": 80,
		"independence_recognized": true
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "global_recognition"),
		"Should achieve with diplomatic success"
	)

func test_global_recognition_minimum_requirements():
	var game_state = {
		"international_support": 75,
		"diplomatic_missions": 5,
		"global_awareness": 70,
		"independence_recognized": true
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "global_recognition"),
		"Should achieve with minimum requirements"
	)

func test_global_recognition_fail_no_independence():
	var game_state = {
		"international_support": 90,
		"diplomatic_missions": 10,
		"global_awareness": 85,
		"independence_recognized": false
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "global_recognition"),
		"Should fail without independence recognition"
	)

func test_global_recognition_fail_low_support():
	var game_state = {
		"international_support": 50,
		"diplomatic_missions": 6,
		"global_awareness": 75,
		"independence_recognized": true
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "global_recognition"),
		"Should fail with low international support"
	)

func test_global_recognition_fail_few_missions():
	var game_state = {
		"international_support": 80,
		"diplomatic_missions": 2,
		"global_awareness": 75,
		"independence_recognized": true
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "global_recognition"),
		"Should fail with too few diplomatic missions"
	)

# ========== MULTIPLE VICTORIES TESTS ==========

func test_multiple_victories_possible():
	var game_state = {
		"cultural_preservation": 95,
		"population_survival": 90,
		"spiritual_practices_maintained": 5,
		"language_preservation": 90,
		"territorial_integrity": 80,
		"education_level": 90,
		"cultural_institutions": 6,
		"artistic_works": 10,
		"international_support": 85,
		"diplomatic_missions": 8,
		"global_awareness": 80,
		"independence_recognized": true
	}
	
	var victories = victory_system.get_achieved_victories(game_state)
	assert_gte(victories.size(), 2, "Should achieve multiple victories")

func test_best_victory_selection():
	var game_state = {
		"cultural_preservation": 95,
		"population_survival": 90,
		"spiritual_practices_maintained": 5,
		"language_preservation": 90,
		"territorial_integrity": 80,
		"education_level": 90,
		"cultural_institutions": 6,
		"artistic_works": 10
	}
	
	var victories = victory_system.get_achieved_victories(game_state)
	if victories.size() > 1:
		# Cultural rebirth should have higher weight than dignified survival
		var best_victory = victories[0]
		for victory in victories:
			if victory.score_weight > best_victory.score_weight:
				best_victory = victory
		assert_true(best_victory.score_weight > 1.0, "Best victory should have bonus weight")

# ========== SCORING TESTS ==========

func test_victory_score_calculation():
	var game_state = {
		"cultural_preservation": 80,
		"population_survival": 75,
		"territorial_integrity": 70,
		"international_legitimacy": 65,
		"education_level": 80,
		"international_support": 70,
		"independence_status": 90,
		"resistance_effectiveness": 60
	}
	
	var result = victory_system.calculate_victory_score(game_state)
	
	assert_true(result.has("total_score"), "Should have total score")
	assert_true(result.has("category_scores"), "Should have category scores")
	assert_gt(result.total_score, 0, "Total score should be positive")

func test_score_categories_weighted():
	var high_state = {
		"cultural_preservation": 100,
		"population_survival": 100,
		"territorial_integrity": 100,
		"international_legitimacy": 100,
		"education_level": 100,
		"international_support": 100,
		"independence_status": 100,
		"resistance_effectiveness": 100
	}
	
	var low_state = {
		"cultural_preservation": 50,
		"population_survival": 50,
		"territorial_integrity": 50,
		"international_legitimacy": 50,
		"education_level": 50,
		"international_support": 50,
		"independence_status": 50,
		"resistance_effectiveness": 50
	}
	
	var high_score = victory_system.calculate_victory_score(high_state)
	var low_score = victory_system.calculate_victory_score(low_state)
	
	assert_gt(high_score.total_score, low_score.total_score, "Higher metrics should give higher score")

func test_victory_bonus_applied():
	var game_state = {
		"cultural_preservation": 95,
		"population_survival": 90,
		"spiritual_practices_maintained": 5,
		"language_preservation": 90,
		"territorial_integrity": 80,
		"education_level": 90,
		"cultural_institutions": 6,
		"artistic_works": 10,
		"international_legitimacy": 70,
		"international_support": 70,
		"independence_status": 80,
		"resistance_effectiveness": 60
	}
	
	var result = victory_system.calculate_victory_score(game_state)
	
	# Should have bonuses for achieved victories
	assert_true(result.has("achievements"), "Should track achievements")
	if result.achievements.size() > 0:
		assert_gt(result.total_score, 500, "Victory bonuses should significantly increase score")

# ========== DEFEAT CONDITIONS TESTS ==========

func test_defeat_cultural_extinction():
	watch_signals(victory_system)
	
	var game_state = {
		"cultural_preservation": 5,
		"population_survival": 10,
		"language_preservation": 8
	}
	
	# This should trigger defeat
	victory_system.check_defeat_conditions(game_state)
	
	# Verify defeat signal emitted
	assert_signal_emitted(victory_system, "defeat_triggered", "Should trigger cultural extinction defeat")

func test_defeat_population_collapse():
	watch_signals(victory_system)
	
	var game_state = {
		"population_survival": 8,
		"cultural_preservation": 40
	}
	
	victory_system.check_defeat_conditions(game_state)
	assert_signal_emitted(victory_system, "defeat_triggered", "Should trigger population collapse defeat")

func test_no_defeat_with_moderate_stats():
	watch_signals(victory_system)
	
	var game_state = {
		"cultural_preservation": 50,
		"population_survival": 50,
		"language_preservation": 45
	}
	
	victory_system.check_defeat_conditions(game_state)
	assert_signal_not_emitted(victory_system, "defeat_triggered", "Should not trigger defeat with moderate stats")

# ========== EDGE CASES ==========

func test_victory_at_exact_thresholds():
	var game_state = {
		"cultural_preservation": 60,
		"population_survival": 65,
		"spiritual_practices_maintained": 2,
		"language_preservation": 50,
		"territorial_integrity": 40
	}
	
	assert_true(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should achieve at exact threshold values"
	)

func test_victory_one_below_threshold():
	var game_state = {
		"cultural_preservation": 59,
		"population_survival": 65,
		"spiritual_practices_maintained": 2,
		"language_preservation": 50,
		"territorial_integrity": 40
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should fail one point below threshold"
	)

func test_victory_with_missing_metrics():
	var game_state = {
		"cultural_preservation": 90
		# Missing other metrics
	}
	
	assert_false(
		victory_system.check_victory_condition(game_state, "dignified_survival"),
		"Should fail with missing required metrics"
	)

# ========== INTEGRATION TESTS ==========

func test_full_victory_evaluation():
	var game_state = {
		"cultural_preservation": 85,
		"population_survival": 80,
		"spiritual_practices_maintained": 4,
		"language_preservation": 80,
		"territorial_integrity": 70,
		"education_level": 85,
		"cultural_institutions": 5,
		"artistic_works": 8,
		"international_support": 80,
		"diplomatic_missions": 7,
		"global_awareness": 75,
		"independence_recognized": true,
		"international_legitimacy": 70,
		"independence_status": 85,
		"resistance_effectiveness": 65
	}
	
	var outcome = victory_system.evaluate_game_outcome(game_state)
	
	assert_not_null(outcome, "Should return outcome")
	assert_true(outcome.has("victories"), "Should have victories")
	assert_true(outcome.has("score"), "Should have score")
	assert_gt(outcome.victories.size(), 0, "Should have at least one victory")

func test_outcome_ranking():
	var high_performance = {
		"cultural_preservation": 95,
		"population_survival": 90,
		"education_level": 92,
		"territorial_integrity": 88,
		"international_support": 85,
		"spiritual_practices_maintained": 5,
		"language_preservation": 90,
		"cultural_institutions": 6,
		"artistic_works": 10,
		"diplomatic_missions": 8,
		"global_awareness": 85,
		"independence_recognized": true,
		"international_legitimacy": 80,
		"independence_status": 90,
		"resistance_effectiveness": 75
	}
	
	var outcome = victory_system.evaluate_game_outcome(high_performance)
	assert_true(outcome.score.has("rank"), "Should have rank")
	# Rank should be high tier with these stats
	assert_true(
		outcome.score.rank in ["Legendary", "Heroic", "Triumphant"],
		"Should have high rank with excellent performance"
	)
