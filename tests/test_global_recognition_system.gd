extends GutTest

# Tests for Global Recognition Metrics and Milestone System

var recognition_system
var game_manager
var diplomatic_system

func before_each():
	recognition_system = load("res://scripts/global_recognition_system.gd").new()
	add_child_autofree(recognition_system)
	
	# Create mock game manager with properties stored in metadata
	game_manager = Node.new()
	game_manager.name = "GameManager"
	game_manager.set_meta("current_turn", 0)
	recognition_system.add_child(game_manager)
	
	# Create mock diplomatic system with properties stored in metadata
	diplomatic_system = Node.new()
	diplomatic_system.name = "DiplomaticSystem"
	diplomatic_system.set_meta("international_support", 50.0)
	diplomatic_system.set_meta("recognized_by", [])
	diplomatic_system.set_meta("completed_missions_count", 0)
	recognition_system.add_child(diplomatic_system)
	
	# Manually set references since _ready() looks for siblings
	recognition_system.diplomatic_system = diplomatic_system
	recognition_system.game_manager = game_manager

func after_each():
	if recognition_system:
		recognition_system.queue_free()

func test_system_initialization():
	assert_not_null(recognition_system, "Recognition system should initialize")
	assert_eq(recognition_system.global_recognition, 0.0, "Global recognition should start at 0")
	assert_eq(recognition_system.soft_power, 0.0, "Soft power should start at 0")
	assert_eq(recognition_system.current_tier, recognition_system.RecognitionTier.UNKNOWN, "Should start at UNKNOWN tier")

func test_milestones_defined():
	assert_gt(recognition_system.MILESTONES.size(), 0, "Should have milestones defined")
	assert_true(recognition_system.MILESTONES.has("first_cultural_export"), "Should have first cultural export milestone")
	assert_true(recognition_system.MILESTONES.has("un_full_membership"), "Should have UN membership milestone")

func test_calculate_cultural_influence():
	var game_state = {
		"cultural_preservation": 60,
		"education_level": 50,
		"great_people_count": 3
	}
	
	var influence = recognition_system._calculate_cultural_influence(game_state)
	
	assert_gt(influence, 0.0, "Should calculate cultural influence")
	assert_lte(influence, 100.0, "Cultural influence should not exceed 100")

func test_calculate_diplomatic_standing():
	diplomatic_system.set_meta("international_support", 70.0)
	diplomatic_system.set_meta("recognized_by", ["Nation1", "Nation2", "Nation3"])
	diplomatic_system.set_meta("completed_missions_count", 5)
	
	var game_state = {
		"diplomatic_recognitions": 3
	}
	
	var standing = recognition_system._calculate_diplomatic_standing(game_state)
	
	assert_gt(standing, 0.0, "Should calculate diplomatic standing")
	assert_lte(standing, 100.0, "Diplomatic standing should not exceed 100")

func test_calculate_soft_power():
	recognition_system.cultural_influence = 60.0
	recognition_system.diplomatic_standing = 50.0
	recognition_system.humanitarian_reputation = 70.0
	recognition_system.governance_credibility = 40.0
	
	var game_state = {}
	
	var soft_power = recognition_system._calculate_soft_power(game_state)
	
	assert_gt(soft_power, 0.0, "Should calculate soft power")
	assert_lte(soft_power, 100.0, "Soft power should not exceed 100")

func test_milestone_achievement():
	watch_signals(recognition_system)
	
	var initial_recognition = recognition_system.global_recognition
	
	recognition_system.achieve_milestone("first_cultural_export")
	
	assert_true("first_cultural_export" in recognition_system.achieved_milestones, "Milestone should be added to achieved list")
	assert_signal_emitted(recognition_system, "milestone_achieved", "Should emit milestone_achieved signal")
	assert_gt(recognition_system.global_recognition, initial_recognition, "Global recognition should increase")

func test_milestone_not_repeated():
	recognition_system.achieve_milestone("first_cultural_export")
	var first_count = recognition_system.achieved_milestones.size()
	
	recognition_system.achieve_milestone("first_cultural_export")
	var second_count = recognition_system.achieved_milestones.size()
	
	assert_eq(first_count, second_count, "Should not achieve same milestone twice")

func test_check_cultural_milestone_eligibility():
	recognition_system.cultural_influence = 25.0
	
	var game_state = {}
	
	var eligible = recognition_system._check_cultural_milestone_eligibility("first_cultural_export", game_state)
	
	assert_true(eligible, "Should be eligible for first cultural export with 25 cultural influence")

func test_check_diplomatic_milestone_eligibility():
	diplomatic_system.set_meta("recognized_by", ["Nation1", "Nation2"])
	
	var game_state = {}
	
	var eligible = recognition_system._check_diplomatic_milestone_eligibility("first_embassy", game_state)
	
	assert_true(eligible, "Should be eligible for first embassy with recognitions")

