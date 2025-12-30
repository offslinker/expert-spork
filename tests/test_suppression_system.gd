extends GutTest

var suppression_system
var mock_culture_system
var mock_resource_manager

func before_each():
	suppression_system = load("res://scripts/suppression_system.gd").new()
	add_child_autofree(suppression_system)
	
	mock_culture_system = Node.new()
	mock_culture_system.acquired_traits = []
	mock_culture_system.adopted_practices = []
	
	mock_resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(mock_resource_manager)
	
	# Wait for nodes to be ready
	await get_tree().process_frame

func test_initial_state():
	assert_eq(suppression_system.get_suppression_level(), 0.0, "Should start with no suppression")
	assert_false(suppression_system.is_active, "Should start inactive")

func test_activation():
	suppression_system.activate()
	assert_true(suppression_system.is_active, "Should be active after activation")

func test_increase_suppression():
	suppression_system.activate()
	suppression_system.increase_suppression(0.3)
	assert_almost_eq(suppression_system.get_suppression_level(), 0.3, 0.01, "Suppression should increase")

func test_suppression_clamped():
	suppression_system.activate()
	suppression_system.increase_suppression(1.5)
	assert_eq(suppression_system.get_suppression_level(), 1.0, "Suppression should be clamped to 1.0")

func test_ban_practice():
	suppression_system.activate()
	watch_signals(suppression_system)
	suppression_system.ban_practice("harvest_rituals")
	
	assert_signal_emitted(suppression_system, "practice_banned")
	assert_true(suppression_system.is_practice_banned("harvest_rituals"), "Practice should be banned")

func test_suppress_trait():
	suppression_system.activate()
	watch_signals(suppression_system)
	suppression_system.suppress_trait("ancestral_wisdom")
	
	assert_signal_emitted(suppression_system, "trait_suppressed")
	assert_true(suppression_system.is_trait_suppressed("ancestral_wisdom"), "Trait should be suppressed")

func test_resistance_trigger():
	suppression_system.activate()
	watch_signals(suppression_system)
	suppression_system.increase_suppression(0.7)
	
	assert_signal_emitted(suppression_system, "resistance_triggered")

func test_process_turn_affects_resources():
	suppression_system.activate()
	suppression_system.increase_suppression(0.5)
	
	var initial_morale = mock_resource_manager.get_resource("morale")
	suppression_system.process_turn(mock_culture_system, mock_resource_manager)
	
	var final_morale = mock_resource_manager.get_resource("morale")
	assert_lt(final_morale, initial_morale, "Suppression should decrease morale")

func test_suppression_increases_resistance():
	suppression_system.activate()
	suppression_system.increase_suppression(0.5)
	
	var initial_resistance = mock_resource_manager.get_resource("resistance")
	suppression_system.process_turn(mock_culture_system, mock_resource_manager)
	
	var final_resistance = mock_resource_manager.get_resource("resistance")
	assert_gt(final_resistance, initial_resistance, "Suppression should increase resistance")

func test_cultural_penalty_multiplier():
	suppression_system.activate()
	suppression_system.increase_suppression(0.5)
	
	var multiplier = suppression_system.get_cultural_penalty_multiplier()
	assert_lt(multiplier, 1.0, "Penalty multiplier should be less than 1.0")
	assert_gt(multiplier, 0.0, "Penalty multiplier should be greater than 0.0")

func test_remove_ban():
	suppression_system.activate()
	suppression_system.ban_practice("harvest_rituals")
	var level_with_ban = suppression_system.get_suppression_level()
	
	suppression_system.remove_ban("harvest_rituals")
	assert_false(suppression_system.is_practice_banned("harvest_rituals"), "Ban should be removed")
	assert_lt(suppression_system.get_suppression_level(), level_with_ban, "Suppression should decrease")

func test_liberation_effects():
	suppression_system.activate()
	suppression_system.increase_suppression(0.8)
	
	var initial_level = suppression_system.get_suppression_level()
	var resistance_bonus = suppression_system.apply_liberation_effects()
	
	assert_gt(resistance_bonus, 0, "Should gain resistance bonus")
	assert_lt(suppression_system.get_suppression_level(), initial_level, "Suppression should decrease")

func test_inactive_suppression_no_effect():
	suppression_system.ban_practice("test")
	assert_false(suppression_system.is_practice_banned("test"), "Should not ban when inactive")

func test_decrease_suppression():
	suppression_system.activate()
	suppression_system.increase_suppression(0.5)
	suppression_system.decrease_suppression(0.2)
	assert_almost_eq(suppression_system.get_suppression_level(), 0.3, 0.01, "Should decrease suppression")

func test_suppression_signal():
	watch_signals(suppression_system)
	suppression_system.activate()
	suppression_system.increase_suppression(0.1)
	assert_signal_emitted(suppression_system, "suppression_increased")
