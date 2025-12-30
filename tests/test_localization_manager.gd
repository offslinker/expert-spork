extends GutTest

var LocalizationManager = preload("res://scripts/localization_manager.gd")
var localization_manager

func before_each():
	localization_manager = LocalizationManager.new()
	add_child_autofree(localization_manager)
	await wait_frames(2)

func test_localization_manager_initializes():
	assert_not_null(localization_manager, "LocalizationManager should exist")

func test_default_language_is_english():
	assert_eq(localization_manager.get_current_language(), "en", "Default language should be English")

func test_available_languages():
	var languages = localization_manager.get_available_languages()
	assert_true(languages.size() > 0, "Should have available languages")
	assert_true("en" in languages, "English should be available")

func test_get_text():
	var text = localization_manager.get_text("game_title")
	assert_eq(text, "Rebel Rebel", "Should get correct translation")

func test_get_text_with_missing_key():
	var text = localization_manager.get_text("non_existent_key", "default_value")
	assert_eq(text, "default_value", "Should return default value for missing key")

func test_translate_alias():
	var text = localization_manager.translate("main_menu_start")
	assert_eq(text, "Start Game", "translate() should work as alias for get_text()")

func test_language_change():
	watch_signals(localization_manager)
	if "es" in localization_manager.get_available_languages():
		var result = localization_manager.set_language("es")
		assert_true(result, "Should successfully change language")
		assert_eq(localization_manager.get_current_language(), "es", "Current language should be Spanish")
		assert_signal_emitted(localization_manager, "language_changed", "Should emit language_changed signal")

func test_invalid_language():
	var result = localization_manager.set_language("invalid_lang")
	assert_false(result, "Should fail to set invalid language")
	assert_eq(localization_manager.get_current_language(), "en", "Should remain on English")
