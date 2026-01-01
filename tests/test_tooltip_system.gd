extends GutTest

var tooltip_system

func before_each():
	tooltip_system = load("res://scripts/tooltip_system.gd").new()
	add_child_autofree(tooltip_system)

func test_initialization():
	assert_not_null(tooltip_system, "Tooltip system should be initialized")
	assert_true(tooltip_system.default_tooltips.size() > 0, "Should have default tooltips")

func test_ensure_tooltip_with_existing():
	var button = Button.new()
	button.text = "Test"
	button.tooltip_text = "Existing tooltip"
	add_child_autofree(button)
	
	tooltip_system.ensure_tooltip(button)
	assert_eq(button.tooltip_text, "Existing tooltip", "Should keep existing tooltip")

func test_ensure_tooltip_with_custom():
	var button = Button.new()
	button.text = "Test"
	add_child_autofree(button)
	
	tooltip_system.ensure_tooltip(button, "Custom tooltip")
	assert_eq(button.tooltip_text, "Custom tooltip", "Should use custom tooltip")

func test_ensure_tooltip_with_default():
	var button = Button.new()
	button.text = "OK"
	add_child_autofree(button)
	
	tooltip_system.ensure_tooltip(button)
	assert_eq(button.tooltip_text, "Confirm and close", "Should use default tooltip for OK")

func test_ensure_tooltip_generated():
	var button = Button.new()
	button.text = "Custom Button"
	add_child_autofree(button)
	
	tooltip_system.ensure_tooltip(button)
	assert_true(button.tooltip_text.contains("custom button"), "Should generate tooltip from button text")

func test_ensure_tooltip_null_control():
	# Should not crash
	tooltip_system.ensure_tooltip(null)
	pass_test("Should handle null control gracefully")

func test_add_detailed_tooltip():
	var button = Button.new()
	add_child_autofree(button)
	
	tooltip_system.add_detailed_tooltip(button, "Short", "Detailed explanation")
	assert_eq(button.tooltip_text, "Short", "Should set short tooltip")
	assert_eq(tooltip_system.get_detailed_tooltip(button), "Detailed explanation", "Should store detailed tooltip")

func test_get_detailed_tooltip_fallback():
	var button = Button.new()
	button.tooltip_text = "Regular tooltip"
	add_child_autofree(button)
	
	assert_eq(tooltip_system.get_detailed_tooltip(button), "Regular tooltip", "Should fallback to regular tooltip")

func test_register_custom_tooltip():
	tooltip_system.register_custom_tooltip("Custom", "Custom tooltip text")
	
	var button = Button.new()
	button.text = "Custom"
	add_child_autofree(button)
	
	tooltip_system.ensure_tooltip(button)
	assert_eq(button.tooltip_text, "Custom tooltip text", "Should use registered tooltip")

func test_get_tooltip_for_action():
	var tooltip = tooltip_system.get_tooltip_for_action("Test Action", "Action description", {})
	assert_eq(tooltip, "Action description", "Should return description for action without costs")

func test_get_tooltip_for_action_with_costs():
	var costs = {"food": 10, "morale": 5}
	var tooltip = tooltip_system.get_tooltip_for_action("Test", "Description", costs)
	
	assert_true(tooltip.contains("Description"), "Should contain description")
	assert_true(tooltip.contains("Costs:"), "Should contain costs header")
	assert_true(tooltip.contains("Food"), "Should contain food cost")
	assert_true(tooltip.contains("Morale"), "Should contain morale cost")

func test_add_keyboard_shortcut_to_tooltip():
	var button = Button.new()
	button.text = "Test"
	button.tooltip_text = "Original tooltip"
	add_child_autofree(button)
	
	tooltip_system.add_keyboard_shortcut_to_tooltip(button, "Ctrl+S")
	assert_true(button.tooltip_text.contains("Original tooltip"), "Should keep original tooltip")
	assert_true(button.tooltip_text.contains("Ctrl+S"), "Should add shortcut")

func test_add_keyboard_shortcut_ensures_tooltip():
	var button = Button.new()
	button.text = "Test"
	add_child_autofree(button)
	
	tooltip_system.add_keyboard_shortcut_to_tooltip(button, "Space")
	assert_false(button.tooltip_text.is_empty(), "Should create tooltip if missing")
	assert_true(button.tooltip_text.contains("Space"), "Should add shortcut")

func test_scan_and_add_tooltips():
	var container = VBoxContainer.new()
	add_child_autofree(container)
	
	var button1 = Button.new()
	button1.text = "OK"
	container.add_child(button1)
	
	var button2 = Button.new()
	button2.text = "Cancel"
	container.add_child(button2)
	
	tooltip_system.scan_and_add_tooltips(container)
	
	assert_false(button1.tooltip_text.is_empty(), "Button1 should have tooltip")
	assert_false(button2.tooltip_text.is_empty(), "Button2 should have tooltip")

func test_enhanced_mode():
	tooltip_system.set_enhanced_mode(true)
	assert_true(tooltip_system.enhanced_mode, "Should enable enhanced mode")
	
	tooltip_system.set_enhanced_mode(false)
	assert_false(tooltip_system.enhanced_mode, "Should disable enhanced mode")

func test_all_default_tooltips_present():
	var expected_buttons = ["OK", "Cancel", "Close", "Apply", "Save", "Load"]
	for button_text in expected_buttons:
		assert_true(tooltip_system.default_tooltips.has(button_text), 
					"Should have tooltip for " + button_text)
