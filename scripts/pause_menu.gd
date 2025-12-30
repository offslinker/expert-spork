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

var is_paused: bool = false

func _ready():
	resume_button.pressed.connect(_on_resume_pressed)
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	hide_menu()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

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

func _on_resume_pressed():
	resume_pressed.emit()
	resume_game()

func _on_save_pressed():
	save_pressed.emit()
	print("Save game not yet implemented")

func _on_load_pressed():
	load_pressed.emit()
	print("Load game not yet implemented")

func _on_settings_pressed():
	settings_pressed.emit()
	print("Settings not yet implemented")

func _on_main_menu_pressed():
	main_menu_pressed.emit()
	resume_game()
