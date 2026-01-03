extends Node

# UI Theme Manager
# Provides consistent styling across all three game stages

signal theme_changed(stage: int)

var current_stage: int = 0
var accessibility_manager = null
var viewport_scale_factor: float = 1.0

# Global UI scale multiplier - increase this to make everything bigger
const UI_SCALE_MULTIPLIER: float = 3.0

# Base viewport size for scaling calculations
const BASE_VIEWPORT_SIZE = Vector2(1920, 1080)

# Stage-specific color schemes
const STAGE_COLORS = {
	0: {  # Genesis - Natural, earthy tones
		"primary": Color(0.4, 0.6, 0.3),      # Forest green
		"secondary": Color(0.7, 0.5, 0.3),    # Earth brown
		"accent": Color(0.9, 0.7, 0.4),       # Golden yellow
		"background": Color(0.15, 0.12, 0.1), # Dark earth
		"text": Color(0.95, 0.95, 0.9),       # Cream white
		"text_dim": Color(0.7, 0.7, 0.65)     # Dim cream
	},
	1: {  # Colonial - Muted, oppressed tones
		"primary": Color(0.3, 0.3, 0.4),      # Muted blue-gray
		"secondary": Color(0.4, 0.35, 0.35),  # Dusty red-brown
		"accent": Color(0.6, 0.5, 0.3),       # Faded gold
		"background": Color(0.12, 0.12, 0.15),# Dark gray
		"text": Color(0.85, 0.85, 0.85),      # Light gray
		"text_dim": Color(0.6, 0.6, 0.6)      # Dim gray
	},
	2: {  # Liberation - Vibrant, hopeful tones
		"primary": Color(0.5, 0.3, 0.7),      # Royal purple
		"secondary": Color(0.9, 0.4, 0.2),    # Warm orange
		"accent": Color(1.0, 0.8, 0.3),       # Bright gold
		"background": Color(0.1, 0.08, 0.15), # Deep purple-black
		"text": Color(1.0, 1.0, 1.0),         # Pure white
		"text_dim": Color(0.75, 0.75, 0.8)    # Light purple-gray
	}
}

# Resource-specific colors
const RESOURCE_COLORS = {
	"food": Color(0.8, 0.6, 0.3),      # Orange-brown
	"morale": Color(0.4, 0.7, 0.9),    # Sky blue
	"education": Color(0.7, 0.5, 0.9), # Purple
	"identity": Color(0.9, 0.7, 0.4),  # Gold
	"population": Color(0.6, 0.8, 0.5) # Green
}

# Status colors
const STATUS_COLORS = {
	"good": Color(0.3, 0.8, 0.3),    # Green
	"warning": Color(0.9, 0.7, 0.2), # Yellow
	"danger": Color(0.9, 0.2, 0.2),  # Red
	"neutral": Color(0.6, 0.6, 0.6)  # Gray
}

# Font sizes
const FONT_SIZES = {
	"title": 32,
	"heading": 24,
	"subheading": 18,
	"normal": 14,
	"small": 12,
	"tiny": 10
}

# Spacing constants
const SPACING = {
	"margin": 20,
	"padding": 10,
	"gap": 8,
	"small_gap": 4
}

# Icon sizes
const ICON_SIZES = {
	"small": 16,
	"medium": 24,
	"large": 32,
	"xlarge": 48
}

# Button style definitions
const BUTTON_STYLES = {
	"primary": {
		"normal_color": Color(0.3, 0.5, 0.7),
		"hover_color": Color(0.4, 0.6, 0.8),
		"pressed_color": Color(0.2, 0.4, 0.6),
		"font_color": Color(1.0, 1.0, 1.0)
	},
	"secondary": {
		"normal_color": Color(0.4, 0.4, 0.4),
		"hover_color": Color(0.5, 0.5, 0.5),
		"pressed_color": Color(0.3, 0.3, 0.3),
		"font_color": Color(1.0, 1.0, 1.0)
	},
	"danger": {
		"normal_color": Color(0.7, 0.2, 0.2),
		"hover_color": Color(0.8, 0.3, 0.3),
		"pressed_color": Color(0.6, 0.1, 0.1),
		"font_color": Color(1.0, 1.0, 1.0)
	},
	"success": {
		"normal_color": Color(0.2, 0.7, 0.2),
		"hover_color": Color(0.3, 0.8, 0.3),
		"pressed_color": Color(0.1, 0.6, 0.1),
		"font_color": Color(1.0, 1.0, 1.0)
	}
}

