extends Node

# Performance Optimizer
# Optimizes procedural generation and event systems for better performance

signal optimization_applied(system: String, improvement: float)
signal performance_warning(system: String, metric: String, value: float)

# Performance tracking
var frame_budgets: Dictionary = {
	"event_generation": 2.0,  # ms
	"procedural_content": 5.0,  # ms
	"ai_processing": 3.0,  # ms
	"ui_updates": 2.0  # ms
}

var performance_metrics: Dictionary = {}
var optimization_enabled: bool = true

# Caching systems
var event_cache: Dictionary = {}
var procedural_cache: Dictionary = {}
var condition_cache: Dictionary = {}
const MAX_CACHE_SIZE = 200

# Object pooling
var object_pools: Dictionary = {}
const POOL_INITIAL_SIZE = 10

# Batch processing
var batch_queue: Array = []
const MAX_BATCH_SIZE = 50
const BATCH_PROCESS_TIME = 3.0  # ms per frame

func _ready():
	print("Performance Optimizer initialized")
	_initialize_performance_tracking()

func _initialize_performance_tracking():
	"""Initialize performance tracking for key systems"""
	performance_metrics = {
		"event_generation": {
			"total_time": 0.0,
			"call_count": 0,
			"avg_time": 0.0,
			"peak_time": 0.0
		},
		"procedural_content": {
			"total_time": 0.0,
			"call_count": 0,
			"avg_time": 0.0,
			"peak_time": 0.0
		},
		"cache_hits": 0,
		"cache_misses": 0,
		"objects_pooled": 0,
		"batches_processed": 0
	}

func _process(_delta):
	"""Process batch queue every frame"""
	if batch_queue.size() > 0:
		_process_batch_queue()

func track_performance(system: String, time_ms: float):
	"""Track performance for a specific system"""
	if not performance_metrics.has(system):
		return
	
	var metrics = performance_metrics[system]
	metrics.total_time += time_ms
	metrics.call_count += 1
	metrics.avg_time = metrics.total_time / metrics.call_count
	metrics.peak_time = max(metrics.peak_time, time_ms)
	
	# Check if exceeding budget
	if frame_budgets.has(system) and time_ms > frame_budgets[system]:
		performance_warning.emit(system, "time", time_ms)
		print("Performance Warning: %s took %.2f ms (budget: %.2f ms)" % 
			[system, time_ms, frame_budgets[system]])

func optimize_event_generation(event_templates: Dictionary, game_state: Dictionary) -> Array:
	"""Optimize event generation with caching and early-out conditions"""
	var start_time = Time.get_ticks_usec()
	var eligible_events = []
	
	if not optimization_enabled:
		# Fallback to unoptimized path
		return _generate_events_unoptimized(event_templates, game_state)
	
	# Create cache key from relevant game state
	var cache_key = _create_state_hash(game_state)
	
	# Check cache
	if event_cache.has(cache_key):
		performance_metrics.cache_hits += 1
		var end_time = Time.get_ticks_usec()
		track_performance("event_generation", (end_time - start_time) / 1000.0)
		return event_cache[cache_key]
	
	performance_metrics.cache_misses += 1
	
	# Generate events with optimizations
	var current_stage = game_state.get("stage", 0)
	
	for category in event_templates:
		var templates = event_templates[category]
		
		for template_id in templates:
			var template = templates[template_id]
			
			# Early stage filter (most common filter)
			if not template.stages.has(current_stage):
				continue
			
			# Cached condition evaluation
			if _evaluate_condition_cached(template_id, template, game_state):
				eligible_events.append({
					"id": template_id,
					"category": category,
					"template": template
				})
	
	# Cache result (with size limit)
	if event_cache.size() >= MAX_CACHE_SIZE:
		_evict_oldest_cache_entry(event_cache)
	
	event_cache[cache_key] = eligible_events
	
	var end_time = Time.get_ticks_usec()
	track_performance("event_generation", (end_time - start_time) / 1000.0)
	
	return eligible_events

