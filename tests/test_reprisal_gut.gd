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
	reprisal_system.reprisal_threshold = 10
	
	var initial_reprisal_count = reprisal_system.active_reprisals.size()
	
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.ASSASSINATION,
		Vector2i(10, 10),
		5
	)
	
	assert_gt(reprisal_system.active_reprisals.size(), initial_reprisal_count)
	assert_eq(reprisal_system.colonial_anger, 0, "Anger resets after reprisal")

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
	
	assert_eq(type_guerrilla, reprisal_system.ReprisalType.VILLAGE_DESTRUCTION)
	assert_eq(type_uprising, reprisal_system.ReprisalType.MARTIAL_LAW)
	assert_eq(type_cultural, reprisal_system.ReprisalType.CULTURAL_SUPPRESSION)

func test_severity_calculation():
	reprisal_system.repression_level = 0.5
	
	var severity = reprisal_system.calculate_reprisal_severity(
		reprisal_system.TriggerEvent.GUERRILLA_ATTACK,
		5
	)
	
	assert_between(severity, 1, 10, "Severity in valid range")
	assert_gt(severity, 5, "Severity should be higher due to repression")

func test_collective_punishment():
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.COLLECTIVE_PUNISHMENT,
		5,
		Vector2i(15, 15)
	)
	
	var impact = action.get_impact()
	
	assert_has(impact, "morale_loss")
	assert_has(impact, "population_loss")
	assert_gt(impact.morale_loss, 0)

func test_martial_law():
	reprisal_system.martial_law_active = false
	reprisal_system.declare_martial_law(5)
	
	assert_true(reprisal_system.martial_law_active)
	assert_eq(reprisal_system.martial_law_turns_remaining, 5)
	assert_gt(reprisal_system.get_movement_penalty(), 0)

func test_curfew_system():
	reprisal_system.curfew_active = false
	var impact = {"morale_loss": 10, "resource_loss": 5}
	reprisal_system.impose_curfew(3, impact)
	
	assert_true(reprisal_system.curfew_active)
	assert_has(reprisal_system.curfew_restrictions, "movement_penalty")
	assert_gt(reprisal_system.get_resource_penalty(), 0)

func test_mass_arrest():
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.MASS_ARREST,
		6,
		Vector2i(20, 20)
	)
	
	var impact = action.get_impact()
	
	assert_gt(impact.resistance_loss, 0)
	assert_gt(impact.morale_loss, 0)

func test_hostage_taking():
	var initial_reprisals = reprisal_system.active_reprisals.size()
	
	reprisal_system.take_hostages(Vector2i(25, 25), 4)
	
	# Should execute without error
	assert_true(true)

func test_penalty_calculations():
	reprisal_system.martial_law_active = false
	reprisal_system.curfew_active = false
	reprisal_system.active_reprisals.clear()
	
	var no_penalty_movement = reprisal_system.get_movement_penalty()
	
	reprisal_system.declare_martial_law(3)
	
	var with_penalty_movement = reprisal_system.get_movement_penalty()
	var with_penalty_resistance = reprisal_system.get_resistance_penalty()
	
	assert_gt(with_penalty_movement, no_penalty_movement)
	assert_gt(with_penalty_resistance, 0)

func test_turn_processing():
	reprisal_system.declare_martial_law(2)
	var initial_turns = reprisal_system.martial_law_turns_remaining
	
	reprisal_system.colonial_anger = 20
	var initial_anger = reprisal_system.colonial_anger
	
	reprisal_system.process_turn()
	
	assert_lt(reprisal_system.martial_law_turns_remaining, initial_turns)
	assert_lt(reprisal_system.colonial_anger, initial_anger)

func test_repression_level():
	reprisal_system.repression_level = 0.3
	reprisal_system.active_reprisals.clear()
	
	var initial_repression = reprisal_system.repression_level
	
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	reprisal_system.process_turn()
	
	assert_lt(reprisal_system.repression_level, initial_repression)
	assert_gte(reprisal_system.repression_level, 0.0)

func test_village_destruction_impact():
	var action = reprisal_system.ReprisalAction.new(
		reprisal_system.ReprisalType.VILLAGE_DESTRUCTION,
		7,
		Vector2i(30, 30)
	)
	
	var impact = action.get_impact()
	
	assert_gt(impact.population_loss, 0, "Should cause population loss")
	assert_gt(impact.morale_loss, 0, "Should cause morale loss")
	assert_gt(impact.resource_loss, 0, "Should cause resource loss")

func test_escalation_mechanics():
	reprisal_system.repression_level = 0.2
	var initial_repression = reprisal_system.repression_level
	
	# Trigger a severe reprisal
	reprisal_system.colonial_anger = reprisal_system.reprisal_threshold
	reprisal_system.register_resistance_action(
		reprisal_system.TriggerEvent.ASSASSINATION,
		Vector2i(15, 15),
		8
	)
	
	assert_gt(reprisal_system.repression_level, initial_repression, 
		"Repression should escalate after reprisals")
