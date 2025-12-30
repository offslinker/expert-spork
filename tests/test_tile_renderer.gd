extends GutTest

var tile_renderer
var map

func before_each():
	map = autofree(preload("res://scripts/map.gd").new())
	map.map_width = 10
	map.map_height = 10
	
	tile_renderer = autofree(preload("res://scripts/tile_renderer.gd").new())
	add_child_autofree(map)
	add_child_autofree(tile_renderer)
	
	map.generate_map(12345)
	tile_renderer.initialize(map)

func test_renderer_initializes():
	assert_not_null(tile_renderer, "Renderer should be created")
	assert_eq(tile_renderer.map_ref, map, "Renderer should reference map")

func test_render_full_map():
	tile_renderer.render_full_map()
	assert_gt(tile_renderer.tile_visuals.size(), 0, "Should create visuals for tiles")
	assert_eq(tile_renderer.tile_visuals.size(), map.tiles.size(), "Should create visual for each tile")

func test_tile_visual_structure():
	tile_renderer.render_full_map()
	var pos = Vector2i(5, 5)
	
	assert_true(tile_renderer.tile_visuals.has(pos), "Should have visual for position")
	var visual = tile_renderer.tile_visuals[pos]
	
	assert_true(visual.has("container"), "Visual should have container")
	assert_true(visual.has("base"), "Visual should have base")
	assert_true(visual.has("fog"), "Visual should have fog overlay")

func test_village_visual():
	tile_renderer.render_full_map()
	var villages = map.get_player_villages()
	
	assert_gt(villages.size(), 0, "Map should have villages")
	var village_pos = villages[0]
	var visual = tile_renderer.tile_visuals[village_pos]
	
	assert_not_null(visual.village_marker, "Village tile should have marker")

func test_fog_updates_on_reveal():
	tile_renderer.render_full_map()
	var pos = Vector2i(0, 0)
	
	# Initially should be hidden
	var tile = map.get_tile(pos)
	var visual = tile_renderer.tile_visuals[pos]
	
	# Reveal tile
	map.reveal_tile(pos)
	await wait_frames(1)
	
	# Check fog updated
	var fog_color = visual.fog.color
	assert_eq(fog_color.a < 0.1, true, "Visible tile should have transparent fog")

func test_clear_visuals():
	tile_renderer.render_full_map()
	var initial_count = tile_renderer.tile_visuals.size()
	
	assert_gt(initial_count, 0, "Should have visuals")
	
	tile_renderer.clear_visuals()
	assert_eq(tile_renderer.tile_visuals.size(), 0, "Should clear all visuals")

func test_update_single_tile():
	tile_renderer.render_full_map()
	var pos = Vector2i(5, 5)
	
	# Change tile type
	var tile = map.get_tile(pos)
	tile.type = map.TileType.VILLAGE
	tile.owner_id = 0
	
	tile_renderer.update_tile_visual(pos)
	
	var visual = tile_renderer.tile_visuals[pos]
	assert_not_null(visual.village_marker, "Updated tile should have village marker")