func _evaluate_condition_cached(template_id: String, template: Dictionary, game_state: Dictionary) -> bool:
	"""Evaluate condition with caching for expensive checks"""
	# If no condition exists, always return true
	if not template.has("condition"):
		return true
	
	# Create cache key
	var state_subset = _extract_relevant_state(template, game_state)
	var cache_key = str(template_id) + "_" + str(state_subset.hash())
	
	# Check condition cache
	if condition_cache.has(cache_key):
		return condition_cache[cache_key]
	
	# Evaluate condition
	var result = true
	var condition = template.get("condition")
	if condition and condition is Callable:
		result = condition.call(game_state)
	elif condition:
		# If condition exists but isn't callable, it might be a boolean or other value
		result = bool(condition)
	
	# Cache with size limit
	if condition_cache.size() >= MAX_CACHE_SIZE:
		_evict_oldest_cache_entry(condition_cache)
	
	condition_cache[cache_key] = result
	
	return result

func _extract_relevant_state(template: Dictionary, game_state: Dictionary) -> Dictionary:
	"""Extract only state relevant to this template's condition"""
	var relevant = {}
	
	# Extract commonly used state values
	if game_state.has("stage"):
		relevant.stage = game_state.stage
	if game_state.has("resources"):
		relevant.resources = game_state.resources
	if game_state.has("great_people_count"):
		relevant.great_people_count = game_state.great_people_count
	
	return relevant

func optimize_procedural_generation(generator: Callable, params: Dictionary) -> Variant:
	"""Optimize procedural generation with caching"""
	var start_time = Time.get_ticks_usec()
	
	if not optimization_enabled:
		return generator.call(params)
	
	# Create cache key
	var cache_key = str(generator.hash()) + "_" + str(params.hash())
	
	# Check cache
	if procedural_cache.has(cache_key):
		performance_metrics.cache_hits += 1
		var end_time = Time.get_ticks_usec()
		track_performance("procedural_content", (end_time - start_time) / 1000.0)
		return procedural_cache[cache_key]
	
	performance_metrics.cache_misses += 1
	
	# Generate content
	var result = generator.call(params)
	
	# Cache with size limit
	if procedural_cache.size() >= MAX_CACHE_SIZE:
		_evict_oldest_cache_entry(procedural_cache)
	
	procedural_cache[cache_key] = result
	
	var end_time = Time.get_ticks_usec()
	track_performance("procedural_content", (end_time - start_time) / 1000.0)
	
	return result

func _create_state_hash(game_state: Dictionary) -> int:
	"""Create hash from relevant game state for caching"""
	var hash_components = []
	
	# Hash key state components
	if game_state.has("stage"):
		hash_components.append(game_state.stage)
	if game_state.has("turn"):
		hash_components.append(game_state.turn)
	if game_state.has("resources"):
		for key in game_state.resources:
			# Round to reduce cache misses on minor changes
			hash_components.append(int(game_state.resources[key] / 5) * 5)
	
	return str(hash_components).hash()

func _evict_oldest_cache_entry(cache: Dictionary):
	"""Remove oldest entry from cache"""
	if cache.size() > 0:
		var first_key = cache.keys()[0]
		cache.erase(first_key)

func clear_caches():
	"""Clear all caches (useful for testing or when state changes significantly)"""
	event_cache.clear()
	procedural_cache.clear()
	condition_cache.clear()
	print("Performance caches cleared")

func get_pool(pool_name: String, creator: Callable) -> Object:
	"""Get object from pool or create new one"""
	if not object_pools.has(pool_name):
		object_pools[pool_name] = []
	
	var pool = object_pools[pool_name]
	
	# Try to reuse from pool
	if pool.size() > 0:
		performance_metrics.objects_pooled += 1
		return pool.pop_back()
	
	# Create new object
	return creator.call()

func return_to_pool(pool_name: String, obj: Object):
	"""Return object to pool for reuse"""
	if not object_pools.has(pool_name):
		object_pools[pool_name] = []
	
	var pool = object_pools[pool_name]
	
	# Limit pool size
	if pool.size() < POOL_INITIAL_SIZE * 2:
		pool.append(obj)
	else:
		# Pool full, free object
		if obj.has_method("queue_free"):
			obj.queue_free()

func add_to_batch(task: Dictionary):
	"""Add task to batch processing queue"""
	batch_queue.append(task)

