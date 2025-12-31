extends Node

# Event State Tracking System for improved procedural generation
# Tracks event history, patterns, and state to generate more contextual events

signal event_pattern_detected(pattern_type: String, data: Dictionary)
signal state_threshold_reached(state_type: String, value: float)

class EventRecord:
	var event_id: String
	var template_key: String
	var stage: int
	var turn: int
	var choice_index: int
	var effects: Dictionary
	var consequences: Array = []
	var tags: Array = []
	
	func _init(data: Dictionary = {}):
		event_id = data.get("event_id", "")
		template_key = data.get("template_key", "")
		stage = data.get("stage", 0)
		turn = data.get("turn", 0)
		choice_index = data.get("choice_index", -1)
		effects = data.get("effects", {})
		consequences = data.get("consequences", [])
		tags = data.get("tags", [])
	
	func to_dict() -> Dictionary:
		return {
			"event_id": event_id,
			"template_key": template_key,
			"stage": stage,
			"turn": turn,
			"choice_index": choice_index,
			"effects": effects,
			"consequences": consequences,
			"tags": tags
		}

class GameStateSnapshot:
	var turn: int
	var stage: int
	var resources: Dictionary
	var flags: Dictionary
	var metrics: Dictionary
	
	func _init(data: Dictionary = {}):
		turn = data.get("turn", 0)
		stage = data.get("stage", 0)
		resources = data.get("resources", {})
		flags = data.get("flags", {})
		metrics = data.get("metrics", {})
	
	func to_dict() -> Dictionary:
		return {
			"turn": turn,
			"stage": stage,
			"resources": resources,
			"flags": flags,
			"metrics": metrics
		}

# Event history
var event_records: Array[EventRecord] = []
var state_snapshots: Array[GameStateSnapshot] = []

# State tracking
var event_frequency: Dictionary = {}  # template_key -> count
var choice_patterns: Dictionary = {}  # template_key -> {choice_index: count}
var consequence_chains: Array = []  # Tracks chains of events
var event_tags_frequency: Dictionary = {}  # tag -> count

# Pattern detection
var detected_patterns: Array = []
var pattern_cooldown: Dictionary = {}  # pattern_type -> turns_remaining

# State thresholds for triggering events
var state_thresholds: Dictionary = {
	"crisis_streak": 3,  # Number of crisis events in a row
	"prosperity_duration": 5,  # Turns of high resources
	"cultural_decline": 0.3,  # Identity strength threshold
	"resource_variance": 30,  # Resource fluctuation threshold
	"event_drought": 5  # Turns without events
}

# Current state tracking
var turns_since_last_event: int = 0
var consecutive_crisis_count: int = 0
var consecutive_opportunity_count: int = 0
var prosperity_turn_count: int = 0
var resource_history: Array = []  # Last N turns of resources
const RESOURCE_HISTORY_SIZE = 10

func _ready():
	print("Event State Tracker initialized")

func record_event(event_data: Dictionary, choice_index: int, effects: Dictionary):
	var record = EventRecord.new({
		"event_id": event_data.get("id", ""),
		"template_key": event_data.get("template", ""),
		"stage": event_data.get("stage", 0),
		"turn": event_data.get("turn_generated", 0),
		"choice_index": choice_index,
		"effects": effects,
		"tags": event_data.get("tags", [])
	})
	
	event_records.append(record)
	_update_event_frequency(record.template_key)
	_update_choice_patterns(record.template_key, choice_index)
	_update_tag_frequency(record.tags)
	_detect_patterns()
	
	turns_since_last_event = 0
	
	print("Event recorded: %s (choice: %d)" % [record.template_key, choice_index])

func record_state_snapshot(game_state: Dictionary):
	var snapshot = GameStateSnapshot.new(game_state)
	state_snapshots.append(snapshot)
	
	# Keep only recent snapshots
	if state_snapshots.size() > 50:
		state_snapshots.pop_front()
	
	# Track resource history
	if game_state.has("resources"):
		resource_history.append(game_state.resources.duplicate())
		if resource_history.size() > RESOURCE_HISTORY_SIZE:
			resource_history.pop_front()
	
	_check_state_thresholds(snapshot)

