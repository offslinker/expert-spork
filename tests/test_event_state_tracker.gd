extends GutTest

var tracker
var test_game_state: Dictionary

func before_each():
	tracker = load("res://scripts/event_state_tracker.gd").new()
	add_child_autofree(tracker)
	
	test_game_state = {
		"turn": 1,
		"stage": 1,
		"resources": {
			"food": 50,
			"morale": 50,
			"education": 50
		},
		"flags": {},
		"metrics": {}
	}

func test_initialization():
	assert_not_null(tracker, "Tracker should be initialized")
	assert_eq(tracker.event_records.size(), 0, "Should start with no records")
	assert_eq(tracker.turns_since_last_event, 0, "Should start at turn 0")

func test_record_event():
	var event_data = {
		"id": "test_event_1",
		"template": "food_shortage",
		"stage": 1,
		"turn_generated": 5,
		"tags": ["crisis"]
	}
	
	var effects = {"food": -10, "morale": -5}
	
	tracker.record_event(event_data, 0, effects)
	
	assert_eq(tracker.event_records.size(), 1, "Should have 1 event record")
	assert_eq(tracker.turns_since_last_event, 0, "Should reset turn counter")
	assert_true(tracker.event_frequency.has("food_shortage"), "Should track frequency")
	assert_eq(tracker.event_frequency["food_shortage"], 1, "Frequency should be 1")

func test_record_multiple_events():
	var event1 = {
		"id": "event_1",
		"template": "food_shortage",
		"stage": 1,
		"turn_generated": 1,
		"tags": ["crisis"]
	}
	
	var event2 = {
		"id": "event_2",
		"template": "morale_collapse",
		"stage": 1,
		"turn_generated": 2,
		"tags": ["crisis"]
	}
	
	tracker.record_event(event1, 0, {"food": -10})
	tracker.record_event(event2, 1, {"morale": -15})
	
	assert_eq(tracker.event_records.size(), 2, "Should have 2 event records")
	assert_eq(tracker.event_frequency["food_shortage"], 1)
	assert_eq(tracker.event_frequency["morale_collapse"], 1)

func test_choice_pattern_tracking():
	var event_data = {
		"id": "test_event",
		"template": "food_shortage",
		"stage": 1,
		"turn_generated": 1,
		"tags": []
	}
	
	# Record same event with different choices
	tracker.record_event(event_data, 0, {})
	event_data.id = "test_event_2"
	tracker.record_event(event_data, 0, {})
	event_data.id = "test_event_3"
	tracker.record_event(event_data, 1, {})
	
	var analysis = tracker.analyze_player_choices("food_shortage")
	
	assert_eq(analysis.total_events, 3, "Should track 3 events")
	assert_eq(analysis.most_common_choice, 0, "Most common choice should be 0")
	assert_eq(analysis.most_common_count, 2, "Choice 0 selected 2 times")

func test_state_snapshot_recording():
	tracker.record_state_snapshot(test_game_state)
	
	assert_eq(tracker.state_snapshots.size(), 1, "Should have 1 snapshot")
	assert_eq(tracker.resource_history.size(), 1, "Should have 1 resource history entry")

func test_increment_turn():
	tracker.increment_turn()
	assert_eq(tracker.turns_since_last_event, 1, "Turn counter should increment")
	
	tracker.increment_turn()
	tracker.increment_turn()
	assert_eq(tracker.turns_since_last_event, 3, "Turn counter should be 3")

func test_event_drought_detection():
	# Simulate event drought
	for i in range(6):
		tracker.increment_turn()
	
	assert_true(tracker.should_force_event(), "Should force event after drought")

func test_get_template_avoidance_list():
	# Add some recent events
	for i in range(3):
		var event = {
			"id": "event_%d" % i,
			"template": "template_%d" % i,
			"stage": 1,
			"turn_generated": i,
			"tags": []
		}
		tracker.record_event(event, 0, {})
	
	var avoid_list = tracker.get_template_avoidance_list()
	
	assert_true(avoid_list.size() > 0, "Should have templates to avoid")
	assert_true("template_2" in avoid_list, "Recent template should be in avoid list")

