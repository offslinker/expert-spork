extends GutTest

var action_menu_script = preload("res://scripts/action_menu.gd")
var action_menu

func before_each():
	action_menu = action_menu_script.new()
	add_child_autofree(action_menu)

func test_action_menu_initializes():
	assert_not_null(action_menu, "Action menu should initialize")

func test_genesis_actions_available():
	# Mock stage manager
	var stage_manager = Node.new()
	stage_manager.set_script(preload("res://scripts/stage_manager.gd"))
	action_menu.add_child(stage_manager)
	stage_manager.name = "StageManager"
	
	action_menu._connect_systems()
	action_menu._refresh_available_actions()
	
	var actions = action_menu.get_available_actions()
	assert_gt(actions.size(), 0, "Should have genesis actions available")
	
	# Check for specific genesis actions
	var action_ids = actions.map(func(a): return a.id)
	assert_true(action_ids.has("develop_agriculture"), "Should have agriculture action")
	assert_true(action_ids.has("establish_oral_traditions"), "Should have oral traditions action")

func test_action_has_costs():
	action_menu._add_genesis_actions()
	var actions = action_menu.available_actions
	
	var develop_action = actions.filter(func(a): return a.id == "develop_agriculture")[0]
	assert_true(develop_action.has("costs"), "Action should have costs")
	assert_true(develop_action.costs.has("food"), "Should have food cost")

func test_action_has_effects():
	action_menu._add_genesis_actions()
	var actions = action_menu.available_actions
	
	var develop_action = actions.filter(func(a): return a.id == "develop_agriculture")[0]
	assert_true(develop_action.has("effects"), "Action should have effects")

func test_action_has_cooldown():
	action_menu._add_genesis_actions()
	var actions = action_menu.available_actions
	
	var develop_action = actions.filter(func(a): return a.id == "develop_agriculture")[0]
	assert_true(develop_action.has("cooldown"), "Action should have cooldown")
	assert_gt(develop_action.cooldown, 0, "Cooldown should be positive")

func test_colonial_actions_different_from_genesis():
	action_menu._add_genesis_actions()
	var genesis_actions = action_menu.available_actions.duplicate()
	
	action_menu.available_actions.clear()
	action_menu._add_colonial_actions()
	var colonial_actions = action_menu.available_actions
	
	# Should have resistance actions in colonial
	var colonial_ids = colonial_actions.map(func(a): return a.id)
	assert_true(colonial_ids.has("preserve_language"), "Should have language preservation")
	assert_true(colonial_ids.has("passive_resistance"), "Should have passive resistance")

func test_liberation_actions_include_military():
	action_menu._add_liberation_actions()
	var actions = action_menu.available_actions
	
	var action_ids = actions.map(func(a): return a.id)
	assert_true(action_ids.has("guerrilla_raid"), "Should have guerrilla raid")
	assert_true(action_ids.has("recruit_fighters"), "Should have recruitment")

func test_liberation_actions_include_cultural():
	action_menu._add_liberation_actions()
	var actions = action_menu.available_actions
	
	var action_ids = actions.map(func(a): return a.id)
	assert_true(action_ids.has("cultural_festival"), "Should have cultural festival")
	assert_true(action_ids.has("publish_literature"), "Should have literature")

func test_liberation_actions_include_diplomatic():
	action_menu._add_liberation_actions()
	var actions = action_menu.available_actions
	
	var action_ids = actions.map(func(a): return a.id)
	assert_true(action_ids.has("appeal_international"), "Should have international appeal")
	assert_true(action_ids.has("negotiate_autonomy"), "Should have autonomy negotiation")

func test_cooldown_prevents_action():
	action_menu._add_genesis_actions()
	action_menu.action_cooldowns["develop_agriculture"] = 3
	
	var action = action_menu._find_action("develop_agriculture")
	assert_false(action_menu._is_action_available(action), "Action on cooldown should not be available")

func test_process_turn_reduces_cooldowns():
	action_menu.action_cooldowns["test_action"] = 3
	action_menu.process_turn()
	assert_eq(action_menu.action_cooldowns["test_action"], 2, "Cooldown should reduce by 1")
	
	action_menu.process_turn()
	action_menu.process_turn()
	assert_eq(action_menu.action_cooldowns["test_action"], 0, "Cooldown should reach 0")

func test_get_actions_by_category():
	action_menu._add_liberation_actions()
	
	var military_actions = action_menu.get_actions_by_category(action_menu.ActionCategory.MILITARY)
	assert_gt(military_actions.size(), 0, "Should have military actions")
	
	for action in military_actions:
		assert_eq(action.category, action_menu.ActionCategory.MILITARY, "All should be military category")

func test_action_signals_emitted():
	action_menu._add_genesis_actions()
	watch_signals(action_menu)
	
	# Mock successful execution
	var action = action_menu._find_action("develop_agriculture")
	if action:
		action_menu.execute_action("develop_agriculture")
		assert_signal_emitted(action_menu, "action_selected", "Should emit action_selected")
		assert_signal_emitted(action_menu, "action_completed", "Should emit action_completed")