func increment_turn():
	turns_since_last_event += 1
	
	# Decrement pattern cooldowns
	for pattern_type in pattern_cooldown.keys():
		pattern_cooldown[pattern_type] -= 1
		if pattern_cooldown[pattern_type] <= 0:
			pattern_cooldown.erase(pattern_type)

func get_event_suggestions(game_state: Dictionary) -> Array:
	var suggestions = []
	
	# Suggest based on patterns
	if consecutive_crisis_count >= state_thresholds.crisis_streak:
		suggestions.append({
			"type": "opportunity",
			"reason": "Crisis streak detected - time for relief",
			"priority": "high"
		})
	
	if turns_since_last_event >= state_thresholds.event_drought:
		suggestions.append({
			"type": "any",
			"reason": "Event drought - generate any event",
			"priority": "critical"
		})
	
	if prosperity_turn_count >= state_thresholds.prosperity_duration:
		suggestions.append({
			"type": "crisis",
			"reason": "Long prosperity - introduce challenge",
			"priority": "medium"
		})
	
	# Suggest based on underused templates
	var underused = _find_underused_templates()
	if not underused.is_empty():
		suggestions.append({
			"type": "specific",
			"templates": underused,
			"reason": "Variety - use underrepresented events",
			"priority": "low"
		})
	
	# Suggest based on resource state
	var resource_suggestion = _analyze_resource_state(game_state)
	if resource_suggestion:
		suggestions.append(resource_suggestion)
	
	return suggestions

func get_template_avoidance_list() -> Array:
	# Return templates that should be avoided (recently used)
	var avoid = []
	var recent_limit = 5
	
	# Look at recent events (up to recent_limit or all if less)
	var num_to_check = min(recent_limit, event_records.size())
	if num_to_check == 0:
		return []
	
	var start_index = max(0, event_records.size() - num_to_check)
	for i in range(start_index, event_records.size()):
		var record = event_records[i]
		if record.template_key not in avoid:
			avoid.append(record.template_key)
	
	return avoid

func get_preferred_templates() -> Array:
	# Return templates that would be good to use based on player patterns
	var preferred = []
	
	# Templates the player hasn't seen in a while
	var all_templates = event_frequency.keys()
	var recent_templates = []
	
	var lookback = mini(10, event_records.size())
	for i in range(event_records.size() - lookback, event_records.size()):
		recent_templates.append(event_records[i].template_key)
	
	for template in all_templates:
		if template not in recent_templates:
			preferred.append(template)
	
	return preferred

func get_consequence_chains() -> Array:
	# Return events that are part of consequence chains
	return consequence_chains.duplicate()

func analyze_player_choices(template_key: String) -> Dictionary:
	# Analyze which choices the player tends to make for a template
	if not choice_patterns.has(template_key):
		return {}
	
	var pattern = choice_patterns[template_key]
	var total = 0
	for count in pattern.values():
		total += count
	
	var analysis = {
		"total_events": total,
		"choice_distribution": {},
		"most_common_choice": -1,
		"most_common_count": 0
	}
	
	for choice_index in pattern:
		var count = pattern[choice_index]
		var percentage = (float(count) / total) * 100.0
		analysis.choice_distribution[choice_index] = {
			"count": count,
			"percentage": percentage
		}
		
		if count > analysis.most_common_count:
			analysis.most_common_count = count
			analysis.most_common_choice = choice_index
	
	return analysis

func get_event_frequency_stats() -> Dictionary:
	var stats = {
		"total_events": event_records.size(),
		"by_template": event_frequency.duplicate(),
		"by_stage": {},
		"by_turn_range": {}
	}
	
	# Count by stage
	for record in event_records:
		var stage_key = "stage_%d" % record.stage
		if not stats.by_stage.has(stage_key):
			stats.by_stage[stage_key] = 0
		stats.by_stage[stage_key] += 1
	
	return stats

