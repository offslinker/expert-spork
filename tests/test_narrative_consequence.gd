extends Node

var narrative_consequence

func _ready():
	print("=== Testing Narrative Consequence System ===")
	
	narrative_consequence = load("res://scripts/narrative_consequence.gd").new()
	add_child(narrative_consequence)
	
	test_choice_recording()
	test_future_consequences()
	test_consequence_prevention()
	test_consequence_chains()
	test_narrative_summary()
	test_impact_calculation()
	
	print("=== All Narrative Consequence Tests Complete ===")
	get_tree().quit()

func test_choice_recording():
	print("\n--- Test: Choice Recording ---")
	
	narrative_consequence.clear_history()
	
	var choice_data = {
		"text": "Build a library",
		"effects": {"education": 5}
	}
	
	narrative_consequence.record_choice("genesis_event_1", 0, choice_data, 5, 0)
	
	var history = narrative_consequence.get_choice_history()
	print("  Choice history size: ", history.size())
	check(history.size() == 1, "Should record choice")
	
	var has_choice = narrative_consequence.has_made_choice("genesis_event_1")
	print("  Has made choice: ", has_choice)
	check(has_choice, "Should find recorded choice")
	
	var retrieved_choice = narrative_consequence.get_choice_for_event("genesis_event_1")
	print("  Retrieved choice index: ", retrieved_choice.get("choice_index"))
	check(retrieved_choice.get("choice_index") == 0, "Should retrieve correct choice")
	
	print("  ✓ Choice recording works correctly")

func test_future_consequences():
	print("\n--- Test: Future Consequences ---")
	
	narrative_consequence.clear_history()
	
	var choice_with_consequence = {
		"text": "Resist the colonizers",
		"effects": {"resistance": 10},
		"future_consequences": [
			{
				"id": "reprisal",
				"turn_delay": 5,
				"trigger_stage": 1,
				"effects": {"morale": -15, "food": -10},
				"narrative": "The colonizers retaliate harshly",
				"severity": "major"
			}
		]
	}
	
	narrative_consequence.record_choice("resistance_event", 0, choice_with_consequence, 10, 1)
	
	var pending = narrative_consequence.get_pending_consequences()
	print("  Pending consequences: ", pending.size())
	check(pending.size() == 1, "Should register future consequence")
	
	# Process turns before trigger
	var triggered = narrative_consequence.process_turn(12, 1, {})
	print("  Triggered at turn 12: ", triggered.size())
	check(triggered.size() == 0, "Should not trigger yet")
	
	# Process turn at trigger time
	triggered = narrative_consequence.process_turn(15, 1, {})
	print("  Triggered at turn 15: ", triggered.size())
	check(triggered.size() == 1, "Should trigger consequence")
	
	print("  ✓ Future consequences work correctly")

func test_consequence_prevention():
	print("\n--- Test: Consequence Prevention ---")
	
	narrative_consequence.clear_history()
	
	var preventable_consequence = {
		"text": "Take risky action",
		"effects": {"resistance": 5},
		"future_consequences": [
			{
				"id": "disaster",
				"turn_delay": 3,
				"effects": {"morale": -20},
				"narrative": "The risky action backfires",
				"severity": "major",
				"can_be_prevented": true,
				"prevention_conditions": {
					"min_education": 50
				}
			}
		]
	}
	
	narrative_consequence.record_choice("risky_event", 0, preventable_consequence, 20, 1)
	
	# Try to trigger with low education (should trigger)
	var game_state_low = {"education": 30}
	var triggered = narrative_consequence.process_turn(23, 1, game_state_low)
	print("  Triggered with low education: ", triggered.size())
	check(triggered.size() == 1, "Should trigger with insufficient education")
	
	# Reset and try again with high education
	narrative_consequence.clear_history()
	narrative_consequence.record_choice("risky_event_2", 0, preventable_consequence, 20, 1)
	
	var game_state_high = {"education": 60}
	triggered = narrative_consequence.process_turn(23, 1, game_state_high)
	print("  Triggered with high education: ", triggered.size())
	check(triggered.size() == 0, "Should prevent consequence with sufficient education")
	
	var resolved = narrative_consequence.get_resolved_consequences()
	print("  Resolved consequences: ", resolved.size())
	check(resolved.size() == 1, "Should have resolved (prevented) consequence")
	
	print("  ✓ Consequence prevention works correctly")

func test_consequence_chains():
	print("\n--- Test: Consequence Chains ---")
	
	narrative_consequence.clear_history()
	
	var chain_starter = {
		"text": "Start a movement",
		"effects": {"morale": 10},
		"unlocks_events": ["movement_event_2", "movement_event_3"]
	}
	
	narrative_consequence.record_choice("movement_event_1", 0, chain_starter, 15, 1)
	
	var is_unlocked = narrative_consequence.is_event_unlocked("movement_event_2")
	print("  Event 2 unlocked: ", is_unlocked)
	check(is_unlocked, "Should unlock chained event")
	
	is_unlocked = narrative_consequence.is_event_unlocked("unrelated_event")
	print("  Unrelated event unlocked: ", is_unlocked)
	check(!is_unlocked, "Should not unlock unrelated event")
	
	print("  ✓ Consequence chains work correctly")

func test_narrative_summary():
	print("\n--- Test: Narrative Summary ---")
	
	narrative_consequence.clear_history()
	
	# Make choices across different stages
	narrative_consequence.record_choice("genesis_1", 0, {"text": "Choice 1", "effects": {}}, 5, 0)
	narrative_consequence.record_choice("genesis_2", 1, {"text": "Choice 2", "effects": {}}, 8, 0)
	narrative_consequence.record_choice("colonial_1", 0, {"text": "Choice 3", "effects": {}}, 35, 1)
	narrative_consequence.record_choice("liberation_1", 1, {"text": "Choice 4", "effects": {}}, 65, 2)
	
	var summary = narrative_consequence.get_narrative_summary()
	print("  Total choices: ", summary.total_choices)
	print("  Choices by stage: ", summary.choices_by_stage)
	
	check(summary.total_choices == 4, "Should count all choices")
	check(summary.choices_by_stage[0] == 2, "Should count Genesis choices")
	check(summary.choices_by_stage[1] == 1, "Should count Colonial choices")
	check(summary.choices_by_stage[2] == 1, "Should count Liberation choices")
	
	print("  ✓ Narrative summary works correctly")

func test_impact_calculation():
	print("\n--- Test: Impact Calculation ---")
	
	narrative_consequence.clear_history()
	
	# Make several choices with varying consequences
	var major_choice = {
		"text": "Major decision",
		"effects": {"morale": 10},
		"future_consequences": [
			{
				"id": "major_impact",
				"turn_delay": 1,
				"effects": {"resistance": 20},
				"severity": "major"
			}
		]
	}
	
	narrative_consequence.record_choice("major_event", 0, major_choice, 10, 1)
	narrative_consequence.process_turn(11, 1, {})
	
	var weight = narrative_consequence.calculate_narrative_weight()
	print("  Narrative weight: ", weight)
	check(weight > 0, "Should calculate narrative weight")
	
	var impactful = narrative_consequence.get_most_impactful_choices(3)
	print("  Most impactful choices: ", impactful.size())
	check(impactful.size() > 0, "Should identify impactful choices")
	
	print("  ✓ Impact calculation works correctly")

func check(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error(message)
	else:
		print("    ✓ ", message)
