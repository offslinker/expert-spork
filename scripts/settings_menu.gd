extends Control

signal settings_applied(settings: Dictionary)
signal settings_cancelled

@onready var language_option = $PanelContainer/VBoxContainer/LanguageContainer/LanguageOptionButton
@onready var sfx_volume_slider = $PanelContainer/VBoxContainer/SFXVolumeContainer/SFXVolumeSlider
@onready var music_volume_slider = $PanelContainer/VBoxContainer/MusicVolumeContainer/MusicVolumeSlider
@onready var sfx_enabled_check = $PanelContainer/VBoxContainer/SFXEnabledContainer/SFXEnabledCheckButton
@onready var music_enabled_check = $PanelContainer/VBoxContainer/MusicEnabledContainer/MusicEnabledCheckButton
@onready var apply_button = $PanelContainer/VBoxContainer/ButtonsContainer/ApplyButton
@onready var cancel_button = $PanelContainer/VBoxContainer/ButtonsContainer/CancelButton

var localization_manager
var audio_manager

func _ready():
	apply_button.pressed.connect(_on_apply_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	language_option.item_selected.connect(_on_language_selected)

func setup(loc_manager, aud_manager):
	localization_manager = loc_manager
	audio_manager = aud_manager
	_populate_languages()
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

func _load_current_settings():
	if not audio_manager:
		return
	
	sfx_volume_slider.value = audio_manager.sfx_volume * 100
	music_volume_slider.value = audio_manager.music_volume * 100
	sfx_enabled_check.button_pressed = audio_manager.sfx_enabled
	music_enabled_check.button_pressed = audio_manager.music_enabled

func _on_language_selected(index: int):
	if not localization_manager:
		return
	
	var lang_code = language_option.get_item_metadata(index)
	localization_manager.set_language(lang_code)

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
	
	settings_applied.emit(settings)
	hide()

func _on_cancel_pressed():
	_load_current_settings()
	settings_cancelled.emit()
	hide()
