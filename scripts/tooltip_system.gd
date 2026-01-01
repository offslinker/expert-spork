extends Node

# Tooltip System Manager
# Ensures all interactive elements have helpful tooltips

signal tooltip_shown(text: String)
signal tooltip_hidden

# Default tooltips for common UI elements
var default_tooltips: Dictionary = {
	# Common button names
	"OK": "Confirm and close",
	"Cancel": "Cancel and close without saving",
	"Close": "Close this window",
	"Apply": "Apply changes",
	"Save": "Save current state",
	"Load": "Load saved state",
	"Delete": "Delete selected item",
	"Confirm": "Confirm action",
	"Back": "Go back",
	"Next": "Continue to next step",
	"Skip": "Skip this step",
	"Help": "Show help information",
	"Settings": "Open settings",
	
	# Game-specific
	"End Turn": "End the current turn and advance the game",
	"Start Game": "Begin a new game",
	"Continue": "Continue from last save",
	"Quit": "Exit the game",
	"Resume": "Resume the game",
	"Pause": "Pause the game",
	"Main Menu": "Return to main menu",
	"Restart": "Restart current game",
}

# Enhanced tooltip mode (show more details)
var enhanced_mode: bool = false

func _ready():
	print("Tooltip System Manager initialized")

func ensure_tooltip(control: Control, custom_tooltip: String = ""):
	"""Ensure a control has a tooltip, add default if missing"""
	if not control:
		return
	
	# If already has tooltip, keep it
	if not control.tooltip_text.is_empty():
		return
	
	# If custom tooltip provided, use it
	if not custom_tooltip.is_empty():
		control.tooltip_text = custom_tooltip
		return
	
	# Try to infer tooltip from button text
	if control is Button:
		var button_text = control.text
		if default_tooltips.has(button_text):
			control.tooltip_text = default_tooltips[button_text]
		else:
			# Create basic tooltip from button text
			control.tooltip_text = "Click to: " + button_text.to_lower()

func add_detailed_tooltip(control: Control, short_text: String, detailed_text: String):
	"""Add tooltip with short and detailed versions"""
	if not control:
		return
	
	control.tooltip_text = short_text
	control.set_meta("detailed_tooltip", detailed_text)

func get_detailed_tooltip(control: Control) -> String:
	"""Get detailed tooltip if available"""
	if not control:
		return ""
	
	if control.has_meta("detailed_tooltip"):
		return control.get_meta("detailed_tooltip")
	
	return control.tooltip_text

func scan_and_add_tooltips(node: Node):
	"""Recursively scan node tree and add tooltips to controls without them"""
	if node is Control:
		ensure_tooltip(node)
	
	for child in node.get_children():
		scan_and_add_tooltips(child)

func set_enhanced_mode(enabled: bool):
	"""Toggle enhanced tooltip mode (show more details)"""
	enhanced_mode = enabled

func create_contextual_tooltip(control: Control, context: String):
	"""Create a contextual tooltip based on game state"""
	if not control:
		return
	
	# This can be expanded to generate dynamic tooltips based on game state
	var base_tooltip = control.tooltip_text
	if base_tooltip.is_empty():
		ensure_tooltip(control)
		base_tooltip = control.tooltip_text
	
	if enhanced_mode and not context.is_empty():
		control.tooltip_text = base_tooltip + "\n\n" + context

func register_custom_tooltip(button_text: String, tooltip: String):
	"""Register a custom tooltip for a button text"""
	default_tooltips[button_text] = tooltip

func get_tooltip_for_action(action_name: String, action_description: String, costs: Dictionary = {}) -> String:
	"""Generate comprehensive tooltip for an action"""
	var tooltip = action_description
	
	if not costs.is_empty():
		tooltip += "\n\nCosts:"
		for resource in costs:
			tooltip += "\n  • %s: %d" % [resource.capitalize(), costs[resource]]
	
	return tooltip

func add_keyboard_shortcut_to_tooltip(control: Control, shortcut: String):
	"""Add keyboard shortcut information to existing tooltip"""
	if not control:
		return
	
	var current_tooltip = control.tooltip_text
	if current_tooltip.is_empty():
		ensure_tooltip(control)
		current_tooltip = control.tooltip_text
	
	if not shortcut.is_empty():
		control.tooltip_text = current_tooltip + "\n\nShortcut: " + shortcut
