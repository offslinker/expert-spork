extends GutTest

var pause_menu_scene = preload("res://scenes/pause_menu.tscn")
var pause_menu

func before_each():
	pause_menu = pause_menu_scene.instantiate()
	add_child_autofree(pause_menu)

func test_pause_menu_has_resume_button():
	assert_not_null(pause_menu.resume_button, "Pause menu should have resume button")

func test_pause_menu_has_save_button():
	assert_not_null(pause_menu.save_button, "Pause menu should have save button")

func test_pause_menu_has_load_button():
	assert_not_null(pause_menu.load_button, "Pause menu should have load button")

func test_pause_menu_has_settings_button():
	assert_not_null(pause_menu.settings_button, "Pause menu should have settings button")

func test_pause_menu_has_main_menu_button():
	assert_not_null(pause_menu.main_menu_button, "Pause menu should have main menu button")

func test_pause_menu_starts_hidden():
	assert_false(pause_menu.pause_panel.visible, "Pause menu should start hidden")
	assert_false(pause_menu.is_paused, "Game should not be paused initially")

func test_pause_game():
	pause_menu.pause_game()
	assert_true(pause_menu.is_paused, "Game should be paused")
	assert_true(pause_menu.pause_panel.visible, "Pause menu should be visible")

func test_resume_game():
	pause_menu.pause_game()
	pause_menu.resume_game()
	assert_false(pause_menu.is_paused, "Game should not be paused")
	assert_false(pause_menu.pause_panel.visible, "Pause menu should be hidden")

func test_toggle_pause():
	pause_menu.toggle_pause()
	assert_true(pause_menu.is_paused, "Game should be paused after first toggle")
	pause_menu.toggle_pause()
	assert_false(pause_menu.is_paused, "Game should not be paused after second toggle")

func test_resume_button_emits_signal():
	watch_signals(pause_menu)
	pause_menu.pause_game()
	pause_menu.resume_button.pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(pause_menu, "resume_pressed", "Should emit resume_pressed signal")
