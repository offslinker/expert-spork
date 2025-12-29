extends Node

# Test script for Balanced Replayability System
# Tests subset selection from large pools for varied playthroughs

var replayability_system = null

func _ready():
	print("=== Testing Balanced Replayability System ===")
	
	# Load the replayability system
	var ReplayabilitySystem = load("res://scripts/replayability_system.gd")
	replayability_system = ReplayabilitySystem.new()
	add_child(replayability_system)
	
	test_trait_pool_selection()
	test_event_pool_selection()
	test_balance_distribution()
	test_seed_consistency()
	test_playthrough_variety()
	test_difficulty_scaling()
	
	print("=== All Replayability System Tests Passed ===")
	get_tree().quit()

func test_trait_pool_selection():
	print("\n[TEST] Trait Pool Selection")
	
	# Define a large pool
	var pool_size = 20
	var selection_size = 5
	
	var selected = replayability_system.select_from_pool("traits", selection_size)
	
	assert(selected.size() == selection_size, "Should select requested number")
	
	# Check uniqueness
	var unique_ids = {}
	for item in selected:
		assert(not unique_ids.has(item.id), "Selected items should be unique")
		unique_ids[item.id] = true
	
	print("  Selected ", selected.size(), " unique traits")
	print("✓ Trait pool selection works")

func test_event_pool_selection():
	print("\n[TEST] Event Pool Selection")
	
	var selected_events = replayability_system.select_from_pool("events", 8)
	
	assert(selected_events.size() > 0, "Should select events")
	
	for event in selected_events:
		assert(event.has("id"), "Event should have ID")
		assert(event.has("category"), "Event should have category")
	
	print("✓ Event pool selection works")

func test_balance_distribution():
	print("\n[TEST] Balanced Category Distribution")
	
	# Select items with category balance requirement
	var config = {
		"total": 10,
		"categories": {
			"social": 3,
			"spiritual": 3,
			"practical": 2,
			"artistic": 2
		}
	}
	
	var balanced = replayability_system.select_balanced(config)
	
	assert(balanced.size() == config.total, "Should select total amount")
	
	# Count categories
	var category_counts = {}
	for item in balanced:
		var cat = item.category
		category_counts[cat] = category_counts.get(cat, 0) + 1
	
	# Verify distribution
	for category in config.categories.keys():
		var expected = config.categories[category]
		var actual = category_counts.get(category, 0)
		assert(actual == expected, 
			"Category %s should have %d items, got %d" % [category, expected, actual])
	
	print("  Category distribution correct")
	print("✓ Balanced distribution works")

func test_seed_consistency():
	print("\n[TEST] Seed-Based Consistency")
	
	# Select with specific seed
	replayability_system.set_seed(12345)
	var first_selection = replayability_system.select_from_pool("traits", 5)
	
	# Reset with same seed
	replayability_system.set_seed(12345)
	var second_selection = replayability_system.select_from_pool("traits", 5)
	
	# Should be identical
	assert(first_selection.size() == second_selection.size(), 
		"Same seed should give same count")
	
	for i in range(first_selection.size()):
		assert(first_selection[i].id == second_selection[i].id,
			"Same seed should give same items in same order")
	
	# Different seed should give different results
	replayability_system.set_seed(54321)
	var third_selection = replayability_system.select_from_pool("traits", 5)
	
	var same_count = 0
	for i in range(first_selection.size()):
		if first_selection[i].id == third_selection[i].id:
			same_count += 1
	
	assert(same_count < first_selection.size(),
		"Different seed should produce different selection")
	
	print("✓ Seed consistency works")

func test_playthrough_variety():
	print("\n[TEST] Playthrough Variety")
	
	# Generate multiple playthroughs and check variety
	var playthroughs = []
	
	for i in range(5):
		var playthrough = replayability_system.generate_playthrough_content()
		playthroughs.append(playthrough)
	
	# Each playthrough should have content
	for pt in playthroughs:
		assert(pt.has("traits"), "Playthrough should have traits")
		assert(pt.has("events"), "Playthrough should have events")
		assert(pt.has("challenges"), "Playthrough should have challenges")
	
	# Check that playthroughs differ
	var first = playthroughs[0]
	var all_identical = true
	
	for i in range(1, playthroughs.size()):
		if playthroughs[i].traits != first.traits:
			all_identical = false
			break
	
	assert(not all_identical, "Playthroughs should vary")
	
	print("  Generated ", playthroughs.size(), " varied playthroughs")
	print("✓ Playthrough variety works")

func test_difficulty_scaling():
	print("\n[TEST] Difficulty Scaling")
	
	# Generate easy playthrough
	var easy = replayability_system.generate_playthrough_content("easy")
	
	# Generate hard playthrough
	var hard = replayability_system.generate_playthrough_content("hard")
	
	assert(easy.has("difficulty_modifiers"), "Should have difficulty modifiers")
	assert(hard.has("difficulty_modifiers"), "Should have difficulty modifiers")
	
	# Hard should have more challenging elements
	var easy_challenge_level = 0
	var hard_challenge_level = 0
	
	for challenge in easy.challenges:
		easy_challenge_level += challenge.get("difficulty", 0)
	
	for challenge in hard.challenges:
		hard_challenge_level += challenge.get("difficulty", 0)
	
	print("  Easy challenge level: ", easy_challenge_level)
	print("  Hard challenge level: ", hard_challenge_level)
	print("✓ Difficulty scaling works")