func _process_batch_queue():
	"""Process batch queue with time budget"""
	var start_time = Time.get_ticks_usec()
	var processed = 0
	
	while batch_queue.size() > 0:
		var current_time = Time.get_ticks_usec()
		var elapsed = (current_time - start_time) / 1000.0
		
		if elapsed >= BATCH_PROCESS_TIME:
			break
		
		var task = batch_queue.pop_front()
		_process_batch_task(task)
		processed += 1
		
		if processed >= MAX_BATCH_SIZE:
			break
	
	if processed > 0:
		performance_metrics.batches_processed += 1

func _process_batch_task(task: Dictionary):
	"""Process a single batch task"""
	if task.has("callable") and task.callable is Callable:
		task.callable.call(task.get("params", {}))

func _generate_events_unoptimized(event_templates: Dictionary, game_state: Dictionary) -> Array:
	"""Fallback unoptimized event generation"""
	var eligible_events = []
	var current_stage = game_state.get("stage", 0)
	
	for category in event_templates:
		var templates = event_templates[category]
		for template_id in templates:
			var template = templates[template_id]
			if template.stages.has(current_stage):
				if template.has("condition") and template.condition is Callable:
					if template.condition.call(game_state):
						eligible_events.append({
							"id": template_id,
							"category": category,
							"template": template
						})
	
	return eligible_events

func get_cache_statistics() -> Dictionary:
	"""Get cache performance statistics"""
	var total_cache_attempts = performance_metrics.cache_hits + performance_metrics.cache_misses
	var hit_rate = 0.0
	if total_cache_attempts > 0:
		hit_rate = float(performance_metrics.cache_hits) / total_cache_attempts
	
	return {
		"event_cache_size": event_cache.size(),
		"procedural_cache_size": procedural_cache.size(),
		"condition_cache_size": condition_cache.size(),
		"cache_hits": performance_metrics.cache_hits,
		"cache_misses": performance_metrics.cache_misses,
		"hit_rate": hit_rate,
		"objects_pooled": performance_metrics.objects_pooled,
		"batches_processed": performance_metrics.batches_processed
	}

func get_performance_report() -> Dictionary:
	"""Get comprehensive performance report"""
	return {
		"metrics": performance_metrics.duplicate(true),
		"cache_stats": get_cache_statistics(),
		"batch_queue_size": batch_queue.size(),
		"pool_sizes": _get_pool_sizes()
	}

func _get_pool_sizes() -> Dictionary:
	"""Get sizes of all object pools"""
	var sizes = {}
	for pool_name in object_pools:
		sizes[pool_name] = object_pools[pool_name].size()
	return sizes

func set_optimization_enabled(enabled: bool):
	"""Enable or disable optimizations"""
	optimization_enabled = enabled
	if enabled:
		print("Performance optimizations enabled")
	else:
		print("Performance optimizations disabled")

func set_cache_size(size: int):
	"""Set maximum cache size"""
	# Note: MAX_CACHE_SIZE is a const, so we can't change it at runtime
	# This is here for API compatibility but doesn't actually change the const
	print("Cache size limit: %d (const, cannot be changed at runtime)" % MAX_CACHE_SIZE)

func print_performance_report():
	"""Print detailed performance report"""
	var report = get_performance_report()
	
	print("\n=== Performance Optimization Report ===")
	print("\nSystem Performance:")
	for system in report.metrics:
		if report.metrics[system] is Dictionary:
			var m = report.metrics[system]
			print("  %s:" % system)
			print("    Calls: %d" % m.get("call_count", 0))
			print("    Avg Time: %.2f ms" % m.get("avg_time", 0))
			print("    Peak Time: %.2f ms" % m.get("peak_time", 0))
	
	print("\nCache Statistics:")
	var cache = report.cache_stats
	print("  Hit Rate: %.1f%%" % (cache.hit_rate * 100))
	print("  Hits: %d, Misses: %d" % [cache.cache_hits, cache.cache_misses])
	print("  Event Cache: %d entries" % cache.event_cache_size)
	print("  Procedural Cache: %d entries" % cache.procedural_cache_size)
	print("  Condition Cache: %d entries" % cache.condition_cache_size)
	
	print("\nObject Pooling:")
	print("  Objects Reused: %d" % cache.objects_pooled)
	print("  Pool Sizes:", report.pool_sizes)
	
	print("\nBatch Processing:")
	print("  Batches Processed: %d" % cache.batches_processed)
	print("  Queue Size: %d" % report.batch_queue_size)
	print("\n======================================\n")
