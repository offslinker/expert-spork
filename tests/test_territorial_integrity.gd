extends GutTest

# Test Territorial Integrity Maintenance Mechanics for Survival Victory

var territorial_integrity
var territory_control
var game_manager
var resource_manager
var stage_manager
var victory_system

func before_each():
	territorial_integrity = load("res://scripts/territorial_integrity.gd").new()
	territory_control = load("res://scripts/territory_control.gd").new()
	game_manager = load("res://scripts/game_manager.gd").new()
	resource_manager = load("res://scripts/resource_manager.gd").new()
	stage_manager = load("res://scripts/stage_manager.gd").new()
	victory_system = load("res://scripts/victory_system.gd").new()
	
	add_child(territorial_integrity)
	add_child(territory_control)
	add_child(game_manager)
	add_child(resource_manager)
	add_child(stage_manager)
	add_child(victory_system)
	
	territorial_integrity.territory_control = territory_control
	territorial_integrity.resource_manager = resource_manager
	territorial_integrity.stage_manager = stage_manager
	territorial_integrity.game_manager = game_manager
	territorial_integrity.victory_system = victory_system

func after_each():
	territorial_integrity.queue_free()
	territory_control.queue_free()
	game_manager.queue_free()
	resource_manager.queue_free()
	stage_manager.queue_free()
	victory_system.queue_free()

func test_territorial_integrity_initialization():
	assert_not_null(territorial_integrity, "Territorial integrity should be created")
	assert_has_method(territorial_integrity, "calculate_integrity")
	assert_has_method(territorial_integrity, "get_integrity_status")
	assert_has_method(territorial_integrity, "check_survival_victory_eligibility")

func test_calculate_integrity_all_native():
	# Setup mock territories
	var territories = []
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory.native_loyalty = 90.0
		territories.append(territory)
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var integrity = territorial_integrity.calculate_integrity()
	assert_gt(integrity, 80.0, "Full native control should give high integrity")

func test_calculate_integrity_mixed_control():
	# Setup mixed territories
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		if i < 3:
			territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
			territory.native_loyalty = 80.0
		else:
			territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
			territory.native_loyalty = 30.0
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var integrity = territorial_integrity.calculate_integrity()
	assert_gt(integrity, 40.0, "Mixed control should give moderate integrity")
	assert_lt(integrity, 80.0, "Mixed control should not give high integrity")

func test_calculate_integrity_lost_control():
	# Setup mostly lost territories
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
		territory.native_loyalty = 20.0
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var integrity = territorial_integrity.calculate_integrity()
	assert_lt(integrity, 40.0, "Lost control should give low integrity")

func test_integrity_status_classification():
	# Test status classification based on integrity levels
	var status_high = territorial_integrity.get_integrity_status(85.0)
	assert_eq(status_high, "stable", "High integrity should be stable")
	
	var status_mid = territorial_integrity.get_integrity_status(65.0)
	assert_eq(status_mid, "threatened", "Medium integrity should be threatened")
	
	var status_low = territorial_integrity.get_integrity_status(35.0)
	assert_eq(status_low, "critical", "Low integrity should be critical")
	
	var status_very_low = territorial_integrity.get_integrity_status(15.0)
	assert_eq(status_very_low, "collapsing", "Very low integrity should be collapsing")

func test_minimum_territory_requirement():
	# Test minimum territory requirement for survival
	for i in range(3):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var min_met = territorial_integrity.check_minimum_territory_requirement()
	assert_true(min_met, "Should meet minimum with 3 native territories")
	
	# Remove territories
	territory_control.territories.clear()
	for i in range(1):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var min_not_met = territorial_integrity.check_minimum_territory_requirement()
	assert_false(min_not_met, "Should not meet minimum with only 1 territory")

func test_population_threshold_requirement():
	# Test minimum population threshold for survival
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 80)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var pop_met = territorial_integrity.check_population_threshold()
	assert_true(pop_met, "Should meet population threshold")
	
	# Low population scenario
	territory_control.territories.clear()
	for i in range(2):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 20)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var pop_not_met = territorial_integrity.check_population_threshold()
	assert_false(pop_not_met, "Should not meet population threshold with low population")

func test_check_survival_victory_eligibility():
	# Setup scenario eligible for survival victory
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory.native_loyalty = 80.0
		territory_control.territories[Vector2i(i, 0)] = territory
	
	resource_manager.resources = {"morale": 60, "food": 50, "education": 40}
	
	var eligible = territorial_integrity.check_survival_victory_eligibility()
	assert_true(eligible, "Should be eligible for survival victory")

func test_territory_border_integrity():
	# Test contiguous territory bonus
	for i in range(4):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var border_integrity = territorial_integrity.calculate_border_integrity()
	assert_gt(border_integrity, 0.0, "Should have positive border integrity")

func test_integrity_decline_tracking():
	# Test tracking integrity decline over time
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory.native_loyalty = 60.0  # Lower loyalty so we don't max out at 100%
		territory_control.territories[Vector2i(i, 0)] = territory
	
	game_manager.current_turn = 1
	var integrity_1 = territorial_integrity.calculate_integrity()
	territorial_integrity.record_integrity_snapshot(integrity_1)
	
	# Simulate territory loss
	var lost_territory = territory_control.territories[Vector2i(0, 0)]
	lost_territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
	
	game_manager.current_turn = 2
	var integrity_2 = territorial_integrity.calculate_integrity()
	territorial_integrity.record_integrity_snapshot(integrity_2)
	
	var decline_rate = territorial_integrity.get_integrity_decline_rate()
	assert_gt(decline_rate, 0.0, "Should detect integrity decline")

func test_integrity_signals():
	# Test signal emissions
	watch_signals(territorial_integrity)
	
	# Simulate integrity threshold breach
	for i in range(2):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory_control.territories[Vector2i(i, 0)] = territory
	
	territorial_integrity.calculate_integrity()
	
	# Should emit signal when integrity is critical
	# (Implementation will determine exact signal behavior)

func test_integrity_affects_survival_victory():
	# Test that low integrity prevents survival victory
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
		territory.native_loyalty = 20.0
		territory_control.territories[Vector2i(i, 0)] = territory
	
	resource_manager.resources = {"morale": 70, "food": 60, "education": 50}
	
	var eligible = territorial_integrity.check_survival_victory_eligibility()
	assert_false(eligible, "Low integrity should prevent survival victory")

func test_core_territory_identification():
	# Test identification of core territories that must be held
	for i in range(5):
		var territory = territory_control.TerritoryData.new(Vector2i(i, 0), 100)
		territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		territory.native_practices_strength = 90.0 if i < 2 else 50.0
		territory_control.territories[Vector2i(i, 0)] = territory
	
	var core_territories = territorial_integrity.identify_core_territories()
	assert_gt(core_territories.size(), 0, "Should identify core territories")
