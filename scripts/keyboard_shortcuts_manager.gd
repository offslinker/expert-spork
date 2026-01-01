extends Node

# Keyboard Shortcuts Manager
# Manages keyboard shortcuts and provides shortcut labels for buttons

signal shortcuts_changed

# Shortcut definitions
var shortcuts: Dictionary = {
	"end_turn": {
		"action": "end_turn",
		"label": "Space",
		"description": "End current turn"
	},
	"quick_save": {
		"action": "quick_save",
		"label": "Ctrl+S",
		"description": "Quick save game"
	},
	"quick_load": {
		"action": "quick_load",
		"label": "Ctrl+L",
		"description": "Quick load game"
	},
	"toggle_pause": {
		"action": "toggle_pause",
		"label": "Esc",
		"description": "Toggle pause menu"
	},
	"show_help": {
		"action": "show_help",
		"label": "H",
		"description": "Show keyboard shortcuts help"
	},
	"action_1": {
		"action": "action_1",
		"label": "1",
		"description": "Quick select action 1"
	},
	"action_2": {
		"action": "action_2",
		"label": "2",
		"description": "Quick select action 2"
	},
	"action_3": {
		"action": "action_3",
		"label": "3",
		"description": "Quick select action 3"
	},
	"action_4": {
		"action": "action_4",
		"label": "4",
		"description": "Quick select action 4"
	},
	"action_5": {
		"action": "action_5",
		"label": "5",
		"description": "Quick select action 5"
	}
}

func _ready():
	print("Keyboard Shortcuts Manager initialized")

func get_shortcut_label(action_name: String) -> String:
	"""Get the display label for a keyboard shortcut"""
	if shortcuts.has(action_name):
		return shortcuts[action_name].label
	return ""

func get_shortcut_description(action_name: String) -> String:
	"""Get the description for a keyboard shortcut"""
	if shortcuts.has(action_name):
		return shortcuts[action_name].description
	return ""

func get_all_shortcuts() -> Dictionary:
	"""Get all keyboard shortcuts"""
	return shortcuts.duplicate()

func add_shortcut_to_button(button: Button, action_name: String, separator: String = " - "):
	"""Add shortcut label to button text"""
	if not button:
		return
	
	var shortcut_label = get_shortcut_label(action_name)
	if shortcut_label.is_empty():
		return
	
	var original_text = button.text
	# Check if shortcut is already in text
	if not original_text.contains("[" + shortcut_label + "]"):
		button.text = original_text + separator + "[" + shortcut_label + "]"

func create_shortcut_label(action_name: String, parent: Control = null) -> Label:
	"""Create a separate label for displaying a shortcut"""
	var label = Label.new()
	var shortcut_text = get_shortcut_label(action_name)
	
	if not shortcut_text.is_empty():
		label.text = "[" + shortcut_text + "]"
		label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 0.8))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		
		if parent:
			parent.add_child(label)
	
	return label

func format_button_with_shortcut(button_text: String, action_name: String) -> String:
	"""Format button text with shortcut appended"""
	var shortcut_label = get_shortcut_label(action_name)
	if shortcut_label.is_empty():
		return button_text
	return button_text + " [" + shortcut_label + "]"

func is_action_just_pressed(action_name: String) -> bool:
	"""Check if action was just pressed"""
	if shortcuts.has(action_name):
		return Input.is_action_just_pressed(shortcuts[action_name].action)
	return false

func generate_help_text() -> String:
	"""Generate formatted help text showing all shortcuts"""
	var help_text = "KEYBOARD SHORTCUTS\n\n"
	
	# Group shortcuts by category
	var game_controls = ["end_turn", "toggle_pause"]
	var file_controls = ["quick_save", "quick_load"]
	var action_controls = ["action_1", "action_2", "action_3", "action_4", "action_5"]
	var other_controls = ["show_help"]
	
	help_text += "Game Controls:\n"
	for action in game_controls:
		if shortcuts.has(action):
			help_text += "  %s - %s\n" % [shortcuts[action].label.rpad(12), shortcuts[action].description]
	
	help_text += "\nFile Operations:\n"
	for action in file_controls:
		if shortcuts.has(action):
			help_text += "  %s - %s\n" % [shortcuts[action].label.rpad(12), shortcuts[action].description]
	
	help_text += "\nQuick Actions:\n"
	for action in action_controls:
		if shortcuts.has(action):
			help_text += "  %s - %s\n" % [shortcuts[action].label.rpad(12), shortcuts[action].description]
	
	help_text += "\nHelp:\n"
	for action in other_controls:
		if shortcuts.has(action):
			help_text += "  %s - %s\n" % [shortcuts[action].label.rpad(12), shortcuts[action].description]
	
	return help_text
