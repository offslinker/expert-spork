extends GutTest

## Tests for Territory Control System

var territory_control

func before_each():
	territory_control = load("res://scripts/territory_control.gd").new()
	add_child_autofree(territory_control)

func test_territory_initialization():
	var pos = Vector2i(5, 5)
	var territory = territory_control.TerritoryData.new(pos, 100)
	
	assert_eq(territory.position, pos, "Position should be set")
	assert_eq(territory.population, 100, "Population should be set")
	assert_eq(territory.native_loyalty, 100.0, "Should start with full native loyalty")
	assert_eq(territory.colonial_loyalty, 0.0, "Should start with zero colonial loyalty")
	assert_eq(territory.cultural_alignment, territory_control.CulturalAlignment.NATIVE, "Should start as native aligned")

func test_get_dominant_loyalty():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	
	territory.native_loyalty = 80.0
	territory.colonial_loyalty = 20.0
	assert_eq(territory.get_dominant_loyalty(), "native", "Should be native dominant")
	
	territory.native_loyalty = 20.0
	territory.colonial_loyalty = 80.0
	assert_eq(territory.get_dominant_loyalty(), "colonial", "Should be colonial dominant")
	
	territory.native_loyalty = 50.0
	territory.colonial_loyalty = 50.0
	assert_eq(territory.get_dominant_loyalty(), "contested", "Should be contested")

func test_get_loyalty_ratio():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	
	territory.native_loyalty = 80.0
	territory.colonial_loyalty = 20.0
	assert_almost_eq(territory.get_loyalty_ratio(), 0.8, 0.01, "Ratio should be 0.8")
	
	territory.native_loyalty = 50.0
	territory.colonial_loyalty = 50.0
	assert_almost_eq(territory.get_loyalty_ratio(), 0.5, 0.01, "Ratio should be 0.5")

func test_update_loyalty():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	# Setup mock game manager
	var mock_game_manager = Node.new()
	mock_game_manager.set_name("GameManager")
	mock_game_manager.set_script(preload("res://scripts/game_manager.gd"))
	mock_game_manager.current_turn = 1
	territory_control.add_sibling(mock_game_manager)
	territory_control.game_manager = mock_game_manager
	
	territory_control.update_loyalty(pos, -10.0, 10.0)
	
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.native_loyalty, 90.0, "Native loyalty should decrease")
	assert_eq(territory.colonial_loyalty, 10.0, "Colonial loyalty should increase")
	
	mock_game_manager.queue_free()

func test_loyalty_clamping():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	# Try to exceed bounds
	territory_control.update_loyalty(pos, 50.0, 0.0)  # Would go to 150
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.native_loyalty, 100.0, "Should clamp at 100")
	
	territory_control.update_loyalty(pos, -200.0, 0.0)  # Would go negative
	assert_eq(territory.native_loyalty, 0.0, "Should clamp at 0")

func test_alignment_update_native():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	territory.native_loyalty = 90.0
	territory.colonial_loyalty = 10.0
	
	territory_control._update_alignment(territory)
	assert_eq(territory.cultural_alignment, territory_control.CulturalAlignment.NATIVE, "Should be NATIVE aligned")

func test_alignment_update_colonial():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	territory.native_loyalty = 10.0
	territory.colonial_loyalty = 90.0
	
	territory_control._update_alignment(territory)
	assert_eq(territory.cultural_alignment, territory_control.CulturalAlignment.COLONIAL, "Should be COLONIAL aligned")

func test_alignment_update_contested():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	territory.native_loyalty = 50.0
	territory.colonial_loyalty = 50.0
	territory.resistance_activity = 50.0
	
	territory_control._update_alignment(territory)
	assert_eq(territory.cultural_alignment, territory_control.CulturalAlignment.CONTESTED, "Should be CONTESTED")

func test_update_resistance_activity():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	territory_control.update_resistance_activity(pos, 75.0)
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.resistance_activity, 75.0, "Resistance activity should be updated")

func test_update_colonial_presence():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	territory_control.update_colonial_presence(pos, 60.0)
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.colonial_presence, 60.0, "Colonial presence should be updated")

func test_update_happiness():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	territory_control.update_happiness(pos, 10.0)
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.happiness, 85.0, "Happiness should increase from 75 to 85")
	
	territory_control.update_happiness(pos, -20.0)
	assert_eq(territory.happiness, 65.0, "Happiness should decrease to 65")

