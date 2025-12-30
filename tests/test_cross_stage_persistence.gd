extends GutTest

# Tests for Cross-Stage Narrative Consequence Persistence

var persistence_system
var narrative_consequence

func before_each():
	persistence_system = load("res://scripts/cross_stage_persistence.gd").new()
	add_child_autofree(persistence_system)
	
	# Create mock narrative consequence system using the mock script
	narrative_consequence = load("res://tests/mock_narrative_consequence.gd").new()
	narrative_consequence.name = "NarrativeConsequence"
	persistence_system.add_child(narrative_consequence)
	
	# Manually set the reference since _ready looks for sibling
	await get_tree().process_frame
	persistence_system.narrative_consequence = narrative_consequence

func after_each():
	if persistence_system:
		persistence_system.queue_free()

func test_system_initialization():
	assert_not_null(persistence_system, "Persistence system should initialize")
	assert_eq(persistence_system.stage_0_legacy.size(), 0, "Stage 0 legacy should start empty")
	assert_eq(persistence_system.cross_stage_consequences.size(), 0, "Cross-stage consequences should start empty")

func test_inheritance_rules_defined():
	assert_true(persistence_system.INHERITANCE_RULES.has("genesis_to_colonial"), "Should have genesis to colonial rules")
	assert_true(persistence_system.INHERITANCE_RULES.has("colonial_to_liberation"), "Should have colonial to liberation rules")
	assert_true(persistence_system.INHERITANCE_RULES.has("genesis_to_liberation"), "Should have genesis to liberation rules")

func test_stage_amplifiers_defined():
	assert_true(persistence_system.STAGE_AMPLIFIERS.has(0), "Should have stage 0 amplifiers")
	assert_true(persistence_system.STAGE_AMPLIFIERS.has(1), "Should have stage 1 amplifiers")
	assert_true(persistence_system.STAGE_AMPLIFIERS.has(2), "Should have stage 2 amplifiers")

func test_process_stage_transition():
	watch_signals(persistence_system)
	
	var game_state = {
		"current_turn": 50,
		"cultural_preservation": 65,
		"resistance_strength": 55
	}
	
	var transition_data = persistence_system.process_stage_transition(0, 1, game_state)
	
	assert_not_null(transition_data, "Should return transition data")
	assert_eq(transition_data.from_stage, 0, "Should record from_stage")
	assert_eq(transition_data.to_stage, 1, "Should record to_stage")
	assert_signal_emitted(persistence_system, "stage_transition_processed", "Should emit transition signal")

func test_archive_stage_legacy():
	var game_state = {
		"current_turn": 40,
		"cultural_preservation": 70,
		"morale": 60,
		"resistance_strength": 50,
		"education_level": 55
	}
	
	# Add some choices to narrative system
	narrative_consequence.choice_history.append({
		"event_id": "test_event",
		"stage": 0,
		"choice_index": 0
	})
	
	persistence_system._archive_stage_legacy(0, game_state)
	
	assert_eq(persistence_system.stage_0_legacy.size(), 1, "Should have 1 legacy entry for stage 0")
	assert_eq(persistence_system.stage_0_legacy[0].stage, 0, "Legacy should be for stage 0")
	assert_eq(persistence_system.stage_0_legacy[0].choices_made, 1, "Should record 1 choice")

func test_apply_inheritance_rules_cultural_foundation():
	var game_state = {
		"cultural_preservation": 70  # Above threshold of 60
	}
	
	var applied_rules = persistence_system._apply_inheritance_rules(0, 1, game_state)
	
	var has_cultural_foundation = false
	for rule in applied_rules:
		if rule.rule_name == "cultural_foundation":
			has_cultural_foundation = true
			assert_true(rule.effects.has("cultural_resistance_bonus"), "Should have resistance bonus")
	
	assert_true(has_cultural_foundation, "Should apply cultural foundation rule")

func test_apply_inheritance_rules_weak_foundation():
	var game_state = {
		"cultural_preservation": 25  # Below threshold of 30
	}
	
	var applied_rules = persistence_system._apply_inheritance_rules(0, 1, game_state)
	
	var has_weak_foundation = false
	for rule in applied_rules:
		if rule.rule_name == "weak_cultural_foundation":
			has_weak_foundation = true
			assert_true(rule.is_negative, "Should be marked as negative")
	
	assert_true(has_weak_foundation, "Should apply weak foundation rule")

func test_verify_narrative_continuity():
	var integrity = persistence_system._verify_narrative_continuity(1)
	
	assert_true(integrity.has("continuous"), "Should have continuous field")
	assert_true(integrity.has("warnings"), "Should have warnings array")
	assert_true(integrity.has("orphaned_consequences"), "Should track orphaned consequences")