# Panel style definitions
const PANEL_STYLES = {
	"main": {
		"bg_color": Color(0.1, 0.1, 0.12, 0.95),
		"border_color": Color(0.3, 0.3, 0.35),
		"border_width": 2
	},
	"dialog": {
		"bg_color": Color(0.08, 0.08, 0.1, 0.98),
		"border_color": Color(0.5, 0.5, 0.6),
		"border_width": 3
	},
	"hud": {
		"bg_color": Color(0.05, 0.05, 0.08, 0.9),
		"border_color": Color(0.2, 0.2, 0.25),
		"border_width": 1
	}
}

func _ready():
	print("UI Theme Manager initialized")

func calculate_viewport_scale(viewport_size: Vector2) -> float:
	"""Calculate scale factor based on viewport size"""
	return min(viewport_size.x / BASE_VIEWPORT_SIZE.x, viewport_size.y / BASE_VIEWPORT_SIZE.y)

func update_viewport_scale(viewport_size: Vector2):
	"""Update the viewport scale factor"""
	var new_scale = calculate_viewport_scale(viewport_size)
	if abs(new_scale - viewport_scale_factor) > 0.01:  # Only update if significantly different
		viewport_scale_factor = new_scale
		theme_changed.emit(current_stage)

func set_accessibility_manager(manager):
	"""Set reference to accessibility manager"""
	accessibility_manager = manager
	if accessibility_manager:
		accessibility_manager.accessibility_changed.connect(_on_accessibility_changed)

func _on_accessibility_changed(settings: Dictionary):
	"""Handle accessibility settings changes"""
	print("Accessibility changed, refreshing UI theme")
	theme_changed.emit(current_stage)

func get_stage_colors(stage: int) -> Dictionary:
	"""Get color scheme for a specific stage"""
	if STAGE_COLORS.has(stage):
		return STAGE_COLORS[stage]
	return STAGE_COLORS[0]  # Default to stage 0

func get_font_size(size_name: String) -> int:
	"""Get font size by name"""
	var base_size = FONT_SIZES.get(size_name, FONT_SIZES.normal)
	
	# Apply viewport scaling and UI scale multiplier
	var scaled_size = int(base_size * viewport_scale_factor * UI_SCALE_MULTIPLIER)
	
	# Apply accessibility text scaling
	if accessibility_manager:
		return accessibility_manager.get_scaled_font_size(scaled_size)
	
	return scaled_size

func get_scaled_font_size(base_size: int) -> int:
	"""Get a scaled font size from a custom base size"""
	var scaled_size = int(base_size * viewport_scale_factor * UI_SCALE_MULTIPLIER)
	
	# Apply accessibility text scaling
	if accessibility_manager:
		return accessibility_manager.get_scaled_font_size(scaled_size)
	
	return scaled_size

func get_spacing(spacing_name: String) -> int:
	"""Get spacing value by name"""
	return SPACING.get(spacing_name, SPACING.gap)

func get_icon_size(size_name: String) -> int:
	"""Get icon size by name"""
	return ICON_SIZES.get(size_name, ICON_SIZES.medium)

func get_button_style(style_name: String) -> Dictionary:
	"""Get button style definition"""
	return BUTTON_STYLES.get(style_name, BUTTON_STYLES.primary)

func get_panel_style(style_name: String) -> Dictionary:
	"""Get panel style definition"""
	return PANEL_STYLES.get(style_name, PANEL_STYLES.main)

func get_resource_color(resource_name: String) -> Color:
	"""Get color for a specific resource type"""
	var default_color = RESOURCE_COLORS.get(resource_name, Color.WHITE)
	
	# Apply accessibility adjustments
	if accessibility_manager:
		return accessibility_manager.get_accessible_color(resource_name, default_color)
	
	return default_color

func get_status_color(status: String) -> Color:
	"""Get color for a status indicator"""
	var default_color = STATUS_COLORS.get(status, STATUS_COLORS.neutral)
	
	# Apply accessibility adjustments
	if accessibility_manager:
		return accessibility_manager.get_accessible_color(status, default_color)
	
	return default_color

func set_current_stage(stage: int):
	"""Set the current game stage and emit theme changed signal"""
	if stage != current_stage:
		current_stage = stage
		theme_changed.emit(stage)
		print("Theme changed to stage %d" % stage)

