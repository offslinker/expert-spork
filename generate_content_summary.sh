#!/usr/bin/env bash

# Content Summary Generator Script
# Generates comprehensive summaries of all game content including mods

set -e

PROJECT_PATH="/Users/oleksandr.slynko/personal/rebelrebel"
GODOT_BIN="godot"
OUTPUT_DIR="$PROJECT_PATH/content_summaries"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

echo "================================================"
echo "Rebel Rebel - Content Summary Generator"
echo "================================================"
echo ""

# Create a temporary Godot script to run the summary generator
TEMP_SCRIPT="$PROJECT_PATH/.godot/temp_summary_script.gd"

cat > "$TEMP_SCRIPT" << 'EOF'
extends SceneTree

func _init():
	print("Loading game systems...")
	
	# Load the required systems
	var modding_system = load("res://scripts/modding_system.gd").new()
	var mod_loader = load("res://scripts/mod_loader.gd").new()
	var data_loader = load("res://scripts/data_loader.gd").new()
	var summary_generator = load("res://scripts/content_summary_generator.gd").new()
	
	# Setup systems
	mod_loader.setup(modding_system, data_loader)
	data_loader.set_modding_system(modding_system)
	summary_generator.setup(modding_system, data_loader)
	
	# Load all data
	print("Loading mods...")
	mod_loader.discover_and_load_mods()
	
	print("Loading core data...")
	data_loader.load_all_data()
	
	print("\nGenerating summaries...\n")
	
	# Generate summaries in different formats
	var timestamp = Time.get_datetime_string_from_system().replace(":", "-")
	var base_path = "user://content_summaries/"
	
	# Ensure directory exists
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("content_summaries"):
		dir.make_dir("content_summaries")
	
	# Generate text summary
	var text_path = base_path + "content_summary_%s.txt" % timestamp
	summary_generator.save_summary_to_file(text_path, "text")
	print("✓ Text summary saved")
	
	# Generate markdown summary
	var md_path = base_path + "content_summary_%s.md" % timestamp
	summary_generator.save_summary_to_file(md_path, "markdown")
	print("✓ Markdown summary saved")
	
	# Generate JSON summary
	var json_path = base_path + "content_summary_%s.json" % timestamp
	summary_generator.save_summary_to_file(json_path, "json")
	print("✓ JSON summary saved")
	
	print("\n================================================")
	print("Summary generation complete!")
	print("Files saved to: %s" % ProjectSettings.globalize_path(base_path))
	print("================================================")
	
	# Also print to console
	print("\n--- CONSOLE OUTPUT ---\n")
	summary_generator.print_summary()
	
	quit()
EOF

echo "Running content summary generator..."
echo ""

$GODOT_BIN --headless --path "$PROJECT_PATH" --script "$TEMP_SCRIPT"

echo ""
echo "Summary files location:"
echo "  Local: $OUTPUT_DIR"
echo "  Godot user:// path: $(godot --headless --path "$PROJECT_PATH" --quit 2>&1 | grep "User data" | sed 's/.*: //')/content_summaries/"
echo ""
echo "================================================"

# Clean up temp script
rm -f "$TEMP_SCRIPT"
