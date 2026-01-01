extends VBoxContainer

# Expandable Label Component
# Shows truncated text with "Show More" / "Show Less" button

signal expanded
signal collapsed

@export var max_lines_collapsed: int = 3
@export var full_text: String = ""
@export var show_more_text: String = "Show More..."
@export var show_less_text: String = "Show Less"

var is_expanded: bool = false
var text_label: Label
var toggle_button: Button

func _ready():
	_create_ui()
	if not full_text.is_empty():
		set_text(full_text)

func _create_ui():
	# Create text label
	text_label = Label.new()
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_label.clip_text = false
	add_child(text_label)
	
	# Create toggle button
	toggle_button = Button.new()
	toggle_button.text = show_more_text
	toggle_button.flat = true
	toggle_button.pressed.connect(_on_toggle_pressed)
	add_child(toggle_button)
	toggle_button.visible = false  # Hidden until text is set

func set_text(text: String):
	"""Set the full text and update display"""
	full_text = text
	_update_display()

func get_text() -> String:
	"""Get the full text"""
	return full_text

func _update_display():
	if full_text.is_empty():
		text_label.text = ""
		toggle_button.visible = false
		return
	
	# Count lines in full text
	var lines = full_text.split("\n")
	var needs_expansion = lines.size() > max_lines_collapsed
	
	if is_expanded or not needs_expansion:
		# Show full text
		text_label.text = full_text
		text_label.max_lines_visible = 0  # Show all lines
		toggle_button.text = show_less_text
		toggle_button.visible = needs_expansion
	else:
		# Show truncated text
		var truncated_lines = []
		for i in range(min(max_lines_collapsed, lines.size())):
			truncated_lines.append(lines[i])
		text_label.text = "\n".join(truncated_lines)
		text_label.max_lines_visible = max_lines_collapsed
		toggle_button.text = show_more_text
		toggle_button.visible = true

func _on_toggle_pressed():
	is_expanded = not is_expanded
	_update_display()
	
	if is_expanded:
		expanded.emit()
	else:
		collapsed.emit()

func set_expanded(expanded_state: bool):
	"""Set expansion state"""
	if is_expanded != expanded_state:
		var previous_state = is_expanded
		is_expanded = expanded_state
		_update_display()
		
		# Emit signals
		if is_expanded and not previous_state:
			expanded.emit()
		elif not is_expanded and previous_state:
			collapsed.emit()

func set_max_lines_collapsed(lines: int):
	"""Set maximum lines to show when collapsed"""
	max_lines_collapsed = lines
	_update_display()

func apply_theme(font_size: int, color: Color = Color.WHITE):
	"""Apply theme to text label"""
	if text_label:
		text_label.add_theme_font_size_override("font_size", font_size)
		text_label.add_theme_color_override("font_color", color)
	if toggle_button:
		toggle_button.add_theme_font_size_override("font_size", int(font_size * 0.9))
