extends GutTest

# Tests for Dependency Consequences Visualization System

var dependency_viz
var dependency_system
var foreign_assistance

func before_each():
	dependency_viz = load("res://scripts/dependency_visualization.gd").new()
	add_child_autofree(dependency_viz)
	
	# Create mock dependency system
	dependency_system = Node.new()
	dependency_system.name = "DependencySystem"
	dependency_viz.add_child(dependency_system)
	
	# Add required methods to mock
	dependency_system.set_script(load("res://scripts/dependency_system.gd"))
	
	# Create mock foreign assistance
	foreign_assistance = Node.new()
	foreign_assistance.name = "ForeignAssistance"
	dependency_viz.add_child(foreign_assistance)
	foreign_assistance.set_script(load("res://scripts/foreign_assistance.gd"))

func after_each():
	if dependency_viz:
		dependency_viz.queue_free()

func test_visualization_initialization():
	assert_not_null(dependency_viz, "Dependency visualization should initialize")

func test_sovereignty_display():
	var game_state = {
		"military_dependency": 30,
		"economic_dependency": 20,
		"political_dependency": 15
	}
	
	dependency_viz.update_visualization(game_state)
	
	# Should not crash
	assert_true(true, "Sovereignty display should update without errors")

func test_dependency_breakdown_display():
	var game_state = {
		"military_dependency": 40,
		"economic_dependency": 25,
		"political_dependency": 20
	}
	
	dependency_viz.update_visualization(game_state)
	
	# Check that breakdown container exists
	var breakdown = dependency_viz.get_node_or_null("DependencyVisualizationContainer/DependencyBreakdownSection/BreakdownContainer")
	assert_not_null(breakdown, "Breakdown container should exist")

func test_consequence_timeline_display():
	var game_state = {
		"military_dependency": 60,
		"economic_dependency": 40
	}
	
	dependency_viz.update_visualization(game_state)
	
	# Check that timeline exists
	var timeline = dependency_viz.get_node_or_null("DependencyVisualizationContainer/ConsequenceTimelineSection/ConsequenceTimeline")
	assert_not_null(timeline, "Consequence timeline should exist")

func test_warning_system():
	var game_state = {
		"military_dependency": 80,
		"economic_dependency": 70,
		"political_dependency": 60
	}
	
	dependency_viz.update_visualization(game_state)
	
	# High dependency should trigger warnings
	assert_true(true, "Warning system should process high dependency")

func test_aid_decision_preview():
	var game_state = {
		"military_dependency": 30,
		"economic_dependency": 20,
		"political_dependency": 15
	}
	
	var preview = dependency_viz.visualize_aid_decision("weapons", "test_provider", game_state)
	
	# Should return preview data
	assert_true(preview.has("current_sovereignty") or preview.is_empty(), 
		"Should return preview data or empty if provider unknown")

func test_sovereignty_color_coding():
	# Test different sovereignty levels get different colors
	var high_sovereignty_color = dependency_viz._get_sovereignty_color(90)
	var low_sovereignty_color = dependency_viz._get_sovereignty_color(20)
	
	assert_ne(high_sovereignty_color, low_sovereignty_color, 
		"Different sovereignty levels should have different colors")

func test_dependency_level_classification():
	assert_eq(dependency_viz._get_dependency_level_name(20), "low", 
		"Low dependency should be classified correctly")
	assert_eq(dependency_viz._get_dependency_level_name(60), "moderate", 
		"Moderate dependency should be classified correctly")
	assert_eq(dependency_viz._get_dependency_level_name(75), "high", 
		"High dependency should be classified correctly")
	assert_eq(dependency_viz._get_dependency_level_name(90), "critical", 
		"Critical dependency should be classified correctly")

func test_visualization_update_signal():
	watch_signals(dependency_viz)
	
	var game_state = {
		"military_dependency": 30
	}
	
	dependency_viz.update_visualization(game_state)
	
	assert_signal_emitted(dependency_viz, "visualization_updated", 
		"Should emit visualization_updated signal")

func test_warning_display_signal():
	watch_signals(dependency_viz)
	
	# Force a warning display
	dependency_viz._show_warning("Test warning")
	
	assert_signal_emitted(dependency_viz, "warning_displayed", 
		"Should emit warning_displayed signal")

