extends GutTest

var end_game_summary
var mock_game_data

func before_each():
	end_game_summary = load("res://scripts/end_game_summary.gd").new()
	add_child_autofree(end_game_summary)
	
	# Create mock game data
	mock_game_data = {
		"victory_type": "cultural_rebirth",
		"final_score": 8500,
		"turns_played": 75,
		"stage_reached": 2,
		"key_choices": [
			{"turn": 5, "event": "First Contact", "choice": "Cautious Diplomacy"},
			{"turn": 35, "event": "Colonial Pressure", "choice": "Hidden Resistance"},
			{"turn": 65, "event": "Liberation Path", "choice": "Cultural Renaissance"}
		],
		"great_people": [
			{"name": "Elder Wisdom", "type": "philosopher"},
			{"name": "Voice of Hope", "type": "poet"}
		],
		"final_stats": {
			"cultural_preservation": 85,
			"population_survival": 78,
			"education_level": 82,
			"morale": 70,
			"independence": true
		},
		"cultural_traits_preserved": ["Storytelling", "Traditional Medicine", "Sacred Ceremonies"],
		"territories_held": 8,
		"total_territories": 12,
		"achievements": ["Survived Occupation", "Cultural Renaissance", "Global Recognition"]
	}

func test_summary_initialization():
	assert_not_null(end_game_summary, "End game summary should be created")
	assert_false(end_game_summary.is_displayed, "Summary should not be displayed initially")

func test_display_summary_with_victory():
	end_game_summary.display_summary(mock_game_data)
	
	assert_true(end_game_summary.is_displayed, "Summary should be displayed")
	assert_eq(end_game_summary.victory_type, "cultural_rebirth", "Should store victory type")
	assert_eq(end_game_summary.final_score, 8500, "Should store final score")

func test_key_choices_timeline():
	end_game_summary.display_summary(mock_game_data)
	var timeline = end_game_summary.get_choices_timeline()
	
	assert_eq(timeline.size(), 3, "Should have 3 key choices")
	assert_eq(timeline[0].turn, 5, "First choice should be at turn 5")
	assert_eq(timeline[1].event, "Colonial Pressure", "Second choice event should match")

func test_stats_summary():
	end_game_summary.display_summary(mock_game_data)
	var stats = end_game_summary.get_final_stats_summary()
	
	assert_true(stats.has("cultural_preservation"), "Should have cultural preservation stat")
	assert_eq(stats.cultural_preservation, 85, "Cultural preservation should be 85")

func test_achievement_display():
	end_game_summary.display_summary(mock_game_data)
	var achievements = end_game_summary.get_achievements()
	
	assert_eq(achievements.size(), 3, "Should have 3 achievements")
	assert_has(achievements, "Cultural Renaissance", "Should have Cultural Renaissance achievement")

func test_great_people_display():
	end_game_summary.display_summary(mock_game_data)
	var people = end_game_summary.get_great_people_list()
	
	assert_eq(people.size(), 2, "Should have 2 great people")
	assert_eq(people[0].name, "Elder Wisdom", "First person should be Elder Wisdom")

func test_cultural_traits_summary():
	end_game_summary.display_summary(mock_game_data)
	var traits = end_game_summary.get_preserved_traits()
	
	assert_eq(traits.size(), 3, "Should have 3 preserved traits")
	assert_has(traits, "Storytelling", "Should have Storytelling trait")

func test_territory_summary():
	end_game_summary.display_summary(mock_game_data)
	var territory_pct = end_game_summary.get_territory_percentage()
	
	assert_almost_eq(territory_pct, 66.67, 0.1, "Should calculate territory percentage correctly")

func test_summary_score_calculation():
	end_game_summary.display_summary(mock_game_data)
	var score_breakdown = end_game_summary.get_score_breakdown()
	
	assert_true(score_breakdown.has("cultural_preservation_score"), "Should have cultural score")
	assert_true(score_breakdown.has("survival_score"), "Should have survival score")
	assert_true(score_breakdown.has("bonus_score"), "Should have bonus score")

func test_defeat_summary():
	var defeat_data = mock_game_data.duplicate()
	defeat_data.victory_type = "defeat"
	defeat_data.defeat_reason = "cultural_extinction"
	
	end_game_summary.display_summary(defeat_data)
	
	assert_true(end_game_summary.is_displayed, "Summary should be displayed")
	assert_eq(end_game_summary.victory_type, "defeat", "Should be defeat")
	assert_true(end_game_summary.has_defeat_reason(), "Should have defeat reason")

func test_journey_narrative():
	end_game_summary.display_summary(mock_game_data)
	var narrative = end_game_summary.generate_journey_narrative()
	
	assert_not_null(narrative, "Should generate narrative")
	assert_gt(narrative.length(), 50, "Narrative should be substantial")

func test_restart_game_signal():
	watch_signals(end_game_summary)
	end_game_summary.display_summary(mock_game_data)
	end_game_summary.request_restart()
	
	assert_signal_emitted(end_game_summary, "restart_requested", "Should emit restart signal")

func test_main_menu_signal():
	watch_signals(end_game_summary)
	end_game_summary.display_summary(mock_game_data)
	end_game_summary.request_main_menu()
	
	assert_signal_emitted(end_game_summary, "main_menu_requested", "Should emit main menu signal")

func test_hide_summary():
	end_game_summary.display_summary(mock_game_data)
	assert_true(end_game_summary.is_displayed, "Should be displayed")
	
	end_game_summary.hide_summary()
	assert_false(end_game_summary.is_displayed, "Should be hidden")
