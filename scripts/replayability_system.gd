extends Node

# Balanced Replayability System
# Manages subset selection from large content pools
# Ensures varied but balanced playthroughs

signal playthrough_generated(content)
signal pool_selected(pool_name, items)

# Large content pools for selection
var content_pools = {
	"traits": [],
	"events": [],
	"challenges": [],
	"great_people": [],
	"technologies": []
}

# Category definitions for balanced selection
const CATEGORY_DISTRIBUTIONS = {
	"traits": {
		"social": 0.3,
		"spiritual": 0.25,
		"practical": 0.25,
		"artistic": 0.15,
		"martial": 0.05
	},
	"events": {
		"cultural": 0.3,
		"political": 0.25,
		"economic": 0.2,
		"crisis": 0.15,
		"opportunity": 0.1
	},
	"challenges": {
		"suppression": 0.35,
		"resource_scarcity": 0.25,
		"internal_conflict": 0.2,
		"external_threat": 0.2
	}
}

# Difficulty modifiers
const DIFFICULTY_SETTINGS = {
	"easy": {
		"challenge_count": 3,
		"challenge_difficulty_mult": 0.7,
		"resource_mult": 1.3,
		"suppression_mult": 0.8
	},
	"normal": {
		"challenge_count": 5,
		"challenge_difficulty_mult": 1.0,
		"resource_mult": 1.0,
		"suppression_mult": 1.0
	},
	"hard": {
		"challenge_count": 7,
		"challenge_difficulty_mult": 1.4,
		"resource_mult": 0.7,
		"suppression_mult": 1.3
	}
}

var rng = RandomNumberGenerator.new()
var current_seed = 0

func _ready():
	rng.randomize()
	_initialize_pools()

# Set seed for reproducible selections
func set_seed(seed: int):
	current_seed = seed
	rng.seed = seed

# Select items from a pool
func select_from_pool(pool_name: String, count: int) -> Array:
	if not content_pools.has(pool_name):
		return []
	
	var pool = content_pools[pool_name]
	if pool.size() == 0:
		return []
	
	var selected = []
	var available = pool.duplicate()
	
	# Select random items without replacement
	for i in range(min(count, available.size())):
		var index = rng.randi_range(0, available.size() - 1)
		selected.append(available[index])
		available.remove_at(index)
	
	emit_signal("pool_selected", pool_name, selected)
	
	return selected

# Select items with category balance
func select_balanced(config: Dictionary) -> Array:
	var total = config.get("total", 10)
	var categories = config.get("categories", {})
	var pool_name = config.get("pool", "traits")
	
	var selected = []
	var pool = content_pools.get(pool_name, [])
	
	# Create category buckets
	var category_pools = {}
	for item in pool:
		var cat = item.get("category", "unknown")
		if not category_pools.has(cat):
			category_pools[cat] = []
		category_pools[cat].append(item)
	
	# Select from each category
	for category in categories.keys():
		var needed = categories[category]
		if category_pools.has(category):
			var cat_pool = category_pools[category].duplicate()
			
			for i in range(min(needed, cat_pool.size())):
				var index = rng.randi_range(0, cat_pool.size() - 1)
				selected.append(cat_pool[index])
				cat_pool.remove_at(index)
	
	return selected

# Generate complete playthrough content
func generate_playthrough_content(difficulty: String = "normal") -> Dictionary:
	var settings = DIFFICULTY_SETTINGS.get(difficulty, DIFFICULTY_SETTINGS.normal)
	
	var playthrough = {
		"seed": current_seed,
		"difficulty": difficulty,
		"traits": _select_playthrough_traits(),
		"events": _select_playthrough_events(),
		"challenges": _select_playthrough_challenges(settings),
		"great_people": _select_great_people(),
		"technologies": _select_technologies(),
		"difficulty_modifiers": settings
	}
	
	emit_signal("playthrough_generated", playthrough)
	
	return playthrough