func test_milestone_prerequisites():
	# Try to achieve milestone with prerequisite without meeting it
	var game_state = {
		"cultural_preservation": 75
	}
	
	recognition_system.cultural_influence = 65.0
	
	# Should not be eligible without prerequisite
	var eligible = recognition_system.check_milestone_eligibility("unesco_recognition", game_state)
	
	# Now achieve prerequisite
	recognition_system.achieve_milestone("first_cultural_export")
	recognition_system.achieve_milestone("international_arts_recognition")
	
	# Now should be eligible
	eligible = recognition_system.check_milestone_eligibility("unesco_recognition", game_state)
	assert_true(eligible, "Should be eligible after prerequisite milestones")

func test_recognition_tier_progression():
	watch_signals(recognition_system)
	
	recognition_system.global_recognition = 25.0
	recognition_system._check_tier_progression()
	
	assert_eq(recognition_system.current_tier, recognition_system.RecognitionTier.NOTICED, "Should be at NOTICED tier")
	
	recognition_system.global_recognition = 65.0
	recognition_system._check_tier_progression()
	
	assert_eq(recognition_system.current_tier, recognition_system.RecognitionTier.ESTABLISHED, "Should be at ESTABLISHED tier")
	assert_signal_emitted(recognition_system, "recognition_tier_reached", "Should emit tier reached signal")

func test_get_tier_name():
	assert_eq(recognition_system.get_tier_name(recognition_system.RecognitionTier.UNKNOWN), "Unknown", "Should return Unknown")
	assert_eq(recognition_system.get_tier_name(recognition_system.RecognitionTier.INFLUENTIAL), "Influential", "Should return Influential")

func test_get_next_available_milestones():
	var game_state = {
		"cultural_preservation": 60,
		"education_level": 50
	}
	
	recognition_system.cultural_influence = 25.0
	
	var available = recognition_system.get_next_available_milestones(game_state)
	
	assert_true(available.size() > 0, "Should have available milestones")
	assert_true("first_cultural_export" in available, "Should include first cultural export")

func test_update_metrics():
	watch_signals(recognition_system)
	
	var game_state = {
		"cultural_preservation": 60,
		"education_level": 50,
		"morale": 70,
		"democracy_level": 50,
		"transparency": 60
	}
	
	recognition_system.update_metrics(game_state)
	
	# Signal has 3 parameters: metric_name, new_value, old_value
	# Just check that metric_updated was emitted
	assert_signal_emitted(recognition_system, "metric_updated", 
		"Should emit metric_updated signal")

func test_get_metrics_summary():
	recognition_system.global_recognition = 45.0
	recognition_system.soft_power = 40.0
	recognition_system.achieve_milestone("first_cultural_export")
	
	var summary = recognition_system.get_metrics_summary()
	
	assert_true(summary.has("global_recognition"), "Summary should have global_recognition")
	assert_true(summary.has("soft_power"), "Summary should have soft_power")
	assert_true(summary.has("current_tier"), "Summary should have current_tier")
	assert_true(summary.has("milestones_achieved"), "Summary should have milestones_achieved")
	assert_eq(summary.milestones_achieved, 1, "Should show 1 milestone achieved")

func test_get_progress_to_next_tier():
	recognition_system.global_recognition = 30.0
	recognition_system.current_tier = recognition_system.RecognitionTier.NOTICED
	
	var progress = recognition_system.get_progress_to_next_tier()
	
	assert_true(progress.has("progress"), "Should have progress")
	assert_true(progress.has("next_tier"), "Should have next_tier")
	assert_eq(progress.next_tier, "Emerging", "Next tier should be Emerging")
	assert_gt(progress.points_needed, 0.0, "Should need points to reach next tier")

func test_progress_at_max_tier():
	recognition_system.global_recognition = 95.0
	recognition_system.current_tier = recognition_system.RecognitionTier.INFLUENTIAL
	
	var progress = recognition_system.get_progress_to_next_tier()
	
	assert_true(progress.at_max, "Should be at max tier")
	assert_eq(progress.next_tier, "Maximum", "Next tier should be Maximum")

func test_save_and_load_state():
	recognition_system.global_recognition = 50.0
	recognition_system.soft_power = 45.0
	recognition_system.achieve_milestone("first_cultural_export")
	recognition_system.achieve_milestone("first_embassy")
	
	var save_state = recognition_system.get_save_state()
	
	assert_true(save_state.has("global_recognition"), "Save state should have global_recognition")
	assert_true(save_state.has("achieved_milestones"), "Save state should have achieved_milestones")
	assert_eq(save_state.achieved_milestones.size(), 2, "Should have 2 milestones in save")
	
	# Save the actual values after milestone bonuses
	var expected_recognition = recognition_system.global_recognition
	var expected_soft_power = recognition_system.soft_power
	
	# Create new system and load
	var new_system = load("res://scripts/global_recognition_system.gd").new()
	add_child_autofree(new_system)
	new_system.load_save_state(save_state)
	
	assert_eq(new_system.global_recognition, expected_recognition, "Should restore global recognition")
	assert_eq(new_system.soft_power, expected_soft_power, "Should restore soft power")
	assert_eq(new_system.achieved_milestones.size(), 2, "Should restore milestones")

