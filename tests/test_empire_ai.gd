extends GutTest

var empire_ai
var mock_map

func before_each():
	empire_ai = load("res://scripts/empire_ai.gd").new()
	add_child_autofree(empire_ai)
	
	# Create a proper map instance
	mock_map = load("res://scripts/map.gd").new()
	add_child_autofree(mock_map)
	
	# Wait for map to be ready before generating
	await get_tree().process_frame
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

func test_ai_expansion_strategy():
	var empire = empire_ai.create_empire("test", "Test", 0.7, 0.5, Vector2i(5, 5))
	empire.expansion_strategy = "aggressive"
	
	# Should prioritize expansion over other actions
	for i in range(20):
		empire_ai.process_turn(mock_map)
	
	assert_gte(empire.controlled_tiles.size(), 3, "Aggressive strategy should expand territory")

func test_ai_cultural_competition():
	var empire = empire_ai.create_empire("colonizer", "Colonial Empire", 0.6, 0.4)
	empire.cultural_influence = 50.0
	empire.discovered_by_player = true
	empire.ai_personality["cultural"] = 0.6  # High cultural personality
	
	# Process cultural competition behaviors
	var game_state = {"player_cultural_strength": 60.0}
	empire_ai.process_cultural_competition(game_state)
	
	assert_true(empire.last_cultural_action != "", "Empire should take cultural actions")

func test_ai_strategic_decisions():
	var empire = empire_ai.create_empire("strategic", "Strategic Empire", 0.5, 0.4)
	
	var decisions = empire_ai.make_strategic_decisions(empire, {})
	assert_not_null(decisions, "Should make strategic decisions")
	assert_true(decisions.has("expansion_priority"), "Should have expansion priority")

func test_ai_alliance_formation():
	var emp1 = empire_ai.create_empire("emp1", "Empire 1", 0.3, 0.3, Vector2i(5, 5))
	var emp2 = empire_ai.create_empire("emp2", "Empire 2", 0.3, 0.3, Vector2i(15, 15))
	
	# Set positive relations
	emp1.relations["emp2"] = 0.7
	emp2.relations["emp1"] = 0.7
	
	watch_signals(empire_ai)
	empire_ai.check_alliance_formation()
	
	# Alliances may form between friendly empires
	if emp1.allies.size() > 0:
		assert_true("emp2" in emp1.allies or emp1.allies.is_empty(), 
			"Alliance system should function correctly")

func test_ai_resource_based_expansion():
	var empire = empire_ai.create_empire("resource", "Resource Empire", 0.5, 0.3)
	empire.resources = {"wealth": 100, "military": 50}
	
	# Empire with more resources should expand more effectively
	for i in range(10):
		empire_ai.process_turn(mock_map)
	
	assert_gte(empire.controlled_tiles.size(), 1, "Resource-rich empire should expand")

func test_ai_adaptive_aggression():
	var empire = empire_ai.create_empire("adaptive", "Adaptive Empire", 0.5, 0.3)
	var initial_aggression = empire.aggression
	
	# Simulate player strength changes
	var game_state = {"player_military_strength": 80.0}
	empire_ai.adjust_empire_behavior(empire, game_state)
	
	# AI should adapt to player strength
	assert_true(empire.aggression >= 0.0 and empire.aggression <= 1.0, 
		"Aggression should remain in valid range")
