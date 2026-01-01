extends GutTest

var guerrilla_tactics
var military_resistance

func before_each():
	guerrilla_tactics = load("res://scripts/guerrilla_tactics.gd").new()
	add_child_autofree(guerrilla_tactics)
	
	military_resistance = load("res://scripts/military_resistance.gd").new()
	add_child_autofree(military_resistance)
	
	guerrilla_tactics.military_resistance = military_resistance
	
	await wait_frames(1)

func test_terrain_provides_combat_bonus():
	var location = Vector2i(5, 5)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.MOUNTAIN)
	
	var bonus = guerrilla_tactics.get_terrain_bonus(location)
	assert_gt(bonus, 1.0, "Mountain terrain should provide combat bonus")
	assert_eq(bonus, 1.5, "Mountain should provide 1.5x combat bonus")

func test_forest_provides_concealment():
	var location = Vector2i(3, 3)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.FOREST)
	
	var mock_units = [create_mock_unit(10)]
	var base_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(10, 10),
		mock_units
	)
	
	var forest_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		location,
		mock_units
	)
	
	assert_gt(forest_chance, base_chance, "Forest should increase ambush success")

func test_plains_penalty():
	var location = Vector2i(7, 7)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.PLAINS)
	
	var bonus = guerrilla_tactics.get_terrain_bonus(location)
	assert_lt(bonus, 1.0, "Plains should provide combat penalty for guerrilla")

func test_urban_terrain_characteristics():
	var location = Vector2i(8, 8)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.URBAN)
	
	var terrain = guerrilla_tactics.TerrainAdvantage.new(guerrilla_tactics.TerrainType.URBAN)
	assert_eq(terrain.combat_bonus, 1.2, "Urban combat bonus")
	assert_eq(terrain.concealment_bonus, 0.2, "Urban concealment bonus")
	assert_eq(terrain.mobility_modifier, 0.9, "Urban mobility modifier")

func test_ambush_preparation_increases_success():
	var mock_units = [create_mock_unit(15)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(5, 5),
		mock_units
	)
	
	var initial_chance = operation.success_chance
	assert_false(operation.is_ready, "Ambush should not be ready initially")
	
	operation.prepare()
	assert_false(operation.is_ready, "Ambush needs 2 turns preparation")
	
	operation.prepare()
	assert_true(operation.is_ready, "Ambush should be ready after 2 turns")
	assert_gt(operation.success_chance, initial_chance, "Preparation increases success")

func test_multiple_terrain_types_learned():
	guerrilla_tactics.learn_terrain(Vector2i(1, 1), guerrilla_tactics.TerrainType.FOREST)
	guerrilla_tactics.learn_terrain(Vector2i(2, 2), guerrilla_tactics.TerrainType.MOUNTAIN)
	guerrilla_tactics.learn_terrain(Vector2i(3, 3), guerrilla_tactics.TerrainType.URBAN)
	
	assert_eq(guerrilla_tactics.terrain_knowledge.size(), 3, "Should track 3 terrain locations")
	assert_eq(guerrilla_tactics.get_terrain_bonus(Vector2i(1, 1)), 1.4, "Forest bonus")
	assert_eq(guerrilla_tactics.get_terrain_bonus(Vector2i(2, 2)), 1.5, "Mountain bonus")

func test_ambush_execution_with_terrain():
	var location = Vector2i(5, 5)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.FOREST)
	guerrilla_tactics.local_support = 0.7
	
	var mock_units = [create_mock_unit(20)]
	var operation = guerrilla_tactics.set_ambush(location, mock_units)
	
	operation.is_ready = true
	var result = guerrilla_tactics.execute_operation(operation)
	
	assert_has(result, "success")
	assert_eq(result.tactic, "AMBUSH")

func test_hit_and_run_in_different_terrains():
	guerrilla_tactics.local_support = 0.6
	guerrilla_tactics.enemy_alertness = 0.3
	
	var mock_units = [create_mock_unit(15)]
	
	# Test in forest
	var forest_loc = Vector2i(5, 5)
	guerrilla_tactics.learn_terrain(forest_loc, guerrilla_tactics.TerrainType.FOREST)
	var forest_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN,
		forest_loc,
		mock_units
	)
	
	# Test in plains
	var plains_loc = Vector2i(10, 10)
	guerrilla_tactics.learn_terrain(plains_loc, guerrilla_tactics.TerrainType.PLAINS)
	var plains_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.HIT_AND_RUN,
		plains_loc,
		mock_units
	)
	
	assert_gt(forest_chance, plains_chance, "Forest should be better for hit-and-run")

func test_terrain_exploitation_tactic():
	var location = Vector2i(8, 8)
	guerrilla_tactics.learn_terrain(location, guerrilla_tactics.TerrainType.MOUNTAIN)
	
	var mock_units = [create_mock_unit(12)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.TERRAIN_EXPLOITATION,
		location,
		mock_units
	)
	
	operation.is_ready = true
	var result = guerrilla_tactics.execute_operation(operation)
	
	assert_true(result.has("success"))
	if result.success:
		assert_has(result.gains, "positional_advantage")

func test_experience_affects_tactics():
	guerrilla_tactics.guerrilla_experience = 0
	
	var mock_units = [create_mock_unit(10)]
	var novice_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(5, 5),
		mock_units
	)
	
	guerrilla_tactics.guerrilla_experience = 500
	var veteran_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(5, 5),
		mock_units
	)
	
	assert_gt(veteran_chance, novice_chance, "Experience should improve success")

