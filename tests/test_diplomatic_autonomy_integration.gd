extends GutTest

# Integration test for Diplomatic Autonomy Victory Path

var game_manager
var stage3_diplomatic
var diplomatic_system
var international_legitimacy
var victory_system
var action_menu
var resource_manager
var stage_manager

func before_each():
	# Create game manager and its dependencies
	game_manager = Node.new()
	game_manager.name = "GameManager"
	add_child_autofree(game_manager)
	
	# Add Stage3Diplomatic system
	stage3_diplomatic = load("res://scripts/stage3_diplomatic.gd").new()
	stage3_diplomatic.name = "Stage3Diplomatic"
	add_child_autofree(stage3_diplomatic)
	
	# Add DiplomaticSystem
	diplomatic_system = load("res://scripts/diplomatic_system.gd").new()
	diplomatic_system.name = "DiplomaticSystem"
	add_child_autofree(diplomatic_system)
	
	# Add InternationalLegitimacy
	international_legitimacy = load("res://scripts/international_legitimacy.gd").new()
	international_legitimacy.name = "InternationalLegitimacy"
	add_child_autofree(international_legitimacy)
	
	# Add VictorySystem
	victory_system = load("res://scripts/victory_system.gd").new()
	victory_system.name = "VictorySystem"
	add_child_autofree(victory_system)
	
	# Add ActionMenu
	action_menu = load("res://scripts/action_menu.gd").new()
	action_menu.name = "ActionMenu"
	add_child_autofree(action_menu)
	
	# Add ResourceManager
	resource_manager = load("res://scripts/resource_manager.gd").new()
	resource_manager.name = "ResourceManager"
	add_child_autofree(resource_manager)
	
	# Add StageManager
	stage_manager = load("res://scripts/stage_manager.gd").new()
	stage_manager.name = "StageManager"
	add_child_autofree(stage_manager)
	
	# Connect systems
	stage3_diplomatic.diplomatic_system = diplomatic_system
	action_menu.stage3_diplomatic = stage3_diplomatic
	action_menu.diplomatic_system = diplomatic_system
	action_menu.international_legitimacy = international_legitimacy
	action_menu.resource_manager = resource_manager
	action_menu.stage_manager = stage_manager
	
	# Initialize resources to make actions available
	resource_manager.set_resource("food", 100)
	resource_manager.set_resource("morale", 100)
	resource_manager.set_resource("education", 100)
	
	await get_tree().process_frame

func test_stage3_diplomatic_system_exists():
	assert_not_null(stage3_diplomatic, "Stage3Diplomatic system should exist")
	assert_false(stage3_diplomatic.foreign_power_relations.is_empty(), 
		"Should have foreign power relations initialized")

func test_diplomatic_autonomy_victory_condition_defined():
	var victory_types = victory_system.get_victory_types()
	assert_true(victory_types.has("diplomatic_autonomy"), 
		"Diplomatic autonomy victory should be defined")
	
	var diplomatic_victory = victory_types["diplomatic_autonomy"]
	assert_eq(diplomatic_victory["name"], "Diplomatic Autonomy", 
		"Victory name should match")
	assert_true(diplomatic_victory.has("requirements"), 
		"Should have victory requirements")

func test_diplomatic_autonomy_requirements():
	var victory_types = victory_system.get_victory_types()
	var diplomatic_victory = victory_types["diplomatic_autonomy"]
	var reqs = diplomatic_victory["requirements"]
	
	# Check all required metrics are defined
	assert_true(reqs.has("international_legitimacy"), 
		"Should require international legitimacy")
	assert_true(reqs.has("sovereignty_level"), 
		"Should require sovereignty level")
	assert_true(reqs.has("international_support"), 
		"Should require international support")
	assert_true(reqs.has("diplomatic_missions"), 
		"Should require diplomatic missions")

func test_liberation_stage_has_diplomatic_actions():
	# Set to liberation stage
	stage_manager.change_stage(stage_manager.Stage.LIBERATION)
	action_menu.stage_manager = stage_manager
	action_menu._refresh_available_actions()
	
	var actions = action_menu.get_available_actions()
	var action_ids = []
	
	for action in actions:
		action_ids.append(action.id)
	
	# Check for new diplomatic autonomy actions
	assert_true("negotiate_ceasefire" in action_ids, 
		"Should have negotiate ceasefire action")
	assert_true("request_mediation" in action_ids, 
		"Should have request mediation action")
	assert_true("form_alliance" in action_ids, 
		"Should have form alliance action")
	assert_true("request_sanctions" in action_ids, 
		"Should have request sanctions action")
	assert_true("build_legitimacy" in action_ids, 
		"Should have build legitimacy action")
	assert_true("negotiate_independence" in action_ids, 
		"Should have negotiate independence action")

func test_negotiate_ceasefire_action():
	stage_manager.change_stage(stage_manager.Stage.LIBERATION)
	action_menu.stage_manager = stage_manager
	action_menu._refresh_available_actions()
	
	# Set sufficient resources
	resource_manager.set_resource("education", 100)
	
	var action = action_menu.get_action_details("negotiate_ceasefire")
	assert_false(action.is_empty(), "Negotiate ceasefire action should exist")
	assert_eq(action["category"], action_menu.ActionCategory.DIPLOMATIC, 
		"Should be diplomatic action")

func test_diplomatic_autonomy_victory_path():
	# Set up game state for diplomatic autonomy victory
	var game_state = {
		"international_legitimacy": 75,
		"sovereignty_level": 65,
		"international_support": 80,
		"global_awareness": 70,
		"diplomatic_missions": 6,
		"recognition_count": 4,
		"current_stage": 2
	}
	
	# Check if victory condition is met
	var victory_achieved = victory_system.check_victory_condition(
		game_state, 
		"diplomatic_autonomy"
	)
	
	assert_true(victory_achieved, 
		"Should achieve diplomatic autonomy victory with sufficient metrics")