func get_state_analysis() -> Dictionary:
	return {
		"turns_since_last_event": turns_since_last_event,
		"consecutive_crisis_count": consecutive_crisis_count,
		"consecutive_opportunity_count": consecutive_opportunity_count,
		"prosperity_turn_count": prosperity_turn_count,
		"detected_patterns": detected_patterns.duplicate(),
		"event_drought": turns_since_last_event >= state_thresholds.event_drought,
		"crisis_streak": consecutive_crisis_count >= state_thresholds.crisis_streak
	}

func should_force_event() -> bool:
	# Returns true if an event should be forced based on state
	return turns_since_last_event >= state_thresholds.event_drought

func get_recommended_event_type() -> String:
	# Recommend event type based on current state
	if consecutive_crisis_count >= state_thresholds.crisis_streak:
		return "opportunity"
	
	if prosperity_turn_count >= state_thresholds.prosperity_duration:
		return "crisis"
	
	if consecutive_opportunity_count >= 3:
		return "political"
	
	return ""  # No specific recommendation

# Private methods

func _update_event_frequency(template_key: String):
	if not event_frequency.has(template_key):
		event_frequency[template_key] = 0
	event_frequency[template_key] += 1

func _update_choice_patterns(template_key: String, choice_index: int):
	if not choice_patterns.has(template_key):
		choice_patterns[template_key] = {}
	
	var pattern = choice_patterns[template_key]
	if not pattern.has(choice_index):
		pattern[choice_index] = 0
	pattern[choice_index] += 1

func _update_tag_frequency(tags: Array):
	for tag in tags:
		if not event_tags_frequency.has(tag):
			event_tags_frequency[tag] = 0
		event_tags_frequency[tag] += 1

func _detect_patterns():
	# Detect crisis streak
	if event_records.size() >= 3:
		var recent_crisis = true
		for i in range(event_records.size() - 3, event_records.size()):
			if "crisis" not in event_records[i].tags:
				recent_crisis = false
				break
		
		if recent_crisis:
			consecutive_crisis_count = 3  # At least 3 in a row
			# Count additional consecutive crises beyond the initial 3
			for i in range(event_records.size() - 4, -1, -1):
				if "crisis" in event_records[i].tags:
					consecutive_crisis_count += 1
				else:
					break
			
			if "crisis_streak" not in pattern_cooldown:
				_emit_pattern("crisis_streak", {"count": consecutive_crisis_count})
				pattern_cooldown["crisis_streak"] = 5
		else:
			consecutive_crisis_count = 0
	
	# Detect opportunity streak
	if event_records.size() >= 2:
		var recent_opportunity = true
		for i in range(event_records.size() - 2, event_records.size()):
			if "opportunity" not in event_records[i].tags:
				recent_opportunity = false
				break
		
		if recent_opportunity:
			consecutive_opportunity_count += 1
		else:
			consecutive_opportunity_count = 0

func _emit_pattern(pattern_type: String, data: Dictionary):
	if pattern_type not in detected_patterns:
		detected_patterns.append(pattern_type)
	
	event_pattern_detected.emit(pattern_type, data)
	print("Pattern detected: %s" % pattern_type)

func _check_state_thresholds(snapshot: GameStateSnapshot):
	# Check resource levels for prosperity
	var resources = snapshot.resources
	var high_resource_count = 0
	
	for resource in resources.values():
		if resource >= 70:
			high_resource_count += 1
	
	if high_resource_count >= 2:
		prosperity_turn_count += 1
	else:
		prosperity_turn_count = 0
	
	if prosperity_turn_count >= state_thresholds.prosperity_duration:
		state_threshold_reached.emit("prosperity", prosperity_turn_count)
	
	# Check resource variance
	if resource_history.size() >= RESOURCE_HISTORY_SIZE:
		var variance = _calculate_resource_variance()
		if variance > state_thresholds.resource_variance:
			state_threshold_reached.emit("high_variance", variance)

