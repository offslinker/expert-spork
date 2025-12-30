extends GutTest

var settings_menu_scene = preload("res://scenes/settings_menu.tscn")
var settings_menu

func before_each():
	settings_menu = settings_menu_scene.instantiate()
	add_child_autofree(settings_menu)

func test_settings_menu_has_language_option():
	assert_not_null(settings_menu.language_option, "Settings menu should have language option button")

func test_settings_menu_has_volume_sliders():
	assert_not_null(settings_menu.sfx_volume_slider, "Settings menu should have SFX volume slider")
	assert_not_null(settings_menu.music_volume_slider, "Settings menu should have music volume slider")

func test_settings_menu_has_enabled_checks():
	assert_not_null(settings_menu.sfx_enabled_check, "Settings menu should have SFX enabled check")
	assert_not_null(settings_menu.music_enabled_check, "Settings menu should have music enabled check")

func test_settings_menu_has_buttons():
	assert_not_null(settings_menu.apply_button, "Settings menu should have apply button")
	assert_not_null(settings_menu.cancel_button, "Settings menu should have cancel button")

func test_apply_button_emits_signal():
	watch_signals(settings_menu)
	settings_menu.apply_button.pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(settings_menu, "settings_applied", "Should emit settings_applied signal")

func test_cancel_button_emits_signal():
	watch_signals(settings_menu)
	settings_menu.cancel_button.pressed.emit()
	await wait_frames(1)
	assert_signal_emitted(settings_menu, "settings_cancelled", "Should emit settings_cancelled signal")
