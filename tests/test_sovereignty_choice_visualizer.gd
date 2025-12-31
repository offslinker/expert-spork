extends GutTest

# Tests for Stage 3 Sovereignty vs Dependency Choice Visualization

var visualizer
var stage3_system
var dependency_system

func before_each():
	visualizer = load("res://scripts/sovereignty_choice_visualizer.gd").new()
	add_child_autofree(visualizer)
	await get_tree().process_frame
	await get_tree().process_frame  # Wait for _ready to complete
	
	# Create mock systems
	stage3_system = Node.new()
	stage3_system.name = "Stage3System"
	visualizer.add_child(stage3_system)
	stage3_system.set_script(load("res://scripts/stage3_system.gd"))
	
	dependency_system = Node.new()
	dependency_system.name = "DependencySystem"
	visualizer.add_child(dependency_system)
	dependency_system.set_script(load("res://scripts/dependency_system.gd"))

func after_each():
	if visualizer:
		visualizer.queue_free()

func test_visualizer_initialization():
	assert_not_null(visualizer, "Visualizer should initialize")
	assert_true(visualizer is Control, "Visualizer should be a Control node")

func test_ui_components_created():
	# Check that main UI components exist
	var container = visualizer.get_node_or_null("SovereigntyChoiceContainer")
	assert_not_null(container, "Main container should exist")
	
	var comparison_panel = visualizer.get_node_or_null("SovereigntyChoiceContainer/ComparisonPanel")
	assert_not_null(comparison_panel, "Comparison panel should exist")

func test_armed_resistance_display_created():
	var armed_display = visualizer.get_node_or_null("SovereigntyChoiceContainer/ComparisonPanel/ComparisonHBox/armed_resistance_display")
	assert_not_null(armed_display, "Armed resistance display should be created")

func test_cultural_renaissance_display_created():
	var cultural_display = visualizer.get_node_or_null("SovereigntyChoiceContainer/ComparisonPanel/ComparisonHBox/cultural_renaissance_display")
	assert_not_null(cultural_display, "Cultural renaissance display should be created")

func test_comparison_meters_exist():
	assert_not_null(visualizer.sovereignty_preservation_meter, "Sovereignty preservation meter should exist")
	assert_not_null(visualizer.dependency_risk_meter, "Dependency risk meter should exist")

func test_recommendation_section_exists():
	assert_not_null(visualizer.recommendation_label, "Recommendation label should exist")

func test_analyze_armed_resistance():
	var game_state = {
		"military_dependency": 20,
		"sovereignty": 80,
		"resistance_strength": 60,
		"military_support": 50,
		"population_morale": 60
	}
	
	var analysis = visualizer._analyze_armed_resistance(game_state)
	
	assert_not_null(analysis, "Should return analysis")
	assert_true(analysis.has("sovereignty_impact"), "Should have sovereignty impact")
	assert_true(analysis.has("dependency_risk"), "Should have dependency risk")
	assert_true(analysis.has("time_to_liberation"), "Should have time estimate")
	assert_true(analysis.sovereignty_impact < 0, "Armed resistance should have negative sovereignty impact")
	assert_true(analysis.dependency_risk > 50, "Armed resistance should have high dependency risk")

func test_analyze_cultural_renaissance():
	var game_state = {
		"cultural_preservation": 70,
		"education_level": 60,
		"international_support": 50
	}
	
	var analysis = visualizer._analyze_cultural_renaissance(game_state)
	
	assert_not_null(analysis, "Should return analysis")
	assert_true(analysis.has("sovereignty_impact"), "Should have sovereignty impact")
	assert_true(analysis.has("dependency_risk"), "Should have dependency risk")
	assert_true(analysis.has("time_to_liberation"), "Should have time estimate")
	assert_true(analysis.sovereignty_impact > 0, "Cultural renaissance should have positive sovereignty impact")
	assert_true(analysis.dependency_risk < 50, "Cultural renaissance should have low dependency risk")

func test_visualize_choice():
	watch_signals(visualizer)
	
	var game_state = {
		"military_dependency": 30,
		"sovereignty": 70,
		"resistance_strength": 60,
		"military_support": 50,
		"population_morale": 60,
		"cultural_preservation": 65,
		"education_level": 55,
		"international_support": 50
	}
	
	visualizer.visualize_choice(game_state)
	
	assert_signal_emitted(visualizer, "comparison_updated", "Should emit comparison_updated signal")

