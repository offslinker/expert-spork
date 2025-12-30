extends GutTest

var visualizer
var mock_consequence_tracker

func before_each():
	visualizer = load("res://scripts/consequence_tree_visualizer.gd").new()
	add_child_autofree(visualizer)
	
	# Create mock consequence tracker with proper properties
	mock_consequence_tracker = Node.new()
	mock_consequence_tracker.set_meta("choice_history", [])
	mock_consequence_tracker.set_meta("pending_consequences", {})
	mock_consequence_tracker.set_meta("consequence_chains", {})
	add_child_autofree(mock_consequence_tracker)
	
	# Add getter methods to mock
	mock_consequence_tracker.set_script(load("res://tests/mock_consequence_tracker.gd"))

func test_initialization():
	assert_not_null(visualizer)
	assert_eq(visualizer.tree_nodes.size(), 0)
	assert_eq(visualizer.tree_connections.size(), 0)

func test_tree_node_creation():
	var node = visualizer.TreeNode.new(
		"test_event",
		0,
		"Test Event",
		"Test Choice",
		1,
		5
	)
	
	assert_eq(node.event_id, "test_event")
	assert_eq(node.choice_index, 0)
	assert_eq(node.event_title, "Test Event")
	assert_eq(node.choice_text, "Test Choice")
	assert_eq(node.stage, 1)
	assert_eq(node.turn, 5)
	assert_eq(node.consequences.size(), 0)
	assert_false(node.is_resolved)
	assert_false(node.is_pending)

func test_setup_with_empty_tracker():
	visualizer.setup(mock_consequence_tracker)
	assert_eq(visualizer.tree_nodes.size(), 0)

func test_build_tree_with_single_choice():
	# Add a choice to history
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "Choice A"},
		"turn": 1,
		"stage": 0,
		"event_title": "First Event"
	})
	
	visualizer.setup(mock_consequence_tracker)
	assert_eq(visualizer.tree_nodes.size(), 1)
	assert_has(visualizer.tree_nodes, "event1_0")

func test_build_tree_with_multiple_choices():
	# Add multiple choices
	for i in range(3):
		mock_consequence_tracker.choice_history.append({
			"event_id": "event" + str(i),
			"choice_index": 0,
			"choice_data": {"text": "Choice " + str(i)},
			"turn": i + 1,
			"stage": 0,
			"event_title": "Event " + str(i)
		})
	
	visualizer.setup(mock_consequence_tracker)
	assert_eq(visualizer.tree_nodes.size(), 3)

func test_node_with_pending_consequences():
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "Important Choice"},
		"turn": 1,
		"stage": 0,
		"event_title": "Critical Event"
	})
	
	# Add pending consequence
	mock_consequence_tracker.pending_consequences["event1_consequence"] = {
		"source_event": "event1",
		"trigger_turn": 10,
		"severity": "major",
		"narrative": "This will have consequences"
	}
	
	visualizer.setup(mock_consequence_tracker)
	var node = visualizer.tree_nodes["event1_0"]
	assert_true(node.is_pending)
	assert_eq(node.consequences.size(), 1)
	assert_eq(node.severity, "major")

func test_consequence_chains():
	# Add two events with chain relationship
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "First Choice"},
		"turn": 1,
		"stage": 0,
		"event_title": "First Event"
	})
	
	mock_consequence_tracker.choice_history.append({
		"event_id": "event2",
		"choice_index": 0,
		"choice_data": {"text": "Second Choice"},
		"turn": 5,
		"stage": 0,
		"event_title": "Second Event"
	})
	
	# Create chain
	mock_consequence_tracker.consequence_chains["event1"] = [
		{"unlocked_event_id": "event2", "unlocked_at_turn": 1}
	]
	
	visualizer.setup(mock_consequence_tracker)
	
	# Check that connection was created
	assert_gt(visualizer.tree_connections.size(), 0)

func test_severity_colors():
	assert_has(visualizer.SEVERITY_COLORS, "minor")
	assert_has(visualizer.SEVERITY_COLORS, "moderate")
	assert_has(visualizer.SEVERITY_COLORS, "major")
	assert_has(visualizer.SEVERITY_COLORS, "critical")

func test_stage_colors():
	assert_has(visualizer.STAGE_COLORS, 0)
	assert_has(visualizer.STAGE_COLORS, 1)
	assert_has(visualizer.STAGE_COLORS, 2)

func test_get_choice_path_to_node():
	# Create simple chain
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "Choice 1"},
		"turn": 1,
		"stage": 0,
		"event_title": "Event 1"
	})
	
	visualizer.setup(mock_consequence_tracker)
	
	var path = visualizer.get_choice_path_to_node("event1_0")
	assert_eq(path.size(), 1)
	assert_eq(path[0].event_id, "event1")
	assert_eq(path[0].turn, 1)

func test_export_tree_data():
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "Test"},
		"turn": 1,
		"stage": 0,
		"event_title": "Test Event"
	})
	
	visualizer.setup(mock_consequence_tracker)
	
	var export_data = visualizer.export_tree_data()
	assert_has(export_data, "nodes")
	assert_has(export_data, "connections")
	assert_eq(export_data.nodes.size(), 1)

func test_refresh_updates_tree():
	visualizer.setup(mock_consequence_tracker)
	assert_eq(visualizer.tree_nodes.size(), 0)
	
	# Add choice
	mock_consequence_tracker.choice_history.append({
		"event_id": "event1",
		"choice_index": 0,
		"choice_data": {"text": "New Choice"},
		"turn": 1,
		"stage": 0,
		"event_title": "New Event"
	})
	
	visualizer.refresh()
	assert_eq(visualizer.tree_nodes.size(), 1)

func test_node_signals():
	watch_signals(visualizer)
	
	# Simulate closing
	if visualizer.has_signal("visualization_closed"):
		visualizer._on_close_pressed()
		assert_signal_emitted(visualizer, "visualization_closed")

func test_connection_color():
	var color = visualizer._get_connection_color("chain")
	assert_ne(color, null)
	assert_typeof(color, TYPE_COLOR)

func test_multiple_stages():
	# Add choices from different stages
	for stage in range(3):
		mock_consequence_tracker.choice_history.append({
			"event_id": "event_stage" + str(stage),
			"choice_index": 0,
			"choice_data": {"text": "Stage " + str(stage)},
			"turn": stage * 10,
			"stage": stage,
			"event_title": "Stage " + str(stage) + " Event"
		})
	
	visualizer.setup(mock_consequence_tracker)
	assert_eq(visualizer.tree_nodes.size(), 3)
	
	# Verify different stages
	assert_has(visualizer.tree_nodes, "event_stage0_0")
	assert_has(visualizer.tree_nodes, "event_stage1_0")
	assert_has(visualizer.tree_nodes, "event_stage2_0")

func test_consequence_severity_propagation():
	mock_consequence_tracker.choice_history.append({
		"event_id": "critical_event",
		"choice_index": 0,
		"choice_data": {"text": "Critical Choice"},
		"turn": 1,
		"stage": 0,
		"event_title": "Critical Event"
	})
	
	mock_consequence_tracker.pending_consequences["critical_event_consequence"] = {
		"source_event": "critical_event",
		"trigger_turn": 10,
		"severity": "critical",
		"narrative": "Critical consequence"
	}
	
	visualizer.setup(mock_consequence_tracker)
	var node = visualizer.tree_nodes["critical_event_0"]
	assert_eq(node.severity, "critical")

func test_empty_choice_path():
	var path = visualizer.get_choice_path_to_node("nonexistent")
	assert_eq(path.size(), 0)
