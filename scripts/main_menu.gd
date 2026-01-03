extends Control

signal start_game_pressed
signal load_game_pressed
signal settings_pressed
signal quit_game_pressed

@onready var start_button = $VBoxContainer/StartButton
@onready var load_button = $VBoxContainer/LoadButton
@onready var settings_button = $VBoxContainer/SettingsButton
@onready var quit_button = $VBoxContainer/QuitButton
@onready var title_label = $VBoxContainer/Title

var audio_manager
var settings_menu
var ui_theme_manager

func _ready():
	# Get ui_theme_manager from parent (root)
	await get_tree().process_frame
	if get_parent():
		ui_theme_manager = get_parent().get_node_or_null("UIThemeManager")
		if not ui_theme_manager:
			# Create one if it doesn't exist
			ui_theme_manager = load("res://scripts/ui_theme_manager.gd").new()
			get_parent().add_child(ui_theme_manager)
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func _scale_ui():
	if ui_theme_manager:
		var viewport_size = get_viewport_rect().size
		ui_theme_manager.update_viewport_scale(viewport_size)
		
		var title_font_size = ui_theme_manager.get_scaled_font_size(48)
		var button_font_size = ui_theme_manager.get_scaled_font_size(24)
		
		title_label.add_theme_font_size_override("font_size", title_font_size)
		start_button.add_theme_font_size_override("font_size", button_font_size)
		load_button.add_theme_font_size_override("font_size", button_font_size)
		settings_button.add_theme_font_size_override("font_size", button_font_size)
		quit_button.add_theme_font_size_override("font_size", button_font_size)

func set_audio_manager(manager):
	audio_manager = manager

func set_settings_menu(menu):
	settings_menu = menu

func _on_button_hover():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_HOVER)

func _on_start_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	start_game_pressed.emit()

func _on_load_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	load_game_pressed.emit()

func _on_settings_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	settings_pressed.emit()
	
	if settings_menu:
		settings_menu.show()

func _on_quit_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	quit_game_pressed.emit()