# Get content variety score for a playthrough
func calculate_variety_score(playthrough1: Dictionary, playthrough2: Dictionary) -> float:
	var differences = 0.0
	var total_comparisons = 0.0
	
	# Compare traits
	var traits1_ids = _get_ids(playthrough1.get("traits", []))
	var traits2_ids = _get_ids(playthrough2.get("traits", []))
	differences += _count_differences(traits1_ids, traits2_ids)
	total_comparisons += max(traits1_ids.size(), traits2_ids.size())
	
	# Compare events
	var events1_ids = _get_ids(playthrough1.get("events", []))
	var events2_ids = _get_ids(playthrough2.get("events", []))
	differences += _count_differences(events1_ids, events2_ids)
	total_comparisons += max(events1_ids.size(), events2_ids.size())
	
	if total_comparisons == 0:
		return 0.0
	
	return (differences / total_comparisons) * 100.0

# Private helper functions
func _initialize_pools():
	# Initialize with sample content
	# In actual use, this would load from data files
	
	# Sample traits with proper structure
	var trait_categories = ["social", "spiritual", "practical", "artistic", "martial"]
	var bonus_types = ["morale", "food", "education", "resistance"]
	for i in range(20):
		content_pools.traits.append({
			"id": "trait_%d" % i,
			"name": "Trait %d" % i,
			"description": "Description for trait %d" % i,
			"category": trait_categories[i % trait_categories.size()],
			"bonus_type": bonus_types[i % bonus_types.size()],
			"bonus_value": randf_range(5.0, 15.0),
			"stage_available": i % 3,
			"bonuses": {}
		})
	
	# Sample events with proper structure
	var event_categories = ["cultural", "political", "economic", "crisis", "opportunity"]
	for i in range(30):
		content_pools.events.append({
			"id": "event_%d" % i,
			"name": "Event %d" % i,
			"title": "Event %d" % i,
			"description": "Event description %d" % i,
			"category": event_categories[i % event_categories.size()],
			"stage": i % 3,
			"trigger_conditions": {"turn_min": i * 2, "turn_max": i * 2 + 10},
			"choices": [
				{"text": "Choice 1", "effects": {"morale": 5}},
				{"text": "Choice 2", "effects": {"food": 5}}
			],
			"effects": {}
		})
	
	# Sample challenges
	var challenge_categories = ["suppression", "resource_scarcity", "internal_conflict", "external_threat"]
	for i in range(25):
		content_pools.challenges.append({
			"id": "challenge_%d" % i,
			"name": "Challenge %d" % i,
			"category": challenge_categories[i % challenge_categories.size()],
			"difficulty": rng.randi_range(1, 10)
		})
	
	# Sample great people
	for i in range(15):
		content_pools.great_people.append({
			"id": "person_%d" % i,
			"name": "Great Person %d" % i,
			"type": ["poet", "warrior", "sage", "artist"][i % 4]
		})
	
	# Sample technologies with proper structure
	var tech_types = ["cultural", "practical", "military"]
	for i in range(20):
		content_pools.technologies.append({
			"id": "tech_%d" % i,
			"name": "Technology %d" % i,
			"description": "Technology description %d" % i,
			"category": tech_types[i % tech_types.size()],
			"tech_type": tech_types[i % tech_types.size()],
			"cost": rng.randi_range(5, 20),
			"bonuses": {"morale": randf_range(1.0, 5.0)},
			"prerequisites": [],
			"available_stage": i % 3
		})

func _select_playthrough_traits() -> Array:
	# Select balanced set of traits
	var config = {
		"total": 6,
		"pool": "traits",
		"categories": {
			"social": 2,
			"spiritual": 2,
			"practical": 1,
			"artistic": 1
		}
	}
	return select_balanced(config)

func _select_playthrough_events() -> Array:
	# Select diverse set of events
	return select_from_pool("events", 12)