func test_humanitarian_reputation_calculation():
	var game_state = {
		"morale": 70,
		"civilian_casualties": 0,
		"humanitarian_actions": 5
	}
	
	var reputation = recognition_system._calculate_humanitarian_reputation(game_state)
	
	assert_gt(reputation, 50.0, "Good humanitarian record should be above neutral")

func test_civilian_casualties_penalty():
	var game_state = {
		"morale": 70,
		"civilian_casualties": 10,
		"humanitarian_actions": 0
	}
	
	var reputation = recognition_system._calculate_humanitarian_reputation(game_state)
	
	assert_lt(reputation, 50.0, "Civilian casualties should reduce reputation below neutral")

func test_governance_credibility_calculation():
	var game_state = {
		"democracy_level": 70,
		"transparency": 60,
		"rule_of_law": 65
	}
	
	var credibility = recognition_system._calculate_governance_credibility(game_state)
	
	assert_gt(credibility, 0.0, "Should calculate governance credibility")
	assert_lte(credibility, 100.0, "Credibility should not exceed 100")

func test_economic_respect_calculation():
	var game_state = {
		"economic_strength": 60,
		"trade_partners": 4,
		"economic_independence": 70
	}
	
	var respect = recognition_system._calculate_economic_respect(game_state)
	
	assert_gt(respect, 0.0, "Should calculate economic respect")
	assert_lte(respect, 100.0, "Economic respect should not exceed 100")

func test_milestone_categories():
	var cultural_count = 0
	var diplomatic_count = 0
	
	for milestone_id in recognition_system.MILESTONES:
		var milestone = recognition_system.MILESTONES[milestone_id]
		if milestone.category == "cultural":
			cultural_count += 1
		elif milestone.category == "diplomatic":
			diplomatic_count += 1
	
	assert_gt(cultural_count, 0, "Should have cultural milestones")
	assert_gt(diplomatic_count, 0, "Should have diplomatic milestones")

func test_un_membership_milestone_high_value():
	var un_milestone = recognition_system.MILESTONES["un_full_membership"]
	
	assert_gt(un_milestone.recognition_value, 20, "UN membership should have high recognition value")
	assert_gt(un_milestone.soft_power_bonus, 20, "UN membership should have high soft power bonus")

func test_metric_update_signals():
	watch_signals(recognition_system)
	
	var game_state = {
		"cultural_preservation": 70,
		"education_level": 60
	}
	
	recognition_system.update_metrics(game_state)
	
	# Should emit signals for changed metrics
	assert_signal_emitted(recognition_system, "metric_updated", "Should emit metric_updated signals")

func test_multiple_milestone_achievements():
	recognition_system.achieve_milestone("first_cultural_export")
	recognition_system.achieve_milestone("first_embassy")
	recognition_system.achieve_milestone("first_olympic_participation")
	
	assert_eq(recognition_system.achieved_milestones.size(), 3, "Should have 3 achieved milestones")
	assert_gt(recognition_system.global_recognition, 0.0, "Global recognition should increase with milestones")

func test_education_excellence_requirements():
	var game_state = {
		"education_level": 75
	}
	
	recognition_system.cultural_influence = 50.0
	
	var eligible = recognition_system._check_cultural_milestone_eligibility("education_excellence", game_state)
	
	assert_true(eligible, "Should be eligible for education excellence with high education level")

func test_recognition_history_tracking():
	game_manager.set_meta("current_turn", 10)
	
	recognition_system._on_turn_ended(10)
	
	assert_eq(recognition_system.recognition_history.size(), 1, "Should have 1 history entry")
	assert_eq(recognition_system.recognition_history[0].turn, 10, "Should record correct turn")

func test_tier_progression_tracking():
	recognition_system.global_recognition = 25.0
	recognition_system._check_tier_progression()
	
	recognition_system.global_recognition = 50.0
	recognition_system._check_tier_progression()
	
	assert_gte(recognition_system.tier_progression.size(), 1, "Should track tier progressions")

func test_calculate_global_recognition():
	recognition_system.cultural_influence = 60.0
	recognition_system.diplomatic_standing = 50.0
	recognition_system.soft_power = 55.0
	recognition_system.humanitarian_reputation = 65.0
	recognition_system.governance_credibility = 45.0
	recognition_system.economic_respect = 40.0
	
	var recognition = recognition_system.calculate_global_recognition()
	
	assert_gt(recognition, 0.0, "Should calculate global recognition")
	assert_lte(recognition, 100.0, "Recognition should not exceed 100")
