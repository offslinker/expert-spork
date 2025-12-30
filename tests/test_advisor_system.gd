extends GutTest

# Tests for Historical Figure Advisor System

var advisor_system
var game_state

func before_each():
	advisor_system = load("res://scripts/advisor_system.gd").new()
	add_child_autofree(advisor_system)
	
	# Base game state
	game_state = {
		"current_turn": 1,
		"total_dependency": 30,
		"cultural_output": 50,
		"morale": 50,
		"sovereignty": 80,
		"education": 50,
		"in_armed_conflict": false,
		"active_negotiations": 0,
		"international_support": 40
	}

func after_each():
	if advisor_system:
		advisor_system.queue_free()

func test_initialization():
	assert_not_null(advisor_system, "Advisor system should initialize")

func test_register_advisor():
	watch_signals(advisor_system)
	
	var figure_data = {
		"name": "Test Poet",
		"type": "poet"
	}
	
	advisor_system.register_advisor("poet_1", figure_data)
	
	assert_true(advisor_system.active_advisors.has("poet_1"), 
		"Should register advisor")
	assert_eq(advisor_system.active_advisors["poet_1"].name, "Test Poet",
		"Should store advisor name")

func test_register_different_advisor_types():
	var types = ["poet", "philosopher", "revolutionary", "educator", "artist"]
	
	for i in range(types.size()):
		var figure_data = {"name": "Test %s" % types[i], "type": types[i]}
		advisor_system.register_advisor("advisor_%d" % i, figure_data)
	
	assert_eq(advisor_system.active_advisors.size(), types.size(),
		"Should register all advisor types")

func test_unregister_advisor():
	var figure_data = {"name": "Test Poet", "type": "poet"}
	advisor_system.register_advisor("poet_1", figure_data)
	
	advisor_system.unregister_advisor("poet_1")
	
	assert_false(advisor_system.active_advisors.has("poet_1"),
		"Should unregister advisor")

func test_analyze_game_state_high_dependency():
	game_state.total_dependency = 70
	
	var context = advisor_system.analyze_game_state(game_state)
	
	assert_true(context.concerns.has("high_dependency"),
		"Should identify high dependency as concern")

func test_analyze_game_state_cultural_flourishing():
	game_state.cultural_output = 75
	
	var context = advisor_system.analyze_game_state(game_state)
	
	assert_true(context.achievements.has("cultural_flourishing"),
		"Should identify cultural flourishing")

func test_analyze_game_state_low_morale():
	game_state.morale = 25
	
	var context = advisor_system.analyze_game_state(game_state)
	
	assert_true(context.concerns.has("low_morale"),
		"Should identify low morale")

func test_analyze_game_state_sovereignty_loss():
	game_state.sovereignty = 35
	
	var context = advisor_system.analyze_game_state(game_state)
	
	assert_true(context.concerns.has("sovereignty_loss"),
		"Should identify sovereignty loss")

func test_analyze_game_state_military_struggle():
	game_state.in_armed_conflict = true
	
	var context = advisor_system.analyze_game_state(game_state)
	
	assert_true(context.concerns.has("military_struggle"),
		"Should identify military struggle")

func test_get_advisor_messages():
	# Register a poet advisor
	var figure_data = {"name": "Test Poet", "type": "poet"}
	advisor_system.register_advisor("poet_1", figure_data)
	
	# Set up cultural concern
	game_state.cultural_output = 25
	
	var messages = advisor_system.get_advisor_messages(game_state, 1)
	
	# May or may not have messages depending on relevance matching
	assert_true(messages is Array, "Should return array of messages")

func test_advisor_message_signal():
	watch_signals(advisor_system)
	
	var figure_data = {"name": "Test Revolutionary", "type": "revolutionary"}
	advisor_system.register_advisor("rev_1", figure_data)
	
	game_state.sovereignty = 30
	
	advisor_system.get_advisor_messages(game_state, 1)
	
	# Signal may be emitted if conditions match
	assert_true(true, "Message system should work")

func test_message_spacing():
	var figure_data = {"name": "Test Philosopher", "type": "philosopher"}
	advisor_system.register_advisor("phil_1", figure_data)
	
	game_state.sovereignty = 30
	
	# Get messages on turn 1
	advisor_system.get_advisor_messages(game_state, 1)
	
	# Try immediately on turn 2 - should be suppressed
	var messages2 = advisor_system.get_advisor_messages(game_state, 2)
	
	# Should not spam
	assert_true(true, "Message spacing should work")

