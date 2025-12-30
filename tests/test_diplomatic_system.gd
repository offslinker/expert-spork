extends Node

# Test script for Diplomatic and International Support System

var diplomatic_system = null

func _ready():
	print("=== Testing Diplomatic Support System ===")
	
	var DiplomaticSystem = load("res://scripts/diplomatic_system.gd")
	diplomatic_system = DiplomaticSystem.new()
	add_child(diplomatic_system)
	
	test_international_support()
	test_diplomatic_missions()
	test_recognition_system()
	test_sovereignty_tracking()
	test_cultural_achievements()
	test_suppression_events()
	
	print("=== All Diplomatic System Tests Passed ===")
	get_tree().quit()

func test_international_support():
	print("\n[TEST] International Support Tracking")
	
	var initial_support = diplomatic_system.international_support
	assert(initial_support == 0.0, "Should start with 0 support")
	
	diplomatic_system.add_international_support(25.0)
	assert(diplomatic_system.international_support == 25.0, "Should increase support")
	
	diplomatic_system.add_international_support(100.0)
	assert(diplomatic_system.international_support == 100.0, "Should cap at 100")
	
	print("✓ International support tracking works")

func test_diplomatic_missions():
	print("\n[TEST] Diplomatic Missions")
	
	# Reset support for this test
	diplomatic_system.international_support = 0.0
	diplomatic_system.diplomatic_capital = 50.0
	
	var success = diplomatic_system.launch_mission("mission_1", "Test Nation", 3)
	assert(success == true, "Should launch mission successfully")
	
	var active_count = diplomatic_system.get_active_missions_count()
	assert(active_count == 1, "Should have 1 active mission")
	
	# Process turns to complete mission
	for i in range(3):
		diplomatic_system.process_turn()
	
	assert(diplomatic_system.completed_missions_count >= 1, "Mission should be completed")
	assert(diplomatic_system.international_support > 0, "Should gain support from mission")
	
	print("  Completed missions: ", diplomatic_system.completed_missions_count)
	print("  Support gained: ", diplomatic_system.international_support)
	print("✓ Diplomatic missions work")

func test_recognition_system():
	print("\n[TEST] Recognition System")
	
	diplomatic_system.international_support = 0.0
	diplomatic_system.recognized_by = []
	
	# Test recognition thresholds
	diplomatic_system.add_international_support(25.0)
	var level = diplomatic_system.check_recognition_level()
	assert(level == "minor_nations", "Should be recognized by minor nations")
	
	diplomatic_system.add_international_support(20.0)  # Now at 45
	level = diplomatic_system.check_recognition_level()
	assert(level == "regional_powers", "Should be recognized by regional powers")
	
	# Test manual recognition
	diplomatic_system.add_recognition("United Nations")
	assert(diplomatic_system.recognized_by.size() == 1, "Should have 1 recognition")
	
	print("  Recognition level: ", level)
	print("  Recognized by: ", diplomatic_system.recognized_by.size(), " entities")
	print("✓ Recognition system works")

func test_sovereignty_tracking():
	print("\n[TEST] Sovereignty Tracking")
	
	var initial_sovereignty = diplomatic_system.sovereignty_level
	assert(initial_sovereignty == 100, "Should start with full sovereignty")
	
	# Simulate dependencies reducing sovereignty
	var dependency_data = {
		"military_dependency": 40,
		"economic_dependency": 30,
		"debt_level": 20
	}
	
	diplomatic_system.update_sovereignty(dependency_data)
	assert(diplomatic_system.sovereignty_level < 100, "Sovereignty should be reduced")
	
	print("  Sovereignty level: ", diplomatic_system.sovereignty_level, "%")
	print("✓ Sovereignty tracking works")

func test_cultural_achievements():
	print("\n[TEST] Cultural Achievement Effects")
	
	diplomatic_system.international_support = 0.0
	diplomatic_system.global_awareness = 0.0
	
	diplomatic_system.handle_cultural_achievement("artistic_masterpiece", 10.0)
	assert(diplomatic_system.global_awareness > 0, "Should increase awareness")
	assert(diplomatic_system.international_support > 0, "Should increase support")
	
	var awareness = diplomatic_system.global_awareness
	var support = diplomatic_system.international_support
	
	print("  Awareness: ", awareness)
	print("  Support: ", support)
	print("✓ Cultural achievements work")

func test_suppression_events():
	print("\n[TEST] Suppression Event Effects")
	
	diplomatic_system.international_support = 0.0
	diplomatic_system.global_awareness = 0.0
	
	diplomatic_system.handle_suppression_event(8.0)
	assert(diplomatic_system.global_awareness > 0, "Suppression should increase awareness")
	assert(diplomatic_system.international_support > 0, "Should increase support through awareness")
	
	print("  Awareness: ", diplomatic_system.global_awareness)
	print("  Support: ", diplomatic_system.international_support)
	print("✓ Suppression events work")
