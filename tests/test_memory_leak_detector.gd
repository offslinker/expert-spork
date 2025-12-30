extends Node

# Test for memory leak detector

func _ready():
	print("Testing Memory Leak Detector...")
	
	var detector = load("res://scripts/memory_leak_detector.gd").new()
	add_child(detector)
	
	# Start monitoring
	detector.start_monitoring()
	
	# Simulate some activity that might cause leaks
	await simulate_game_activity()
	
	# Stop monitoring and get report
	detector.stop_monitoring()
	
	# Print additional diagnostics
	detector.print_resource_usage()
	detector.analyze_scene_tree()
	
	print("Memory leak detection test completed")
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()

func simulate_game_activity():
	print("Simulating game activity...")
	
	# Create and destroy nodes
	for i in range(10):
		var temp_nodes = []
		for j in range(100):
			var node = Node.new()
			node.name = "TestNode_%d_%d" % [i, j]
			add_child(node)
			temp_nodes.append(node)
		
		await get_tree().create_timer(0.5).timeout
		
		# Clean up
		for node in temp_nodes:
			node.queue_free()
		
		await get_tree().create_timer(0.5).timeout
	
	print("Game activity simulation complete")
