extends GutTest

var colonial_centers
var map
var game_manager
var stage_manager

func before_each():
	map = autofree(preload("res://scripts/map.gd").new())
	map.name = "Map"
	map.map_width = 20
	map.map_height = 15
	add_child_autofree(map)
	map.generate_map(12345)
	
	game_manager = autofree(preload("res://scripts/game_manager.gd").new())
	game_manager.name = "GameManager"
	add_child_autofree(game_manager)
	
	stage_manager = autofree(preload("res://scripts/stage_manager.gd").new())
	stage_manager.name = "StageManager"
	add_child_autofree(stage_manager)
	
	colonial_centers = autofree(preload("res://scripts/colonial_centers.gd").new())
	add_child_autofree(colonial_centers)
	
	await wait_frames(1)

func test_centers_initialize():
	assert_not_null(colonial_centers, "Colonial centers should initialize")

func test_establish_center():
	var pos = Vector2i(10, 7)
	var success = colonial_centers.establish_center(pos, "outpost")
	
	assert_true(success, "Should establish center successfully")
	assert_eq(colonial_centers.get_center_count(), 1, "Should have one center")

func test_center_types():
	var pos1 = Vector2i(5, 5)
	var pos2 = Vector2i(10, 10)
	var pos3 = Vector2i(15, 5)
	
	colonial_centers.establish_center(pos1, "outpost")
	colonial_centers.establish_center(pos2, "settlement")
	colonial_centers.establish_center(pos3, "city")
	
	var center1 = colonial_centers.get_center(pos1)
	var center2 = colonial_centers.get_center(pos2)
	var center3 = colonial_centers.get_center(pos3)
	
	assert_eq(center1.type, "outpost", "Should be outpost")
	assert_eq(center2.type, "settlement", "Should be settlement")
	assert_eq(center3.type, "city", "Should be city")
	
	assert_lt(center1.strength, center2.strength, "Outpost should be weaker than settlement")
	assert_lt(center2.strength, center3.strength, "Settlement should be weaker than city")

func test_center_spreads_influence():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	# Check that colonial influence is set
	var tile = map.get_tile(pos)
	assert_gt(tile.colonial_influence, 0.0, "Center tile should have colonial influence")

func test_destroy_center():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	assert_eq(colonial_centers.get_center_count(), 1, "Should have one center")
	
	colonial_centers.destroy_center(pos)
	
	assert_eq(colonial_centers.get_center_count(), 0, "Should have no centers")
	assert_null(colonial_centers.get_center(pos), "Center should be removed")

func test_center_growth():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	var center = colonial_centers.get_center(pos)
	var initial_strength = center.strength
	
	# Simulate growth
	colonial_centers._grow_center(center)
	
	assert_gt(center.strength, initial_strength, "Center should grow stronger")

func test_center_upgrade():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	var center = colonial_centers.get_center(pos)
	center.strength = 65.0
	center.population_converted = 15
	
	colonial_centers._grow_center(center)
	
	assert_eq(center.type, "settlement", "Should upgrade to settlement")
	assert_eq(center.influence_radius, 3, "Should have larger radius")

func test_weaken_center():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "settlement")
	
	var center = colonial_centers.get_center(pos)
	var initial_strength = center.strength
	
	colonial_centers.weaken_center(pos, 20.0)
	
	assert_lt(center.strength, initial_strength, "Center should be weakened")

func test_weaken_destroys_weak_center():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	var center = colonial_centers.get_center(pos)
	
	# Weaken beyond zero
	colonial_centers.weaken_center(pos, center.strength + 10.0)
	
	assert_eq(colonial_centers.get_center_count(), 0, "Weakened center should be destroyed")

func test_initial_centers_on_colonial_stage():
	watch_signals(colonial_centers)
	
	stage_manager.change_stage(1)  # Colonial stage
	await wait_frames(1)
	
	assert_signal_emitted(colonial_centers, "center_established", "Should establish centers on colonial stage")

func test_cannot_establish_on_water():
	# Find water tile
	var water_pos = null
	for pos in map.tiles:
		var tile = map.get_tile(pos)
		if tile.type == map.TileType.WATER:
			water_pos = pos
			break
	
	if water_pos:
		var success = colonial_centers.establish_center(water_pos, "outpost")
		assert_false(success, "Should not establish center on water")

func test_get_all_centers():
	colonial_centers.establish_center(Vector2i(5, 5), "outpost")
	colonial_centers.establish_center(Vector2i(10, 10), "settlement")
	
	var all_centers = colonial_centers.get_all_centers()
	assert_eq(all_centers.size(), 2, "Should return all centers")

func test_conversion_tracking():
	var pos = Vector2i(10, 7)
	colonial_centers.establish_center(pos, "outpost")
	
	assert_eq(colonial_centers.get_total_converted(), 0, "Initially no conversions")
	
	# Manually trigger conversion for testing
	var center = colonial_centers.get_center(pos)
	center.population_converted = 5
	colonial_centers.total_population_converted = 5
	
	assert_eq(colonial_centers.get_total_converted(), 5, "Should track conversions")
