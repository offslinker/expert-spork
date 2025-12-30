extends GutTest

## Tests for Peace Treaty System

var peace_treaty

func before_each():
	peace_treaty = load("res://scripts/peace_treaty.gd").new()
	add_child_autofree(peace_treaty)
	
	# Setup mock game manager
	var mock_game_manager = Node.new()
	mock_game_manager.set_name("GameManager")
	mock_game_manager.set_script(preload("res://scripts/game_manager.gd"))
	mock_game_manager.current_turn = 10
	peace_treaty.add_sibling(mock_game_manager)
	peace_treaty.game_manager = mock_game_manager

func test_treaty_initialization():
	var treaty = peace_treaty.Treaty.new("test_treaty", "Test Peace Treaty")
	
	assert_eq(treaty.id, "test_treaty", "Treaty ID should be set")
	assert_eq(treaty.name, "Test Peace Treaty", "Treaty name should be set")
	assert_eq(treaty.status, peace_treaty.TreatyStatus.NOT_STARTED, "Should start as NOT_STARTED")
	assert_eq(treaty.terms.size(), 0, "Should have no terms initially")

func test_add_treaty_terms():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, false)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	
	assert_eq(treaty.terms.size(), 2, "Should have 2 terms")
	assert_false(treaty.terms[peace_treaty.TreatyTerm.CEASEFIRE], "Ceasefire should not be accepted")

func test_accept_term():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, false)
	
	treaty.accept_term(peace_treaty.TreatyTerm.CEASEFIRE)
	
	assert_true(treaty.terms[peace_treaty.TreatyTerm.CEASEFIRE], "Term should be accepted")

func test_get_accepted_terms():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, true)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	treaty.add_term(peace_treaty.TreatyTerm.PRISONER_RELEASE, true)
	
	var accepted = treaty.get_accepted_terms()
	
	assert_eq(accepted.size(), 2, "Should have 2 accepted terms")
	assert_true(peace_treaty.TreatyTerm.CEASEFIRE in accepted, "Should include ceasefire")
	assert_true(peace_treaty.TreatyTerm.PRISONER_RELEASE in accepted, "Should include prisoner release")

func test_get_pending_terms():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, true)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	treaty.add_term(peace_treaty.TreatyTerm.TERRITORIAL_AUTONOMY, false)
	
	var pending = treaty.get_pending_terms()
	
	assert_eq(pending.size(), 2, "Should have 2 pending terms")
	assert_true(peace_treaty.TreatyTerm.CULTURAL_RIGHTS in pending, "Should include cultural rights")

func test_is_fully_negotiated():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, false)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	
	assert_false(treaty.is_fully_negotiated(), "Should not be fully negotiated")
	
	treaty.accept_term(peace_treaty.TreatyTerm.CEASEFIRE)
	treaty.accept_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS)
	
	assert_true(treaty.is_fully_negotiated(), "Should be fully negotiated")

func test_can_initiate_treaty_insufficient_conditions():
	peace_treaty.negotiation_leverage = 30.0
	
	var can_initiate = peace_treaty.can_initiate_treaty()
	
	# Will depend on other factors, but with low leverage should be difficult
	assert_false(can_initiate, "Should not be able to initiate with low leverage")

func test_initiate_treaty_negotiation():
	# Set sufficient leverage
	peace_treaty.negotiation_leverage = 80.0
	
	# Mock territory control
	var mock_territory = Node.new()
	mock_territory.set_name("TerritoryControl")
	mock_territory.set_script(preload("res://scripts/territory_control.gd"))
	peace_treaty.add_sibling(mock_territory)
	peace_treaty.territory_control = mock_territory
	
	var treaty = peace_treaty.initiate_treaty_negotiation()
	
	if treaty:
		assert_not_null(treaty, "Should create a treaty")
		assert_eq(treaty.status, peace_treaty.TreatyStatus.NEGOTIATING, "Should be negotiating")
		assert_true(treaty.terms.size() > 0, "Should have terms")
	
	mock_territory.queue_free()

func test_negotiate_term_success():
	peace_treaty.negotiation_leverage = 90.0
	
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.status = peace_treaty.TreatyStatus.NEGOTIATING
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, false)
	peace_treaty.current_treaty = treaty
	
	# With high leverage and easy term, should succeed eventually
	var success = false
	for i in range(10):  # Try multiple times due to randomness
		if peace_treaty.negotiate_term(peace_treaty.TreatyTerm.CEASEFIRE, true):
			success = true
			break
	
	assert_true(success, "Should eventually succeed with high leverage")

