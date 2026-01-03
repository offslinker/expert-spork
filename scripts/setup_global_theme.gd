extends Node

# This script creates a global theme with large fonts
# Run once to set up the theme, then can be removed

func _ready():
var theme = Theme.new()

# Set default font size - make it very large
theme.default_font_size = 48

# Set font sizes for specific control types
theme.set_font_size("font_size", "Label", 48)
theme.set_font_size("font_size", "Button", 48)
theme.set_font_size("font_size", "LineEdit", 48)
theme.set_font_size("font_size", "TextEdit", 48)
theme.set_font_size("font_size", "RichTextLabel", 48)
theme.set_font_size("font_size", "LinkButton", 48)
theme.set_font_size("font_size", "CheckBox", 48)
theme.set_font_size("font_size", "CheckButton", 48)
theme.set_font_size("font_size", "OptionButton", 48)

# Save the theme
var error = ResourceSaver.save(theme, "res://default_theme.tres")
if error == OK:
print("Theme saved successfully to res://default_theme.tres")
else:
print("Failed to save theme, error code: ", error)

get_tree().quit()