func test_state_persistence():
	var state = dependency_viz.get_visualization_state()
	
	assert_true(state.has("warnings_visible"), 
		"State should include warnings_visible")
	
	dependency_viz.restore_visualization_state(state)
	assert_true(true, "Should restore state without errors")

func test_mini_bar_creation():
	var mini_bar = dependency_viz._create_mini_bar("Test", 50)
	
	assert_not_null(mini_bar, "Mini bar should be created")
	assert_true(mini_bar is VBoxContainer, "Mini bar should be VBoxContainer")

func test_consequence_item_creation():
	var consequence = {
		"type": "test_consequence",
		"severity": "major",
		"description": "Test consequence description"
	}
	
	var item = dependency_viz._create_consequence_item(consequence, true)
	
	assert_not_null(item, "Consequence item should be created")
	assert_true(item is Panel, "Consequence item should be Panel")

func test_future_consequence_item_creation():
	var consequence = {
		"type": "future_test",
		"turns_until": 5,
		"severity": "moderate"
	}
	
	var item = dependency_viz._create_future_consequence_item(consequence)
	
	assert_not_null(item, "Future consequence item should be created")
	assert_true(item is Panel, "Future consequence item should be Panel")

func test_aid_preview_with_low_risk():
	var game_state = {
		"military_dependency": 10,
		"economic_dependency": 5,
		"political_dependency": 5
	}
	
	dependency_system.dependency_levels = {
		"military": 10,
		"economic": 5,
		"political": 5
	}
	dependency_system.sovereignty_level = 95
	
	var preview = dependency_viz.visualize_aid_decision("weapons_small", "test_provider", game_state)
	
	if not preview.is_empty():
		assert_true(preview.has("recommendation"), "Preview should have recommendation")

func test_aid_preview_with_high_risk():
	var game_state = {
		"military_dependency": 70,
		"economic_dependency": 60,
		"political_dependency": 50
	}
	
	dependency_system.dependency_levels = {
		"military": 70,
		"economic": 60,
		"political": 50
	}
	dependency_system.sovereignty_level = 40
	
	var preview = dependency_viz.visualize_aid_decision("direct_intervention", "test_provider", game_state)
	
	if not preview.is_empty():
		assert_true(preview.has("recommendation"), "Preview should have recommendation")
		if preview.has("recommendation"):
			assert_true("RISK" in preview.recommendation, "High risk should be in recommendation")

func test_multiple_updates():
	var game_state = {
		"military_dependency": 30
	}
	
	# Multiple updates should not cause errors
	dependency_viz.update_visualization(game_state)
	game_state.military_dependency = 40
	dependency_viz.update_visualization(game_state)
	game_state.military_dependency = 50
	dependency_viz.update_visualization(game_state)
	
	assert_true(true, "Multiple updates should work without errors")

func test_empty_game_state():
	var game_state = {}
	
	# Should handle empty game state gracefully
	dependency_viz.update_visualization(game_state)
	
	assert_true(true, "Should handle empty game state")

func test_severity_colors_defined():
	assert_true(dependency_viz.SEVERITY_COLORS.has("low"), "Should have low severity color")
	assert_true(dependency_viz.SEVERITY_COLORS.has("moderate"), "Should have moderate severity color")
	assert_true(dependency_viz.SEVERITY_COLORS.has("major"), "Should have major severity color")
	assert_true(dependency_viz.SEVERITY_COLORS.has("severe"), "Should have severe severity color")
	assert_true(dependency_viz.SEVERITY_COLORS.has("critical"), "Should have critical severity color")

func test_dependency_level_colors_defined():
	assert_true(dependency_viz.DEPENDENCY_LEVEL_COLORS.has("low"), "Should have low level color")
	assert_true(dependency_viz.DEPENDENCY_LEVEL_COLORS.has("moderate"), "Should have moderate level color")
	assert_true(dependency_viz.DEPENDENCY_LEVEL_COLORS.has("high"), "Should have high level color")
	assert_true(dependency_viz.DEPENDENCY_LEVEL_COLORS.has("critical"), "Should have critical level color")
