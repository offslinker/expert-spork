extends Node

# Test for Collapse Prevention System

var collapse_prevention
var resource_manager

func _ready():
	print("Starting Collapse Prevention System Tests")
	await get_tree().process_frame
	
	# Create test instances
	collapse_prevention = preload("res://scripts/collapse_prevention.gd").new()
	add_child(collapse_prevention)
	
	# Create mock resource manager
	resource_manager = Node.new()
	resource_manager.name = "ResourceManager"
	resource_manager.set_script(preload("res://scripts/resource_manager.gd"))
	get_node("/root").add_child(resource_manager)
	
	# Wait for initialization
	await get_tree().process_frame
	
	run_all_tests()

func run_all_tests():
	print("\n=== Running Collapse Prevention Tests ===\n")
	
	test_collapse_level_detection()
	test_emergency_actions_availability()
	test_emergency_action_execution()
	test_action_cooldowns()
	test_limited_use_actions()
	test_collapse_warning_signals()
	test_recommended_actions()
	test_save_load()
	
	print("\n=== All Collapse Prevention Tests Complete ===\n")
	get_tree().quit()

func test_collapse_level_detection():
	print("Test: Collapse Level Detection")
	
	# Test stable state
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 70)
	resource_manager.set_resource("education", 60)
	
	var level = collapse_prevention.check_collapse_status({})
	assert(level == collapse_prevention.CollapseLevel.STABLE, "Should be stable with good resources")
	print("  ✓ Stable state detected correctly")
	
	# Test warning state
	resource_manager.set_resource("food", 25)
	level = collapse_prevention.check_collapse_status({})
	assert(level == collapse_prevention.CollapseLevel.WARNING, "Should be warning with one low resource")
	print("  ✓ Warning state detected correctly")
	
	# Test danger state
	resource_manager.set_resource("morale", 12)
	level = collapse_prevention.check_collapse_status({})
	assert(level == collapse_prevention.CollapseLevel.DANGER, "Should be danger with two critical resources")
	print("  ✓ Danger state detected correctly")
	
	# Test critical state
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	level = collapse_prevention.check_collapse_status({})
	assert(level >= collapse_prevention.CollapseLevel.CRITICAL, "Should be critical with two resources below 10%")
	print("  ✓ Critical state detected correctly")
	
	print("  PASS: Collapse level detection\n")

func test_emergency_actions_availability():
	print("Test: Emergency Actions Availability")
	
	# Reset to stable
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 70)
	resource_manager.set_resource("education", 60)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	var actions = collapse_prevention.get_available_emergency_actions()
	assert(actions.size() == 0, "No emergency actions should be available when stable")
	print("  ✓ No actions available when stable")
	
	# Set to danger level
	resource_manager.set_resource("food", 12)
	resource_manager.set_resource("morale", 13)
	collapse_prevention.check_collapse_status({})
	
	actions = collapse_prevention.get_available_emergency_actions()
	assert(actions.size() > 0, "Emergency actions should be available at danger level")
	print("  ✓ Actions available at danger level: ", actions.size())
	
	# Set to critical level
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	collapse_prevention.check_collapse_status({})
	
	var critical_actions = collapse_prevention.get_available_emergency_actions()
	assert(critical_actions.size() >= actions.size(), "More actions should be available at critical level")
	print("  ✓ More actions available at critical level: ", critical_actions.size())
	
	print("  PASS: Emergency actions availability\n")

func test_emergency_action_execution():
	print("Test: Emergency Action Execution")
	
	# Set to critical state
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	resource_manager.set_resource("education", 15)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	var actions = collapse_prevention.get_available_emergency_actions()
	assert(actions.size() > 0, "Should have emergency actions available")
	
	# Execute first available action
	var action_id = actions[0].id
	var food_before = resource_manager.get_resource("food")
	
	var result = collapse_prevention.execute_emergency_action(action_id, {})
	assert(result.has("action_id"), "Should return action result")
	assert(result.action_id == action_id, "Should return correct action ID")
	print("  ✓ Emergency action executed: ", result.action_name)
	print("  ✓ Narrative: ", result.narrative)
	
	# Check if resources improved
	var food_after = resource_manager.get_resource("food")
	if result.immediate_effects.has("food") and result.immediate_effects.food > 0:
		assert(food_after > food_before, "Food should increase after emergency action")
		print("  ✓ Resources improved: Food ", food_before, " → ", food_after)
	
	print("  PASS: Emergency action execution\n")

func test_action_cooldowns():
	print("Test: Action Cooldowns")
	
	# Set to critical state
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	var actions = collapse_prevention.get_available_emergency_actions()
	var action_id = actions[0].id
	
	# Execute action
	collapse_prevention.execute_emergency_action(action_id, {})
	
	# Check that action is now on cooldown
	var actions_after = collapse_prevention.get_available_emergency_actions()
	var found_same_action = false
	for action in actions_after:
		if action.id == action_id:
			found_same_action = true
	
	assert(not found_same_action, "Action should be on cooldown after use")
	print("  ✓ Action entered cooldown after use")
	
	# Simulate cooldown expiration
	for i in range(50):
		collapse_prevention._update_cooldowns()
	
	var actions_later = collapse_prevention.get_available_emergency_actions()
	var cooldown_expired = false
	for action in actions_later:
		if action.id == action_id:
			cooldown_expired = true
	
	assert(cooldown_expired, "Action should be available after cooldown expires")
	print("  ✓ Action available after cooldown")
	
	print("  PASS: Action cooldowns\n")

