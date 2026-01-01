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
var expandable_content: Node = null

func _ready():
	got_it_button.pressed.connect(_on_got_it_pressed)
	dont_show_button.pressed.connect(_on_dont_show_pressed)
	close_button.pressed.connect(_on_close_pressed)
	hide()
	
	_setup_expandable_content()
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func _setup_expandable_content():
	"""Replace scroll container with expandable label"""
	if not content_label:
		return
	
	# Find the scroll container
	var scroll_container = content_label.get_parent()
	if not scroll_container:
		return
	
	# Create expandable label
	var ExpandableLabel = load("res://scripts/expandable_label.gd")
	expandable_content = ExpandableLabel.new()
	expandable_content.max_lines_collapsed = 10  # Tutorials can be longer
	expandable_content.show_more_text = "[Show More]"
	expandable_content.show_less_text = "[Show Less]"
	
	# Get parent and index of scroll container
	var parent = scroll_container.get_parent()
	var index = scroll_container.get_index()
	
	# Remove scroll container and add expandable
	parent.remove_child(scroll_container)
	parent.add_child(expandable_content)
	parent.move_child(expandable_content, index)
	
	# Free the scroll container
	scroll_container.queue_free()

func _scale_ui():
	var viewport_size = get_viewport_rect().size
	var base_size = Vector2(1920, 1080)
	var scale_factor = min(viewport_size.x / base_size.x, viewport_size.y / base_size.y)
	
	var title_font_size = int(24 * scale_factor)
	var content_font_size = int(18 * scale_factor)
	var button_font_size = int(18 * scale_factor)
	
	title_label.add_theme_font_size_override("font_size", title_font_size)
	got_it_button.add_theme_font_size_override("font_size", button_font_size)
	dont_show_button.add_theme_font_size_override("font_size", button_font_size)
	close_button.add_theme_font_size_override("font_size", button_font_size)
	
	# Scale expandable content if it exists
	if expandable_content:
		expandable_content.apply_theme(content_font_size)
	elif content_label:
		content_label.add_theme_font_size_override("font_size", content_font_size)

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
	
	if expandable_content:
		expandable_content.set_text(tutorial.content)
	elif content_label:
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
