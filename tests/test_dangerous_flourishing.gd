extends Node

var dangerous_flourishing
var flourishing_system
var extermination_risk
var cultural_output_system
var suppression_system
var resource_manager
var stage_manager

func _ready():
	print("Running Dangerous Flourishing Tests...")
	_setup()
	_run_all_tests()
	print("Dangerous Flourishing Tests Completed!")
	get_tree().quit()

func _setup():
	# Create mock systems
	flourishing_system = Node.new()
	flourishing_system.set_script(load("res://scripts/flourishing_system.gd"))
	flourishing_system.flourishing_history = []
	add_child(flourishing_system)
	
	extermination_risk = Node.new()
	extermination_risk.set_script(load("res://scripts/extermination_risk.gd"))
	add_child(extermination_risk)
	
	cultural_output_system = Node.new()
	cultural_output_system.set_script(load("res://scripts/cultural_output_system.gd"))
	add_child(cultural_output_system)
	
	suppression_system = Node.new()
	suppression_system.set_script(load("res://scripts/suppression_system.gd"))
	add_child(suppression_system)
	
	resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	add_child(resource_manager)
	
	stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	add_child(stage_manager)
	
	dangerous_flourishing = Node.new()
	dangerous_flourishing.set_script(load("res://scripts/dangerous_flourishing.gd"))
	add_child(dangerous_flourishing)
	
	dangerous_flourishing.initialize(
		flourishing_system,
		extermination_risk,
		cultural_output_system,
		suppression_system,
		resource_manager,
		stage_manager
	)

func _run_all_tests():
	test_initialization()
	test_strategy_setting()
	test_risk_calculation()
	test_visibility_split()
	test_strategic_choices()
	test_hiding_activities()
	test_flourishing_status()
	test_save_load()

func test_initialization():
	print("Test: Initialization")
	test_assert(dangerous_flourishing != null, "System should be initialized")
	test_assert(dangerous_flourishing.visible_flourishing == 0.0, "Initial visible flourishing should be 0")
	test_assert(dangerous_flourishing.hidden_flourishing == 0.0, "Initial hidden flourishing should be 0")
	test_assert(dangerous_flourishing.current_risk_level == 0.0, "Initial risk should be 0")
	print("✓ Initialization test passed")

func test_strategy_setting():
	print("Test: Strategy Setting")
	
	# Test each strategy
	dangerous_flourishing.set_flourishing_strategy(dangerous_flourishing.FlourishingStrategy.VISIBLE)
	test_assert(dangerous_flourishing.current_strategy == dangerous_flourishing.FlourishingStrategy.VISIBLE, 
		"Should set to VISIBLE strategy")
	
	dangerous_flourishing.set_flourishing_strategy(dangerous_flourishing.FlourishingStrategy.UNDERGROUND)
	test_assert(dangerous_flourishing.current_strategy == dangerous_flourishing.FlourishingStrategy.UNDERGROUND, 
		"Should set to UNDERGROUND strategy")
	
	dangerous_flourishing.set_flourishing_strategy(dangerous_flourishing.FlourishingStrategy.BALANCED)
	test_assert(dangerous_flourishing.current_strategy == dangerous_flourishing.FlourishingStrategy.BALANCED, 
		"Should set to BALANCED strategy")
	
	print("✓ Strategy setting test passed")

func test_risk_calculation():
	print("Test: Risk Calculation")
	
	# Set some visible flourishing
	dangerous_flourishing.visible_flourishing = 50.0
	dangerous_flourishing._update_risk_level()
	
	test_assert(dangerous_flourishing.current_risk_level > 0.0, "Risk should increase with visible flourishing")
	
	var initial_risk = dangerous_flourishing.current_risk_level
	
	# Increase visible flourishing
	dangerous_flourishing.visible_flourishing = 80.0
	dangerous_flourishing._update_risk_level()
	
	test_assert(dangerous_flourishing.current_risk_level > initial_risk, "Higher visibility should increase risk")
	
	print("✓ Risk calculation test passed")

