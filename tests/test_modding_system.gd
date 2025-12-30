extends Node

var modding_system

func _ready():
	print("=== Testing Modding System ===")
	
	modding_system = load("res://scripts/modding_system.gd").new()
	add_child(modding_system)
	
	test_uuid_generation()
	test_content_registration()
	test_content_validation()
	test_registry_stats()
	
	print("=== All Modding System Tests Complete ===")
	get_tree().quit()

func test_uuid_generation():
	print("\n--- Test: UUID Generation ---")
	
	var uuid1 = modding_system.generate_uuid()
	var uuid2 = modding_system.generate_uuid()
	
	print("  Generated UUID 1: ", uuid1)
	print("  Generated UUID 2: ", uuid2)
	
	check(uuid1.length() > 0, "UUID should not be empty")
	check(uuid2.length() > 0, "UUID should not be empty")
	check(uuid1 != uuid2, "UUIDs should be unique")
	
	print("  ✓ UUID generation works correctly")

func test_content_registration():
	print("\n--- Test: Content Registration ---")
	
	modding_system.clear_registry()
	
	var test_trait = {
		"uuid": "test-uuid-001",
		"id": "test_trait",
		"name": "Test Trait",
		"description": "A test cultural trait",
		"bonus_type": "education",
		"bonus_value": 0.1,
		"stage_available": 0
	}
	
	var result = modding_system.register_content(test_trait, modding_system.ContentType.TRAIT)
	
	print("  Registration result: ", result)
	check(result == true, "Content should register successfully")
	
	var retrieved = modding_system.get_content_by_uuid("test-uuid-001")
	print("  Retrieved content: ", retrieved.get("name"))
	check(retrieved.get("name") == "Test Trait", "Should retrieve registered content")
	
	print("  ✓ Content registration works correctly")

func test_content_validation():
	print("\n--- Test: Content Validation ---")
	
	modding_system.clear_registry()
	
	var valid_event = {
		"uuid": "test-uuid-event-001",
		"id": "test_event",
		"title": "Test Event",
		"description": "A test event",
		"stage": 0,
		"choices": [
			{"text": "Choice 1", "effects": {"morale": 1}}
		]
	}
	
	var valid_result = modding_system.register_content(valid_event, modding_system.ContentType.EVENT)
	print("  Valid event registration: ", valid_result)
	check(valid_result == true, "Valid content should register")
	
	var invalid_event = {
		"uuid": "test-uuid-event-002",
		"id": "invalid_event",
		"title": "Invalid Event"
	}
	
	var invalid_result = modding_system.register_content(invalid_event, modding_system.ContentType.EVENT)
	print("  Invalid event registration: ", invalid_result)
	check(invalid_result == false, "Invalid content should fail validation")
	
	print("  ✓ Content validation works correctly")

func test_registry_stats():
	print("\n--- Test: Registry Stats ---")
	
	modding_system.clear_registry()
	
	for i in range(3):
		var test_trait = {
			"uuid": "stat-trait-%03d" % i,
			"id": "trait_%d" % i,
			"name": "Trait %d" % i,
			"description": "Test",
			"bonus_type": "morale",
			"bonus_value": 0.1
		}
		modding_system.register_content(test_trait, modding_system.ContentType.TRAIT)
	
	for i in range(2):
		var test_event = {
			"uuid": "stat-event-%03d" % i,
			"id": "event_%d" % i,
			"title": "Event %d" % i,
			"description": "Test",
			"stage": 0,
			"choices": []
		}
		modding_system.register_content(test_event, modding_system.ContentType.EVENT)
	
	var stats = modding_system.get_registry_stats()
	print("  Total content: ", stats.total_content)
	print("  By type: ", stats.by_type)
	
	check(stats.total_content == 5, "Should count all content")
	check(stats.by_type.TRAIT == 3, "Should count traits correctly")
	check(stats.by_type.EVENT == 2, "Should count events correctly")
	
	print("  ✓ Registry stats work correctly")

func check(condition: bool, message: String):
	if not condition:
		print("  ✗ ASSERTION FAILED: ", message)
		push_error(message)
	else:
		print("    ✓ ", message)
