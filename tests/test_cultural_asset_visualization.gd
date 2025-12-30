extends GutTest

var visualization
var mock_map
var mock_tile_renderer

func before_each():
	visualization = load("res://scripts/cultural_asset_visualization.gd").new()
	add_child_autofree(visualization)
	
	# Create mock objects
	mock_map = Node2D.new()
	mock_map.set_script(load("res://scripts/map.gd"))
	add_child_autofree(mock_map)
	
	mock_tile_renderer = Node2D.new()
	add_child_autofree(mock_tile_renderer)

func test_initialization():
	assert_not_null(visualization, "Visualization should be initialized")
	assert_eq(visualization.markers.size(), 0, "Should start with no markers")
	assert_true(visualization.show_labels, "Labels should be enabled by default")
	assert_true(visualization.visualization_enabled, "Visualization should be enabled by default")

func test_setup():
	visualization.setup(mock_map, mock_tile_renderer)
	assert_eq(visualization.map_ref, mock_map, "Map reference should be set")
	assert_eq(visualization.tile_renderer, mock_tile_renderer, "Tile renderer reference should be set")

func test_add_cultural_trait_marker():
	var trait_id = "ancestral_wisdom"
	var position = Vector2i(5, 5)
	
	visualization.add_cultural_trait_marker(trait_id, position, 0.8)
	
	assert_true(visualization.markers.has(trait_id), "Marker should be added")
	assert_eq(visualization.markers[trait_id].asset_type, visualization.AssetType.CULTURAL_TRAIT)
	assert_eq(visualization.markers[trait_id].position, position)
	assert_almost_eq(visualization.markers[trait_id].strength, 0.8, 0.01)

func test_add_spiritual_practice_marker():
	var practice_id = "harvest_rituals"
	var position = Vector2i(3, 7)
	
	visualization.add_spiritual_practice_marker(practice_id, position, 0.9)
	
	assert_true(visualization.markers.has(practice_id), "Marker should be added")
	assert_eq(visualization.markers[practice_id].asset_type, visualization.AssetType.SPIRITUAL_PRACTICE)
	assert_eq(visualization.markers[practice_id].position, position)

func test_add_great_person_marker():
	var person_id = "poet_001"
	var position = Vector2i(10, 8)
	
	visualization.add_great_person_marker(person_id, position, 1.0)
	
	assert_true(visualization.markers.has(person_id), "Marker should be added")
	assert_eq(visualization.markers[person_id].asset_type, visualization.AssetType.GREAT_PERSON)

func test_add_cultural_center_marker():
	var center_id = "center_001"
	var position = Vector2i(12, 3)
	
	visualization.add_cultural_center_marker(center_id, position, 0.7)
	
	assert_true(visualization.markers.has(center_id), "Marker should be added")
	assert_eq(visualization.markers[center_id].asset_type, visualization.AssetType.CULTURAL_CENTER)

func test_add_resistance_cell_marker():
	var cell_id = "resistance_001"
	var position = Vector2i(8, 9)
	
	visualization.add_resistance_cell_marker(cell_id, position, 0.6)
	
	assert_true(visualization.markers.has(cell_id), "Marker should be added")
	assert_eq(visualization.markers[cell_id].asset_type, visualization.AssetType.RESISTANCE_CELL)

func test_remove_marker():
	var trait_id = "test_trait"
	visualization.add_cultural_trait_marker(trait_id, Vector2i(5, 5))
	
	assert_true(visualization.markers.has(trait_id), "Marker should exist")
	
	visualization.remove_marker(trait_id)
	
	assert_false(visualization.markers.has(trait_id), "Marker should be removed")

func test_update_marker_position():
	var trait_id = "test_trait"
	var old_pos = Vector2i(5, 5)
	var new_pos = Vector2i(10, 10)
	
	visualization.add_cultural_trait_marker(trait_id, old_pos)
	visualization.update_marker_position(trait_id, new_pos)
	
	assert_eq(visualization.markers[trait_id].position, new_pos, "Position should be updated")

func test_update_marker_strength():
	var trait_id = "test_trait"
	visualization.add_cultural_trait_marker(trait_id, Vector2i(5, 5), 0.5)
	
	visualization.update_marker_strength(trait_id, 0.9)
	
	assert_almost_eq(visualization.markers[trait_id].strength, 0.9, 0.01, "Strength should be updated")

func test_update_marker_strength_clamping():
	var trait_id = "test_trait"
	visualization.add_cultural_trait_marker(trait_id, Vector2i(5, 5), 0.5)
	
	# Test upper bound
	visualization.update_marker_strength(trait_id, 1.5)
	assert_almost_eq(visualization.markers[trait_id].strength, 1.0, 0.01, "Strength should be clamped to 1.0")
	
	# Test lower bound
	visualization.update_marker_strength(trait_id, -0.5)
	assert_almost_eq(visualization.markers[trait_id].strength, 0.0, 0.01, "Strength should be clamped to 0.0")

func test_toggle_labels():
	visualization.toggle_labels(false)
	assert_false(visualization.show_labels, "Labels should be disabled")
	
	visualization.toggle_labels(true)
	assert_true(visualization.show_labels, "Labels should be enabled")