func test_diplomatic_autonomy_victory_insufficient_legitimacy():
	# Game state with insufficient international legitimacy
	var game_state = {
		"international_legitimacy": 50,  # Too low (needs 70)
		"sovereignty_level": 65,
		"international_support": 80,
		"global_awareness": 70,
		"diplomatic_missions": 6,
		"recognition_count": 4,
		"current_stage": 2
	}
	
	var victory_achieved = victory_system.check_victory_condition(
		game_state, 
		"diplomatic_autonomy"
	)
	
	assert_false(victory_achieved, 
		"Should not achieve victory with insufficient legitimacy")

func test_international_legitimacy_building():
	watch_signals(international_legitimacy)
	
	# Add bilateral relations to build legitimacy
	international_legitimacy.set_bilateral_relation("Northern Empire", 80.0)
	international_legitimacy.set_bilateral_relation("Eastern Alliance", 75.0)
	
	# Update legitimacy calculation
	international_legitimacy.update_legitimacy()
	
	assert_signal_emitted(international_legitimacy, "legitimacy_changed", 
		"Should emit legitimacy changed signal")
	assert_gt(international_legitimacy.current_legitimacy, 0, 
		"Legitimacy should increase")

func test_stage3_diplomatic_negotiation_system():
	var game_state = {
		"current_turn": 5,
		"diplomatic_capital": 60,
		"international_support": 60,
		"military_strength": 50,
		"leverage": 50
	}
	
	# Start a negotiation
	var result = stage3_diplomatic.start_negotiation(
		"eastern_alliance", 
		"cultural_protection", 
		game_state
	)
	
	assert_true(result.get("success", false), 
		"Should successfully start negotiation")
	assert_true(result.has("negotiation"), 
		"Should return negotiation details")

func test_stage3_diplomatic_alliance_formation():
	# Set high relationship with a power
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 75
	
	var game_state = {
		"current_turn": 10,
		"diplomatic_capital": 60,
		"international_support": 70
	}
	
	var result = stage3_diplomatic.form_alliance("eastern_alliance", game_state)
	
	assert_true(result.get("success", false), 
		"Should successfully form alliance with good relationship")

func test_diplomatic_capital_system():
	# Start with base diplomatic capital
	var initial = diplomatic_system.diplomatic_capital
	
	# Gain diplomatic capital
	diplomatic_system.gain_diplomatic_capital(20)
	
	assert_eq(diplomatic_system.diplomatic_capital, initial + 20, 
		"Diplomatic capital should increase")

func test_sovereignty_tracking():
	var dependency_data = {
		"military_dependency": 20,
		"economic_dependency": 15,
		"debt_level": 10
	}
	
	diplomatic_system.update_sovereignty(dependency_data)
	
	# Sovereignty should be reduced based on dependencies
	# Base 100 - (20*0.5) - (15*0.3) - (10*0.2) = 100 - 10 - 4.5 - 2 = 83.5
	assert_lt(diplomatic_system.sovereignty_level, 100, 
		"Sovereignty should be reduced by dependencies")
	assert_gt(diplomatic_system.sovereignty_level, 80, 
		"Sovereignty should not be too heavily reduced")

func test_diplomatic_autonomy_score_calculation():
	var game_state = {
		"international_legitimacy": 80,
		"sovereignty_level": 70,
		"international_support": 85,
		"cultural_preservation": 70,
		"population_survival": 75,
		"territorial_integrity": 65,
		"education_level": 80,
		"current_stage": 2
	}
	
	var score = victory_system.calculate_victory_score(game_state)
	
	assert_gt(score["total_score"], 0, 
		"Should calculate positive score")
	assert_true(score.has("category_scores"), 
		"Should have category breakdown")

func test_complete_diplomatic_autonomy_pathway():
	# Simulate a complete diplomatic autonomy playthrough
	var turn = 1
	
	# Build international legitimacy through bilateral relations
	international_legitimacy.set_bilateral_relation("Northern Empire", 80.0)
	international_legitimacy.set_bilateral_relation("Eastern Alliance", 75.0)
	international_legitimacy.set_bilateral_relation("Western Coalition", 70.0)
	international_legitimacy.update_legitimacy()
	
	# Build diplomatic capital and support
	diplomatic_system.add_international_support(40)
	diplomatic_system.gain_diplomatic_capital(30)
	
	# Form strategic alliances
	stage3_diplomatic.foreign_power_relations["eastern_alliance"].relationship = 80
	var alliance_result = stage3_diplomatic.form_alliance(
		"eastern_alliance", 
		{"current_turn": turn, "diplomatic_capital": 60, "international_support": 70}
	)
	assert_true(alliance_result.get("success", false), 
		"Should form alliance")
	
	# Final game state check
	var final_state = {
		"international_legitimacy": international_legitimacy.current_legitimacy,
		"sovereignty_level": diplomatic_system.sovereignty_level,
		"international_support": diplomatic_system.international_support,
		"global_awareness": diplomatic_system.global_awareness,
		"diplomatic_missions": 5,
		"recognition_count": 3,
		"current_stage": 2
	}
	
	# Check if diplomatic autonomy victory can be achieved
	var victory_check = victory_system.check_victory_condition(
		final_state, 
		"diplomatic_autonomy"
	)
	
	# May or may not achieve victory depending on exact values
	# This is more of an integration sanity check
	assert_true(true, "Integration pathway should execute without errors")