func test_get_territories_by_alignment():
	# Create multiple territories with different alignments
	for i in range(5):
		var pos = Vector2i(i, 0)
		var territory = territory_control.TerritoryData.new(pos)
		
		if i < 2:
			territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
		elif i < 4:
			territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
		else:
			territory.cultural_alignment = territory_control.CulturalAlignment.CONTESTED
		
		territory_control.territories[pos] = territory
	
	var native_territories = territory_control.get_territories_by_alignment(territory_control.CulturalAlignment.NATIVE)
	assert_eq(native_territories.size(), 2, "Should have 2 native territories")
	
	var colonial_territories = territory_control.get_territories_by_alignment(territory_control.CulturalAlignment.COLONIAL)
	assert_eq(colonial_territories.size(), 2, "Should have 2 colonial territories")
	
	var contested_territories = territory_control.get_territories_by_alignment(territory_control.CulturalAlignment.CONTESTED)
	assert_eq(contested_territories.size(), 1, "Should have 1 contested territory")

func test_get_loyalty_summary():
	# Create territories with different alignments
	var alignments = [
		territory_control.CulturalAlignment.NATIVE,
		territory_control.CulturalAlignment.NATIVE,
		territory_control.CulturalAlignment.MIXED,
		territory_control.CulturalAlignment.CONTESTED,
		territory_control.CulturalAlignment.COLONIAL
	]
	
	for i in range(alignments.size()):
		var pos = Vector2i(i, 0)
		var territory = territory_control.TerritoryData.new(pos, 100)
		territory.cultural_alignment = alignments[i]
		territory_control.territories[pos] = territory
	
	var summary = territory_control.get_loyalty_summary()
	
	assert_eq(summary.total_territories, 5, "Should have 5 total territories")
	assert_eq(summary.native_territories, 2, "Should have 2 native territories")
	assert_eq(summary.mixed_territories, 1, "Should have 1 mixed territory")
	assert_eq(summary.contested_territories, 1, "Should have 1 contested territory")
	assert_eq(summary.colonial_territories, 1, "Should have 1 colonial territory")
	assert_eq(summary.total_population, 500, "Should have total population of 500")

func test_get_territory_color():
	var territory = territory_control.TerritoryData.new(Vector2i(0, 0))
	
	territory.cultural_alignment = territory_control.CulturalAlignment.NATIVE
	var color = territory_control.get_territory_color(territory)
	assert_true(color.g > color.r, "Native should be greenish")
	
	territory.cultural_alignment = territory_control.CulturalAlignment.COLONIAL
	color = territory_control.get_territory_color(territory)
	assert_true(color.r > color.g, "Colonial should be reddish")
	
	territory.cultural_alignment = territory_control.CulturalAlignment.MIXED
	color = territory_control.get_territory_color(territory)
	assert_true(color.r > 0.5 and color.g > 0.5, "Mixed should be yellowish")

func test_loyalty_signals():
	watch_signals(territory_control)
	
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	# Setup mock game manager
	var mock_game_manager = Node.new()
	mock_game_manager.set_name("GameManager")
	mock_game_manager.set_script(preload("res://scripts/game_manager.gd"))
	mock_game_manager.current_turn = 1
	territory_control.add_sibling(mock_game_manager)
	territory_control.game_manager = mock_game_manager
	
	territory_control.update_loyalty(pos, -10.0, 10.0)
	
	assert_signal_emitted(territory_control, "territory_loyalty_changed", "Should emit loyalty changed signal")
	
	mock_game_manager.queue_free()

func test_loyalty_crisis_signal():
	watch_signals(territory_control)
	
	var pos = Vector2i(5, 5)
	var territory = territory_control.TerritoryData.new(pos)
	territory.native_loyalty = 50.0
	territory_control.territories[pos] = territory
	
	territory_control.update_loyalty(pos, -30.0, 0.0)  # Drop below 30
	
	assert_signal_emitted(territory_control, "loyalty_crisis", "Should emit loyalty crisis signal")

func test_territory_history_tracking():
	var pos = Vector2i(5, 5)
	territory_control.territories[pos] = territory_control.TerritoryData.new(pos)
	
	# Setup mock game manager
	var mock_game_manager = Node.new()
	mock_game_manager.set_name("GameManager")
	mock_game_manager.set_script(preload("res://scripts/game_manager.gd"))
	mock_game_manager.current_turn = 1
	territory_control.add_sibling(mock_game_manager)
	territory_control.game_manager = mock_game_manager
	
	territory_control.update_loyalty(pos, -10.0, 10.0)
	territory_control.update_loyalty(pos, -5.0, 5.0)
	
	var territory = territory_control.get_territory(pos)
	assert_eq(territory.history.size(), 2, "Should track 2 loyalty changes")
	
	mock_game_manager.queue_free()
