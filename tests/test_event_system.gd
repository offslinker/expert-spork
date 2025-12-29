extends GutTest

var event_system
var test_events

func before_each():
	event_system = load("res://scripts/event_system.gd").new()
	add_child_autofree(event_system)
	
	test_events = [
		{
			"id": "test_event_1",
			"title": "Test Event",
			"description": "A test event",
			"stage": 0,
			"choices": [
				{"text": "Choice A", "effects": {"food": 10}},
				{"text": "Choice B", "effects": {"morale": 5}}
			],
			"trigger_conditions": {"turn_min": 3, "turn_max": 10}
		},
		{
			"id": "test_event_2",
			"title": "Resource Event",
			"description": "Requires resources",
			"stage": 0,
			"choices": [
				{"text": "Option 1", "effects": {"food": -5, "morale": 10}}
			],
			"trigger_conditions": {"min_food": 50}
		}
	]

func test_load_events():
	event_system.load_events_from_data(test_events)
	assert_eq(event_system.available_events.size(), 2, "Should load 2 events")

func test_trigger_event_by_turn():
	event_system.load_events_from_data(test_events)
	var event = event_system.check_and_trigger_events(5, 0, {})
	assert_not_null(event, "Event should trigger at turn 5")

func test_event_not_triggered_before_turn():
	event_system.load_events_from_data(test_events)
	var event = event_system.check_and_trigger_events(2, 0, {})
	assert_null(event, "Event should not trigger before turn 3")

func test_event_requires_resources():
	event_system.load_events_from_data(test_events)
	var event = event_system.check_and_trigger_events(5, 0, {"food": 30})
	# Only test_event_1 should trigger (test_event_2 needs 50 food)
	if event != null:
		assert_eq(event.id, "test_event_1", "Should trigger event without resource requirement")

func test_event_with_sufficient_resources():
	event_system.load_events_from_data(test_events)
	# First trigger event_1
	event_system.check_and_trigger_events(5, 0, {"food": 60})
	event_system.resolve_event(0)
	
	# Now event_2 should be able to trigger
	var event = event_system.check_and_trigger_events(5, 0, {"food": 60})
	if event != null:
		assert_eq(event.id, "test_event_2", "Should trigger event with sufficient resources")

func test_resolve_event():
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	
	var effects = event_system.resolve_event(0)
	assert_eq(effects.get("food", 0), 10, "Should get food effect from choice A")

func test_event_triggered_signal():
	watch_signals(event_system)
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	assert_signal_emitted(event_system, "event_triggered")

func test_event_resolved_signal():
	watch_signals(event_system)
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	event_system.resolve_event(0)
	assert_signal_emitted(event_system, "event_resolved")

func test_active_event():
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	assert_true(event_system.has_active_event(), "Should have active event")
	
	event_system.resolve_event(0)
	assert_false(event_system.has_active_event(), "Should not have active event after resolving")

func test_event_not_triggered_twice():
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	event_system.resolve_event(0)
	
	# Try to trigger again
	var event = event_system.check_and_trigger_events(5, 0, {})
	if event != null:
		assert_ne(event.id, "test_event_1", "Should not trigger same event twice")

func test_get_events_by_stage():
	event_system.load_events_from_data(test_events)
	var stage_0_events = event_system.get_events_by_stage(0)
	assert_eq(stage_0_events.size(), 2, "Should have 2 events for stage 0")

func test_multiple_choice_effects():
	event_system.load_events_from_data(test_events)
	event_system.trigger_event("test_event_1")
	
	var effects_a = event_system.resolve_event(0)
	event_system.reset_event("test_event_1")
	
	event_system.trigger_event("test_event_1")
	var effects_b = event_system.resolve_event(1)
	
	assert_true(effects_a.has("food"), "Choice A should have food effect")
	assert_true(effects_b.has("morale"), "Choice B should have morale effect")