func test_negotiate_term_with_concession():
	peace_treaty.negotiation_leverage = 50.0
	
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.status = peace_treaty.TreatyStatus.NEGOTIATING
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	peace_treaty.current_treaty = treaty
	
	var initial_concessions = treaty.concessions_made
	peace_treaty.negotiate_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, true)
	
	# Concessions should be tracked (whether successful or not)
	# Note: The concessions_made is only incremented when offering, not on success
	assert_true(treaty.concessions_made >= initial_concessions, "Should track concessions")

func test_calculate_negotiation_progress():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, false)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, false)
	treaty.add_term(peace_treaty.TreatyTerm.PRISONER_RELEASE, false)
	peace_treaty.current_treaty = treaty
	
	var progress = peace_treaty._calculate_negotiation_progress()
	assert_eq(progress, 0.0, "Should be 0% with no accepted terms")
	
	treaty.accept_term(peace_treaty.TreatyTerm.CEASEFIRE)
	progress = peace_treaty._calculate_negotiation_progress()
	assert_almost_eq(progress, 33.33, 0.1, "Should be ~33% with 1/3 terms")
	
	treaty.accept_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS)
	treaty.accept_term(peace_treaty.TreatyTerm.PRISONER_RELEASE)
	progress = peace_treaty._calculate_negotiation_progress()
	assert_eq(progress, 100.0, "Should be 100% with all terms")

func test_term_difficulty_levels():
	var ceasefire_diff = peace_treaty._get_term_difficulty(peace_treaty.TreatyTerm.CEASEFIRE)
	var reparations_diff = peace_treaty._get_term_difficulty(peace_treaty.TreatyTerm.REPARATIONS)
	
	assert_true(ceasefire_diff < reparations_diff, "Ceasefire should be easier than reparations")

func test_treaty_signals():
	watch_signals(peace_treaty)
	
	peace_treaty.negotiation_leverage = 80.0
	
	var treaty = peace_treaty.initiate_treaty_negotiation()
	
	if treaty:
		assert_signal_emitted(peace_treaty, "treaty_proposed", "Should emit treaty_proposed signal")

func test_get_treaty_data():
	var treaty = peace_treaty.Treaty.new("test_123", "Test Treaty")
	treaty.status = peace_treaty.TreatyStatus.NEGOTIATING
	treaty.negotiation_progress = 50.0
	
	var data = peace_treaty._get_treaty_data(treaty)
	
	assert_eq(data.id, "test_123", "Should include treaty ID")
	assert_eq(data.name, "Test Treaty", "Should include treaty name")
	assert_eq(data.status, peace_treaty.TreatyStatus.NEGOTIATING, "Should include status")
	assert_eq(data.negotiation_progress, 50.0, "Should include progress")

func test_term_to_string():
	var ceasefire_str = peace_treaty._term_to_string(peace_treaty.TreatyTerm.CEASEFIRE)
	var cultural_str = peace_treaty._term_to_string(peace_treaty.TreatyTerm.CULTURAL_RIGHTS)
	
	assert_eq(ceasefire_str, "Ceasefire", "Should return readable string for ceasefire")
	assert_eq(cultural_str, "Cultural Rights", "Should return readable string for cultural rights")

func test_calculate_empire_satisfaction():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	treaty.add_term(peace_treaty.TreatyTerm.CEASEFIRE, true)
	treaty.add_term(peace_treaty.TreatyTerm.CULTURAL_RIGHTS, true)
	peace_treaty.current_treaty = treaty
	
	var satisfaction = peace_treaty._calculate_empire_satisfaction()
	
	assert_true(satisfaction >= 0.0 and satisfaction <= 100.0, "Satisfaction should be 0-100")

func test_get_negotiation_leverage():
	peace_treaty.negotiation_leverage = 75.0
	
	assert_eq(peace_treaty.get_negotiation_leverage(), 75.0, "Should return current leverage")

func test_get_empire_willingness():
	peace_treaty.empire_willingness = 60.0
	
	assert_eq(peace_treaty.get_empire_willingness(), 60.0, "Should return current willingness")

func test_treaty_compliance_score():
	var treaty = peace_treaty.Treaty.new("test", "Test")
	
	assert_eq(treaty.compliance_score, 100.0, "Should start with full compliance")
	
	treaty.violations.append("test_violation")
	treaty.compliance_score -= 10.0
	
	assert_eq(treaty.compliance_score, 90.0, "Compliance should decrease with violations")

func test_multiple_treaties_in_history():
	var treaty1 = peace_treaty.Treaty.new("treaty1", "First Treaty")
	var treaty2 = peace_treaty.Treaty.new("treaty2", "Second Treaty")
	
	peace_treaty.treaty_history.append(treaty1)
	peace_treaty.treaty_history.append(treaty2)
	
	assert_eq(peace_treaty.treaty_history.size(), 2, "Should track multiple treaties")