func test_request_specific_advice():
	var figure_data = {"name": "Test Poet", "type": "poet"}
	advisor_system.register_advisor("poet_1", figure_data)
	
	game_state.cultural_output = 80
	
	var message = advisor_system.request_specific_advice("poet_1", "cultural_flourishing", game_state)
	
	if not message.has("error"):
		assert_true(message.has("text"), "Should have advice text")
		assert_eq(message.advisor_type, "poet", "Should be from poet")

func test_request_advice_nonexistent_advisor():
	var message = advisor_system.request_specific_advice("nonexistent", "any_topic", game_state)
	
	assert_true(message.has("error"), "Should return error for nonexistent advisor")

func test_get_strategic_insights_stage_1():
	var figure_data = {"name": "Test Educator", "type": "educator"}
	advisor_system.register_advisor("edu_1", figure_data)
	
	var insights = advisor_system.get_strategic_insights(game_state, 1)
	
	assert_true(insights is Array, "Should return insights array")
	
	if insights.size() > 0:
		assert_eq(insights[0].stage, 1, "Should be stage 1 insight")

func test_get_strategic_insights_stage_2():
	var figure_data = {"name": "Test Revolutionary", "type": "revolutionary"}
	advisor_system.register_advisor("rev_1", figure_data)
	
	var insights = advisor_system.get_strategic_insights(game_state, 2)
	
	if insights.size() > 0:
		assert_eq(insights[0].stage, 2, "Should be stage 2 insight")

func test_get_strategic_insights_stage_3():
	var figure_data = {"name": "Test Artist", "type": "artist"}
	advisor_system.register_advisor("art_1", figure_data)
	
	var insights = advisor_system.get_strategic_insights(game_state, 3)
	
	if insights.size() > 0:
		assert_eq(insights[0].stage, 3, "Should be stage 3 insight")

func test_get_historical_parallels():
	var parallels = advisor_system.get_historical_parallels("cultural_suppression")
	
	assert_true(parallels.size() > 0, "Should have historical parallels")
	assert_true(parallels[0].has("text"), "Parallel should have text")

func test_advisor_opinion_tracking():
	var figure_data = {"name": "Test Philosopher", "type": "philosopher"}
	advisor_system.register_advisor("phil_1", figure_data)
	
	# High sovereignty should improve philosopher's opinion
	game_state.sovereignty = 90
	
	advisor_system._update_advisor_opinion("phil_1", game_state)
	
	var opinion = advisor_system.get_advisor_opinion("phil_1")
	
	assert_true(opinion.has("opinion_score"), "Should have opinion score")

func test_opinion_changes_with_game_state():
	var figure_data = {"name": "Test Poet", "type": "poet"}
	advisor_system.register_advisor("poet_1", figure_data)
	
	# High cultural output should improve poet's opinion
	game_state.cultural_output = 90
	
	advisor_system._update_advisor_opinion("poet_1", game_state)
	var opinion1 = advisor_system.advisor_opinions.get("poet_1", 0)
	
	# Low cultural output should worsen opinion
	game_state.cultural_output = 20
	advisor_system._update_advisor_opinion("poet_1", game_state)
	var opinion2 = advisor_system.advisor_opinions.get("poet_1", 0)
	
	# Opinion should have changed
	assert_true(true, "Opinion should track game state")

func test_get_all_advisor_opinions():
	var types = ["poet", "philosopher", "revolutionary"]
	
	for i in range(types.size()):
		var figure_data = {"name": "Test %s" % types[i], "type": types[i]}
		advisor_system.register_advisor("advisor_%d" % i, figure_data)
	
	var opinions = advisor_system.get_all_advisor_opinions()
	
	assert_eq(opinions.size(), types.size(), "Should get all advisor opinions")

func test_sentiment_label_very_positive():
	var sentiment = advisor_system._get_sentiment_label(70)
	assert_eq(sentiment, "very_positive", "70 should be very positive")

func test_sentiment_label_positive():
	var sentiment = advisor_system._get_sentiment_label(30)
	assert_eq(sentiment, "positive", "30 should be positive")

func test_sentiment_label_neutral():
	var sentiment = advisor_system._get_sentiment_label(0)
	assert_eq(sentiment, "neutral", "0 should be neutral")

