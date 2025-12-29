extends GutTest

var empire_ai
var mock_map

func before_each():
	empire_ai = load("res://scripts/empire_ai.gd").new()
	add_child_autofree(empire_ai)
	
	# Create a mock map
	mock_map = Node.new()
	mock_map.set_script(load("res://scripts/map.gd"))
	add_child_autofree(mock_map)
	mock_map.generate_map(12345)

func test_create_empire():
	var empire = empire_ai.create_empire("test_empire", "Test Empire", 0.5, 0.3)
	assert_not_null(empire, "Should create empire")
	assert_eq(empire.name, "Test Empire", "Empire should have correct name")
	assert_gt(empire.controlled_tiles.size(), 0, "Empire should have starting territory")

func test_multiple_empires():
	empire_ai.create_empire("empire1", "Empire One", 0.5, 0.3)
	empire_ai.create_empire("empire2", "Empire Two", 0.7, 0.4)
	assert_eq(empire_ai.empires.size(), 2, "Should have 2 empires")

func test_empire_expansion():
	var empire = empire_ai.create_empire("test", "Test", 0.5, 1.0, Vector2i(5, 5))
	var initial_tiles = empire.controlled_tiles.size()
	
	# Process several turns to allow expansion
	for i in range(10):
		empire_ai.process_turn(mock_map)
	
	assert_gte(empire.controlled_tiles.size(), initial_tiles, "Empire should expand or stay same")

func test_empire_discovery():
	watch_signals(empire_ai)
	var empire = empire_ai.create_empire("test", "Test", 0.5, 0.3, Vector2i(10, 7))
	
	# Reveal the area where empire is
	mock_map.reveal_around(Vector2i(10, 7), 5)
	
	empire_ai.process_turn(mock_map)
	
	if empire.discovered_by_player:
		assert_signal_emitted(empire_ai, "empire_discovered")

func test_war_declaration():
	var empire1 = empire_ai.create_empire("emp1", "Empire 1", 0.8, 0.3, Vector2i(5, 5))
	var empire2 = empire_ai.create_empire("emp2", "Empire 2", 0.8, 0.3, Vector2i(6, 5))
	
	watch_signals(empire_ai)
	empire_ai.declare_war("emp1", "emp2")
	
	assert_signal_emitted(empire_ai, "war_declared")
	assert_true("emp2" in empire1.at_war_with, "Empire 1 should be at war with Empire 2")
	assert_true("emp1" in empire2.at_war_with, "Empire 2 should be at war with Empire 1")

func test_war_ending():
	var empire1 = empire_ai.create_empire("emp1", "Empire 1", 0.5, 0.3)
	var empire2 = empire_ai.create_empire("emp2", "Empire 2", 0.5, 0.3)
	
	empire_ai.declare_war("emp1", "emp2")
	
	watch_signals(empire_ai)
	empire_ai.end_war("emp1", "emp2")
	
	assert_signal_emitted(empire_ai, "war_ended")
	assert_false("emp2" in empire1.at_war_with, "Empire 1 should not be at war")
	assert_false("emp1" in empire2.at_war_with, "Empire 2 should not be at war")

func test_get_discovered_empires():
	var empire1 = empire_ai.create_empire("emp1", "Empire 1", 0.5, 0.3)
	var empire2 = empire_ai.create_empire("emp2", "Empire 2", 0.5, 0.3)
	
	empire1.discovered_by_player = true
	
	var discovered = empire_ai.get_discovered_empires()
	assert_eq(discovered.size(), 1, "Should have 1 discovered empire")

func test_empire_relations():
	var empire1 = empire_ai.create_empire("emp1", "Empire 1", 0.5, 0.3, Vector2i(5, 5))
	var empire2 = empire_ai.create_empire("emp2", "Empire 2", 0.5, 0.3, Vector2i(6, 5))
	
	# Process turns to develop relations
	for i in range(20):
		empire_ai.process_turn(mock_map)
	
	# Relations should exist between empires
	assert_true(empire1.relations.has("emp2") or empire2.relations.has("emp1"), 
		"Empires should have developed relations")

func test_active_wars_tracking():
	empire_ai.create_empire("emp1", "Empire 1", 0.5, 0.3)
	empire_ai.create_empire("emp2", "Empire 2", 0.5, 0.3)
	
	empire_ai.declare_war("emp1", "emp2")
	var wars = empire_ai.get_active_wars()
	assert_eq(wars.size(), 1, "Should have 1 active war")
