extends Node

## Performance Profiler
## Attach this to your main scene to collect runtime performance metrics

var frame_times: Array[float] = []
var max_samples: int = 600  # 10 seconds at 60 FPS
var start_time: float = 0.0

func _ready() -> void:
	print("=== Performance Profiler Started ===")
	start_time = Time.get_ticks_msec()
	
	# Print system info
	print("OS: ", OS.get_name())
	print("Processor: ", OS.get_processor_name())
	print("Processor Count: ", OS.get_processor_count())
	print("Video Adapter: ", RenderingServer.get_video_adapter_name())
	print("Memory: ", OS.get_static_memory_usage() / 1024 / 1024, " MB")
	print("")

func _process(delta: float) -> void:
	# Track frame times
	if frame_times.size() < max_samples:
		frame_times.append(delta)
	
	# Auto-quit and print stats after collecting samples
	if frame_times.size() >= max_samples:
		_print_statistics()
		get_tree().quit()

func _print_statistics() -> void:
	print("\n=== Performance Statistics ===")
	
	# Calculate metrics
	var total_time: float = 0.0
	var min_frame: float = INF
	var max_frame: float = 0.0
	
	for ft in frame_times:
		total_time += ft
		min_frame = min(min_frame, ft)
		max_frame = max(max_frame, ft)
	
	var avg_frame: float = total_time / frame_times.size()
	var avg_fps: float = 1.0 / avg_frame if avg_frame > 0 else 0
	
	# Calculate percentiles
	var sorted_times := frame_times.duplicate()
	sorted_times.sort()
	var p95_idx: int = int(sorted_times.size() * 0.95)
	var p99_idx: int = int(sorted_times.size() * 0.99)
	
	print("Frames Analyzed: ", frame_times.size())
	print("Total Runtime: ", (Time.get_ticks_msec() - start_time) / 1000.0, "s")
	print("")
	print("Frame Time:")
	print("  Average: ", avg_frame * 1000, " ms (", avg_fps, " FPS)")
	print("  Min: ", min_frame * 1000, " ms")
	print("  Max: ", max_frame * 1000, " ms")
	print("  95th percentile: ", sorted_times[p95_idx] * 1000, " ms")
	print("  99th percentile: ", sorted_times[p99_idx] * 1000, " ms")
	print("")
	print("Memory:")
	print("  Static: ", OS.get_static_memory_usage() / 1024 / 1024, " MB")
	print("  Peak: ", Performance.get_monitor(Performance.MEMORY_STATIC_MAX) / 1024 / 1024, " MB")
	print("")
	print("Performance Monitors:")
	print("  FPS: ", Performance.get_monitor(Performance.TIME_FPS))
	print("  Process Time: ", Performance.get_monitor(Performance.TIME_PROCESS) * 1000, " ms")
	print("  Physics Process Time: ", Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, " ms")
	print("  Objects: ", Performance.get_monitor(Performance.OBJECT_COUNT))
	print("  Resources: ", Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	print("  Nodes: ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("  Orphan Nodes: ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	print("")
	print("Rendering:")
	print("  Draw Calls: ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("  Vertices: ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	print("  Video Memory: ", Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1024 / 1024, " MB")
	print("  Texture Memory: ", Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1024 / 1024, " MB")
	print("")
	print("=================================")
