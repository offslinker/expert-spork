extends GutTest

var keyboard_shortcuts_manager

func before_each():
	keyboard_shortcuts_manager = load("res://scripts/keyboard_shortcuts_manager.gd").new()
	add_child_autofree(keyboard_shortcuts_manager)

func test_manager_initialization():
	assert_not_null(keyboard_shortcuts_manager, "Manager should be initialized")
	assert_true(keyboard_shortcuts_manager.shortcuts.size() > 0, "Should have shortcuts defined")

func test_get_shortcut_label():
	var label = keyboard_shortcuts_manager.get_shortcut_label("end_turn")
	assert_eq(label, "Space", "End turn should have Space shortcut")
	
	label = keyboard_shortcuts_manager.get_shortcut_label("quick_save")
	assert_eq(label, "Ctrl+S", "Quick save should have Ctrl+S shortcut")
	
	label = keyboard_shortcuts_manager.get_shortcut_label("quick_load")
	assert_eq(label, "Ctrl+L", "Quick load should have Ctrl+L shortcut")
	
	label = keyboard_shortcuts_manager.get_shortcut_label("toggle_pause")
	assert_eq(label, "Esc", "Toggle pause should have Esc shortcut")

func test_get_shortcut_label_invalid():
	var label = keyboard_shortcuts_manager.get_shortcut_label("invalid_action")
	assert_eq(label, "", "Invalid action should return empty string")

func test_get_shortcut_description():
	var desc = keyboard_shortcuts_manager.get_shortcut_description("end_turn")
	assert_false(desc.is_empty(), "End turn should have a description")
	
	desc = keyboard_shortcuts_manager.get_shortcut_description("show_help")
	assert_false(desc.is_empty(), "Show help should have a description")

func test_get_all_shortcuts():
	var shortcuts = keyboard_shortcuts_manager.get_all_shortcuts()
	assert_true(shortcuts is Dictionary, "Should return a dictionary")
	assert_true(shortcuts.size() > 0, "Should have shortcuts")
	assert_true(shortcuts.has("end_turn"), "Should have end_turn shortcut")
	assert_true(shortcuts.has("quick_save"), "Should have quick_save shortcut")

func test_format_button_with_shortcut():
	var formatted = keyboard_shortcuts_manager.format_button_with_shortcut("End Turn", "end_turn")
	assert_eq(formatted, "End Turn [Space]", "Should format button text with shortcut")
	
	formatted = keyboard_shortcuts_manager.format_button_with_shortcut("Save", "quick_save")
	assert_eq(formatted, "Save [Ctrl+S]", "Should format save button with shortcut")

func test_format_button_with_invalid_shortcut():
	var formatted = keyboard_shortcuts_manager.format_button_with_shortcut("Test", "invalid")
	assert_eq(formatted, "Test", "Should return original text for invalid action")

func test_add_shortcut_to_button():
	var button = Button.new()
	button.text = "End Turn"
	add_child_autofree(button)
	
	keyboard_shortcuts_manager.add_shortcut_to_button(button, "end_turn")
	assert_true(button.text.contains("[Space]"), "Button text should contain shortcut")
	assert_true(button.text.begins_with("End Turn"), "Button text should start with original text")

func test_add_shortcut_to_button_custom_separator():
	var button = Button.new()
	button.text = "Save"
	add_child_autofree(button)
	
	keyboard_shortcuts_manager.add_shortcut_to_button(button, "quick_save", " ")
	assert_true(button.text.contains("[Ctrl+S]"), "Button text should contain shortcut")

func test_add_shortcut_to_null_button():
	# Should not crash
	keyboard_shortcuts_manager.add_shortcut_to_button(null, "end_turn")
	pass_test("Should handle null button gracefully")

func test_create_shortcut_label():
	var label = keyboard_shortcuts_manager.create_shortcut_label("end_turn")
	assert_not_null(label, "Should create a label")
	assert_true(label is Label, "Should be a Label node")
	assert_eq(label.text, "[Space]", "Label should have shortcut text")

func test_create_shortcut_label_with_parent():
	var parent = Control.new()
	add_child_autofree(parent)
	
	var label = keyboard_shortcuts_manager.create_shortcut_label("quick_save", parent)
	assert_eq(parent.get_child_count(), 1, "Parent should have one child")
	assert_eq(parent.get_child(0), label, "Child should be the created label")

func test_generate_help_text():
	var help_text = keyboard_shortcuts_manager.generate_help_text()
	assert_false(help_text.is_empty(), "Help text should not be empty")
	assert_true(help_text.contains("KEYBOARD SHORTCUTS"), "Should have title")
	assert_true(help_text.contains("Space"), "Should contain Space shortcut")
	assert_true(help_text.contains("Ctrl+S"), "Should contain Ctrl+S shortcut")
	assert_true(help_text.contains("Esc"), "Should contain Esc shortcut")

func test_numbered_action_shortcuts():
	for i in range(1, 6):
		var action_name = "action_%d" % i
		var label = keyboard_shortcuts_manager.get_shortcut_label(action_name)
		assert_eq(label, str(i), "Action %d should have number key shortcut" % i)

func test_all_shortcuts_have_labels():
	var shortcuts = keyboard_shortcuts_manager.get_all_shortcuts()
	for action_name in shortcuts.keys():
		var label = keyboard_shortcuts_manager.get_shortcut_label(action_name)
		assert_false(label.is_empty(), "Action %s should have a label" % action_name)

func test_all_shortcuts_have_descriptions():
	var shortcuts = keyboard_shortcuts_manager.get_all_shortcuts()
	for action_name in shortcuts.keys():
		var desc = keyboard_shortcuts_manager.get_shortcut_description(action_name)
		assert_false(desc.is_empty(), "Action %s should have a description" % action_name)
