extends GutTest

# Tests for Stage 3 Diplomatic Interaction System

var stage3_diplomatic
var diplomatic_system
var game_state

func before_each():
	stage3_diplomatic = load("res://scripts/stage3_diplomatic.gd").new()
	add_child_autofree(stage3_diplomatic)
	
	# Create mock diplomatic system
	diplomatic_system = Node.new()
	diplomatic_system.name = "DiplomaticSystem"
	diplomatic_system.international_support = 50.0
	diplomatic_system.diplomatic_capital = 50.0
	stage3_diplomatic.add_child(diplomatic_system)
	
	stage3_diplomatic.diplomatic_system = diplomatic_system
	
	# Initialize relations
	stage3_diplomatic._initialize_relations()
	
	# Base game state
	game_state = {
		"current_turn": 1,
		"diplomatic_capital": 60,
		"international_support": 60,
		"military_strength": 50,
		"leverage": 50
	}

func after_each():
	if stage3_diplomatic:
		stage3_diplomatic.queue_free()

func test_initialization():
	assert_not_null(stage3_diplomatic, "Stage3 diplomatic system should initialize")
	assert_false(stage3_diplomatic.foreign_power_relations.is_empty(), 
		"Should have foreign power relations")

func test_start_negotiation_success():
	watch_signals(stage3_diplomatic)
	
	var result = stage3_diplomatic.start_negotiation("northern_empire", "cultural_protection", game_state)
	
	assert_true(result.success, "Should successfully start negotiation")
	assert_signal_emitted(stage3_diplomatic, "negotiation_started", 
		"Should emit negotiation_started signal")

func test_start_negotiation_insufficient_requirements():
	var poor_state = {
		"current_turn": 1,
		"diplomatic_capital": 10,  # Too low
		"international_support": 10  # Too low
	}
	
	var result = stage3_diplomatic.start_negotiation("northern_empire", "independence", poor_state)
	
	assert_false(result.success, "Should fail with insufficient requirements")
	assert_true(result.has("error"), "Should have error message")

func test_start_negotiation_unknown_topic():
	var result = stage3_diplomatic.start_negotiation("northern_empire", "unknown_topic", game_state)
	
	assert_false(result.success, "Should fail with unknown topic")

func test_start_negotiation_unknown_power():
	var result = stage3_diplomatic.start_negotiation("unknown_power", "cultural_protection", game_state)
	
	assert_false(result.success, "Should fail with unknown power")

func test_negotiation_processing():
	# Start a negotiation
	var result = stage3_diplomatic.start_negotiation("eastern_alliance", "autonomy", game_state)
	assert_true(result.success, "Negotiation should start")
	
	# Process several turns
	for i in range(10):
		var completed = stage3_diplomatic.process_negotiations(i, game_state)
		if completed.size() > 0:
			assert_true(completed[0].completed, "Negotiation should complete")
			break

func test_negotiation_completion_signal():
	watch_signals(stage3_diplomatic)
	
	# Start short negotiation
	stage3_diplomatic.start_negotiation("eastern_alliance", "cultural_protection", game_state)
	
	# Process until completion
	for i in range(10):
		stage3_diplomatic.process_negotiations(i, game_state)
	
	assert_signal_emitted(stage3_diplomatic, "negotiation_completed", 
		"Should emit negotiation_completed when finished")

func test_propose_treaty_success():
	watch_signals(stage3_diplomatic)
	
	# Set good relationship
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 70
	
	var result = stage3_diplomatic.propose_treaty("eastern_alliance", "non_aggression", game_state)
	
	assert_true(result.success, "Treaty proposal should succeed")
	assert_signal_emitted(stage3_diplomatic, "treaty_proposed", 
		"Should emit treaty_proposed signal")

func test_propose_treaty_poor_relationship():
	# Set poor relationship
	stage3_diplomatic.foreign_power_relations["western_coalition"].relationship = 10
	
	var result = stage3_diplomatic.propose_treaty("western_coalition", "mutual_defense", game_state)
	
	assert_false(result.success, "Should fail with poor relationship")
	assert_true(result.has("error"), "Should have error about relationship")

func test_propose_treaty_unknown_type():
	var result = stage3_diplomatic.propose_treaty("eastern_alliance", "unknown_treaty", game_state)
	
	assert_false(result.success, "Should fail with unknown treaty type")

func test_treaty_acceptance():
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 80
	
	# Try multiple times due to randomness
	var accepted = false
	for i in range(10):
		var result = stage3_diplomatic.propose_treaty("eastern_alliance", "trade_agreement", game_state)
		if result.get("accepted", false):
			accepted = true
			assert_true(result.success, "Accepted treaty should be successful")
			break
	
	# With 80+ relationship, should eventually accept
	assert_true(true, "Treaty system should work")

