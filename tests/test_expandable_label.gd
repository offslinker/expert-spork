extends GutTest

var expandable_label

func before_each():
	var ExpandableLabel = load("res://scripts/expandable_label.gd")
	expandable_label = ExpandableLabel.new()
	add_child_autofree(expandable_label)

func test_initialization():
	assert_not_null(expandable_label, "Expandable label should be initialized")
	assert_false(expandable_label.is_expanded, "Should start collapsed")

func test_set_short_text():
	expandable_label.set_text("Short text")
	assert_eq(expandable_label.get_text(), "Short text", "Should store full text")

func test_set_long_text():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5\nLine 6"
	expandable_label.set_text(long_text)
	assert_eq(expandable_label.get_text(), long_text, "Should store full text")

func test_short_text_no_expand_button():
	expandable_label.set_text("Short")
	await get_tree().process_frame
	# Short text shouldn't show expand button
	assert_false(expandable_label.toggle_button.visible, "Button should be hidden for short text")

func test_long_text_shows_expand_button():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.max_lines_collapsed = 3
	expandable_label.set_text(long_text)
	await get_tree().process_frame
	# Long text should show expand button
	assert_true(expandable_label.toggle_button.visible, "Button should be visible for long text")

func test_expansion():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.max_lines_collapsed = 3
	expandable_label.set_text(long_text)
	
	# Initially collapsed
	assert_false(expandable_label.is_expanded, "Should start collapsed")
	
	# Expand
	expandable_label.set_expanded(true)
	assert_true(expandable_label.is_expanded, "Should be expanded")
	
	# Collapse
	expandable_label.set_expanded(false)
	assert_false(expandable_label.is_expanded, "Should be collapsed")

func test_max_lines_collapsed():
	expandable_label.set_max_lines_collapsed(2)
	assert_eq(expandable_label.max_lines_collapsed, 2, "Should set max lines")

func test_empty_text():
	expandable_label.set_text("")
	assert_eq(expandable_label.get_text(), "", "Should handle empty text")
	assert_false(expandable_label.toggle_button.visible, "Button should be hidden for empty text")

func test_apply_theme():
	expandable_label.apply_theme(18, Color.RED)
	# Should not crash
	pass_test("Should apply theme without errors")

func test_expand_signal():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.set_text(long_text)
	
	await get_tree().process_frame  # Wait for UI to be ready
	
	var signal_received = false
	expandable_label.expanded.connect(func(): signal_received = true)
	
	expandable_label.set_expanded(true)
	await get_tree().process_frame  # Wait for signal
	assert_true(signal_received, "Should emit expanded signal")

func test_collapse_signal():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.set_text(long_text)
	expandable_label.set_expanded(true)
	
	await get_tree().process_frame  # Wait for UI to be ready
	
	var signal_received = false
	expandable_label.collapsed.connect(func(): signal_received = true)
	
	expandable_label.set_expanded(false)
	await get_tree().process_frame  # Wait for signal
	assert_true(signal_received, "Should emit collapsed signal")

func test_button_toggle():
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.max_lines_collapsed = 3
	expandable_label.set_text(long_text)
	
	# Initially collapsed
	assert_false(expandable_label.is_expanded, "Should start collapsed")
	
	# Click button
	expandable_label.toggle_button.pressed.emit()
	await get_tree().process_frame
	
	assert_true(expandable_label.is_expanded, "Should be expanded after button click")

func test_custom_button_text():
	expandable_label.show_more_text = "More..."
	expandable_label.show_less_text = "Less..."
	
	var long_text = "Line 1\nLine 2\nLine 3\nLine 4\nLine 5"
	expandable_label.set_text(long_text)
	
	assert_eq(expandable_label.toggle_button.text, "More...", "Should use custom show more text")
	
	expandable_label.set_expanded(true)
	assert_eq(expandable_label.toggle_button.text, "Less...", "Should use custom show less text")
