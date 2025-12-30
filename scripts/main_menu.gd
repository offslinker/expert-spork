extends Control

signal start_game_pressed
signal load_game_pressed
signal quit_game_pressed

@onready var start_button = $VBoxContainer/StartButton
@onready var load_button = $VBoxContainer/LoadButton
@onready var quit_button = $VBoxContainer/QuitButton

func _ready():
	start_button.pressed.connect(_on_start_pressed)
	load_button.pressed.connect(_on_load_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_start_pressed():
	start_game_pressed.emit()

func _on_load_pressed():
	load_game_pressed.emit()

func _on_quit_pressed():
	quit_game_pressed.emit()