func test_recommendation_generation_both_available():
	var armed_analysis = {
		"requirements_met": true,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": true,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 80,
		"total_dependency": 25
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_not_null(recommendation, "Should generate recommendation")
	assert_gt(recommendation.length(), 20, "Recommendation should be substantive")

func test_recommendation_high_existing_dependency():
	var armed_analysis = {
		"requirements_met": true,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": true,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 60,
		"total_dependency": 70  # High existing dependency
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_true("WARNING" in recommendation, "Should warn about high dependency")
	assert_true("Cultural Renaissance" in recommendation, "Should recommend cultural path")

func test_recommendation_only_armed_available():
	var armed_analysis = {
		"requirements_met": true,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": false,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 80,
		"total_dependency": 25
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_true("Only Armed Resistance" in recommendation, "Should indicate only armed path available")

func test_recommendation_only_cultural_available():
	var armed_analysis = {
		"requirements_met": false,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": true,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 80,
		"total_dependency": 25
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_true("Only Cultural Renaissance" in recommendation, "Should indicate only cultural path available")

func test_sovereignty_impact_color_positive():
	var color = visualizer._get_sovereignty_impact_color(20)
	assert_eq(color, Color(0.3, 0.8, 0.3), "Positive impact should be green")

func test_sovereignty_impact_color_negative():
	var color = visualizer._get_sovereignty_impact_color(-40)
	assert_eq(color, Color(0.9, 0.2, 0.2), "Very negative impact should be red")

func test_dependency_risk_color_low():
	var color = visualizer._get_dependency_risk_color(25)
	assert_eq(color, visualizer.RISK_LEVEL_COLORS.low, "Low risk should use low color")

func test_dependency_risk_color_critical():
	var color = visualizer._get_dependency_risk_color(85)
	assert_eq(color, visualizer.RISK_LEVEL_COLORS.critical, "High risk should use critical color")

func test_path_display_update():
	var analysis = {
		"path_name": "Test Path",
		"description": "Test description",
		"sovereignty_impact": 10,
		"dependency_risk": 30,
		"time_to_liberation": 40,
		"long_term_consequences": ["Consequence 1", "Consequence 2"]
	}
	
	visualizer._update_path_display("armed_resistance", analysis)
	
	# Should not crash
	assert_true(true, "Path display update should complete without errors")

func test_comparison_meters_update():
	var armed_analysis = {
		"sovereignty_impact": -40,
		"dependency_risk": 75
	}
	
	var cultural_analysis = {
		"sovereignty_impact": 15,
		"dependency_risk": 20
	}
	
	visualizer._update_comparison_meters(armed_analysis, cultural_analysis)
	
	assert_not_null(visualizer.sovereignty_preservation_meter.value, "Sovereignty meter should have value")
	assert_not_null(visualizer.dependency_risk_meter.value, "Dependency meter should have value")

func test_recommendation_update():
	var recommendation = "Test recommendation text"
	
	visualizer._update_recommendation(recommendation)
	
	assert_eq(visualizer.recommendation_label.text, recommendation, "Should update recommendation text")

func test_recommendation_update_with_warning():
	var recommendation = "WARNING: This is a test warning"
	
	visualizer._update_recommendation(recommendation)
	
	assert_eq(visualizer.recommendation_label.text, recommendation, "Should update recommendation text")
	assert_eq(visualizer.recommendation_label.modulate, Color(0.9, 0.3, 0.3), "Warning should be red")

func test_state_persistence():
	var state = visualizer.get_visualization_state()
	
	assert_true(state.has("visible"), "State should include visible")
	assert_true(state.has("last_recommendation"), "State should include last recommendation")
	
	visualizer.restore_visualization_state(state)
	assert_true(true, "Should restore state without errors")

func test_signal_emission_on_choice_visualization():
	watch_signals(visualizer)
	
	var game_state = {
		"sovereignty": 80,
		"military_dependency": 20,
		"resistance_strength": 60,
		"cultural_preservation": 65
	}
	
	visualizer.visualize_choice(game_state)
	
	assert_signal_emitted(visualizer, "comparison_updated", "Should emit comparison_updated")

func test_recommendation_signal_emission():
	watch_signals(visualizer)
	
	var armed_analysis = {
		"requirements_met": true,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": true,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 80,
		"total_dependency": 25
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_signal_emitted(visualizer, "recommendation_generated", "Should emit recommendation_generated signal")

func test_full_visualization_workflow():
	# Test complete workflow from start to finish
	var game_state = {
		"military_dependency": 30,
		"sovereignty": 70,
		"resistance_strength": 60,
		"military_support": 50,
		"population_morale": 60,
		"cultural_preservation": 65,
		"education_level": 55,
		"international_support": 50,
		"total_dependency": 30
	}
	
	watch_signals(visualizer)
	
	# Run full visualization
	visualizer.visualize_choice(game_state)
	
	# Verify all components updated
	assert_not_null(visualizer.recommendation_label.text, "Recommendation should be set")
	assert_gt(visualizer.recommendation_label.text.length(), 10, "Recommendation should be substantive")
	
	# Verify signals
	assert_signal_emitted(visualizer, "comparison_updated", "Should emit comparison signal")

func test_neither_path_available():
	var armed_analysis = {
		"requirements_met": false,
		"sovereignty_impact": -40,
		"dependency_risk": 75,
		"time_to_liberation": 35
	}
	
	var cultural_analysis = {
		"requirements_met": false,
		"sovereignty_impact": 15,
		"dependency_risk": 20,
		"time_to_liberation": 55
	}
	
	var game_state = {
		"sovereignty": 80,
		"total_dependency": 25
	}
	
	var recommendation = visualizer._generate_recommendation(armed_analysis, cultural_analysis, game_state)
	
	assert_true("Neither path" in recommendation, "Should indicate neither path available")
	assert_true("resistance strength" in recommendation or "cultural preservation" in recommendation, 
		"Should mention what needs to be built")
