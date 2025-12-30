extends GutTest

var main_menu_scene = preload("res://scenes/main_menu.tscn")
var main_menu

func before_each():
	main_menu = main_menu_scene.instantiate()
	add_child_autofree(main_menu)

func test_main_menu_has_start_button():
	assert_not_null(main_menu.get_node("VBoxContainer/StartButton"), "Start button should exist")

func test_main_menu_has_load_button():
	assert_not_null(main_menu.get_node("VBoxContainer/LoadButton"), "Load button should exist")

func test_main_menu_has_settings_button():
	assert_not_null(main_menu.get_node("VBoxContainer/SettingsButton"), "Settings button should exist")

func test_main_menu_has_quit_button():
	assert_not_null(main_menu.get_node("VBoxContainer/QuitButton"), "Quit button should exist")

func test_start_button_emits_signal():
	watch_signals(main_menu)
	main_menu.get_node("VBoxContainer/StartButton").pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(main_menu, "start_game_pressed", "Should emit start_game_pressed signal")

func test_load_button_emits_signal():
	watch_signals(main_menu)
	main_menu.get_node("VBoxContainer/LoadButton").pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(main_menu, "load_game_pressed", "Should emit load_game_pressed signal")

func test_settings_button_emits_signal():
	watch_signals(main_menu)
	main_menu.get_node("VBoxContainer/SettingsButton").pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(main_menu, "settings_pressed", "Should emit settings_pressed signal")

func test_quit_button_emits_signal():
	watch_signals(main_menu)
	main_menu.get_node("VBoxContainer/QuitButton").pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(main_menu, "quit_game_pressed", "Should emit quit_game_pressed signal")