func test_limited_use_actions():
	print("Test: Limited Use Actions")
	
	# Find a limited use action
	var limited_action_id = ""
	for action_id in collapse_prevention.EMERGENCY_ACTIONS.keys():
		var action = collapse_prevention.EMERGENCY_ACTIONS[action_id]
		if action.uses_allowed > 0 and action.uses_allowed < 5:
			limited_action_id = action_id
			break
	
	if limited_action_id == "":
		print("  SKIP: No limited use actions found\n")
		return
	
	var action = collapse_prevention.EMERGENCY_ACTIONS[limited_action_id]
	var max_uses = action.uses_allowed
	
	# Set to critical state
	resource_manager.set_resource("food", 5)
	resource_manager.set_resource("morale", 5)
	resource_manager.set_resource("education", 5)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	# Use action until exhausted
	var successful_uses = 0
	for i in range(max_uses + 2):
		var actions = collapse_prevention.get_available_emergency_actions()
		var can_use = false
		for act in actions:
			if act.id == limited_action_id:
				can_use = true
				break
		
		if can_use:
			collapse_prevention.execute_emergency_action(limited_action_id, {})
			successful_uses += 1
			# Reset cooldown for testing
			collapse_prevention.action_cooldowns[limited_action_id] = 0
	
	assert(successful_uses == max_uses, "Should only allow maximum uses")
	print("  ✓ Limited action used exactly ", max_uses, " times")
	
	# Verify it's no longer available
	var final_actions = collapse_prevention.get_available_emergency_actions()
	var still_available = false
	for act in final_actions:
		if act.id == limited_action_id:
			still_available = true
	
	assert(not still_available, "Action should not be available after exhausting uses")
	print("  ✓ Action unavailable after exhausting uses")
	
	print("  PASS: Limited use actions\n")

func test_collapse_warning_signals():
	print("Test: Collapse Warning Signals")
	
	var warning_received = false
	var emergency_option_received = false
	
	var on_warning = func(level, resources):
		warning_received = true
		print("  ✓ Warning signal received: level ", level, ", resources: ", resources)
	
	var on_emergency = func(option):
		emergency_option_received = true
		print("  ✓ Emergency option signal received: ", option.name)
	
	collapse_prevention.collapse_warning_triggered.connect(on_warning)
	collapse_prevention.emergency_option_available.connect(on_emergency)
	
	# Trigger collapse warning
	resource_manager.set_resource("food", 80)
	resource_manager.set_resource("morale", 70)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	# Now trigger danger
	resource_manager.set_resource("food", 12)
	resource_manager.set_resource("morale", 13)
	collapse_prevention.check_collapse_status({})
	
	await get_tree().process_frame
	
	assert(warning_received, "Should receive warning signal")
	assert(emergency_option_received, "Should receive emergency option signal")
	
	print("  PASS: Collapse warning signals\n")

func test_recommended_actions():
	print("Test: Recommended Actions")
	
	# Set to critical state
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	resource_manager.set_resource("education", 50)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	var status = collapse_prevention.get_collapse_status_report({})
	assert(status.has("recommended_action"), "Should have recommended action")
	assert(status.recommended_action != "none", "Should recommend an action in critical state")
	print("  ✓ Recommended action: ", status.recommended_action)
	print("  ✓ Collapse level: ", status.level_name)
	print("  ✓ Critical resources: ", status.critical_resources)
	print("  ✓ Available actions: ", status.available_emergency_actions)
	
	print("  PASS: Recommended actions\n")

func test_save_load():
	print("Test: Save/Load State")
	
	# Set up state
	resource_manager.set_resource("food", 8)
	resource_manager.set_resource("morale", 9)
	collapse_prevention.reset()
	collapse_prevention.check_collapse_status({})
	
	# Execute some actions
	var actions = collapse_prevention.get_available_emergency_actions()
	if actions.size() > 0:
		collapse_prevention.execute_emergency_action(actions[0].id, {})
	
	# Save state
	var save_state = collapse_prevention.get_save_state()
	assert(save_state.has("current_collapse_level"), "Save state should include collapse level")
	assert(save_state.has("emergency_actions_used"), "Save state should include actions used")
	print("  ✓ State saved successfully")
	
	# Reset and restore
	collapse_prevention.reset()
	collapse_prevention.restore_save_state(save_state)
	
	var restored_level = collapse_prevention.current_collapse_level
	assert(restored_level == save_state.current_collapse_level, "Collapse level should be restored")
	print("  ✓ State restored successfully")
	print("  ✓ Restored collapse level: ", collapse_prevention.get_collapse_level_name())
	
	print("  PASS: Save/load state\n")

func test_assert(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error("Test assertion failed: " + message)
	# Don't quit on failure, continue with other tests
