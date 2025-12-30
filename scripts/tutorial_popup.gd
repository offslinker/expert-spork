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
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func _scale_ui():
	var viewport_size = get_viewport_rect().size
	var base_size = Vector2(1920, 1080)
	var scale_factor = min(viewport_size.x / base_size.x, viewport_size.y / base_size.y)
	
	var title_font_size = int(24 * scale_factor)
	var content_font_size = int(18 * scale_factor)
	var button_font_size = int(18 * scale_factor)
	
	title_label.add_theme_font_size_override("font_size", title_font_size)
	content_label.add_theme_font_size_override("font_size", content_font_size)
	got_it_button.add_theme_font_size_override("font_size", button_font_size)
	dont_show_button.add_theme_font_size_override("font_size", button_font_size)
	close_button.add_theme_font_size_override("font_size", button_font_size)

func _unhandled_input(event):
	if not visible:
		return
	
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_on_got_it_pressed()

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
