extends Control

signal tutorial_dismissed

@onready var panel = $PanelContainer
@onready var title_label = $PanelContainer/VBoxContainer/TitleLabel
@onready var content_label = $PanelContainer/VBoxContainer/ScrollContainer/ContentLabel
@onready var got_it_button = $PanelContainer/VBoxContainer/ButtonsContainer/GotItButton
@onready var dont_show_button = $PanelContainer/VBoxContainer/ButtonsContainer/DontShowButton
@onready var close_button = $PanelContainer/VBoxContainer/HeaderContainer/CloseButton

var tutorial_system
var current_tutorial_id: String = ""

func _ready():
	got_it_button.pressed.connect(_on_got_it_pressed)
	dont_show_button.pressed.connect(_on_dont_show_pressed)
	close_button.pressed.connect(_on_close_pressed)
	hide()

func set_tutorial_system(system):
	tutorial_system = system
	if tutorial_system:
		tutorial_system.tutorial_shown.connect(_on_tutorial_shown)

func _on_tutorial_shown(tutorial_id: String):
	if not tutorial_system:
		return
	
	var tutorial = tutorial_system.get_tutorial(tutorial_id)
	if tutorial.is_empty():
		return
	
	current_tutorial_id = tutorial_id
	title_label.text = tutorial.title
	content_label.text = tutorial.content
	
	show()
	panel.visible = true

func _on_got_it_pressed():
	if tutorial_system and not current_tutorial_id.is_empty():
		tutorial_system.complete_tutorial(current_tutorial_id)
	
	tutorial_dismissed.emit()
	hide()
	current_tutorial_id = ""

func _on_dont_show_pressed():
	if tutorial_system:
		tutorial_system.set_tutorials_enabled(false)
		if not current_tutorial_id.is_empty():
			tutorial_system.complete_tutorial(current_tutorial_id)
	
	tutorial_dismissed.emit()
	hide()
	current_tutorial_id = ""

func _on_close_pressed():
	# Same as "Got It!" - close and mark as completed
	if tutorial_system and not current_tutorial_id.is_empty():
		tutorial_system.complete_tutorial(current_tutorial_id)
	
	tutorial_dismissed.emit()
	hide()
	current_tutorial_id = ""