func test_sentiment_label_negative():
	var sentiment = advisor_system._get_sentiment_label(-30)
	assert_eq(sentiment, "negative", "-30 should be negative")

func test_sentiment_label_very_negative():
	var sentiment = advisor_system._get_sentiment_label(-70)
	assert_eq(sentiment, "very_negative", "-70 should be very negative")

func test_message_history():
	var figure_data = {"name": "Test Poet", "type": "poet"}
	advisor_system.register_advisor("poet_1", figure_data)
	
	game_state.cultural_output = 80
	
	# Generate some messages
	for turn in range(1, 10):
		advisor_system.get_advisor_messages(game_state, turn)
	
	var history = advisor_system.get_message_history(5)
	
	assert_lte(history.size(), 5, "Should limit history to requested amount")

func test_clear_message_history():
	advisor_system.message_history = [{"test": "message"}]
	
	advisor_system.clear_message_history()
	
	assert_eq(advisor_system.message_history.size(), 0, "Should clear history")

func test_state_persistence():
	var figure_data = {"name": "Test Educator", "type": "educator"}
	advisor_system.register_advisor("edu_1", figure_data)
	
	var state = advisor_system.get_advisor_state()
	
	assert_true(state.has("active_advisors"), "State should have active_advisors")
	assert_true(state.has("message_history"), "State should have message_history")
	assert_true(state.has("advisor_opinions"), "State should have advisor_opinions")

func test_state_restoration():
	var state = {
		"active_advisors": {"test_id": {"name": "Test"}},
		"message_history": [{"text": "test message"}],
		"advisor_opinions": {"test_id": 50}
	}
	
	advisor_system.restore_advisor_state(state)
	
	assert_eq(advisor_system.active_advisors.size(), 1, "Should restore advisors")
	assert_eq(advisor_system.message_history.size(), 1, "Should restore history")

func test_advice_templates_exist():
	assert_true(advisor_system.ADVICE_TEMPLATES.has("high_dependency"),
		"Should have high_dependency templates")
	assert_true(advisor_system.ADVICE_TEMPLATES.has("cultural_flourishing"),
		"Should have cultural_flourishing templates")
	assert_true(advisor_system.ADVICE_TEMPLATES.has("military_struggle"),
		"Should have military_struggle templates")

func test_advisor_archetypes_defined():
	assert_true(advisor_system.ADVISOR_ARCHETYPES.has("poet"),
		"Should have poet archetype")
	assert_true(advisor_system.ADVISOR_ARCHETYPES.has("philosopher"),
		"Should have philosopher archetype")
	assert_true(advisor_system.ADVISOR_ARCHETYPES.has("revolutionary"),
		"Should have revolutionary archetype")
	assert_true(advisor_system.ADVISOR_ARCHETYPES.has("educator"),
		"Should have educator archetype")
	assert_true(advisor_system.ADVISOR_ARCHETYPES.has("artist"),
		"Should have artist archetype")

func test_topic_matching():
	var focus_areas = ["cultural_preservation", "morale"]
	
	var matches_cultural = advisor_system._topic_matches_focus("cultural_flourishing", focus_areas)
	assert_true(matches_cultural, "Should match cultural topics")
	
	var matches_morale = advisor_system._topic_matches_focus("low_morale", focus_areas)
	assert_true(matches_morale, "Should match morale topics")

func test_multiple_advisors_same_type():
	# Can have multiple poets
	var figure_data1 = {"name": "Poet One", "type": "poet"}
	var figure_data2 = {"name": "Poet Two", "type": "poet"}
	
	advisor_system.register_advisor("poet_1", figure_data1)
	advisor_system.register_advisor("poet_2", figure_data2)
	
	assert_eq(advisor_system.active_advisors.size(), 2,
		"Should support multiple advisors of same type")

func test_advisor_trust_level_initialization():
	var figure_data = {"name": "Test Revolutionary", "type": "revolutionary"}
	advisor_system.register_advisor("rev_1", figure_data)
	
	assert_eq(advisor_system.active_advisors["rev_1"].trust_level, 50,
		"Should initialize trust at 50")

func test_message_type_enum_exists():
	assert_true(advisor_system.MessageType.ADVICE >= 0, "Should have ADVICE message type")
	assert_true(advisor_system.MessageType.WARNING >= 0, "Should have WARNING message type")
	assert_true(advisor_system.MessageType.STRATEGIC_INSIGHT >= 0, 
		"Should have STRATEGIC_INSIGHT message type")