func get_current_theme() -> Dictionary:
	"""Get complete theme for current stage"""
	return {
		"stage": current_stage,
		"colors": get_stage_colors(current_stage),
		"fonts": FONT_SIZES,
		"spacing": SPACING,
		"icons": ICON_SIZES,
		"resources": RESOURCE_COLORS,
		"status": STATUS_COLORS
	}

func apply_panel_style(panel: Panel, style_name: String = "main"):
	"""Apply a panel style to a Panel node"""
	var style = get_panel_style(style_name)
	
	# Create a StyleBoxFlat
	var stylebox = StyleBoxFlat.new()
	stylebox.bg_color = style.bg_color
	stylebox.border_color = style.border_color
	stylebox.border_width_left = style.border_width
	stylebox.border_width_right = style.border_width
	stylebox.border_width_top = style.border_width
	stylebox.border_width_bottom = style.border_width
	stylebox.corner_radius_top_left = 4
	stylebox.corner_radius_top_right = 4
	stylebox.corner_radius_bottom_left = 4
	stylebox.corner_radius_bottom_right = 4
	
	panel.add_theme_stylebox_override("panel", stylebox)

func apply_button_style(button: Button, style_name: String = "primary"):
	"""Apply a button style to a Button node"""
	var style = get_button_style(style_name)
	
	# Normal state
	var normal_stylebox = StyleBoxFlat.new()
	normal_stylebox.bg_color = style.normal_color
	normal_stylebox.corner_radius_top_left = 4
	normal_stylebox.corner_radius_top_right = 4
	normal_stylebox.corner_radius_bottom_left = 4
	normal_stylebox.corner_radius_bottom_right = 4
	normal_stylebox.content_margin_left = SPACING.padding
	normal_stylebox.content_margin_right = SPACING.padding
	normal_stylebox.content_margin_top = SPACING.small_gap
	normal_stylebox.content_margin_bottom = SPACING.small_gap
	
	# Hover state
	var hover_stylebox = normal_stylebox.duplicate()
	hover_stylebox.bg_color = style.hover_color
	
	# Pressed state
	var pressed_stylebox = normal_stylebox.duplicate()
	pressed_stylebox.bg_color = style.pressed_color
	
	button.add_theme_stylebox_override("normal", normal_stylebox)
	button.add_theme_stylebox_override("hover", hover_stylebox)
	button.add_theme_stylebox_override("pressed", pressed_stylebox)
	button.add_theme_color_override("font_color", style.font_color)
	
	# Apply scaled font size
	var button_font_size = get_font_size("normal")  # Use "normal" size for buttons
	button.add_theme_font_size_override("font_size", button_font_size)

func apply_label_font_size(label: Label, size_name: String = "normal"):
	"""Apply font size to a Label node"""
	var size = get_font_size(size_name)
	label.add_theme_font_size_override("font_size", size)

func apply_stage_colors_to_control(control: Control):
	"""Apply current stage colors to a control"""
	var colors = get_stage_colors(current_stage)
	
	if control is Label:
		control.add_theme_color_override("font_color", colors.text)
	elif control is Button:
		# Apply primary button style with stage colors
		var style = get_button_style("primary")
		style.normal_color = colors.primary
		style.hover_color = colors.accent
		style.pressed_color = colors.secondary
		apply_button_style(control, "primary")

func get_color_for_value(value: float, max_value: float = 100.0) -> Color:
	"""Get color based on value (good/warning/danger)"""
	var percentage = (value / max_value) * 100.0
	
	if percentage >= 70.0:
		return get_status_color("good")
	elif percentage >= 40.0:
		return get_status_color("warning")
	else:
		return get_status_color("danger")

func create_themed_panel(style_name: String = "main") -> Panel:
	"""Create a new Panel with theme applied"""
	var panel = Panel.new()
	apply_panel_style(panel, style_name)
	return panel

func create_themed_button(text: String, style_name: String = "primary") -> Button:
	"""Create a new Button with theme applied"""
	var button = Button.new()
	button.text = text
	apply_button_style(button, style_name)
	return button

func create_themed_label(text: String, size_name: String = "normal") -> Label:
	"""Create a new Label with theme applied"""
	var label = Label.new()
	label.text = text
	apply_label_font_size(label, size_name)
	
	var colors = get_stage_colors(current_stage)
	label.add_theme_color_override("font_color", colors.text)
	
	return label
