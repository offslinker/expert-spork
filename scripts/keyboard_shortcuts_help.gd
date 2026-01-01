extends Control

# Keyboard Shortcuts Help Popup
# Displays all available keyboard shortcuts

signal help_dismissed

@onready var panel = $PanelContainer if has_node("PanelContainer") else null
@onready var title_label = $PanelContainer/VBoxContainer/TitleLabel if has_node("PanelContainer/VBoxContainer/TitleLabel") else null
@onready var help_text_label = $PanelContainer/VBoxContainer/ScrollContainer/HelpTextLabel if has_node("PanelContainer/VBoxContainer/ScrollContainer/HelpTextLabel") else null
@onready var close_button = $PanelContainer/VBoxContainer/ButtonsContainer/CloseButton if has_node("PanelContainer/VBoxContainer/ButtonsContainer/CloseButton") else null

var keyboard_shortcuts_manager

func _ready():
	# Create UI if nodes don't exist
	if not panel:
		_create_ui()
	
	if close_button:
		close_button.pressed.connect(_on_close_pressed)
	
	hide()
	
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)
	
	# Get shortcuts manager
	await get_tree().process_frame
	keyboard_shortcuts_manager = get_node_or_null("../KeyboardShortcutsManager")

func _create_ui():
	"""Create UI elements programmatically if scene doesn't have them"""
	panel = PanelContainer.new()
	add_child(panel)
	
	var vbox = VBoxContainer.new()
	panel.add_child(vbox)
	
	title_label = Label.new()
	title_label.text = "Keyboard Shortcuts"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, 400)
	vbox.add_child(scroll)
	
	help_text_label = Label.new()
	help_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	scroll.add_child(help_text_label)
	
	var buttons_container = HBoxContainer.new()
	buttons_container.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(buttons_container)
	
	close_button = Button.new()
	close_button.text = "Close [Esc]"
	close_button.pressed.connect(_on_close_pressed)
	buttons_container.add_child(close_button)
	
	# Center the panel
	panel.set_anchors_preset(Control.PRESET_CENTER)

func _scale_ui():
	var viewport_size = get_viewport_rect().size
	var base_size = Vector2(1920, 1080)
	var scale_factor = min(viewport_size.x / base_size.x, viewport_size.y / base_size.y)
	
	if title_label:
		var title_font_size = int(24 * scale_factor)
		title_label.add_theme_font_size_override("font_size", title_font_size)
	
	if help_text_label:
		var content_font_size = int(16 * scale_factor)
		help_text_label.add_theme_font_size_override("font_size", content_font_size)
	
	if close_button:
		var button_font_size = int(18 * scale_factor)
		close_button.add_theme_font_size_override("font_size", button_font_size)

func _unhandled_input(event):
	if not visible:
		if event.is_action_pressed("show_help"):
			get_viewport().set_input_as_handled()
			show_help()
	else:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("show_help"):
			get_viewport().set_input_as_handled()
			_on_close_pressed()

func show_help():
	"""Display the help popup with all shortcuts"""
	if keyboard_shortcuts_manager:
		var help_text = keyboard_shortcuts_manager.generate_help_text()
		if help_text_label:
			help_text_label.text = help_text
	else:
		if help_text_label:
			help_text_label.text = "Keyboard shortcuts manager not available."
	
	show()

func _on_close_pressed():
	help_dismissed.emit()
	hide()
