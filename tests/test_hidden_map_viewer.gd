extends Node

# Test script for Hidden Empire Map Viewer
# Tests border visualization and empire relations tracking

var hidden_map_viewer = null
var empire_ai = null

func _ready():
	print("=== Testing Hidden Empire Map Viewer ===")
	
	# Load the systems
	var EmpireAI = load("res://scripts/empire_ai.gd")
	var HiddenMapViewer = load("res://scripts/hidden_map_viewer.gd")
	
	empire_ai = EmpireAI.new()
	add_child(empire_ai)
	
	hidden_map_viewer = HiddenMapViewer.new()
	add_child(hidden_map_viewer)
	
	test_empire_creation()
	test_border_detection()
	test_territory_revelation()
	test_relations_tracking()
	test_war_visualization()
	
	print("=== All Hidden Map Viewer Tests Passed ===")
	get_tree().quit()

func test_empire_creation():
	print("\n[TEST] Empire Creation and Initial Borders")
	
	# Create test empires
	var empire1 = empire_ai.create_empire(
		"test_empire_1",
		"Test Empire 1",
		0.7,
		0.5,
		Vector2i(5, 5)
	)
	
	var empire2 = empire_ai.create_empire(
		"test_empire_2",
		"Test Empire 2",
		0.6,
		0.4,
		Vector2i(15, 5)
	)
	
	assert(empire1 != null, "Empire 1 should be created")
	assert(empire2 != null, "Empire 2 should be created")
	assert(empire1.controlled_tiles.size() > 0, "Empire 1 should control tiles")
	assert(empire2.controlled_tiles.size() > 0, "Empire 2 should control tiles")
	
	print("✓ Empire creation works")

func test_border_detection():
	print("\n[TEST] Border Detection")
	
	# Manually discover an empire
	var empire1 = empire_ai.get_empire("test_empire_1")
	empire1.discovered_by_player = true
	hidden_map_viewer._on_empire_discovered("test_empire_1")
	
	# Check borders were calculated
	var border_info = hidden_map_viewer.get_border_info("test_empire_1")
	assert(border_info.has("border_length"), "Should have border length")
	assert(border_info.border_length > 0, "Should have borders")
	
	print("  Border length: ", border_info.border_length)
	print("✓ Border detection works")

func test_territory_revelation():
	print("\n[TEST] Territory Revelation")
	
	# Check revealed tiles
	var revealed_empires = hidden_map_viewer.get_revealed_empire_ids()
	assert(revealed_empires.size() == 1, "Should have 1 revealed empire")
	assert("test_empire_1" in revealed_empires, "Empire 1 should be revealed")
	
	# Reveal second empire
	var empire2 = empire_ai.get_empire("test_empire_2")
	empire2.discovered_by_player = true
	hidden_map_viewer._on_empire_discovered("test_empire_2")
	
	revealed_empires = hidden_map_viewer.get_revealed_empire_ids()
	assert(revealed_empires.size() == 2, "Should have 2 revealed empires")
	
	print("  Revealed empires: ", revealed_empires.size())
	print("✓ Territory revelation works")

func test_relations_tracking():
	print("\n[TEST] Relations Tracking")
	
	var empire1 = empire_ai.get_empire("test_empire_1")
	var empire2 = empire_ai.get_empire("test_empire_2")
	
	# Set up relations
	empire1.relations["test_empire_2"] = 0.5
	empire2.relations["test_empire_1"] = 0.5
	
	# Toggle relations display
	hidden_map_viewer.set_show_relations(true)
	assert(hidden_map_viewer.show_relations == true, "Relations should be visible")
	
	hidden_map_viewer.set_show_relations(false)
	assert(hidden_map_viewer.show_relations == false, "Relations should be hidden")
	
	print("✓ Relations tracking works")

func test_war_visualization():
	print("\n[TEST] War Visualization")
	
	# Declare war between empires
	empire_ai.declare_war("test_empire_1", "test_empire_2")
	
	# Check war is tracked
	var active_wars = empire_ai.get_active_wars()
	assert(active_wars.size() == 1, "Should have 1 active war")
	
	# Toggle war display
	hidden_map_viewer.set_show_wars(true)
	assert(hidden_map_viewer.show_wars == true, "Wars should be visible")
	
	hidden_map_viewer.set_show_wars(false)
	assert(hidden_map_viewer.show_wars == false, "Wars should be hidden")
	
	# End war
	empire_ai.end_war("test_empire_1", "test_empire_2")
	active_wars = empire_ai.get_active_wars()
	assert(active_wars.size() == 0, "War should be ended")
	
	print("✓ War visualization works")
