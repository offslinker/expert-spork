extends Node

# Accessibility Manager
# Handles colorblind modes, text scaling, and screen reader support

signal accessibility_changed(settings: Dictionary)
signal text_scale_changed(scale: float)
signal colorblind_mode_changed(mode: String)
signal high_contrast_changed(enabled: bool)

# Colorblind modes
enum ColorblindMode {
	NONE,
	PROTANOPIA,    # Red-blind
	DEUTERANOPIA,  # Green-blind
	TRITANOPIA     # Blue-blind
}

# Current settings
var current_colorblind_mode: ColorblindMode = ColorblindMode.NONE
var text_scale: float = 1.0
var high_contrast_enabled: bool = false
var screen_reader_enabled: bool = false

# Text scale limits
const MIN_TEXT_SCALE = 0.75
const MAX_TEXT_SCALE = 2.0
const SCALE_STEP = 0.25

# Colorblind-safe color palettes
const COLORBLIND_PALETTES = {
	ColorblindMode.NONE: {},  # Use default colors
	
	ColorblindMode.PROTANOPIA: {
		# Red-blind friendly palette
		"good": Color(0.2, 0.6, 0.8),      # Blue instead of green
		"warning": Color(0.9, 0.7, 0.2),   # Keep yellow
		"danger": Color(0.2, 0.2, 0.2),    # Dark gray instead of red
		"food": Color(0.8, 0.7, 0.5),      # Tan
		"morale": Color(0.3, 0.5, 0.9),    # Bright blue
		"education": Color(0.6, 0.4, 0.8), # Purple
		"identity": Color(0.9, 0.8, 0.5),  # Light gold
		"population": Color(0.5, 0.7, 0.6) # Cyan-green
	},
	
	ColorblindMode.DEUTERANOPIA: {
		# Green-blind friendly palette
		"good": Color(0.2, 0.5, 0.9),      # Blue instead of green
		"warning": Color(0.9, 0.6, 0.2),   # Orange
		"danger": Color(0.9, 0.3, 0.5),    # Pink instead of red
		"food": Color(0.8, 0.6, 0.4),      # Orange-brown
		"morale": Color(0.4, 0.6, 0.9),    # Sky blue
		"education": Color(0.7, 0.5, 0.8), # Purple
		"identity": Color(0.9, 0.7, 0.3),  # Gold
		"population": Color(0.5, 0.6, 0.8) # Light blue
	},
	
	ColorblindMode.TRITANOPIA: {
		# Blue-blind friendly palette
		"good": Color(0.2, 0.8, 0.3),      # Keep green
		"warning": Color(0.9, 0.2, 0.2),   # Red instead of yellow
		"danger": Color(0.9, 0.2, 0.5),    # Pink
		"food": Color(0.8, 0.5, 0.3),      # Orange
		"morale": Color(0.3, 0.8, 0.4),    # Green
		"education": Color(0.7, 0.3, 0.5), # Magenta
		"identity": Color(0.9, 0.7, 0.4),  # Gold
		"population": Color(0.5, 0.8, 0.4) # Light green
	}
}

# High contrast color adjustments
const HIGH_CONTRAST_MULTIPLIER = 1.5

func _ready():
	print("Accessibility Manager initialized")
	load_settings()

func load_settings():
	"""Load accessibility settings from config"""
	var config = ConfigFile.new()
	var err = config.load("user://accessibility.cfg")
	
	if err == OK:
		current_colorblind_mode = config.get_value("accessibility", "colorblind_mode", ColorblindMode.NONE)
		text_scale = config.get_value("accessibility", "text_scale", 1.0)
		high_contrast_enabled = config.get_value("accessibility", "high_contrast", false)
		screen_reader_enabled = config.get_value("accessibility", "screen_reader", false)
		
		print("Loaded accessibility settings: colorblind=%d, text_scale=%.2f, high_contrast=%s" % 
			[current_colorblind_mode, text_scale, high_contrast_enabled])
	else:
		print("No accessibility settings found, using defaults")

func reset_to_defaults():
	"""Reset all accessibility settings to defaults without emitting signals"""
	current_colorblind_mode = ColorblindMode.NONE
	text_scale = 1.0
	high_contrast_enabled = false
	screen_reader_enabled = false

func save_settings():
	"""Save accessibility settings to config"""
	var config = ConfigFile.new()
	config.set_value("accessibility", "colorblind_mode", current_colorblind_mode)
	config.set_value("accessibility", "text_scale", text_scale)
	config.set_value("accessibility", "high_contrast", high_contrast_enabled)
	config.set_value("accessibility", "screen_reader", screen_reader_enabled)
	
	var err = config.save("user://accessibility.cfg")
	if err == OK:
		print("Saved accessibility settings")
	else:
		push_error("Failed to save accessibility settings: " + str(err))

func set_colorblind_mode(mode: ColorblindMode):
	"""Set colorblind mode and apply palette"""
	if mode != current_colorblind_mode:
		current_colorblind_mode = mode
		colorblind_mode_changed.emit(get_colorblind_mode_name(mode))
		save_settings()
		_emit_accessibility_changed()
		print("Colorblind mode set to: " + get_colorblind_mode_name(mode))

func get_colorblind_mode() -> ColorblindMode:
	"""Get current colorblind mode"""
	return current_colorblind_mode

