extends Node

# Performance profiling and optimization script

var profiling_active = false
var frame_times = []
var memory_samples = []
var max_samples = 300  # 5 seconds at 60 FPS

var performance_report = {
	"avg_frame_time": 0.0,
	"min_frame_time": 0.0,
	"max_frame_time": 0.0,
	"avg_fps": 0.0,
	"memory_usage_mb": 0.0,
	"peak_memory_mb": 0.0,
	"issues": []
}

func _ready():
	print("=== PERFORMANCE PROFILER INITIALIZED ===")

func start_profiling():
	profiling_active = true
	frame_times.clear()
	memory_samples.clear()
	print("Performance profiling started...")

func stop_profiling():
	profiling_active = false
	generate_report()

func _process(delta):
	if not profiling_active:
		return
	
	# Record frame time
	frame_times.append(delta)
	if frame_times.size() > max_samples:
		frame_times.pop_front()
	
	# Record memory usage every 10 frames
	if Engine.get_process_frames() % 10 == 0:
		var mem_usage = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0  # Convert to MB
		memory_samples.append(mem_usage)
		if memory_samples.size() > max_samples / 10:
			memory_samples.pop_front()

func generate_report():
	print("\n=== PERFORMANCE PROFILING REPORT ===")
	
	if frame_times.is_empty():
		print("No profiling data collected")
		return
	
	# Calculate frame time statistics
	var total_frame_time = 0.0
	var min_ft = frame_times[0]
	var max_ft = frame_times[0]
	
	for ft in frame_times:
		total_frame_time += ft
		if ft < min_ft:
			min_ft = ft
		if ft > max_ft:
			max_ft = ft
	
	var avg_frame_time = total_frame_time / frame_times.size()
	var avg_fps = 1.0 / avg_frame_time if avg_frame_time > 0 else 0.0
	
	performance_report.avg_frame_time = avg_frame_time * 1000.0  # Convert to ms
	performance_report.min_frame_time = min_ft * 1000.0
	performance_report.max_frame_time = max_ft * 1000.0
	performance_report.avg_fps = avg_fps
	
	# Calculate memory statistics
	if not memory_samples.is_empty():
		var total_mem = 0.0
		var peak_mem = memory_samples[0]
		
		for mem in memory_samples:
			total_mem += mem
			if mem > peak_mem:
				peak_mem = mem
		
		performance_report.memory_usage_mb = total_mem / memory_samples.size()
		performance_report.peak_memory_mb = peak_mem
	
	# Identify performance issues
	check_performance_issues()
	
	# Print report
	print("Frame Time (avg): %.2f ms" % performance_report.avg_frame_time)
	print("Frame Time (min): %.2f ms" % performance_report.min_frame_time)
	print("Frame Time (max): %.2f ms" % performance_report.max_frame_time)
	print("Average FPS: %.1f" % performance_report.avg_fps)
	print("Memory Usage (avg): %.1f MB" % performance_report.memory_usage_mb)
	print("Peak Memory: %.1f MB" % performance_report.peak_memory_mb)
	
	if performance_report.issues.is_empty():
		print("\n✓ No performance issues detected")
	else:
		print("\n⚠ Performance Issues Detected:")
		for issue in performance_report.issues:
			print("  - " + issue)
	
	print("====================================\n")
	
	return performance_report

func check_performance_issues():
	performance_report.issues.clear()
	
	# Check for low FPS
	if performance_report.avg_fps < 30:
		performance_report.issues.append("CRITICAL: Average FPS below 30 (%.1f FPS)" % performance_report.avg_fps)
	elif performance_report.avg_fps < 45:
		performance_report.issues.append("WARNING: Average FPS below 45 (%.1f FPS)" % performance_report.avg_fps)
	
	# Check for frame time spikes
	if performance_report.max_frame_time > 100:
		performance_report.issues.append("CRITICAL: Frame time spike detected (%.1f ms)" % performance_report.max_frame_time)
	elif performance_report.max_frame_time > 50:
		performance_report.issues.append("WARNING: Frame time spike detected (%.1f ms)" % performance_report.max_frame_time)
	
	# Check for high memory usage
	if performance_report.peak_memory_mb > 1024:
		performance_report.issues.append("CRITICAL: Peak memory usage over 1GB (%.1f MB)" % performance_report.peak_memory_mb)
	elif performance_report.peak_memory_mb > 512:
		performance_report.issues.append("WARNING: Peak memory usage over 512MB (%.1f MB)" % performance_report.peak_memory_mb)
	
	# Check for memory growth (potential leak)
	if memory_samples.size() > 10:
		var first_quarter_avg = 0.0
		var last_quarter_avg = 0.0
		var quarter_size = memory_samples.size() / 4
		
		for i in range(quarter_size):
			first_quarter_avg += memory_samples[i]
			last_quarter_avg += memory_samples[memory_samples.size() - quarter_size + i]
		
		first_quarter_avg /= quarter_size
		last_quarter_avg /= quarter_size
		
		var growth_percentage = ((last_quarter_avg - first_quarter_avg) / first_quarter_avg) * 100.0
		
		if growth_percentage > 20:
			performance_report.issues.append("WARNING: Potential memory leak - %.1f%% growth detected" % growth_percentage)

func profile_function(callable: Callable, function_name: String = "Function") -> float:
	var start_time = Time.get_ticks_usec()
	callable.call()
	var end_time = Time.get_ticks_usec()
	var duration_ms = (end_time - start_time) / 1000.0
	
	print("%s took %.3f ms" % [function_name, duration_ms])
	return duration_ms

func get_detailed_performance_stats() -> Dictionary:
	return {
		"render_process_time": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"physics_process_time": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"objects_in_tree": Performance.get_monitor(Performance.OBJECT_COUNT),
		"resources_loaded": Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"nodes_in_tree": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"orphan_nodes": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"render_objects_in_frame": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"render_draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"static_memory_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	}

func print_detailed_stats():
	var stats = get_detailed_performance_stats()
	print("\n=== DETAILED PERFORMANCE STATS ===")
	print("Render Process Time: %.2f ms" % stats.render_process_time)
	print("Physics Process Time: %.2f ms" % stats.physics_process_time)
	print("Objects in Tree: %d" % stats.objects_in_tree)
	print("Resources Loaded: %d" % stats.resources_loaded)
	print("Nodes in Tree: %d" % stats.nodes_in_tree)
	print("Orphan Nodes: %d" % stats.orphan_nodes)
	print("Render Objects: %d" % stats.render_objects_in_frame)
	print("Draw Calls: %d" % stats.render_draw_calls)
	print("Static Memory: %.1f MB" % stats.static_memory_mb)
	print("===================================\n")
