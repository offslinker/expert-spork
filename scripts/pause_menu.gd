extends CanvasLayer

signal resume_pressed
signal save_pressed
signal load_pressed
signal settings_pressed
signal main_menu_pressed

@onready var pause_panel = $PausePanel
@onready var resume_button = $PausePanel/VBoxContainer/ResumeButton
@onready var save_button = $PausePanel/VBoxContainer/SaveButton
@onready var load_button = $PausePanel/VBoxContainer/LoadButton
@onready var settings_button = $PausePanel/VBoxContainer/SettingsButton
@onready var main_menu_button = $PausePanel/VBoxContainer/MainMenuButton
@onready var title_label = $PausePanel/VBoxContainer/TitleLabel

var is_paused: bool = false
var audio_manager
var settings_menu
var game_manager
var keyboard_shortcuts_manager
var ui_theme_manager

func _ready():
	resume_button.pressed.connect(_on_resume_pressed)
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	for button in [resume_button, save_button, load_button, settings_button, main_menu_button]:
		button.mouse_entered.connect(_on_button_hover)
	
	# Add tooltips
	resume_button.tooltip_text = "Resume the game"
	save_button.tooltip_text = "Save your current progress as 'quicksave'"
	load_button.tooltip_text = "Load the 'quicksave' game"
	settings_button.tooltip_text = "Open settings menu"
	main_menu_button.tooltip_text = "Return to main menu (progress will be lost if not saved)"
	
	hide_menu()
	
	await get_tree().process_frame
	audio_manager = get_node_or_null("../AudioManager")
	game_manager = get_node_or_null("../GameManager")
	keyboard_shortcuts_manager = get_node_or_null("../KeyboardShortcutsManager")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	
	# Add keyboard shortcuts to buttons
	if keyboard_shortcuts_manager:
		keyboard_shortcuts_manager.add_shortcut_to_button(save_button, "quick_save")
		keyboard_shortcuts_manager.add_shortcut_to_button(load_button, "quick_load")
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func _scale_ui():
	if ui_theme_manager:
		var viewport_size = get_viewport().get_visible_rect().size
		ui_theme_manager.update_viewport_scale(viewport_size)
		
		var title_font_size = ui_theme_manager.get_scaled_font_size(32)
		var button_font_size = ui_theme_manager.get_scaled_font_size(20)
		
		title_label.add_theme_font_size_override("font_size", title_font_size)
		resume_button.add_theme_font_size_override("font_size", button_font_size)
		save_button.add_theme_font_size_override("font_size", button_font_size)
		load_button.add_theme_font_size_override("font_size", button_font_size)
		settings_button.add_theme_font_size_override("font_size", button_font_size)
		main_menu_button.add_theme_font_size_override("font_size", button_font_size)

func set_settings_menu(menu):
	settings_menu = menu

func _input(event):
	if event.is_action_pressed("toggle_pause"):
		if settings_menu and settings_menu.visible:
			settings_menu.hide()
		else:
			toggle_pause()
	elif is_paused:
		# Handle shortcuts when paused
		if event.is_action_pressed("quick_save"):
			get_viewport().set_input_as_handled()
			_on_save_pressed()
		elif event.is_action_pressed("quick_load"):
			get_viewport().set_input_as_handled()
			_on_load_pressed()

func toggle_pause():
	if is_paused:
		resume_game()
	else:
		pause_game()

func pause_game():
	is_paused = true
	get_tree().paused = true
	show_menu()

func resume_game():
	is_paused = false
	get_tree().paused = false
	hide_menu()

func show_menu():
	pause_panel.visible = true

func hide_menu():
	pause_panel.visible = false

func _on_button_hover():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_HOVER)

func _on_resume_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	resume_pressed.emit()
	resume_game()

func _on_save_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	save_pressed.emit()
	
	if game_manager:
		var save_name = "quicksave"
		var success = game_manager.save_game(save_name)
		if success:
			print("Game saved successfully as: ", save_name)
		else:
			print("Failed to save game")
	else:
		print("Game manager not available")

func _on_load_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	load_pressed.emit()
	
	if game_manager:
		var save_name = "quicksave"
		var success = game_manager.load_game(save_name)
		if success:
			print("Game loaded successfully from: ", save_name)
			resume_game()
		else:
			print("Failed to load game")
	else:
		print("Game manager not available")

func _on_settings_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	settings_pressed.emit()
	
	if settings_menu:
		settings_menu.show()
	else:
		print("Settings not yet implemented")

func _on_main_menu_pressed():
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.BUTTON_CLICK)
	main_menu_pressed.emit()
	resume_game()