func test_get_full_narrative_arc():
	var arc = persistence_system.get_full_narrative_arc()
	
	assert_true(arc.has("stage_0_legacy"), "Arc should have stage 0 legacy")
	assert_true(arc.has("stage_1_legacy"), "Arc should have stage 1 legacy")
	assert_true(arc.has("stage_2_legacy"), "Arc should have stage 2 legacy")
	assert_true(arc.has("cross_stage_consequences"), "Arc should have cross-stage consequences")
	assert_true(arc.has("total_stages_completed"), "Arc should have completion count")

func test_get_stage_legacy():
	# Add legacy for stage 0
	persistence_system.stage_0_legacy.append({"stage": 0, "data": "test"})
	
	var legacy = persistence_system.get_stage_legacy(0)
	
	assert_eq(legacy.size(), 1, "Should return stage 0 legacy")
	assert_eq(legacy[0].stage, 0, "Should be stage 0 data")

func test_get_inheritance_preview():
	var game_state = {
		"cultural_preservation": 75,
		"resistance_strength": 60
	}
	
	var preview = persistence_system.get_inheritance_preview(1, 2, game_state)
	
	assert_true(preview is Array, "Preview should be an array")

func test_save_and_load_state():
	# Create some state
	persistence_system.stage_0_legacy.append({"test": "data"})
	persistence_system.cross_stage_consequences["test_id"] = {"origin_stage": 0}
	persistence_system.stage_transitions.append({"from_stage": 0, "to_stage": 1})
	
	var save_state = persistence_system.get_save_state()
	
	assert_true(save_state.has("stage_0_legacy"), "Save should have stage 0 legacy")
	assert_true(save_state.has("cross_stage_consequences"), "Save should have cross-stage consequences")
	assert_eq(save_state.stage_0_legacy.size(), 1, "Should save legacy data")
	
	# Create new system and load
	var new_system = load("res://scripts/cross_stage_persistence.gd").new()
	add_child_autofree(new_system)
	new_system.load_save_state(save_state)
	
	assert_eq(new_system.stage_0_legacy.size(), 1, "Should restore legacy data")
	assert_eq(new_system.stage_transitions.size(), 1, "Should restore transitions")

func test_check_source_condition_spiritual_practice():
	var game_state = {
		"spiritual_practice_strength": 70
	}
	
	var result = persistence_system._check_source_condition("has_strong_spiritual_practice", game_state)
	
	assert_true(result, "Should recognize strong spiritual practice")

func test_check_source_condition_great_people():
	var game_state = {
		"genesis_great_people_count": 3
	}
	
	var result = persistence_system._check_source_condition("has_genesis_great_people", game_state)
	
	assert_true(result, "Should recognize genesis great people")

func test_get_relevant_metric_cultural():
	var game_state = {
		"cultural_preservation": 75
	}
	
	var metric = persistence_system._get_relevant_metric("cultural_foundation", game_state)
	
	assert_eq(metric, 75.0, "Should extract cultural preservation metric")

func test_get_relevant_metric_resistance():
	var game_state = {
		"resistance_strength": 60
	}
	
	var metric = persistence_system._get_relevant_metric("resistance_experience", game_state)
	
	assert_eq(metric, 60.0, "Should extract resistance strength metric")

func test_trigger_cross_stage_consequence():
	watch_signals(persistence_system)
	
	persistence_system.cross_stage_consequences["test_consequence"] = {
		"origin_stage": 0,
		"target_stage": 2
	}
	
	var game_state = {
		"current_turn": 100
	}
	
	persistence_system.trigger_cross_stage_consequence("test_consequence", 2, game_state)
	
	assert_signal_emitted(persistence_system, "cross_stage_consequence_triggered", 
		"Should emit cross-stage trigger signal")

func test_get_consequence_amplifier():
	var cultural_amplifier = persistence_system._get_consequence_amplifier("cultural_renaissance_bonus", 2)
	
	# Stage 2 has cultural_renaissance: 1.1 amplifier
	assert_eq(cultural_amplifier, 1.1, "Should get correct amplifier for cultural consequence in stage 2")

func test_count_completed_stages():
	persistence_system.stage_0_legacy.append({"test": "data"})
	persistence_system.stage_1_legacy.append({"test": "data"})
	
	var count = persistence_system._count_completed_stages()
	
	assert_eq(count, 2, "Should count 2 completed stages")

