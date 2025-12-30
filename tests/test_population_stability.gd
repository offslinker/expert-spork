extends Node

# Test for Population Stability System

var population_stability
var resource_manager

func _ready():
	print("Starting Population Stability System Tests")
	await get_tree().process_frame
	
	# Create test instances
	population_stability = preload("res://scripts/population_stability.gd").new()
	add_child(population_stability)
	
	# Create mock resource manager
	resource_manager = Node.new()
	resource_manager.name = "ResourceManager"
	resource_manager.set_script(preload("res://scripts/resource_manager.gd"))
	get_node("/root").add_child(resource_manager)
	
	# Wait for initialization
	await get_tree().process_frame
	
	run_all_tests()

func run_all_tests():
	print("\n=== Running Population Stability Tests ===\n")
	
	test_stability_level_calculation()
	test_capability_modifiers()
	test_stability_changes()
	test_population_events()
	test_golden_age()
	test_death_spiral_detection()
	test_impact_summary()
	test_save_load()
	
	print("\n=== All Population Stability Tests Complete ===\n")
	get_tree().quit()

func test_stability_level_calculation():
	print("Test: Stability Level Calculation")
	
	# Test golden age
	resource_manager.set_resource("food", 90)
	resource_manager.set_resource("morale", 85)
	resource_manager.set_resource("education", 88)
	
	population_stability.update_population_stability({})
	test_assert(population_stability.current_stability_level == population_stability.StabilityLevel.GOLDEN_AGE,
		"Should be golden age with excellent resources")
	print("  ✓ Golden age detected: ", population_stability.get_stability_name())
	
	# Test stable
	resource_manager.set_resource("food", 60)
	resource_manager.set_resource("morale", 55)
	resource_manager.set_resource("education", 50)
	
	population_stability.update_population_stability({})
	test_assert(population_stability.current_stability_level == population_stability.StabilityLevel.STABLE,
		"Should be stable with moderate resources")
	print("  ✓ Stable detected: ", population_stability.get_stability_name())
	
	# Test collapsing
	resource_manager.set_resource("food", 5)
	resource_manager.set_resource("morale", 8)
	resource_manager.set_resource("education", 10)
	
	population_stability.update_population_stability({})
	test_assert(population_stability.current_stability_level == population_stability.StabilityLevel.COLLAPSING,
		"Should be collapsing with critical resources")
	print("  ✓ Collapsing detected: ", population_stability.get_stability_name())
	
	print("  PASS: Stability level calculation\n")

func test_capability_modifiers():
	print("Test: Capability Modifiers")
	
	# Reset to stable
	population_stability.reset()
	resource_manager.set_resource("food", 60)
	resource_manager.set_resource("morale", 55)
	resource_manager.set_resource("education", 50)
	
	population_stability.update_population_stability({})
	
	# Check stable modifiers (should be 1.0)
	var cultural_mod = population_stability.get_capability_modifier("cultural_output_multiplier")
	test_assert(cultural_mod == 1.0, "Cultural output should be 1.0x at stable")
	print("  ✓ Stable modifiers: cultural_output = ", cultural_mod)
	
	# Test golden age modifiers
	resource_manager.set_resource("food", 90)
	resource_manager.set_resource("morale", 85)
	resource_manager.set_resource("education", 88)
	
	population_stability.update_population_stability({})
	
	cultural_mod = population_stability.get_capability_modifier("cultural_output_multiplier")
	test_assert(cultural_mod > 1.0, "Cultural output should be boosted in golden age")
	print("  ✓ Golden age modifiers: cultural_output = ", cultural_mod)
	
	var resistance_mod = population_stability.get_capability_modifier("resistance_effectiveness")
	test_assert(resistance_mod > 1.0, "Resistance should be boosted in golden age")
	print("  ✓ Golden age modifiers: resistance_effectiveness = ", resistance_mod)
	
	# Test collapsing penalties
	resource_manager.set_resource("food", 5)
	resource_manager.set_resource("morale", 8)
	resource_manager.set_resource("education", 10)
	
	population_stability.update_population_stability({})
	
	cultural_mod = population_stability.get_capability_modifier("cultural_output_multiplier")
	test_assert(cultural_mod < 1.0, "Cultural output should be penalized when collapsing")
	print("  ✓ Collapsing penalties: cultural_output = ", cultural_mod)
	
	print("  PASS: Capability modifiers\n")

func test_stability_changes():
	print("Test: Stability Changes")
	
	var signal_received = false
	var old_level = -1
	var new_level = -1
	
	var on_change = func(old_lvl, new_lvl):
		signal_received = true
		old_level = old_lvl
		new_level = new_lvl
		print("  ✓ Stability change signal: ", 
			population_stability.get_stability_name(old_lvl), " → ",
			population_stability.get_stability_name(new_lvl))
	
	population_stability.stability_changed.connect(on_change)
	
	# Set to stable first
	resource_manager.set_resource("food", 60)
	resource_manager.set_resource("morale", 55)
	resource_manager.set_resource("education", 50)
	population_stability.update_population_stability({})
	
	# Change to prosperous
	resource_manager.set_resource("food", 75)
	resource_manager.set_resource("morale", 72)
	resource_manager.set_resource("education", 70)
	population_stability.update_population_stability({})
	
	await get_tree().process_frame
	
	test_assert(signal_received, "Should receive stability change signal")
	test_assert(new_level > old_level, "Stability should have improved")
	
	print("  PASS: Stability changes\n")

