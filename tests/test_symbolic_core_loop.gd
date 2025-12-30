extends Node

# Test for Symbolic Core Loop System

func _ready():
	print("Testing Symbolic Core Loop System...")
	test_phase_transitions()
	test_symbolic_moments()
	test_achievements()
	test_journey_narrative()
	print("All Symbolic Core Loop tests completed!")

func test_phase_transitions():
	print("\n--- Testing Phase Transitions ---")
	var loop = Node.new()
	loop.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop._ready()
	
	assert(loop.current_phase == 0, "Should start in OBSERVE phase")
	
	loop.transition_to_phase(1)  # ENDURE
	assert(loop.current_phase == 1, "Should transition to ENDURE")
	
	loop.transition_to_phase(2)  # RESIST
	assert(loop.current_phase == 2, "Should transition to RESIST")
	
	loop.transition_to_phase(3)  # TRANSFORM
	assert(loop.current_phase == 3, "Should transition to TRANSFORM")
	
	print("✓ Phase transitions work correctly")
	loop.free()

func test_symbolic_moments():
	print("\n--- Testing Symbolic Moments ---")
	var loop = Node.new()
	loop.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop._ready()
	
	loop.handle_observation_moment("spiritual_discovery")
	assert(loop.phase_progress["observe_moments"].size() == 1, "Should record observation moment")
	
	loop.transition_to_phase(1)  # ENDURE
	loop.handle_endurance_moment("cultural_preservation")
	assert(loop.phase_progress["endure_moments"].size() == 1, "Should record endurance moment")
	
	loop.transition_to_phase(2)  # RESIST
	loop.handle_resistance_moment("open_defiance")
	assert(loop.phase_progress["resist_moments"].size() == 1, "Should record resistance moment")
	
	print("✓ Symbolic moments recorded correctly")
	loop.free()

func test_achievements():
	print("\n--- Testing Achievements ---")
	var loop = Node.new()
	loop.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop._ready()
	
	loop.handle_observation_moment("spiritual_discovery")
	loop.handle_observation_moment("cultural_practice")
	
	var observe_achievements = loop.get_phase_achievements(0)  # OBSERVE
	assert(observe_achievements.size() == 2, "Should have 2 OBSERVE achievements")
	
	var total = loop.get_total_achievements()
	assert(total == 2, "Total achievements should be 2")
	
	print("✓ Achievements tracked correctly")
	loop.free()

func test_journey_narrative():
	print("\n--- Testing Journey Narrative ---")
	var loop = Node.new()
	loop.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop._ready()
	
	loop.handle_observation_moment("spiritual_discovery")
	loop.transition_to_phase(1)  # ENDURE
	loop.handle_endurance_moment("cultural_preservation")
	
	var narrative = loop.get_journey_narrative()
	assert(narrative.length() > 0, "Should generate narrative")
	assert("OBSERVE" in narrative, "Narrative should mention OBSERVE phase")
	assert("ENDURE" in narrative, "Narrative should mention ENDURE phase")
	
	print("✓ Journey narrative generated correctly")
	print("\nSample narrative:")
	print(narrative)
	loop.free()

func test_save_load():
	print("\n--- Testing Save/Load ---")
	var loop1 = Node.new()
	loop1.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop1._ready()
	
	loop1.handle_observation_moment("spiritual_discovery")
	loop1.transition_to_phase(1)
	
	var save_data = loop1.get_save_data()
	
	var loop2 = Node.new()
	loop2.set_script(load("res://scripts/symbolic_core_loop.gd"))
	loop2._ready()
	loop2.load_save_data(save_data)
	
	assert(loop2.current_phase == 1, "Should load correct phase")
	assert(loop2.phase_progress["observe_moments"].size() == 1, "Should load moments")
	
	print("✓ Save/load works correctly")
	loop1.free()
	loop2.free()