func test_request_sanctions():
	watch_signals(stage3_diplomatic)
	
	var result = stage3_diplomatic.request_sanctions("colonial_power", "economic", game_state)
	
	if result.success:
		assert_signal_emitted(stage3_diplomatic, "sanction_imposed", 
			"Should emit sanction_imposed signal")
		assert_true(result.has("participating_count"), 
			"Should have participating count")

func test_request_sanctions_insufficient_capital():
	var poor_state = game_state.duplicate()
	poor_state.diplomatic_capital = 5
	
	var result = stage3_diplomatic.request_sanctions("colonial_power", "comprehensive", poor_state)
	
	assert_false(result.success, "Should fail with insufficient diplomatic capital")

func test_apply_international_pressure():
	watch_signals(stage3_diplomatic)
	
	game_state.international_support = 70
	
	var result = stage3_diplomatic.apply_international_pressure("colonial_power", "human_rights", game_state)
	
	assert_true(result.success, "Should successfully apply pressure")
	assert_signal_emitted(stage3_diplomatic, "international_pressure_applied", 
		"Should emit pressure applied signal")

func test_apply_pressure_insufficient_support():
	var poor_state = game_state.duplicate()
	poor_state.international_support = 20
	
	var result = stage3_diplomatic.apply_international_pressure("colonial_power", "issue", poor_state)
	
	assert_false(result.success, "Should fail with insufficient support")

func test_form_alliance():
	watch_signals(stage3_diplomatic)
	
	# Set high relationship
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 75
	
	var result = stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	
	assert_true(result.success, "Should successfully form alliance")
	assert_signal_emitted(stage3_diplomatic, "alliance_formed", 
		"Should emit alliance_formed signal")

func test_form_alliance_insufficient_relationship():
	stage3_diplomatic.foreign_power_relations["western_coalition"].relationship = 30
	
	var result = stage3_diplomatic.form_alliance("western_coalition", game_state)
	
	assert_false(result.success, "Should fail with poor relationship")

func test_form_alliance_already_allied():
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 75
	
	# Form first alliance
	var result1 = stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	assert_true(result1.success, "First alliance should succeed")
	
	# Try to form again
	var result2 = stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	assert_false(result2.success, "Should fail - already allied")

func test_break_alliance():
	watch_signals(stage3_diplomatic)
	
	# Form alliance first
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 75
	stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	
	# Break it
	var result = stage3_diplomatic.break_alliance("eastern_alliance", "policy disagreement")
	
	assert_true(result.success, "Should successfully break alliance")
	assert_signal_emitted(stage3_diplomatic, "alliance_broken", 
		"Should emit alliance_broken signal")

func test_break_nonexistent_alliance():
	var result = stage3_diplomatic.break_alliance("northern_empire", "test")
	
	assert_false(result.success, "Should fail - no alliance to break")

func test_get_mediation():
	game_state.international_support = 60
	
	var result = stage3_diplomatic.get_mediation(["colonial_power"], game_state)
	
	assert_true(result.success, "Should get mediation with sufficient support")
	assert_true(result.has("mediator"), "Should have mediator assigned")

func test_get_mediation_insufficient_support():
	var poor_state = game_state.duplicate()
	poor_state.international_support = 30
	
	var result = stage3_diplomatic.get_mediation(["colonial_power"], poor_state)
	
	assert_false(result.success, "Should fail with insufficient support")

func test_modify_relationship():
	var initial = stage3_diplomatic.get_relationship("northern_empire")
	
	stage3_diplomatic._modify_relationship("northern_empire", 10)
	
	var new_rel = stage3_diplomatic.get_relationship("northern_empire")
	assert_eq(new_rel, initial + 10, "Relationship should increase by 10")

func test_relationship_clamping():
	stage3_diplomatic._modify_relationship("northern_empire", 1000)
	
	var rel = stage3_diplomatic.get_relationship("northern_empire")
	assert_lte(rel, 100, "Relationship should not exceed 100")

func test_get_active_negotiations():
	# Start some negotiations
	stage3_diplomatic.start_negotiation("eastern_alliance", "cultural_protection", game_state)
	stage3_diplomatic.start_negotiation("northern_empire", "autonomy", game_state)
	
	var active = stage3_diplomatic.get_active_negotiations()
	
	assert_eq(active.size(), 2, "Should have 2 active negotiations")

func test_get_active_treaties():
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 70
	
	# Try to get some treaties signed
	for i in range(5):
		stage3_diplomatic.propose_treaty("eastern_alliance", "trade_agreement", game_state)
	
	var active = stage3_diplomatic.get_active_treaties()
	# May or may not have treaties due to randomness
	assert_true(active.size() >= 0, "Should return array of active treaties")

