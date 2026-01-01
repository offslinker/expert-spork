extends VBoxContainer

# Expandable Container Component
# Replaces ScrollContainer with expandable/collapsible panel

signal expanded
signal collapsed

@export var title: String = "Section"
@export var initially_expanded: bool = true
@export var max_height_collapsed: float = 100.0
@export var animation_duration: float = 0.2

var is_expanded: bool = true
var header_button: Button
var content_container: VBoxContainer
var expand_icon_label: Label

func _ready():
	_create_ui()
	if not initially_expanded:
		_set_expanded(false, false)  # No animation on init

func _create_ui():
	# Create header button
	header_button = Button.new()
	header_button.text = title
	header_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	header_button.pressed.connect(_on_header_pressed)
	add_child(header_button)
	
	# Add expand/collapse indicator
	var hbox = HBoxContainer.new()
	header_button.add_child(hbox)
	
	var title_label = Label.new()
	title_label.text = title
	hbox.add_child(title_label)
	
	expand_icon_label = Label.new()
	expand_icon_label.text = "▼"  # Down arrow when expanded
	expand_icon_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	expand_icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hbox.add_child(expand_icon_label)
	
	# Clear header button text since we use custom layout
	header_button.text = ""
	
	# Create content container
	content_container = VBoxContainer.new()
	content_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(content_container)

func get_content_container() -> VBoxContainer:
	"""Get the container where content should be added"""
	return content_container

func add_content(node: Node):
	"""Add content to the expandable container"""
	if content_container:
		content_container.add_child(node)

func _on_header_pressed():
	toggle_expanded()

func toggle_expanded():
	_set_expanded(not is_expanded, true)

func set_expanded(expanded_state: bool):
	_set_expanded(expanded_state, true)

func _set_expanded(expanded_state: bool, animate: bool):
	is_expanded = expanded_state
	
	if is_expanded:
		expand_icon_label.text = "▼"  # Down arrow
		if animate:
			_animate_expand()
		else:
			content_container.visible = true
			content_container.custom_minimum_size.y = 0
		expanded.emit()
	else:
		expand_icon_label.text = "▶"  # Right arrow
		if animate:
			_animate_collapse()
		else:
			content_container.visible = false
			content_container.custom_minimum_size.y = max_height_collapsed
		collapsed.emit()

func _animate_expand():
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	
	content_container.visible = true
	content_container.custom_minimum_size.y = max_height_collapsed
	
	tween.tween_property(content_container, "custom_minimum_size:y", 0.0, animation_duration)

func _animate_collapse():
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN)
	
	var current_height = content_container.size.y
	tween.tween_property(content_container, "custom_minimum_size:y", max_height_collapsed, animation_duration)
	tween.tween_callback(func(): content_container.visible = false)

func set_title(new_title: String):
	title = new_title
	if header_button and header_button.get_child_count() > 0:
		var hbox = header_button.get_child(0)
		if hbox.get_child_count() > 0:
			hbox.get_child(0).text = new_title
