extends GutTest

var ui_theme_manager

func before_each():
	ui_theme_manager = load("res://scripts/ui_theme_manager.gd").new()
	add_child_autofree(ui_theme_manager)

func test_theme_initialization():
	assert_not_null(ui_theme_manager, "UI theme manager should be created")
	assert_true(ui_theme_manager.has_method("get_current_theme"), "Should have get_current_theme method")

func test_stage_color_schemes():
	var stage1_colors = ui_theme_manager.get_stage_colors(0)  # Genesis
	var stage2_colors = ui_theme_manager.get_stage_colors(1)  # Colonial
	var stage3_colors = ui_theme_manager.get_stage_colors(2)  # Liberation
	
	assert_not_null(stage1_colors, "Stage 1 should have colors")
	assert_not_null(stage2_colors, "Stage 2 should have colors")
	assert_not_null(stage3_colors, "Stage 3 should have colors")
	
	assert_true(stage1_colors.has("primary"), "Should have primary color")
	assert_true(stage1_colors.has("secondary"), "Should have secondary color")
	assert_true(stage1_colors.has("background"), "Should have background color")

func test_font_consistency():
	var title_size = ui_theme_manager.get_font_size("title")
	var normal_size = ui_theme_manager.get_font_size("normal")
	var small_size = ui_theme_manager.get_font_size("small")
	
	assert_gt(title_size, normal_size, "Title should be larger than normal")
	assert_gt(normal_size, small_size, "Normal should be larger than small")

func test_spacing_constants():
	var margin = ui_theme_manager.get_spacing("margin")
	var padding = ui_theme_manager.get_spacing("padding")
	var gap = ui_theme_manager.get_spacing("gap")
	
	assert_gt(margin, 0, "Margin should be positive")
	assert_gt(padding, 0, "Padding should be positive")
	assert_gt(gap, 0, "Gap should be positive")

func test_button_styles():
	var primary_style = ui_theme_manager.get_button_style("primary")
	var secondary_style = ui_theme_manager.get_button_style("secondary")
	var danger_style = ui_theme_manager.get_button_style("danger")
	
	assert_not_null(primary_style, "Should have primary button style")
	assert_not_null(secondary_style, "Should have secondary button style")
	assert_not_null(danger_style, "Should have danger button style")

func test_panel_styles():
	var main_panel_style = ui_theme_manager.get_panel_style("main")
	var dialog_panel_style = ui_theme_manager.get_panel_style("dialog")
	var hud_panel_style = ui_theme_manager.get_panel_style("hud")
	
	assert_not_null(main_panel_style, "Should have main panel style")
	assert_not_null(dialog_panel_style, "Should have dialog panel style")
	assert_not_null(hud_panel_style, "Should have HUD panel style")

func test_resource_colors():
	var food_color = ui_theme_manager.get_resource_color("food")
	var morale_color = ui_theme_manager.get_resource_color("morale")
	var education_color = ui_theme_manager.get_resource_color("education")
	
	assert_not_null(food_color, "Should have food color")
	assert_not_null(morale_color, "Should have morale color")
	assert_not_null(education_color, "Should have education color")

func test_status_colors():
	var good_color = ui_theme_manager.get_status_color("good")
	var warning_color = ui_theme_manager.get_status_color("warning")
	var danger_color = ui_theme_manager.get_status_color("danger")
	
	assert_not_null(good_color, "Should have good status color")
	assert_not_null(warning_color, "Should have warning status color")
	assert_not_null(danger_color, "Should have danger status color")

func test_apply_theme_to_control():
	var test_panel = Panel.new()
	add_child_autofree(test_panel)
	
	ui_theme_manager.apply_panel_style(test_panel, "main")
	# Just verify it doesn't crash
	assert_true(true, "Should apply style without error")

func test_stage_transition_colors():
	# Colors should be different for each stage
	var stage1 = ui_theme_manager.get_stage_colors(0)
	var stage2 = ui_theme_manager.get_stage_colors(1)
	var stage3 = ui_theme_manager.get_stage_colors(2)
	
	assert_ne(stage1.primary, stage2.primary, "Stage 1 and 2 should have different primary colors")
	assert_ne(stage2.primary, stage3.primary, "Stage 2 and 3 should have different primary colors")

func test_transition_theme():
	ui_theme_manager.set_current_stage(0)
	assert_eq(ui_theme_manager.current_stage, 0, "Should set to stage 0")
	
	ui_theme_manager.set_current_stage(1)
	assert_eq(ui_theme_manager.current_stage, 1, "Should set to stage 1")

func test_theme_consistency_signal():
	watch_signals(ui_theme_manager)
	ui_theme_manager.set_current_stage(1)
	
	assert_signal_emitted(ui_theme_manager, "theme_changed", "Should emit theme changed signal")

func test_get_current_theme():
	ui_theme_manager.set_current_stage(0)
	var theme = ui_theme_manager.get_current_theme()
	
	assert_not_null(theme, "Should return current theme")
	assert_true(theme.has("colors"), "Theme should have colors")
	assert_true(theme.has("fonts"), "Theme should have fonts")

func test_icon_sizes():
	var small_icon = ui_theme_manager.get_icon_size("small")
	var medium_icon = ui_theme_manager.get_icon_size("medium")
	var large_icon = ui_theme_manager.get_icon_size("large")
	
	assert_gt(medium_icon, small_icon, "Medium should be larger than small")
	assert_gt(large_icon, medium_icon, "Large should be larger than medium")
