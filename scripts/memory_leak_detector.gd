extends Node

# Memory leak detection and monitoring system

var baseline_memory = 0.0
var monitoring_active = false
var memory_log = []
var orphan_node_log = []
var check_interval = 5.0  # Check every 5 seconds
var last_check_time = 0.0

signal memory_leak_detected(leak_info: Dictionary)
signal orphan_nodes_detected(count: int)

func _ready():
	print("=== MEMORY LEAK DETECTOR INITIALIZED ===")

func start_monitoring():
	monitoring_active = true
	baseline_memory = get_current_memory()
	memory_log.clear()
	orphan_node_log.clear()
	last_check_time = Time.get_ticks_msec() / 1000.0
	
	print("Memory monitoring started. Baseline: %.2f MB" % baseline_memory)

func stop_monitoring():
	monitoring_active = false
	generate_leak_report()

func _process(_delta):
	if not monitoring_active:
		return
	
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_check_time >= check_interval:
		check_memory()
		check_orphan_nodes()
		last_check_time = current_time

func get_current_memory() -> float:
	return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0

func get_orphan_count() -> int:
	return Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)

func check_memory():
	var current_memory = get_current_memory()
	var memory_delta = current_memory - baseline_memory
	
	memory_log.append({
		"timestamp": Time.get_ticks_msec() / 1000.0,
		"memory_mb": current_memory,
		"delta_mb": memory_delta
	})
	
	# Alert if memory grew significantly
	if memory_delta > 100:  # More than 100MB growth
		var leak_info = {
			"current_memory": current_memory,
			"baseline_memory": baseline_memory,
			"growth_mb": memory_delta,
			"severity": "CRITICAL"
		}
		memory_leak_detected.emit(leak_info)
		print("⚠ CRITICAL: Memory grew by %.2f MB (from %.2f to %.2f MB)" % [
			memory_delta, baseline_memory, current_memory
		])

func check_orphan_nodes():
	var orphan_count = get_orphan_count()
	
	orphan_node_log.append({
		"timestamp": Time.get_ticks_msec() / 1000.0,
		"count": orphan_count
	})
	
	# Alert if orphan nodes are accumulating
	if orphan_count > 100:
		orphan_nodes_detected.emit(orphan_count)
		print("⚠ WARNING: %d orphan nodes detected (potential memory leak)" % orphan_count)

func generate_leak_report():
	print("\n=== MEMORY LEAK DETECTION REPORT ===")
	
	if memory_log.is_empty():
		print("No monitoring data collected")
		return
	
	var final_memory = memory_log[-1].memory_mb
	var total_growth = final_memory - baseline_memory
	var monitoring_duration = memory_log[-1].timestamp - memory_log[0].timestamp
	
	print("Monitoring Duration: %.1f seconds" % monitoring_duration)
	print("Baseline Memory: %.2f MB" % baseline_memory)
	print("Final Memory: %.2f MB" % final_memory)
	print("Total Growth: %.2f MB" % total_growth)
	
	if monitoring_duration > 0:
		var growth_rate = (total_growth / monitoring_duration) * 60.0  # MB per minute
		print("Growth Rate: %.2f MB/minute" % growth_rate)
		
		if growth_rate > 10:
			print("\n✗ MEMORY LEAK LIKELY DETECTED")
			print("  High memory growth rate suggests a leak")
		elif growth_rate > 5:
			print("\n⚠ POTENTIAL MEMORY ISSUE")
			print("  Moderate memory growth detected")
		else:
			print("\n✓ MEMORY USAGE NORMAL")
	
	# Check orphan nodes
	if not orphan_node_log.is_empty():
		var final_orphans = orphan_node_log[-1].count
		var initial_orphans = orphan_node_log[0].count if orphan_node_log.size() > 0 else 0
		var orphan_growth = final_orphans - initial_orphans
		
		print("\nOrphan Nodes:")
		print("  Initial: %d" % initial_orphans)
		print("  Final: %d" % final_orphans)
		print("  Growth: %d" % orphan_growth)
		
		if orphan_growth > 50:
			print("  ✗ WARNING: Significant orphan node accumulation")
		elif orphan_growth > 10:
			print("  ⚠ NOTICE: Some orphan nodes created")
		else:
			print("  ✓ Orphan node count acceptable")
	
	print("=====================================\n")
	
	return {
		"baseline_memory": baseline_memory,
		"final_memory": final_memory,
		"total_growth": total_growth,
		"monitoring_duration": monitoring_duration,
		"orphan_nodes": orphan_node_log[-1].count if not orphan_node_log.is_empty() else 0
	}

func analyze_scene_tree():
	print("\n=== SCENE TREE ANALYSIS ===")
	
	var root = get_tree().root
	var node_counts = {}
	
	analyze_node_recursive(root, node_counts)
	
	print("\nNode Type Distribution:")
	for node_type in node_counts.keys():
		print("  %s: %d" % [node_type, node_counts[node_type]])
	
	print("===========================\n")

func analyze_node_recursive(node: Node, counts: Dictionary):
	var type_name = node.get_class()
	
	if type_name in counts:
		counts[type_name] += 1
	else:
		counts[type_name] = 1
	
	for child in node.get_children():
		analyze_node_recursive(child, counts)

func force_garbage_collection():
	print("Forcing garbage collection...")
	# Call multiple times to ensure full collection
	for i in range(3):
		await get_tree().process_frame
	print("Garbage collection complete")

func get_resource_usage() -> Dictionary:
	return {
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"resources": Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"orphan_nodes": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	}

func print_resource_usage():
	var usage = get_resource_usage()
	print("\n=== RESOURCE USAGE ===")
	print("Total Objects: %d" % usage.objects)
	print("Resources Loaded: %d" % usage.resources)
	print("Nodes in Tree: %d" % usage.nodes)
	print("Orphan Nodes: %d" % usage.orphan_nodes)
	print("======================\n")
