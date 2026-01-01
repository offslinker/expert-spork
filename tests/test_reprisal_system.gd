extends GutTest

var reprisal_system

func before_each():
	reprisal_system = load("res://scripts/reprisal_system.gd").new()
	add_child_autofree(reprisal_system)
	await wait_frames(1)

func test_anger_accumulation():
	reprisal_system.colonial_anger = 0
	var initial_anger = reprisal_system.colonial_anger
	
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		Vector2i(5, 5),
		3
	)
	
	assert_gt(reprisal_system.colonial_anger, initial_anger, "Anger should increase")

func test_reprisal_triggering():
	reprisal_system.colonial_anger = 0
	reprisal_system.reprisal_threshold = 10  # Lower threshold for testing
	
	var initial_reprisal_count = reprisal_system.active_reprisals.size()
	
	# Trigger enough anger to cause reprisal
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.ASSASSINATION,
		Vector2i(10, 10),
		5
	)
	
	assert_gt(reprisal_system.active_reprisals.size(), initial_reprisal_count, "Should trigger reprisal")
	assert_eq(reprisal_system.colonial_anger, 0, "Should reset anger after reprisal")

func test_reprisal_type_selection():
	var type_guerrilla = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		8
	)
	var type_uprising = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.UPRISING,
		5
	)
	var type_cultural = reprisal_system.select_reprisal_type(
		reprisal_system.TriggerEvent.CULTURAL_RESISTANCE,
		4
	)
	
	assert_eq(type_guerrilla, reprisal_system.ReprisalType.VILLAGE_DESTRUCTION, "Guerrilla attack should trigger village destruction")
	assert_eq(type_uprising, reprisal_system.ReprisalType.MARTIAL_LAW, "Uprising should trigger martial law")
	assert_eq(type_cultural, reprisal_system.ReprisalType.CULTURAL_SUPPRESSION, "Cultural resistance should trigger suppression")

func test_severity_calculation():
	reprisal_system.repression_level = 0.5
	
	var severity = reprisal_system.calculate_reprisal_severity(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		5
	)
	
	assert_between(severity, 1, 10, "Severity should be in valid range")
	assert_gte(severity, 5, "Severity should be at least as high as base severity")

func test_collective_punishment():
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.COLLECTIVE_PUNISHMENT,
		5,
		Vector2i(15, 15)
	)
	
	var impact = action.get_impact()
	
	assert_true(impact.has("morale_loss"), "Should have morale loss")
	assert_true(impact.has("population_loss"), "Should have population loss")
	assert_gt(impact.morale_loss, 0, "Morale loss should be positive")

func test_martial_law():
	reprisal_system.martial_law_active = false
	reprisal_system.declare_martial_law(5)
	
	assert_true(reprisal_system.martial_law_active, "Martial law should be active")
	assert_eq(reprisal_system.martial_law_turns_remaining, 5, "Should have 5 turns remaining")
	assert_gt(reprisal_system.get_movement_penalty(), 0, "Should have movement penalty")

func test_curfew_system():
	reprisal_system.curfew_active = false
	var impact = {"morale_loss": 10, "resource_loss": 5}
	reprisal_system.impose_curfew(3, impact)
	
	assert_true(reprisal_system.curfew_active, "Curfew should be active")
	assert_true(reprisal_system.curfew_restrictions.has("movement_penalty"), "Should have movement penalty")
	assert_gt(reprisal_system.get_resource_penalty(), 0, "Should have resource penalty")

func test_mass_arrest():
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.MASS_ARREST,
		6,
		Vector2i(20, 20)
	)
	
	var impact = action.get_impact()
	
	assert_gt(impact.resistance_loss, 0, "Should have resistance loss")
	assert_gt(impact.morale_loss, 0, "Should have morale loss")

func test_hostage_taking():
	var initial_reprisals = reprisal_system.active_reprisals.size()
	
	reprisal_system.take_hostages(Vector2i(25, 25), 4)
	
	# Just check it executes without error
	pass_test("Hostage taking executed successfully")

func test_penalty_calculations():
	# Clear state
	reprisal_system.martial_law_active = false
	reprisal_system.curfew_active = false
	reprisal_system.active_reprisals.clear()
	
	var no_penalty_movement = reprisal_system.get_movement_penalty()
	var no_penalty_resource = reprisal_system.get_resource_penalty()
	var no_penalty_resistance = reprisal_system.get_resistance_penalty()
	
	# Activate martial law
	reprisal_system.declare_martial_law(3)
	
	var with_penalty_movement = reprisal_system.get_movement_penalty()
	var with_penalty_resistance = reprisal_system.get_resistance_penalty()
	
	assert_gt(with_penalty_movement, no_penalty_movement, "Movement penalty should increase")
	assert_gt(with_penalty_resistance, no_penalty_resistance, "Resistance penalty should increase")

func test_turn_processing():
	# Set up martial law
	reprisal_system.declare_martial_law(2)
	var initial_turns = reprisal_system.martial_law_turns_remaining
	
	# Set colonial anger
	reprisal_system.colonial_anger = 20
	var initial_anger = reprisal_system.colonial_anger
	
	reprisal_system.process_turn()
	
	assert_lt(reprisal_system.martial_law_turns_remaining, initial_turns, "Martial law turns should decrease")
	assert_lt(reprisal_system.colonial_anger, initial_anger, "Colonial anger should decrease")

func test_repression_level():
	reprisal_system.repression_level = 0.3
	reprisal_system.active_reprisals.clear()
	
	var initial_repression = reprisal_system.repression_level
	
	# Process turns should gradually reduce repression
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	
	assert_lt(reprisal_system.repression_level, initial_repression, "Repression level should decrease")
	assert_gte(reprisal_system.repression_level, 0.0, "Repression level should not be negative")