func test_visibility_split():
	print("Test: Visibility Split")
	
	# Set cultural vitality mock
	cultural_output_system.total_cultural_influence = 100.0
	
	# Test VISIBLE strategy
	dangerous_flourishing.current_strategy = dangerous_flourishing.FlourishingStrategy.VISIBLE
	dangerous_flourishing._calculate_flourishing()
	
	test_assert(dangerous_flourishing.visible_flourishing > dangerous_flourishing.hidden_flourishing,
		"VISIBLE strategy should have more visible than hidden")
	
	# Test UNDERGROUND strategy
	dangerous_flourishing.current_strategy = dangerous_flourishing.FlourishingStrategy.UNDERGROUND
	dangerous_flourishing._calculate_flourishing()
	
	test_assert(dangerous_flourishing.hidden_flourishing > dangerous_flourishing.visible_flourishing,
		"UNDERGROUND strategy should have more hidden than visible")
	
	# Test BALANCED strategy
	dangerous_flourishing.current_strategy = dangerous_flourishing.FlourishingStrategy.BALANCED
	dangerous_flourishing._calculate_flourishing()
	
	var visible = dangerous_flourishing.visible_flourishing
	var hidden = dangerous_flourishing.hidden_flourishing
	var diff = abs(visible - hidden)
	
	test_assert(diff < 10.0, "BALANCED strategy should have roughly equal visible and hidden")
	
	print("✓ Visibility split test passed")

func test_strategic_choices():
	print("Test: Strategic Choices")
	
	# Set high risk
	dangerous_flourishing.current_risk_level = 75.0
	
	# Apply a strategic choice
	dangerous_flourishing.apply_strategic_choice("go_underground")
	
	test_assert(dangerous_flourishing.current_risk_level < 75.0, "Strategic choice should reduce risk")
	
	print("✓ Strategic choices test passed")

func test_hiding_activities():
	print("Test: Hiding Activities")
	
	dangerous_flourishing.visible_flourishing = 50.0
	dangerous_flourishing.hidden_flourishing = 20.0
	
	var initial_visible = dangerous_flourishing.visible_flourishing
	var initial_hidden = dangerous_flourishing.hidden_flourishing
	var initial_risk = dangerous_flourishing.current_risk_level
	
	dangerous_flourishing.hide_cultural_activities(30.0)
	
	test_assert(dangerous_flourishing.visible_flourishing < initial_visible, "Visible should decrease")
	test_assert(dangerous_flourishing.hidden_flourishing > initial_hidden, "Hidden should increase")
	test_assert(dangerous_flourishing.current_risk_level < initial_risk, "Risk should decrease")
	
	print("✓ Hiding activities test passed")

func test_flourishing_status():
	print("Test: Flourishing Status")
	
	dangerous_flourishing.visible_flourishing = 40.0
	dangerous_flourishing.hidden_flourishing = 30.0
	dangerous_flourishing.total_flourishing = 70.0
	dangerous_flourishing.current_risk_level = 55.0
	
	var status = dangerous_flourishing.get_flourishing_status()
	
	test_assert(status.has("visible"), "Status should include visible")
	test_assert(status.has("hidden"), "Status should include hidden")
	test_assert(status.has("total"), "Status should include total")
	test_assert(status.has("risk_level"), "Status should include risk level")
	test_assert(status.has("strategy"), "Status should include strategy")
	test_assert(status.has("danger_level"), "Status should include danger level")
	
	test_assert(status.visible == 40.0, "Visible should match")
	test_assert(status.hidden == 30.0, "Hidden should match")
	test_assert(status.total == 70.0, "Total should match")
	
	print("✓ Flourishing status test passed")

func test_save_load():
	print("Test: Save/Load")
	
	dangerous_flourishing.visible_flourishing = 45.0
	dangerous_flourishing.hidden_flourishing = 35.0
	dangerous_flourishing.current_risk_level = 60.0
	dangerous_flourishing.current_strategy = dangerous_flourishing.FlourishingStrategy.UNDERGROUND
	
	var save_data = dangerous_flourishing.get_save_data()
	
	test_assert(save_data.has("visible_flourishing"), "Save should include visible flourishing")
	test_assert(save_data.has("hidden_flourishing"), "Save should include hidden flourishing")
	test_assert(save_data.has("current_risk_level"), "Save should include risk level")
	test_assert(save_data.has("current_strategy"), "Save should include strategy")
	
	# Create new system and load
	var new_system = Node.new()
	new_system.set_script(load("res://scripts/dangerous_flourishing.gd"))
	add_child(new_system)
	
	new_system.load_save_data(save_data)
	
	test_assert(new_system.visible_flourishing == 45.0, "Should restore visible flourishing")
	test_assert(new_system.hidden_flourishing == 35.0, "Should restore hidden flourishing")
	test_assert(new_system.current_risk_level == 60.0, "Should restore risk level")
	test_assert(new_system.current_strategy == dangerous_flourishing.FlourishingStrategy.UNDERGROUND, 
		"Should restore strategy")
	
	new_system.queue_free()
	
	print("✓ Save/Load test passed")

func test_assert(condition: bool, message: String):
	if not condition:
		print("ASSERTION FAILED: " + message)
		push_error("Test assertion failed: " + message)
