extends GutTest

var optimizer

func before_each():
	optimizer = load("res://scripts/performance_optimizer.gd").new()
	add_child_autofree(optimizer)

func test_initialization():
	assert_not_null(optimizer)
	assert_true(optimizer.optimization_enabled)
	assert_eq(optimizer.event_cache.size(), 0)
	assert_eq(optimizer.procedural_cache.size(), 0)

func test_performance_tracking():
	optimizer.track_performance("event_generation", 1.5)
	
	var metrics = optimizer.performance_metrics["event_generation"]
	assert_eq(metrics.call_count, 1)
	assert_eq(metrics.total_time, 1.5)
	assert_eq(metrics.avg_time, 1.5)
	assert_eq(metrics.peak_time, 1.5)

func test_multiple_performance_tracking():
	optimizer.track_performance("event_generation", 1.0)
	optimizer.track_performance("event_generation", 2.0)
	optimizer.track_performance("event_generation", 1.5)
	
	var metrics = optimizer.performance_metrics["event_generation"]
	assert_eq(metrics.call_count, 3)
	assert_eq(metrics.total_time, 4.5)
	assert_almost_eq(metrics.avg_time, 1.5, 0.01)
	assert_eq(metrics.peak_time, 2.0)

func test_state_hash_creation():
	var state1 = {"stage": 0, "turn": 10, "resources": {"food": 50}}
	var state2 = {"stage": 0, "turn": 10, "resources": {"food": 50}}
	var state3 = {"stage": 1, "turn": 10, "resources": {"food": 50}}
	
	var hash1 = optimizer._create_state_hash(state1)
	var hash2 = optimizer._create_state_hash(state2)
	var hash3 = optimizer._create_state_hash(state3)
	
	assert_eq(hash1, hash2)  # Same state = same hash
	assert_ne(hash1, hash3)  # Different stage = different hash

func test_event_caching():
	var event_templates = {
		"crisis": {
			"food_shortage": {
				"stages": [0, 1],
				"condition": func(state): return state.resources.food < 30
			}
		}
	}
	
	var game_state = {
		"stage": 0,
		"turn": 5,
		"resources": {"food": 20}
	}
	
	# First call - cache miss
	var result1 = optimizer.optimize_event_generation(event_templates, game_state)
	assert_eq(optimizer.performance_metrics.cache_misses, 1)
	
	# Second call with same state - cache hit
	var result2 = optimizer.optimize_event_generation(event_templates, game_state)
	assert_eq(optimizer.performance_metrics.cache_hits, 1)
	
	# Results should be identical
	assert_eq(result1.size(), result2.size())

func test_cache_eviction():
	# Fill cache beyond limit
	for i in range(10):
		var state = {"stage": 0, "turn": i, "resources": {"food": i}}
		optimizer.optimize_event_generation({}, state)
	
	# Cache should not exceed max size
	assert_true(optimizer.event_cache.size() <= optimizer.MAX_CACHE_SIZE)

func test_clear_caches():
	# Add some cached data
	var state = {"stage": 0, "turn": 1, "resources": {"food": 50}}
	optimizer.optimize_event_generation({}, state)
	
	assert_true(optimizer.event_cache.size() > 0)
	
	optimizer.clear_caches()
	
	assert_eq(optimizer.event_cache.size(), 0)
	assert_eq(optimizer.procedural_cache.size(), 0)
	assert_eq(optimizer.condition_cache.size(), 0)

func test_object_pooling():
	var pool_name = "test_objects"
	var creator = func(): return Node.new()
	
	# Get from empty pool - creates new
	var obj1 = optimizer.get_pool(pool_name, creator)
	assert_not_null(obj1)
	
	# Return to pool
	optimizer.return_to_pool(pool_name, obj1)
	assert_eq(optimizer.object_pools[pool_name].size(), 1)
	
	# Get from pool - reuses
	var obj2 = optimizer.get_pool(pool_name, creator)
	assert_eq(obj1, obj2)
	assert_eq(optimizer.performance_metrics.objects_pooled, 1)

func test_batch_processing():
	var processed = []
	var task = {
		"callable": func(params): processed.append(params.value),
		"params": {"value": 42}
	}
	
	optimizer.add_to_batch(task)
	assert_eq(optimizer.batch_queue.size(), 1)
	
	# Process queue
	optimizer._process_batch_queue()
	
	assert_eq(optimizer.batch_queue.size(), 0)
	assert_eq(processed.size(), 1)
	assert_eq(processed[0], 42)