func test_migrate_consequences():
	# Add pending consequence to narrative system
	narrative_consequence.pending_consequences["test_consequence"] = {
		"registered_stage": 0,
		"trigger_stage": 1
	}
	
	var game_state = {
		"current_turn": 50
	}
	
	var migrated = persistence_system._migrate_consequences(0, 1, game_state)
	
	assert_eq(migrated, 1, "Should migrate 1 consequence")
	assert_true(persistence_system.cross_stage_consequences.has("test_consequence"), 
		"Should track migrated consequence")

func test_migrate_stage_agnostic_consequences():
	narrative_consequence.pending_consequences["agnostic_consequence"] = {
		"registered_stage": 0,
		"trigger_stage": -1  # Stage agnostic
	}
	
	var game_state = {
		"current_turn": 50
	}
	
	var migrated = persistence_system._migrate_consequences(0, 1, game_state)
	
	assert_eq(migrated, 1, "Should migrate stage-agnostic consequence")

func test_genesis_to_colonial_inheritance():
	var game_state = {
		"cultural_preservation": 70,
		"spiritual_practice_strength": 65
	}
	
	var applied = persistence_system._apply_inheritance_rules(0, 1, game_state)
	
	assert_gt(applied.size(), 0, "Should apply some inheritance rules")
	
	var has_cultural = false
	var has_spiritual = false
	
	for rule in applied:
		if rule.rule_name == "cultural_foundation":
			has_cultural = true
		if rule.rule_name == "spiritual_practices":
			has_spiritual = true
	
	assert_true(has_cultural, "Should apply cultural foundation rule")
	assert_true(has_spiritual, "Should apply spiritual practices rule")

func test_colonial_to_liberation_inheritance():
	var game_state = {
		"resistance_strength": 60,
		"cultural_preservation": 70
	}
	
	var applied = persistence_system._apply_inheritance_rules(1, 2, game_state)
	
	assert_gt(applied.size(), 0, "Should apply inheritance rules from colonial to liberation")

func test_negative_inheritance_rules():
	var game_state = {
		"cultural_preservation": 20,  # Very low
		"suppression_level": 75,
		"great_people_lost": 2
	}
	
	var applied_genesis = persistence_system._apply_inheritance_rules(0, 1, game_state)
	var applied_colonial = persistence_system._apply_inheritance_rules(1, 2, game_state)
	
	var has_negative = false
	for rule in (applied_genesis + applied_colonial):
		if rule.is_negative:
			has_negative = true
			break
	
	assert_true(has_negative, "Should apply negative inheritance rules")

func test_narrative_persistence_report():
	persistence_system.stage_0_legacy.append({"test": "data"})
	persistence_system.stage_transitions.append({"from_stage": 0, "to_stage": 1, "consequences_migrated": 3})
	
	var report = persistence_system.get_narrative_persistence_report()
	
	assert_true(report.length() > 100, "Report should be substantive")
	assert_true("Narrative Consequence Persistence Report" in report, "Should have title")
	assert_true("Stage Transitions" in report, "Should include transitions")

func test_full_transition_workflow():
	# Simulate full stage transition
	watch_signals(persistence_system)
	
	# Setup narrative state
	narrative_consequence.choice_history.append({
		"event_id": "genesis_event_1",
		"stage": 0,
		"choice_index": 0
	})
	
	narrative_consequence.pending_consequences["future_consequence"] = {
		"registered_stage": 0,
		"trigger_stage": 1,
		"source_event": "genesis_event_1"
	}
	
	var game_state = {
		"current_turn": 50,
		"cultural_preservation": 65,
		"resistance_strength": 55,
		"morale": 60,
		"education_level": 50
	}
	
	# Process transition
	var transition_data = persistence_system.process_stage_transition(0, 1, game_state)
	
	# Verify
	assert_not_null(transition_data, "Should return transition data")
	assert_gt(transition_data.consequences_migrated, 0, "Should migrate consequences")
	assert_gt(transition_data.inheritance_applied.size(), 0, "Should apply inheritance")
	assert_eq(persistence_system.stage_0_legacy.size(), 1, "Should archive stage 0 legacy")
	assert_signal_emitted(persistence_system, "stage_transition_processed", "Should emit transition signal")
	assert_signal_emitted(persistence_system, "narrative_continuity_verified", "Should emit continuity signal")

func test_multiple_stage_transitions():
	var game_state = {
		"current_turn": 50,
		"cultural_preservation": 65
	}
	
	# Stage 0 -> 1
	persistence_system.process_stage_transition(0, 1, game_state)
	
	# Stage 1 -> 2
	game_state.current_turn = 100
	persistence_system.process_stage_transition(1, 2, game_state)
	
	assert_eq(persistence_system.stage_transitions.size(), 2, "Should have 2 transitions")
	assert_eq(persistence_system._count_completed_stages(), 2, "Should have 2 completed stages")
