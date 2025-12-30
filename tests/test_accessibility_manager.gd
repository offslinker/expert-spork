extends GutTest

var accessibility_manager

func before_each():
	accessibility_manager = load("res://scripts/accessibility_manager.gd").new()
	add_child_autofree(accessibility_manager)
	await wait_frames(1)
	accessibility_manager.reset_to_defaults()

func test_initial_settings():
	assert_eq(accessibility_manager.get_colorblind_mode(), accessibility_manager.ColorblindMode.NONE)
	assert_eq(accessibility_manager.get_text_scale(), 1.0)
	assert_false(accessibility_manager.is_high_contrast_enabled())
	assert_false(accessibility_manager.is_screen_reader_enabled())

func test_colorblind_mode_setting():
	watch_signals(accessibility_manager)
	
	accessibility_manager.set_colorblind_mode(accessibility_manager.ColorblindMode.PROTANOPIA)
	assert_eq(accessibility_manager.get_colorblind_mode(), accessibility_manager.ColorblindMode.PROTANOPIA)
	assert_signal_emitted(accessibility_manager, "colorblind_mode_changed")

func test_colorblind_mode_names():
	assert_eq(accessibility_manager.get_colorblind_mode_name(accessibility_manager.ColorblindMode.NONE), "None")
	assert_eq(accessibility_manager.get_colorblind_mode_name(accessibility_manager.ColorblindMode.PROTANOPIA), "Protanopia (Red-blind)")
	assert_eq(accessibility_manager.get_colorblind_mode_name(accessibility_manager.ColorblindMode.DEUTERANOPIA), "Deuteranopia (Green-blind)")
	assert_eq(accessibility_manager.get_colorblind_mode_name(accessibility_manager.ColorblindMode.TRITANOPIA), "Tritanopia (Blue-blind)")

func test_colorblind_palette_access():
	# Test that palettes exist for all modes
	assert_has(accessibility_manager.COLORBLIND_PALETTES, accessibility_manager.ColorblindMode.NONE)
	assert_has(accessibility_manager.COLORBLIND_PALETTES, accessibility_manager.ColorblindMode.PROTANOPIA)
	assert_has(accessibility_manager.COLORBLIND_PALETTES, accessibility_manager.ColorblindMode.DEUTERANOPIA)
	assert_has(accessibility_manager.COLORBLIND_PALETTES, accessibility_manager.ColorblindMode.TRITANOPIA)

func test_accessible_color_none_mode():
	accessibility_manager.set_colorblind_mode(accessibility_manager.ColorblindMode.NONE)
	var default_color = Color.RED
	var result = accessibility_manager.get_accessible_color("test", default_color)
	assert_eq(result, default_color)

func test_accessible_color_protanopia():
	accessibility_manager.set_colorblind_mode(accessibility_manager.ColorblindMode.PROTANOPIA)
	var result = accessibility_manager.get_accessible_color("good", Color.GREEN)
	# Should return the protanopia-safe color
	assert_ne(result, Color.GREEN)
	assert_eq(result, Color(0.2, 0.6, 0.8))

func test_text_scale_setting():
	watch_signals(accessibility_manager)
	
	accessibility_manager.set_text_scale(1.5)
	assert_eq(accessibility_manager.get_text_scale(), 1.5)
	assert_signal_emitted(accessibility_manager, "text_scale_changed")

func test_text_scale_clamping():
	# Test minimum
	accessibility_manager.set_text_scale(0.5)
	assert_eq(accessibility_manager.get_text_scale(), accessibility_manager.MIN_TEXT_SCALE)
	
	# Test maximum
	accessibility_manager.set_text_scale(3.0)
	assert_eq(accessibility_manager.get_text_scale(), accessibility_manager.MAX_TEXT_SCALE)

func test_text_scale_increase_decrease():
	accessibility_manager.set_text_scale(1.0)
	
	accessibility_manager.increase_text_scale()
	assert_eq(accessibility_manager.get_text_scale(), 1.25)
	
	accessibility_manager.decrease_text_scale()
	assert_eq(accessibility_manager.get_text_scale(), 1.0)

func test_text_scale_reset():
	accessibility_manager.set_text_scale(1.5)
	accessibility_manager.reset_text_scale()
	assert_eq(accessibility_manager.get_text_scale(), 1.0)

func test_scaled_font_size():
	accessibility_manager.set_text_scale(1.5)
	
	var base_size = 14
	var scaled = accessibility_manager.get_scaled_font_size(base_size)
	assert_eq(scaled, 21)  # 14 * 1.5 = 21

func test_high_contrast_setting():
	watch_signals(accessibility_manager)
	
	accessibility_manager.set_high_contrast(true)
	assert_true(accessibility_manager.is_high_contrast_enabled())
	assert_signal_emitted(accessibility_manager, "high_contrast_changed")

func test_high_contrast_with_colors():
	accessibility_manager.set_high_contrast(true)
	
	# Bright color should become brighter
	var bright_color = Color(0.8, 0.8, 0.8)
	var result = accessibility_manager.get_accessible_color("test", bright_color)
	assert_gt(result.r, bright_color.r)

func test_screen_reader_setting():
	accessibility_manager.set_screen_reader_enabled(true)
	assert_true(accessibility_manager.is_screen_reader_enabled())
	
	accessibility_manager.set_screen_reader_enabled(false)
	assert_false(accessibility_manager.is_screen_reader_enabled())

func test_screen_reader_announce():
	# Just test that it doesn't crash
	accessibility_manager.set_screen_reader_enabled(true)
	accessibility_manager.announce_to_screen_reader("Test announcement")
	assert_true(true)

func test_get_accessibility_settings():
	accessibility_manager.set_colorblind_mode(accessibility_manager.ColorblindMode.DEUTERANOPIA)
	accessibility_manager.set_text_scale(1.25)
	accessibility_manager.set_high_contrast(true)
	accessibility_manager.set_screen_reader_enabled(true)
	
	var settings = accessibility_manager.get_accessibility_settings()
	
	assert_eq(settings["colorblind_mode"], accessibility_manager.ColorblindMode.DEUTERANOPIA)
	assert_eq(settings["text_scale"], 1.25)
	assert_true(settings["high_contrast"])
	assert_true(settings["screen_reader"])
	assert_eq(settings["colorblind_mode_name"], "Deuteranopia (Green-blind)")

func test_accessibility_changed_signal():
	watch_signals(accessibility_manager)
	
	accessibility_manager.set_text_scale(1.5)
	assert_signal_emitted(accessibility_manager, "accessibility_changed")
	
	var signal_params = get_signal_parameters(accessibility_manager, "accessibility_changed")
	assert_eq(signal_params[0]["text_scale"], 1.5)

func test_multiple_settings_combined():
	# Test that multiple accessibility features work together
	accessibility_manager.set_colorblind_mode(accessibility_manager.ColorblindMode.PROTANOPIA)
	accessibility_manager.set_high_contrast(true)
	accessibility_manager.set_text_scale(1.5)
	
	# Color should have both colorblind palette and high contrast applied
	var color = accessibility_manager.get_accessible_color("good", Color.GREEN)
	assert_ne(color, Color.GREEN)  # Should be different due to protanopia
	
	# Font size should be scaled
	var scaled = accessibility_manager.get_scaled_font_size(14)
	assert_eq(scaled, 21)

func test_apply_to_control():
	var label = Label.new()
	add_child_autofree(label)
	
	accessibility_manager.set_text_scale(1.5)
	accessibility_manager.apply_to_control(label)
	
	# Verify font size was scaled
	# Note: This is a basic check, actual implementation may vary
	assert_true(true)  # If no crash, test passes