func _calculate_resource_variance() -> float:
	if resource_history.size() < 2:
		return 0.0
	
	var total_variance = 0.0
	var resource_types = resource_history[0].keys()
	
	for resource_type in resource_types:
		var values = []
		for resources in resource_history:
			values.append(resources.get(resource_type, 0))
		
		var mean = 0.0
		for val in values:
			mean += val
		mean /= values.size()
		
		var variance = 0.0
		for val in values:
			variance += pow(val - mean, 2)
		variance /= values.size()
		
		total_variance += sqrt(variance)
	
	return total_variance / resource_types.size()

func _find_underused_templates() -> Array:
	var underused = []
	
	if event_frequency.is_empty():
		return []
	
	# Find average frequency
	var total = 0
	for count in event_frequency.values():
		total += count
	var average = float(total) / event_frequency.size()
	
	# Templates below 50% of average are underused
	for template_key in event_frequency:
		if event_frequency[template_key] < average * 0.5:
			underused.append(template_key)
	
	return underused

func _analyze_resource_state(game_state: Dictionary) -> Dictionary:
	if not game_state.has("resources"):
		return {}
	
	var resources = game_state.resources
	var critical_resources = []
	
	for resource_type in resources:
		var value = resources[resource_type]
		if value < 30:
			critical_resources.append(resource_type)
	
	if not critical_resources.is_empty():
		return {
			"type": "crisis",
			"reason": "Critical resources: %s" % ", ".join(critical_resources),
			"priority": "high",
			"focus_resources": critical_resources
		}
	
	return {}

# Save/Load support
func save_state() -> Dictionary:
	var event_records_data = []
	for record in event_records:
		event_records_data.append(record.to_dict())
	
	var state_snapshots_data = []
	for snapshot in state_snapshots:
		state_snapshots_data.append(snapshot.to_dict())
	
	return {
		"event_records": event_records_data,
		"state_snapshots": state_snapshots_data,
		"event_frequency": event_frequency,
		"choice_patterns": choice_patterns,
		"consequence_chains": consequence_chains,
		"event_tags_frequency": event_tags_frequency,
		"detected_patterns": detected_patterns,
		"turns_since_last_event": turns_since_last_event,
		"consecutive_crisis_count": consecutive_crisis_count,
		"consecutive_opportunity_count": consecutive_opportunity_count,
		"prosperity_turn_count": prosperity_turn_count,
		"resource_history": resource_history
	}

func load_state(state: Dictionary):
	event_records.clear()
	for record_data in state.get("event_records", []):
		event_records.append(EventRecord.new(record_data))
	
	state_snapshots.clear()
	for snapshot_data in state.get("state_snapshots", []):
		state_snapshots.append(GameStateSnapshot.new(snapshot_data))
	
	event_frequency = state.get("event_frequency", {})
	choice_patterns = state.get("choice_patterns", {})
	consequence_chains = state.get("consequence_chains", [])
	event_tags_frequency = state.get("event_tags_frequency", {})
	detected_patterns = state.get("detected_patterns", [])
	turns_since_last_event = state.get("turns_since_last_event", 0)
	consecutive_crisis_count = state.get("consecutive_crisis_count", 0)
	consecutive_opportunity_count = state.get("consecutive_opportunity_count", 0)
	prosperity_turn_count = state.get("prosperity_turn_count", 0)
	resource_history = state.get("resource_history", [])
	
	print("Event state tracker loaded with %d records" % event_records.size())

func reset():
	event_records.clear()
	state_snapshots.clear()
	event_frequency.clear()
	choice_patterns.clear()
	consequence_chains.clear()
	event_tags_frequency.clear()
	detected_patterns.clear()
	pattern_cooldown.clear()
	turns_since_last_event = 0
	consecutive_crisis_count = 0
	consecutive_opportunity_count = 0
	prosperity_turn_count = 0
	resource_history.clear()
	
	print("Event state tracker reset")