func get_colorblind_mode_name(mode: ColorblindMode = current_colorblind_mode) -> String:
	"""Get human-readable name for colorblind mode"""
	match mode:
		ColorblindMode.NONE:
			return "None"
		ColorblindMode.PROTANOPIA:
			return "Protanopia (Red-blind)"
		ColorblindMode.DEUTERANOPIA:
			return "Deuteranopia (Green-blind)"
		ColorblindMode.TRITANOPIA:
			return "Tritanopia (Blue-blind)"
		_:
			return "Unknown"

func get_accessible_color(color_name: String, default_color: Color) -> Color:
	"""Get accessible color based on current colorblind mode"""
	var color = default_color
	
	# Apply colorblind palette if active
	if current_colorblind_mode != ColorblindMode.NONE:
		var palette = COLORBLIND_PALETTES.get(current_colorblind_mode, {})
		if palette.has(color_name):
			color = palette[color_name]
	
	# Apply high contrast if enabled
	if high_contrast_enabled:
		color = _apply_high_contrast(color)
	
	return color

func _apply_high_contrast(color: Color) -> Color:
	"""Apply high contrast adjustments to a color"""
	var luminance = 0.299 * color.r + 0.587 * color.g + 0.114 * color.b
	
	if luminance > 0.5:
		# Bright colors become brighter
		return Color(
			min(color.r * HIGH_CONTRAST_MULTIPLIER, 1.0),
			min(color.g * HIGH_CONTRAST_MULTIPLIER, 1.0),
			min(color.b * HIGH_CONTRAST_MULTIPLIER, 1.0),
			color.a
		)
	else:
		# Dark colors become darker
		return Color(
			color.r / HIGH_CONTRAST_MULTIPLIER,
			color.g / HIGH_CONTRAST_MULTIPLIER,
			color.b / HIGH_CONTRAST_MULTIPLIER,
			color.a
		)

func set_text_scale(scale: float):
	"""Set text scale factor"""
	var clamped_scale = clamp(scale, MIN_TEXT_SCALE, MAX_TEXT_SCALE)
	if clamped_scale != text_scale:
		text_scale = clamped_scale
		text_scale_changed.emit(text_scale)
		save_settings()
		_emit_accessibility_changed()
		print("Text scale set to: %.2f" % text_scale)

func increase_text_scale():
	"""Increase text scale by one step"""
	set_text_scale(text_scale + SCALE_STEP)

func decrease_text_scale():
	"""Decrease text scale by one step"""
	set_text_scale(text_scale - SCALE_STEP)

func reset_text_scale():
	"""Reset text scale to default"""
	set_text_scale(1.0)

func get_text_scale() -> float:
	"""Get current text scale factor"""
	return text_scale

func get_scaled_font_size(base_size: int) -> int:
	"""Get font size scaled by current text scale"""
	return int(base_size * text_scale)

func set_high_contrast(enabled: bool):
	"""Enable or disable high contrast mode"""
	if enabled != high_contrast_enabled:
		high_contrast_enabled = enabled
		high_contrast_changed.emit(enabled)
		save_settings()
		_emit_accessibility_changed()
		print("High contrast mode: " + ("enabled" if enabled else "disabled"))

func is_high_contrast_enabled() -> bool:
	"""Check if high contrast mode is enabled"""
	return high_contrast_enabled

func set_screen_reader_enabled(enabled: bool):
	"""Enable or disable screen reader support"""
	if enabled != screen_reader_enabled:
		screen_reader_enabled = enabled
		save_settings()
		_emit_accessibility_changed()
		print("Screen reader support: " + ("enabled" if enabled else "disabled"))

func is_screen_reader_enabled() -> bool:
	"""Check if screen reader support is enabled"""
	return screen_reader_enabled

func announce_to_screen_reader(text: String):
	"""Announce text to screen reader (if enabled)"""
	if screen_reader_enabled:
		# In Godot 4, we can use TTS (Text-To-Speech)
		# tts_speak(message, voice) - voice is required but can be empty
		if DisplayServer.tts_is_speaking():
			DisplayServer.tts_stop()
		DisplayServer.tts_speak(text, "")
		print("[Screen Reader] " + text)

func get_accessibility_settings() -> Dictionary:
	"""Get all accessibility settings as dictionary"""
	return {
		"colorblind_mode": current_colorblind_mode,
		"colorblind_mode_name": get_colorblind_mode_name(),
		"text_scale": text_scale,
		"high_contrast": high_contrast_enabled,
		"screen_reader": screen_reader_enabled
	}

func apply_to_control(control: Control):
	"""Apply accessibility settings to a control"""
	# Apply text scaling to labels and buttons
	if control is Label or control is Button or control is RichTextLabel:
		_apply_text_scale_to_control(control)
	
	# Recursively apply to children
	for child in control.get_children():
		if child is Control:
			apply_to_control(child)

func _apply_text_scale_to_control(control: Control):
	"""Apply text scaling to a specific control"""
	if control is Label:
		var base_size = control.get_theme_font_size("font_size")
		if base_size == 0:
			base_size = 14  # Default size
		control.add_theme_font_size_override("font_size", get_scaled_font_size(base_size))
	
	elif control is Button:
		var base_size = control.get_theme_font_size("font_size")
		if base_size == 0:
			base_size = 14  # Default size
		control.add_theme_font_size_override("font_size", get_scaled_font_size(base_size))
	
	elif control is RichTextLabel:
		# For RichTextLabel, we need to handle it differently
		# Scale will be applied through theme
		pass

func _emit_accessibility_changed():
	"""Emit accessibility changed signal with current settings"""
	accessibility_changed.emit(get_accessibility_settings())