func test_get_event_suggestions():
	# Set up a crisis streak
	for i in range(4):
		var event = {
			"id": "crisis_%d" % i,
			"template": "crisis_template",
			"stage": 1,
			"turn_generated": i,
			"tags": ["crisis"]
		}
		tracker.record_event(event, 0, {})
	
	var suggestions = tracker.get_event_suggestions(test_game_state)
	
	assert_true(suggestions.size() > 0, "Should have suggestions")
	
	# Check if opportunity is suggested after crisis streak
	var has_opportunity_suggestion = false
	for suggestion in suggestions:
		if suggestion.type == "opportunity":
			has_opportunity_suggestion = true
			break
	
	assert_true(has_opportunity_suggestion, "Should suggest opportunity after crisis streak")

func test_get_state_analysis():
	tracker.increment_turn()
	tracker.increment_turn()
	
	var analysis = tracker.get_state_analysis()
	
	assert_not_null(analysis, "Analysis should not be null")
	assert_true(analysis.has("turns_since_last_event"), "Should have turn counter")
	assert_eq(analysis.turns_since_last_event, 2, "Should match turn count")

func test_save_and_load_state():
	# Add some events
	var event1 = {
		"id": "event_1",
		"template": "food_shortage",
		"stage": 1,
		"turn_generated": 1,
		"tags": ["crisis"]
	}
	tracker.record_event(event1, 0, {"food": -10})
	tracker.record_state_snapshot(test_game_state)
	tracker.increment_turn()
	tracker.increment_turn()
	
	# Save state
	var saved_state = tracker.save_state()
	
	assert_not_null(saved_state, "Saved state should not be null")
	assert_true(saved_state.has("event_records"), "Should have event records")
	assert_true(saved_state.has("turns_since_last_event"), "Should have turn counter")
	
	# Create new tracker and load
	var new_tracker = load("res://scripts/event_state_tracker.gd").new()
	add_child_autofree(new_tracker)
	new_tracker.load_state(saved_state)
	
	assert_eq(new_tracker.event_records.size(), 1, "Should restore event records")
	assert_eq(new_tracker.turns_since_last_event, 2, "Should restore turn counter")
	assert_eq(new_tracker.event_frequency["food_shortage"], 1, "Should restore frequency")

func test_reset():
	# Add data
	var event = {
		"id": "event_1",
		"template": "test",
		"stage": 1,
		"turn_generated": 1,
		"tags": []
	}
	tracker.record_event(event, 0, {})
	tracker.increment_turn()
	
	# Reset
	tracker.reset()
	
	assert_eq(tracker.event_records.size(), 0, "Should clear event records")
	assert_eq(tracker.turns_since_last_event, 0, "Should reset turn counter")
	assert_eq(tracker.event_frequency.size(), 0, "Should clear frequency")

func test_recommended_event_type():
	# Test crisis streak recommendation
	tracker.consecutive_crisis_count = 3
	var recommendation = tracker.get_recommended_event_type()
	assert_eq(recommendation, "opportunity", "Should recommend opportunity after crisis streak")
	
	# Test prosperity recommendation
	tracker.reset()
	tracker.prosperity_turn_count = 5
	recommendation = tracker.get_recommended_event_type()
	assert_eq(recommendation, "crisis", "Should recommend crisis after prosperity")

func test_get_frequency_stats():
	# Add varied events
	var templates = ["food_shortage", "morale_collapse", "food_shortage"]
	for i in range(templates.size()):
		var event = {
			"id": "event_%d" % i,
			"template": templates[i],
			"stage": 1,
			"turn_generated": i,
			"tags": []
		}
		tracker.record_event(event, 0, {})
	
	var stats = tracker.get_event_frequency_stats()
	
	assert_eq(stats.total_events, 3, "Should count total events")
	assert_eq(stats.by_template["food_shortage"], 2, "Should count food_shortage twice")
	assert_eq(stats.by_template["morale_collapse"], 1, "Should count morale_collapse once")