func test_local_support_affects_operations():
	var mock_units = [create_mock_unit(15)]
	
	guerrilla_tactics.local_support = 0.2
	var low_support_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.RAID,
		Vector2i(5, 5),
		mock_units
	)
	
	guerrilla_tactics.local_support = 0.9
	var high_support_chance = guerrilla_tactics.calculate_success_chance(
		guerrilla_tactics.GuerrillaTactic.RAID,
		Vector2i(5, 5),
		mock_units
	)
	
	assert_gt(high_support_chance, low_support_chance, "Higher support increases success")

func test_enemy_alertness_increases_risk():
	guerrilla_tactics.enemy_alertness = 0.2
	guerrilla_tactics.local_support = 0.6
	
	var low_alert_risk = guerrilla_tactics.calculate_risk_level(
		guerrilla_tactics.GuerrillaTactic.SABOTAGE,
		Vector2i(5, 5)
	)
	
	guerrilla_tactics.enemy_alertness = 0.8
	var high_alert_risk = guerrilla_tactics.calculate_risk_level(
		guerrilla_tactics.GuerrillaTactic.SABOTAGE,
		Vector2i(5, 5)
	)
	
	assert_gt(high_alert_risk, low_alert_risk, "Higher alertness increases risk")

func test_infiltration_reduces_alertness():
	guerrilla_tactics.enemy_alertness = 0.7
	
	var mock_units = [create_mock_unit(5)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.INFILTRATION,
		Vector2i(3, 3),
		mock_units
	)
	
	operation.is_ready = true
	var initial_alertness = guerrilla_tactics.enemy_alertness
	
	# Force success for test
	guerrilla_tactics.guerrilla_experience = 1000
	guerrilla_tactics.local_support = 1.0
	operation.success_chance = 0.99
	
	var result = guerrilla_tactics.execute_operation(operation)
	
	if result.success:
		assert_lt(guerrilla_tactics.enemy_alertness, initial_alertness, 
			"Successful infiltration reduces alertness")

func test_psychological_warfare_boosts_support():
	guerrilla_tactics.local_support = 0.5
	
	var mock_units = [create_mock_unit(8)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.PSYCHOLOGICAL_WARFARE,
		Vector2i(7, 7),
		mock_units
	)
	
	operation.is_ready = true
	var initial_support = guerrilla_tactics.local_support
	
	# Force success
	operation.success_chance = 0.99
	var result = guerrilla_tactics.execute_operation(operation)
	
	if result.success:
		assert_gt(guerrilla_tactics.local_support, initial_support, 
			"Psyops increases local support")

func test_sabotage_disrupts_supply_lines():
	var mock_units = [create_mock_unit(10)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.SABOTAGE,
		Vector2i(4, 4),
		mock_units
	)
	
	operation.is_ready = true
	operation.success_chance = 0.99
	
	var result = guerrilla_tactics.execute_operation(operation)
	
	if result.success:
		assert_has(result.gains, "infrastructure_damage")
		assert_true("Supply lines disrupted" in result.effects)

func test_raid_captures_resources():
	var mock_units = [create_mock_unit(20)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.RAID,
		Vector2i(6, 6),
		mock_units
	)
	
	operation.is_ready = true
	operation.success_chance = 0.99
	
	var result = guerrilla_tactics.execute_operation(operation)
	
	if result.success:
		assert_has(result.gains, "food")
		assert_has(result.gains, "supplies")

func test_failed_operation_casualties():
	var mock_units = [create_mock_unit(15)]
	mock_units[0].morale = 0.8
	
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.RAID,
		Vector2i(5, 5),
		mock_units
	)
	
	operation.is_ready = true
	operation.success_chance = 0.0  # Force failure
	operation.risk_level = 0.7
	
	var initial_count = mock_units[0].count
	var result = guerrilla_tactics.execute_operation(operation)
	
	assert_false(result.success)
	assert_has(result.casualties, "own")
	assert_gt(result.casualties.own, 0, "Failed operations cause casualties")

func test_multiple_operations_tracking():
	var mock_units1 = [create_mock_unit(10)]
	var mock_units2 = [create_mock_unit(15)]
	
	var op1 = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.AMBUSH,
		Vector2i(5, 5),
		mock_units1
	)
	
	var op2 = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.SABOTAGE,
		Vector2i(10, 10),
		mock_units2
	)
	
	assert_eq(guerrilla_tactics.active_operations.size(), 2, "Should track multiple operations")

func test_turn_processing_prepares_operations():
	var mock_units = [create_mock_unit(12)]
	var operation = guerrilla_tactics.plan_operation(
		guerrilla_tactics.GuerrillaTactic.INFILTRATION,
		Vector2i(3, 3),
		mock_units
	)
	
	assert_eq(operation.preparation_turns, 0)
	
	guerrilla_tactics.process_turn()
	assert_eq(operation.preparation_turns, 1, "Turn processing prepares operations")
	
	guerrilla_tactics.process_turn()
	guerrilla_tactics.process_turn()
	assert_true(operation.is_ready, "Operation ready after sufficient preparation")

func create_mock_unit(count: int):
	var unit = MockUnit.new()
	unit.count = count
	unit.morale = 1.0
	return unit

class MockUnit:
	var count: int = 10
	var morale: float = 1.0
	
	func get_combat_strength() -> float:
		return count * 1.5 * morale
