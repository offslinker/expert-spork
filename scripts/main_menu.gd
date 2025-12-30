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

func _ready():
	start_button.pressed.connect(_on_start_pressed)
	load_button.pressed.connect(_on_load_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	start_button.mouse_entered.connect(_on_button_hover)
	load_button.mouse_entered.connect(_on_button_hover)
	settings_button.mouse_entered.connect(_on_button_hover)
	quit_button.mouse_entered.connect(_on_button_hover)
	
	# Add tooltips
	start_button.tooltip_text = "Begin a new game from the Genesis stage"
	load_button.tooltip_text = "Load a previously saved game"
	settings_button.tooltip_text = "Adjust game settings and preferences"
	quit_button.tooltip_text = "Exit the game"
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func _scale_ui():
	var viewport_size = get_viewport_rect().size
	var base_size = Vector2(1920, 1080)
	var scale_factor = min(viewport_size.x / base_size.x, viewport_size.y / base_size.y)
	
	var title_font_size = int(48 * scale_factor)
	var button_font_size = int(24 * scale_factor)
	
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
