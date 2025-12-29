extends GutTest

var resource_manager

func before_each():
	resource_manager = load("res://scripts/resource_manager.gd").new()
	add_child_autofree(resource_manager)

func test_initial_resources():
	assert_gt(resource_manager.get_resource("food"), 0, "Should have initial food")
	assert_gt(resource_manager.get_resource("morale"), 0, "Should have initial morale")

func test_add_resource():
	var initial_food = resource_manager.get_resource("food")
	resource_manager.add_resource("food", 10)
	assert_eq(resource_manager.get_resource("food"), initial_food + 10, "Food should increase by 10")

func test_resource_limits():
	resource_manager.set_resource("morale", 150)  # Above max
	assert_eq(resource_manager.get_resource("morale"), 100, "Morale should be clamped to max")
	
	resource_manager.set_resource("morale", -10)  # Below min
	assert_eq(resource_manager.get_resource("morale"), 0, "Morale should be clamped to min")

func test_resource_changed_signal():
	watch_signals(resource_manager)
	resource_manager.add_resource("food", 5)
	assert_signal_emitted(resource_manager, "resource_changed")

func test_resource_depleted_signal():
	watch_signals(resource_manager)
	resource_manager.set_resource("food", 0)
	assert_signal_emitted(resource_manager, "resource_depleted")

func test_add_modifier():
	var ModifierClass = load("res://scripts/resource_manager.gd").ResourceModifier
	var modifier = ModifierClass.new("test_bonus", 5.0, false, "test")
	resource_manager.add_modifier("food", modifier)
	
	var total = resource_manager.get_total_modifier("food")
	assert_almost_eq(total, 5.0, 0.01, "Should have flat modifier of 5")

func test_percentage_modifier():
	var ModifierClass = load("res://scripts/resource_manager.gd").ResourceModifier
	resource_manager.set_resource("food", 100)
	var modifier = ModifierClass.new("test_percent", 0.1, true, "test")
	resource_manager.add_modifier("food", modifier)
	
	var total = resource_manager.get_total_modifier("food")
	assert_almost_eq(total, 10.0, 0.01, "Should have 10% of 100 = 10")

func test_remove_modifier():
	var ModifierClass = load("res://scripts/resource_manager.gd").ResourceModifier
	var modifier = ModifierClass.new("test_bonus", 5.0, false, "test")
	resource_manager.add_modifier("food", modifier)
	resource_manager.remove_modifier("food", "test_bonus")
	
	var total = resource_manager.get_total_modifier("food")
	assert_almost_eq(total, 0.0, 0.01, "Modifier should be removed")

func test_process_turn():
	var initial_food = resource_manager.get_resource("food")
	resource_manager.process_turn()
	assert_lt(resource_manager.get_resource("food"), initial_food, "Food should decrease after turn")

func test_low_food_affects_morale():
	resource_manager.set_resource("food", 10)
	var initial_morale = resource_manager.get_resource("morale")
	resource_manager.process_turn()
	assert_lt(resource_manager.get_resource("morale"), initial_morale, "Low food should decrease morale")

func test_get_resource_percentage():
	resource_manager.set_resource("morale", 50)
	var percentage = resource_manager.get_resource_percentage("morale")
	assert_almost_eq(percentage, 0.5, 0.01, "50/100 should be 0.5")

func test_is_resource_critical():
	resource_manager.set_resource("food", 10)
	assert_true(resource_manager.is_resource_critical("food"), "Low food should be critical")
	
	resource_manager.set_resource("food", 500)
	assert_false(resource_manager.is_resource_critical("food"), "High food should not be critical")

func test_apply_effects():
	var initial_food = resource_manager.get_resource("food")
	var initial_morale = resource_manager.get_resource("morale")
	
	resource_manager.apply_effects({"food": 20, "morale": 10})
	
	assert_eq(resource_manager.get_resource("food"), initial_food + 20, "Food should increase")
	assert_eq(resource_manager.get_resource("morale"), initial_morale + 10, "Morale should increase")