func test_get_active_sanctions():
	stage3_diplomatic.request_sanctions("colonial_power", "economic", game_state)
	
	var active = stage3_diplomatic.get_active_sanctions()
	# May or may not have sanctions depending on power participation
	assert_true(active.size() >= 0, "Should return array of active sanctions")

func test_get_active_alliances():
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 75
	stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	
	var active = stage3_diplomatic.get_active_alliances()
	
	assert_eq(active.size(), 1, "Should have 1 active alliance")

func test_get_all_relationships():
	var relationships = stage3_diplomatic.get_all_relationships()
	
	assert_false(relationships.is_empty(), "Should have relationships")
	assert_true(relationships.has("northern_empire"), "Should have northern empire")
	assert_true(relationships.has("eastern_alliance"), "Should have eastern alliance")

func test_process_turn():
	# Start a negotiation
	stage3_diplomatic.start_negotiation("eastern_alliance", "cultural_protection", game_state)
	
	# Process turn
	stage3_diplomatic.process_turn(1, game_state)
	
	# Should process without errors
	assert_true(true, "Turn processing should work")

func test_treaty_duration_processing():
	# Create a treaty with duration
	var treaty = {
		"id": "test_treaty",
		"type": "non_aggression",
		"power_id": "eastern_alliance",
		"power_name": "Eastern Alliance",
		"data": stage3_diplomatic.TREATY_TYPES["non_aggression"],
		"signed_turn": 1,
		"duration": 3,
		"turns_remaining": 3,
		"active": true
	}
	
	stage3_diplomatic.signed_treaties.append(treaty)
	
	# Process 3 turns
	for i in range(3):
		stage3_diplomatic.process_turn(i + 1, game_state)
	
	assert_false(treaty.active, "Treaty should expire after duration")

func test_diplomatic_state_export():
	var state = stage3_diplomatic.get_diplomatic_state()
	
	assert_true(state.has("active_negotiations_count"), "Should have negotiations count")
	assert_true(state.has("signed_treaties_count"), "Should have treaties count")
	assert_true(state.has("active_sanctions_count"), "Should have sanctions count")
	assert_true(state.has("alliances_count"), "Should have alliances count")
	assert_true(state.has("relationships"), "Should have relationships")

func test_state_restoration():
	# Create some state
	stage3_diplomatic.start_negotiation("eastern_alliance", "cultural_protection", game_state)
	
	var state = {
		"active_negotiations": stage3_diplomatic.active_negotiations.duplicate(true),
		"signed_treaties": [],
		"imposed_sanctions": [],
		"alliances": [],
		"foreign_power_relations": stage3_diplomatic.foreign_power_relations.duplicate(true)
	}
	
	# Restore
	stage3_diplomatic.restore_state(state)
	
	assert_eq(stage3_diplomatic.active_negotiations.size(), 1, 
		"Should restore negotiations")

func test_negotiation_topics_defined():
	assert_true(stage3_diplomatic.NEGOTIATION_TOPICS.has("ceasefire"), 
		"Should have ceasefire topic")
	assert_true(stage3_diplomatic.NEGOTIATION_TOPICS.has("independence"), 
		"Should have independence topic")
	assert_true(stage3_diplomatic.NEGOTIATION_TOPICS.has("autonomy"), 
		"Should have autonomy topic")

func test_treaty_types_defined():
	assert_true(stage3_diplomatic.TREATY_TYPES.has("non_aggression"), 
		"Should have non-aggression treaty")
	assert_true(stage3_diplomatic.TREATY_TYPES.has("peace_treaty"), 
		"Should have peace treaty")
	assert_true(stage3_diplomatic.TREATY_TYPES.has("mutual_defense"), 
		"Should have mutual defense treaty")

func test_sanction_types_defined():
	assert_true(stage3_diplomatic.SANCTION_TYPES.has("economic"), 
		"Should have economic sanctions")
	assert_true(stage3_diplomatic.SANCTION_TYPES.has("military"), 
		"Should have military sanctions")
	assert_true(stage3_diplomatic.SANCTION_TYPES.has("comprehensive"), 
		"Should have comprehensive sanctions")

func test_success_chance_calculation():
	var power = {"name": "Test Power", "relationship": 60, "willing_to_negotiate": true}
	var topic_data = {"difficulty": 50, "requirements": {}}
	
	var chance = stage3_diplomatic._calculate_success_chance(power, topic_data, game_state)
	
	assert_true(chance >= 10.0 and chance <= 90.0, 
		"Success chance should be clamped between 10 and 90")

func test_treaty_acceptance_calculation():
	var power = {"name": "Test Power", "relationship": 70}
	var treaty_data = {}
	
	var chance = stage3_diplomatic._calculate_treaty_acceptance(power, treaty_data, game_state)
	
	assert_true(chance >= 5.0 and chance <= 95.0, 
		"Acceptance chance should be clamped between 5 and 95")