func test_toggle_visualization():
	visualization.toggle_visualization(false)
	assert_false(visualization.visualization_enabled, "Visualization should be disabled")
	assert_false(visualization.visible, "Node should be invisible")
	
	visualization.toggle_visualization(true)
	assert_true(visualization.visualization_enabled, "Visualization should be enabled")
	assert_true(visualization.visible, "Node should be visible")

func test_clear_all_markers():
	visualization.add_cultural_trait_marker("trait1", Vector2i(1, 1))
	visualization.add_spiritual_practice_marker("practice1", Vector2i(2, 2))
	visualization.add_great_person_marker("person1", Vector2i(3, 3))
	
	assert_eq(visualization.markers.size(), 3, "Should have 3 markers")
	
	visualization.clear_all_markers()
	
	assert_eq(visualization.markers.size(), 0, "All markers should be cleared")

func test_get_markers_at_position():
	var pos = Vector2i(5, 5)
	visualization.add_cultural_trait_marker("trait1", pos)
	visualization.add_spiritual_practice_marker("practice1", pos)
	visualization.add_great_person_marker("person1", Vector2i(10, 10))
	
	var markers_at_pos = visualization.get_markers_at_position(pos)
	
	assert_eq(markers_at_pos.size(), 2, "Should find 2 markers at position")

func test_get_markers_by_type():
	visualization.add_cultural_trait_marker("trait1", Vector2i(1, 1))
	visualization.add_cultural_trait_marker("trait2", Vector2i(2, 2))
	visualization.add_spiritual_practice_marker("practice1", Vector2i(3, 3))
	visualization.add_great_person_marker("person1", Vector2i(4, 4))
	
	var trait_markers = visualization.get_markers_by_type(visualization.AssetType.CULTURAL_TRAIT)
	
	assert_eq(trait_markers.size(), 2, "Should find 2 cultural trait markers")

func test_clear_markers_by_type():
	visualization.add_cultural_trait_marker("trait1", Vector2i(1, 1))
	visualization.add_cultural_trait_marker("trait2", Vector2i(2, 2))
	visualization.add_spiritual_practice_marker("practice1", Vector2i(3, 3))
	
	assert_eq(visualization.markers.size(), 3, "Should have 3 markers")
	
	visualization.clear_markers_by_type(visualization.AssetType.CULTURAL_TRAIT)
	
	assert_eq(visualization.markers.size(), 1, "Should have 1 marker remaining")
	assert_true(visualization.markers.has("practice1"), "Practice marker should remain")

func test_visualize_cultural_influence():
	var cultural_data = {
		Vector2i(5, 5): 0.8,
		Vector2i(6, 6): 0.5,
		Vector2i(7, 7): 0.2  # Below threshold, should not be visualized
	}
	
	visualization.visualize_cultural_influence(cultural_data)
	
	# Should create markers for positions with strength > 0.3
	var center_markers = visualization.get_markers_by_type(visualization.AssetType.CULTURAL_CENTER)
	assert_eq(center_markers.size(), 2, "Should create 2 cultural center markers")

func test_save_and_load_state():
	# Add various markers
	visualization.add_cultural_trait_marker("trait1", Vector2i(1, 1), 0.8)
	visualization.add_spiritual_practice_marker("practice1", Vector2i(2, 2), 0.9)
	visualization.add_great_person_marker("person1", Vector2i(3, 3), 1.0)
	visualization.toggle_labels(false)
	
	# Save state
	var saved_state = visualization.save_state()
	
	assert_not_null(saved_state, "Saved state should not be null")
	assert_true(saved_state.has("markers"), "Should have markers data")
	assert_eq(saved_state.markers.size(), 3, "Should save 3 markers")
	assert_false(saved_state.show_labels, "Should save label visibility")
	
	# Create new visualization and load
	var new_viz = load("res://scripts/cultural_asset_visualization.gd").new()
	add_child_autofree(new_viz)
	new_viz.load_state(saved_state)
	
	assert_eq(new_viz.markers.size(), 3, "Should restore 3 markers")
	assert_false(new_viz.show_labels, "Should restore label visibility")
	assert_true(new_viz.markers.has("trait1"), "Should restore trait marker")
	assert_true(new_viz.markers.has("practice1"), "Should restore practice marker")
	assert_true(new_viz.markers.has("person1"), "Should restore person marker")

func test_duplicate_marker_updates_strength():
	var trait_id = "test_trait"
	visualization.add_cultural_trait_marker(trait_id, Vector2i(5, 5), 0.5)
	
	assert_eq(visualization.markers.size(), 1, "Should have 1 marker")
	
	# Try to add again with different strength
	visualization.add_cultural_trait_marker(trait_id, Vector2i(5, 5), 0.9)
	
	assert_eq(visualization.markers.size(), 1, "Should still have 1 marker")
	assert_almost_eq(visualization.markers[trait_id].strength, 0.9, 0.01, "Strength should be updated")

func test_multiple_markers_different_types_same_position():
	var pos = Vector2i(5, 5)
	
	visualization.add_cultural_trait_marker("trait1", pos)
	visualization.add_spiritual_practice_marker("practice1", pos)
	visualization.add_great_person_marker("person1", pos)
	
	assert_eq(visualization.markers.size(), 3, "Should have 3 markers")
	
	var markers_at_pos = visualization.get_markers_at_position(pos)
	assert_eq(markers_at_pos.size(), 3, "All 3 markers should be at the same position")
