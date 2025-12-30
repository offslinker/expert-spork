extends GutTest

var map

func before_each():
	map = load("res://scripts/map.gd").new()
	add_child_autofree(map)

func test_map_initialization():
	assert_eq(map.map_width, 20, "Map width should be 20")
	assert_eq(map.map_height, 15, "Map height should be 15")

func test_map_generation():
	map.generate_map(12345)  # Fixed seed
	assert_eq(map.tiles.size(), 300, "Should generate 20x15=300 tiles")

func test_starting_villages_created():
	map.generate_map(12345)
	var villages = map.get_player_villages()
	assert_gt(villages.size(), 0, "Should have at least one starting village")

func test_tile_revelation():
	map.generate_map(12345)
	var center = Vector2i(10, 7)
	map.reveal_tile(center)
	assert_true(map.is_tile_visible(center), "Tile should be visible after revealing")

func test_reveal_around():
	map.generate_map(12345)
	var center = Vector2i(10, 7)
	map.reveal_around(center, 2)
	var visible_tiles = map.get_visible_tiles()
	assert_gt(visible_tiles.size(), 0, "Should have visible tiles after reveal_around")

func test_tile_visibility_states():
	var TileClass = load("res://scripts/map.gd").Tile
	var TileVisEnum = load("res://scripts/map.gd").TileVisibility
	var tile = TileClass.new()
	assert_eq(tile.visibility, TileVisEnum.HIDDEN, "New tile should be hidden")

func test_tile_types():
	map.generate_map(12345)
	var has_different_types = false
	var first_type = null
	for pos in map.tiles:
		var tile = map.get_tile(pos)
		if first_type == null:
			first_type = tile.type
		elif tile.type != first_type:
			has_different_types = true
			break
	assert_true(has_different_types, "Map should have different tile types")

func test_cultural_influence_set():
	map.generate_map(12345)
	var pos = Vector2i(5, 5)
	map.set_cultural_influence(pos, 50.0, 30.0)
	var influence = map.get_cultural_influence(pos)
	assert_eq(influence.player, 50.0, "Player influence should be 50")
	assert_eq(influence.colonial, 30.0, "Colonial influence should be 30")

func test_cultural_influence_add():
	map.generate_map(12345)
	var pos = Vector2i(5, 5)
	map.set_cultural_influence(pos, 30.0, 20.0)
	map.add_cultural_influence(pos, 10.0, 15.0)
	var influence = map.get_cultural_influence(pos)
	assert_eq(influence.player, 40.0, "Player influence should be 40")
	assert_eq(influence.colonial, 35.0, "Colonial influence should be 35")

func test_cultural_influence_clamping():
	map.generate_map(12345)
	var pos = Vector2i(5, 5)
	map.set_cultural_influence(pos, 150.0, -10.0)
	var influence = map.get_cultural_influence(pos)
	assert_eq(influence.player, 100.0, "Player influence should be clamped to 100")
	assert_eq(influence.colonial, 0.0, "Colonial influence should be clamped to 0")

func test_spread_cultural_influence():
	map.generate_map(12345)
	var center = Vector2i(10, 7)
	map.spread_cultural_influence(center, 2, 50.0, 0.0)
	
	# Center should not be affected
	var center_influence = map.get_cultural_influence(center)
	
	# Adjacent tile should have some influence
	var adjacent = Vector2i(11, 7)
	var adjacent_influence = map.get_cultural_influence(adjacent)
	assert_gt(adjacent_influence.player, 0.0, "Adjacent tile should have player influence")

func test_starting_villages_have_cultural_influence():
	map.generate_map(12345)
	var villages = map.get_player_villages()
	assert_gt(villages.size(), 0, "Should have villages")
	
	var village_pos = villages[0]
	var influence = map.get_cultural_influence(village_pos)
	assert_eq(influence.player, 100.0, "Starting village should have 100% player influence")