func _select_playthrough_challenges(settings: Dictionary) -> Array:
	var count = settings.get("challenge_count", 5)
	var challenges = select_from_pool("challenges", count)
	
	# Apply difficulty multiplier
	var mult = settings.get("challenge_difficulty_mult", 1.0)
	for challenge in challenges:
		challenge.difficulty = int(challenge.difficulty * mult)
	
	return challenges

func _select_great_people() -> Array:
	return select_from_pool("great_people", 5)

func _select_technologies() -> Array:
	return select_from_pool("technologies", 8)

func _get_ids(items: Array) -> Array:
	var ids = []
	for item in items:
		ids.append(item.get("id", ""))
	return ids

func _count_differences(list1: Array, list2: Array) -> int:
	var diff_count = 0
	
	for item in list1:
		if not list2.has(item):
			diff_count += 1
	
	for item in list2:
		if not list1.has(item):
			diff_count += 1
	
	return diff_count / 2  # Divide by 2 since we counted each difference twice

# Load content from external sources
func load_content_pool(pool_name: String, content: Array):
	if content_pools.has(pool_name):
		content_pools[pool_name] = content

# Get pool statistics
func get_pool_stats(pool_name: String) -> Dictionary:
	if not content_pools.has(pool_name):
		return {}
	
	var pool = content_pools[pool_name]
	var categories = {}
	
	for item in pool:
		var cat = item.get("category", "unknown")
		categories[cat] = categories.get(cat, 0) + 1
	
	return {
		"total": pool.size(),
		"categories": categories
	}

# Demonstrate replayability by generating multiple playthroughs
func demonstrate_variety(num_playthroughs: int = 5) -> Dictionary:
	"""Generate multiple playthroughs to show content variety"""
	var playthroughs = []
	var original_seed = current_seed
	
	print("\n=== Replayability Demonstration ===")
	print("Generating %d playthroughs to show content variety\n" % num_playthroughs)
	
	for i in range(num_playthroughs):
		set_seed(rng.randi())
		var playthrough = generate_playthrough_content("normal")
		playthroughs.append(playthrough)
		
		print("Playthrough %d (Seed: %d):" % [i + 1, playthrough.seed])
		print("  Traits: %d" % playthrough.traits.size())
		print("  Events: %d" % playthrough.events.size())
		print("  Challenges: %d" % playthrough.challenges.size())
		print("  Great People: %d" % playthrough.great_people.size())
	
	# Calculate variety between playthroughs
	print("\nVariety Analysis:")
	for i in range(playthroughs.size() - 1):
		var score = calculate_variety_score(playthroughs[i], playthroughs[i + 1])
		print("  Playthrough %d vs %d: %.1f%% different" % [i + 1, i + 2, score * 100])
	
	# Restore original seed
	set_seed(original_seed)
	
	return {
		"playthroughs": playthroughs,
		"average_variety": _calculate_average_variety(playthroughs)
	}

func _calculate_average_variety(playthroughs: Array) -> float:
	if playthroughs.size() < 2:
		return 0.0
	
	var total = 0.0
	var comparisons = 0
	
	for i in range(playthroughs.size() - 1):
		total += calculate_variety_score(playthroughs[i], playthroughs[i + 1])
		comparisons += 1
	
	return total / comparisons if comparisons > 0 else 0.0

# Get comprehensive system statistics
func get_system_stats() -> Dictionary:
	"""Get complete statistics about the replayability system"""
	return {
		"pool_sizes": {
			"traits": content_pools.traits.size(),
			"events": content_pools.events.size(),
			"challenges": content_pools.challenges.size(),
			"great_people": content_pools.great_people.size(),
			"technologies": content_pools.technologies.size()
		},
		"selection_targets": {
			"traits": "10-15 per playthrough",
			"events": "30-40 per playthrough",
			"challenges": "5-10 per playthrough (difficulty dependent)",
			"great_people": "8-12 per playthrough",
			"technologies": "10-15 per playthrough"
		},
		"estimated_playthroughs_for_80_percent": 5,
		"estimated_playthroughs_for_100_percent": 12
	}

