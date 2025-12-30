extends Node

# Test script for Periodic Event System

var periodic_event_system = null
var received_events = []

func _ready():
	print("=== Testing Periodic Event System ===")
	
	# Load the system
	var PeriodicEventSystem = load("res://scripts/periodic_event_system.gd")
	periodic_event_system = PeriodicEventSystem.new()
	add_child(periodic_event_system)
	
	# Connect signal
	periodic_event_system.periodic_event_triggered.connect(_on_event_triggered)
	
	test_event_pool_initialization()
	test_periodic_triggering()
	test_stage_specific_events()
	test_save_and_load()
	
	print("=== All Periodic Event System Tests Passed ===")
	get_tree().quit()

func _on_event_triggered(event_data: Dictionary):
	received_events.append(event_data)
	print("  Event triggered: %s" % event_data.title)

func test_event_pool_initialization():
	print("\n[TEST] Event Pool Initialization")
	
	assert(periodic_event_system.event_pool.size() > 0, "Should have events in pool")
	
	# Check events have required fields
	for event in periodic_event_system.event_pool:
		assert(event.has("id"), "Event should have id")
		assert(event.has("stage"), "Event should have stage")
		assert(event.has("title"), "Event should have title")
		assert(event.has("description"), "Event should have description")
	
	print("✓ Event pool properly initialized")

func test_periodic_triggering():
	print("\n[TEST] Periodic Event Triggering")
	
	received_events.clear()
	periodic_event_system.reset()
	
	# Turn 1-2: No events yet
	periodic_event_system.process_turn(1, 0)
	periodic_event_system.process_turn(2, 0)
	assert(received_events.size() == 0, "Should not trigger before interval")
	
	# Turn 3: First event should trigger
	periodic_event_system.process_turn(3, 0)
	assert(received_events.size() == 1, "Should trigger at turn 3 (interval is 3)")
	
	# Turn 4-5: No new events
	periodic_event_system.process_turn(4, 0)
	periodic_event_system.process_turn(5, 0)
	assert(received_events.size() == 1, "Should not trigger again yet")
	
	# Turn 6: Second event should trigger
	periodic_event_system.process_turn(6, 0)
	assert(received_events.size() == 2, "Should trigger at turn 6")
	
	print("✓ Periodic triggering works correctly (every 3 turns)")

func test_stage_specific_events():
	print("\n[TEST] Stage-Specific Events")
	
	received_events.clear()
	periodic_event_system.reset()
	
	# Test stage 0 events
	periodic_event_system.process_turn(3, 0)
	assert(received_events.size() == 1, "Should trigger stage 0 event")
	assert(received_events[0].stage == 0, "Should be stage 0 event")
	
	# Test stage 1 events
	received_events.clear()
	periodic_event_system.reset()
	periodic_event_system.process_turn(3, 1)
	assert(received_events.size() == 1, "Should trigger stage 1 event")
	assert(received_events[0].stage == 1, "Should be stage 1 event")
	
	# Test stage 2 events
	received_events.clear()
	periodic_event_system.reset()
	periodic_event_system.process_turn(3, 2)
	assert(received_events.size() == 1, "Should trigger stage 2 event")
	assert(received_events[0].stage == 2, "Should be stage 2 event")
	
	print("✓ Stage-specific events work correctly")

func test_save_and_load():
	print("\n[TEST] Save and Load State")
	
	periodic_event_system.reset()
	periodic_event_system.process_turn(3, 0)
	periodic_event_system.process_turn(6, 0)
	
	# Save state
	var saved_state = periodic_event_system.save_state()
	assert(saved_state.has("last_event_turn"), "Should save last event turn")
	assert(saved_state.has("triggered_event_ids"), "Should save triggered event IDs")
	assert(saved_state.last_event_turn == 6, "Last event turn should be 6")
	
	# Create new system and load state
	var new_system = load("res://scripts/periodic_event_system.gd").new()
	new_system.load_state(saved_state)
	
	assert(new_system.last_event_turn == 6, "Loaded last event turn should be 6")
	assert(new_system.triggered_event_ids.size() == saved_state.triggered_event_ids.size(), 
		"Loaded triggered events should match")
	
	print("✓ Save and load state works correctly")
