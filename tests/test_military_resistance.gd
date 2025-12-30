extends GutTest

var military
var resource_manager
var map_node

func before_each():
	resource_manager = autofree(preload("res://scripts/resource_manager.gd").new())
	add_child_autofree(resource_manager)
	
	map_node = autofree(preload("res://scripts/map.gd").new())
	add_child_autofree(map_node)
	
	military = autofree(preload("res://scripts/military_resistance.gd").new())
	add_child_autofree(military)
	
	await wait_frames(2)
	
	# Manually link systems for test environment
	military.resource_manager = resource_manager
	military.map_node = map_node
	
	# Set up resources for testing
	resource_manager.set_resource("food", 1000)
	resource_manager.set_resource("morale", 100)

func test_initialization():
	assert_not_null(military, "Military system should be created")
	assert_eq(military.total_supplies, 500, "Should start with 500 supplies")

func test_recruit_guerrilla_fighters():
	var location = Vector2i(5, 5)
	var success = military.recruit_unit(military.UnitType.GUERRILLA_FIGHTER, 10, location)
	
	assert_true(success, "Should recruit successfully")
	assert_eq(military.get_unit_count(military.UnitType.GUERRILLA_FIGHTER), 10, 
		"Should have 10 guerrilla fighters")

func test_recruitment_cost():
	var cost = military.calculate_recruitment_cost(military.UnitType.MILITIA, 5)
	
	assert_true(cost.has("food"), "Cost should include food")
	assert_true(cost.has("morale"), "Cost should include morale")
	assert_true(cost.has("supplies"), "Cost should include supplies")

func test_cannot_recruit_without_resources():
	resource_manager.set_resource("food", 0)
	resource_manager.set_resource("morale", 0)
	military.total_supplies = 0
	
	var success = military.recruit_unit(military.UnitType.MILITIA, 10, Vector2i(0, 0))
	
	assert_false(success, "Should not recruit without resources")

func test_unit_combat_strength():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.GUERRILLA_FIGHTER, 10, location)
	
	var strength = military.get_total_strength()
	
	assert_gt(strength, 0.0, "Should have combat strength")

func test_establish_supply_line():
	var start = Vector2i(0, 0)
	var end = Vector2i(10, 10)
	
	var success = military.establish_supply_line(start, end)
	
	assert_true(success, "Should establish supply line")
	assert_eq(military.supply_lines.size(), 1, "Should have one supply line")

func test_disrupt_supply_line():
	military.establish_supply_line(Vector2i(0, 0), Vector2i(10, 10))
	
	military.disrupt_supply_line(0)
	
	assert_false(military.supply_lines[0].active, "Supply line should be disrupted")

func test_build_fortification():
	var location = Vector2i(5, 5)
	
	var success = military.build_fortification(location)
	
	assert_true(success, "Should build fortification")
	assert_true(military.fortifications.has(location), "Should have fortification at location")
	assert_eq(military.fortifications[location].level, 1, "Should start at level 1")

func test_upgrade_fortification():
	var location = Vector2i(5, 5)
	
	military.build_fortification(location)
	military.build_fortification(location)  # Upgrade
	
	assert_eq(military.fortifications[location].level, 2, "Should upgrade to level 2")

func test_conduct_engagement_success():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.GUERRILLA_FIGHTER, 20, location)
	
	var attacking = military.units[military.UnitType.GUERRILLA_FIGHTER]
	var result = military.conduct_engagement(attacking, 10.0, military.TacticType.GUERRILLA)
	
	assert_true(result.success, "Should win with superior force")
	assert_true(result.has("casualties"), "Should report casualties")

func test_conduct_engagement_failure():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.MILITIA, 5, location)
	
	var attacking = military.units[military.UnitType.MILITIA]
	var result = military.conduct_engagement(attacking, 100.0, military.TacticType.DIRECT_ASSAULT)
	
	assert_false(result.success, "Should lose against superior force")

func test_guerrilla_tactic_modifier():
	var modifier = military.get_tactic_modifier(military.TacticType.GUERRILLA)
	
	assert_gt(modifier, 1.0, "Guerrilla tactics should provide bonus")

func test_ambush_tactic_modifier():
	var modifier = military.get_tactic_modifier(military.TacticType.AMBUSH)
	
	assert_gt(modifier, 1.0, "Ambush should provide significant bonus")

func test_supply_consumption():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.MILITIA, 10, location)
	
	var initial_supplies = military.total_supplies
	military.process_turn()
	
	assert_lt(military.total_supplies, initial_supplies + military.supply_per_turn, 
		"Should consume supplies")

func test_supply_line_provides_supplies():
	military.establish_supply_line(Vector2i(0, 0), Vector2i(10, 10))
	
	var initial_supplies = military.total_supplies
	military.process_turn()
	
	assert_gt(military.total_supplies, initial_supplies, 
		"Supply line should provide supplies")

func test_unit_morale_decreases_without_supplies():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.MILITIA, 50, location)
	military.total_supplies = 10  # Very low supplies
	
	var unit = military.units[military.UnitType.MILITIA][0]
	var initial_morale = unit.morale
	
	military.process_turn()
	
	assert_lt(unit.morale, initial_morale, "Morale should decrease with low supplies")

func test_unit_gains_experience_from_combat():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.GUERRILLA_FIGHTER, 20, location)
	
	var unit = military.units[military.UnitType.GUERRILLA_FIGHTER][0]
	var initial_exp = unit.experience
	
	military.conduct_engagement([unit], 10.0, military.TacticType.GUERRILLA)
	
	assert_gt(unit.experience, initial_exp, "Should gain experience from combat")

func test_get_supply_status():
	var status = military.get_supply_status()
	
	assert_true(status.has("total"), "Status should include total")
	assert_true(status.has("per_turn"), "Status should include per turn")
	assert_true(status.has("consumption"), "Status should include consumption")
	assert_true(status.has("supply_lines"), "Status should include supply lines")

func test_calculate_total_consumption():
	var location = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.MILITIA, 10, location)
	
	var consumption = military.calculate_total_consumption()
	
	assert_eq(consumption, 20, "10 militia should consume 20 supplies (2 per unit)")

func test_multiple_unit_types():
	var loc = Vector2i(5, 5)
	military.recruit_unit(military.UnitType.GUERRILLA_FIGHTER, 5, loc)
	military.recruit_unit(military.UnitType.SCOUT, 3, loc)
	military.recruit_unit(military.UnitType.MEDIC, 2, loc)
	
	assert_eq(military.get_unit_count(military.UnitType.GUERRILLA_FIGHTER), 5)
	assert_eq(military.get_unit_count(military.UnitType.SCOUT), 3)
	assert_eq(military.get_unit_count(military.UnitType.MEDIC), 2)

func test_unit_strength_differences():
	var guerrilla_strength = military.MilitaryUnit.get_unit_strength(
		military.UnitType.GUERRILLA_FIGHTER)
	var militia_strength = military.MilitaryUnit.get_unit_strength(
		military.UnitType.MILITIA)
	
	assert_gt(guerrilla_strength, militia_strength, 
		"Guerrilla fighters should be stronger than militia")