func test_multiple_batch_tasks():
	var results = []
	
	for i in range(5):
		var task = {
			"callable": func(params): results.append(params.val),
			"params": {"val": i}
		}
		optimizer.add_to_batch(task)
	
	optimizer._process_batch_queue()
	
	assert_eq(results.size(), 5)
	assert_has(results, 0)
	assert_has(results, 4)

func test_cache_statistics():
	# Generate some cache activity
	var state = {"stage": 0, "turn": 1, "resources": {"food": 50}}
	optimizer.optimize_event_generation({}, state)  # Miss
	optimizer.optimize_event_generation({}, state)  # Hit
	
	var stats = optimizer.get_cache_statistics()
	
	assert_has(stats, "cache_hits")
	assert_has(stats, "cache_misses")
	assert_has(stats, "hit_rate")
	assert_eq(stats.cache_hits, 1)
	assert_eq(stats.cache_misses, 1)
	assert_almost_eq(stats.hit_rate, 0.5, 0.01)

func test_performance_report():
	var report = optimizer.get_performance_report()
	
	assert_has(report, "metrics")
	assert_has(report, "cache_stats")
	assert_has(report, "batch_queue_size")
	assert_has(report, "pool_sizes")

func test_optimization_toggle():
	optimizer.set_optimization_enabled(false)
	assert_false(optimizer.optimization_enabled)
	
	optimizer.set_optimization_enabled(true)
	assert_true(optimizer.optimization_enabled)

func test_unoptimized_path():
	optimizer.set_optimization_enabled(false)
	
	var event_templates = {
		"crisis": {
			"test_event": {
				"stages": [0],
				"condition": func(state): return true
			}
		}
	}
	
	var state = {"stage": 0, "resources": {}}
	var result = optimizer.optimize_event_generation(event_templates, state)
	
	assert_eq(result.size(), 1)

func test_stage_filtering():
	var event_templates = {
		"crisis": {
			"stage0_event": {
				"stages": [0],
				"condition": func(state): return true
			},
			"stage1_event": {
				"stages": [1],
				"condition": func(state): return true
			}
		}
	}
	
	var state = {"stage": 0, "resources": {}}
	var result = optimizer.optimize_event_generation(event_templates, state)
	
	# Should only get stage 0 event
	assert_eq(result.size(), 1)
	assert_eq(result[0].id, "stage0_event")

func test_condition_evaluation():
	var called = [false]  # Use array to capture by reference
	var condition_func = func(state): 
		called[0] = true
		return state.resources.food > 30
	
	var event_templates = {
		"test": {
			"event1": {
				"stages": [0],
				"condition": condition_func
			}
		}
	}
	
	var state = {"stage": 0, "resources": {"food": 50}}
	var result = optimizer.optimize_event_generation(event_templates, state)
	
	assert_true(called[0], "Condition function should be called")
	assert_eq(result.size(), 1, "Should return one event")

func test_procedural_generation_caching():
	var call_count = [0]  # Use array to capture by reference
	var generator = func(params):
		call_count[0] += 1
		return "result_" + str(params.seed)
	
	var params = {"seed": 42}
	
	# First call
	var result1 = optimizer.optimize_procedural_generation(generator, params)
	assert_eq(call_count[0], 1, "Generator should be called once")
	
	# Second call with same generator and params - should use cache
	var result2 = optimizer.optimize_procedural_generation(generator, params)
	assert_eq(call_count[0], 1, "Generator should not be called again (cached)")
	assert_eq(result1, result2, "Results should match")

func test_performance_warning_signal():
	watch_signals(optimizer)
	
	# Exceed budget
	optimizer.track_performance("event_generation", 10.0)
	
	assert_signal_emitted(optimizer, "performance_warning")

func test_extract_relevant_state():
	var template = {}
	var full_state = {
		"stage": 1,
		"turn": 10,
		"resources": {"food": 50, "morale": 60},
		"great_people_count": 3,
		"extra_data": "ignored"
	}
	
	var extracted = optimizer._extract_relevant_state(template, full_state)
	
	assert_has(extracted, "stage")
	assert_has(extracted, "resources")
	assert_has(extracted, "great_people_count")
	assert_does_not_have(extracted, "extra_data")

func test_pool_size_limit():
	var pool_name = "limited_pool"
	var creator = func(): return Node.new()
	
	# Create many objects and return to pool
	for i in range(30):
		var obj = optimizer.get_pool(pool_name, creator)
		optimizer.return_to_pool(pool_name, obj)
	
	# Pool should not exceed limit
	assert_true(optimizer.object_pools[pool_name].size() <= 20)

func test_print_performance_report():
	# Just test that it doesn't crash
	optimizer.print_performance_report()
	assert_true(true)
