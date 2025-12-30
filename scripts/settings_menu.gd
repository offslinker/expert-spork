extends Control

signal settings_applied(settings: Dictionary)
signal settings_cancelled

@onready var language_option = $PanelContainer/VBoxContainer/LanguageContainer/LanguageOptionButton
@onready var sfx_volume_slider = $PanelContainer/VBoxContainer/SFXVolumeContainer/SFXVolumeSlider
@onready var music_volume_slider = $PanelContainer/VBoxContainer/MusicVolumeContainer/MusicVolumeSlider
@onready var sfx_enabled_check = $PanelContainer/VBoxContainer/SFXEnabledContainer/SFXEnabledCheckButton
@onready var music_enabled_check = $PanelContainer/VBoxContainer/MusicEnabledContainer/MusicEnabledCheckButton
@onready var colorblind_option = $PanelContainer/VBoxContainer/ColorblindContainer/ColorblindOptionButton
@onready var text_scale_slider = $PanelContainer/VBoxContainer/TextScaleContainer/TextScaleSlider
@onready var text_scale_label = $PanelContainer/VBoxContainer/TextScaleContainer/TextScaleValue
@onready var high_contrast_check = $PanelContainer/VBoxContainer/HighContrastContainer/HighContrastCheckButton
@onready var screen_reader_check = $PanelContainer/VBoxContainer/ScreenReaderContainer/ScreenReaderCheckButton
@onready var apply_button = $PanelContainer/VBoxContainer/ButtonsContainer/ApplyButton
@onready var cancel_button = $PanelContainer/VBoxContainer/ButtonsContainer/CancelButton

var localization_manager
var audio_manager
var accessibility_manager

func _ready():
	apply_button.pressed.connect(_on_apply_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	language_option.item_selected.connect(_on_language_selected)
	text_scale_slider.value_changed.connect(_on_text_scale_changed)
	
	# Add tooltips
	language_option.tooltip_text = "Select the game language"
	sfx_volume_slider.tooltip_text = "Adjust sound effects volume"
	music_volume_slider.tooltip_text = "Adjust music volume"
	sfx_enabled_check.tooltip_text = "Enable or disable sound effects"
	music_enabled_check.tooltip_text = "Enable or disable background music"
	colorblind_option.tooltip_text = "Select colorblind mode for better visual accessibility"
	text_scale_slider.tooltip_text = "Adjust text size for better readability"
	high_contrast_check.tooltip_text = "Enable high contrast mode for better visibility"
	screen_reader_check.tooltip_text = "Enable screen reader support (experimental)"
	apply_button.tooltip_text = "Save and apply settings"
	cancel_button.tooltip_text = "Discard changes and close settings"

func setup(loc_manager, aud_manager, access_manager = null):
	localization_manager = loc_manager
	audio_manager = aud_manager
	accessibility_manager = access_manager
	_populate_languages()
	_populate_colorblind_modes()
	_load_current_settings()

func _populate_languages():
	if not localization_manager:
		return
	
	language_option.clear()
	var languages = localization_manager.get_available_languages()
	var current_lang = localization_manager.get_current_language()
	
	for i in range(languages.size()):
		var lang = languages[i]
		var display_name = _get_language_display_name(lang)
		language_option.add_item(display_name)
		language_option.set_item_metadata(i, lang)
		
		if lang == current_lang:
			language_option.selected = i

func _get_language_display_name(code: String) -> String:
	match code:
		"en": return "English"
		"es": return "Español"
		_: return code.to_upper()

func _populate_colorblind_modes():
	if not accessibility_manager:
		return
	
	if not colorblind_option:
		print("Warning: ColorblindOptionButton not found in settings menu")
		return
	
	colorblind_option.clear()
	var modes = ["None", "Protanopia (Red-blind)", "Deuteranopia (Green-blind)", "Tritanopia (Blue-blind)"]
	
	for i in range(modes.size()):
		colorblind_option.add_item(modes[i])
		colorblind_option.set_item_metadata(i, i)

func _load_current_settings():
	if audio_manager:
		sfx_volume_slider.value = audio_manager.sfx_volume * 100
		music_volume_slider.value = audio_manager.music_volume * 100
		sfx_enabled_check.button_pressed = audio_manager.sfx_enabled
		music_enabled_check.button_pressed = audio_manager.music_enabled
	
	if accessibility_manager:
		if colorblind_option:
			colorblind_option.selected = accessibility_manager.get_colorblind_mode()
		if text_scale_slider:
			text_scale_slider.value = accessibility_manager.get_text_scale()
			_update_text_scale_label()
		if high_contrast_check:
			high_contrast_check.button_pressed = accessibility_manager.is_high_contrast_enabled()
		if screen_reader_check:
			screen_reader_check.button_pressed = accessibility_manager.is_screen_reader_enabled()

func _on_language_selected(index: int):
	if not localization_manager:
		return
	
	var lang_code = language_option.get_item_metadata(index)
	localization_manager.set_language(lang_code)

func _on_text_scale_changed(value: float):
	if text_scale_label:
		_update_text_scale_label()

func _update_text_scale_label():
	if text_scale_label:
		text_scale_label.text = "%.0f%%" % (text_scale_slider.value * 100)

func _on_apply_pressed():
	var settings = {
		"sfx_volume": sfx_volume_slider.value / 100.0,
		"music_volume": music_volume_slider.value / 100.0,
		"sfx_enabled": sfx_enabled_check.button_pressed,
		"music_enabled": music_enabled_check.button_pressed
	}
	
	if audio_manager:
		audio_manager.set_sfx_volume(settings.sfx_volume)
		audio_manager.set_music_volume(settings.music_volume)
		audio_manager.set_sfx_enabled(settings.sfx_enabled)
		audio_manager.set_music_enabled(settings.music_enabled)
	
	if accessibility_manager:
		if colorblind_option:
			accessibility_manager.set_colorblind_mode(colorblind_option.selected)
		if text_scale_slider:
			accessibility_manager.set_text_scale(text_scale_slider.value)
		if high_contrast_check:
			accessibility_manager.set_high_contrast(high_contrast_check.button_pressed)
		if screen_reader_check:
			accessibility_manager.set_screen_reader_enabled(screen_reader_check.button_pressed)
			# Announce to screen reader
			if screen_reader_check.button_pressed:
				accessibility_manager.announce_to_screen_reader("Settings applied")
	
	settings_applied.emit(settings)
	hide()

func _on_cancel_pressed():
	_load_current_settings()
	settings_cancelled.emit()
	hide()