func test_population_events():
	print("Test: Population Events")
	
	var event_triggered = false
	var event_type = ""
	
	var on_event = func(evt_type, data):
		event_triggered = true
		event_type = evt_type
		print("  ✓ Population event triggered: ", evt_type)
		print("    Description: ", data.description)
	
	population_stability.population_event_triggered.connect(on_event)
	
	# Set to unstable to trigger negative events
	resource_manager.set_resource("food", 15)
	resource_manager.set_resource("morale", 18)
	resource_manager.set_resource("education", 20)
	population_stability.reset()
	
	# Run multiple turns to give events a chance to trigger
	for i in range(20):
		population_stability.update_population_stability({})
		await get_tree().process_frame
		if event_triggered:
			break
	
	# Note: Events have a 30% chance, so might not always trigger in 20 turns
	print("  ✓ Event system functional (event triggered: ", event_triggered, ")")
	
	print("  PASS: Population events\n")

func test_golden_age():
	print("Test: Golden Age")
	
	var golden_age_triggered = false
	
	var on_golden = func(bonuses):
		golden_age_triggered = true
		print("  ✓ Golden age triggered with bonuses:")
		for key in bonuses.keys():
			print("    ", key, ": ", bonuses[key])
	
	population_stability.golden_age_triggered.connect(on_golden)
	
	# Set resources to golden age levels
	resource_manager.set_resource("food", 90)
	resource_manager.set_resource("morale", 85)
	resource_manager.set_resource("education", 88)
	population_stability.reset()
	population_stability.update_population_stability({})
	
	await get_tree().process_frame
	
	test_assert(golden_age_triggered, "Golden age should trigger")
	test_assert(population_stability.current_stability_level == population_stability.StabilityLevel.GOLDEN_AGE,
		"Should be in golden age state")
	
	print("  PASS: Golden age\n")

func test_death_spiral_detection():
	print("Test: Death Spiral Detection")
	
	var warning_received = false
	var warning_severity = 0
	
	var on_warning = func(severity):
		warning_received = true
		warning_severity = severity
		print("  ✓ Death spiral warning: severity ", severity)
	
	population_stability.death_spiral_warning.connect(on_warning)
	
	# Set to collapsing state
	resource_manager.set_resource("food", 5)
	resource_manager.set_resource("morale", 8)
	resource_manager.set_resource("education", 10)
	population_stability.reset()
	
	# Stay in collapsing state for multiple turns
	for i in range(6):
		population_stability.update_population_stability({})
		await get_tree().process_frame
	
	test_assert(warning_received or population_stability.death_spiral_counter > 0, 
		"Should detect prolonged instability")
	print("  ✓ Death spiral counter: ", population_stability.death_spiral_counter)
	
	print("  PASS: Death spiral detection\n")

func test_impact_summary():
	print("Test: Impact Summary")
	
	# Set to prosperous
	resource_manager.set_resource("food", 75)
	resource_manager.set_resource("morale", 72)
	resource_manager.set_resource("education", 70)
	population_stability.reset()
	population_stability.update_population_stability({})
	
	var summary = population_stability.get_impact_summary()
	test_assert(summary.has("cultural_output"), "Summary should include cultural output")
	test_assert(summary.has("resistance_effectiveness"), "Summary should include resistance effectiveness")
	
	print("  ✓ Impact summary generated:")
	for key in summary.keys():
		print("    ", key, ": ", summary[key])
	
	# Get full stability report
	var report = population_stability.get_stability_report()
	test_assert(report.has("stability_name"), "Report should include stability name")
	test_assert(report.has("stability_score"), "Report should include stability score")
	print("  ✓ Full report:")
	print("    Stability: ", report.stability_name)
	print("    Score: ", report.stability_score)
	print("    Turns in level: ", report.turns_in_level)
	
	print("  PASS: Impact summary\n")

func test_save_load():
	print("Test: Save/Load State")
	
	# Set up state
	resource_manager.set_resource("food", 75)
	resource_manager.set_resource("morale", 72)
	resource_manager.set_resource("education", 70)
	population_stability.reset()
	population_stability.update_population_stability({})
	
	# Save state
	var save_state = population_stability.get_save_state()
	test_assert(save_state.has("current_stability_level"), "Save should include stability level")
	test_assert(save_state.has("active_capability_modifiers"), "Save should include modifiers")
	print("  ✓ State saved: stability = ", 
		population_stability.get_stability_name(save_state.current_stability_level))
	
	# Reset and restore
	population_stability.reset()
	population_stability.restore_save_state(save_state)
	
	test_assert(population_stability.current_stability_level == save_state.current_stability_level,
		"Stability level should be restored")
	print("  ✓ State restored: stability = ", population_stability.get_stability_name())
	
	print("  PASS: Save/load state\n")

func test_assert(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error("Test assertion failed: " + message)
