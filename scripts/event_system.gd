extends Node

signal event_triggered(event_id: String)
signal event_resolved(event_id: String, choice_index: int)

class GameEvent:
	var id: String
	var title: String
	var description: String
	var stage: int
	var choices: Array  # Array of Choice
	var trigger_conditions: Dictionary
	var is_active: bool
	var has_been_triggered: bool
	
	func _init(data: Dictionary):
		id = data.get("id", "")
		title = data.get("title", "")
		description = data.get("description", "")
		stage = data.get("stage", 0)
		trigger_conditions = data.get("trigger_conditions", {})
		is_active = false
		has_been_triggered = false
		
		choices = []
		for choice_data in data.get("choices", []):
			choices.append(Choice.new(choice_data))
	
	class Choice:
		var text: String
		var effects: Dictionary
		
		func _init(data: Dictionary):
			text = data.get("text", "")
			effects = data.get("effects", {})

var available_events: Dictionary = {}
var triggered_events: Array = []
var active_event: GameEvent = null

func _ready():
	print("Event System initialized")

func load_events_from_data(events_data: Array):
	for event_data in events_data:
		var event = GameEvent.new(event_data)
		available_events[event.id] = event
	print("Loaded %d events" % available_events.size())

func check_and_trigger_events(current_turn: int, current_stage: int, resources: Dictionary) -> GameEvent:
	if active_event != null:
		return null  # Already have an active event
	
	for event_id in available_events:
		var event = available_events[event_id]
		
		# Skip if already triggered
		if event.has_been_triggered:
			continue
		
		# Check if event is for current stage
		if event.stage != current_stage:
			continue
		
		# Check trigger conditions
		if _check_trigger_conditions(event, current_turn, current_stage, resources):
			trigger_event(event_id)
			return event
	
	return null

func _check_trigger_conditions(event: GameEvent, current_turn: int, current_stage: int, resources: Dictionary) -> bool:
	var conditions = event.trigger_conditions
	
	# Check turn range
	if conditions.has("turn_min"):
		if current_turn < conditions.turn_min:
			return false
	
	if conditions.has("turn_max"):
		if current_turn > conditions.turn_max:
			return false
	
	# Check stage
	if conditions.has("stage"):
		if current_stage != conditions.stage:
			return false
	
	# Check resource requirements
	for resource_type in ["food", "morale", "education", "resistance"]:
		var min_key = "min_" + resource_type
		if conditions.has(min_key):
			if resources.get(resource_type, 0) < conditions[min_key]:
				return false
	
	# Random chance (if specified)
	if conditions.has("chance"):
		if randf() > conditions.chance:
			return false
	
	return true

func trigger_event(event_id: String):
	if not available_events.has(event_id):
		print("Event not found: ", event_id)
		return
	
	var event = available_events[event_id]
	event.has_been_triggered = true
	event.is_active = true
	active_event = event
	triggered_events.append(event_id)
	
	event_triggered.emit(event_id)
	print("Event triggered: ", event.title)

func resolve_event(choice_index: int) -> Dictionary:
	if active_event == null:
		print("No active event to resolve")
		return {}
	
	if choice_index < 0 or choice_index >= active_event.choices.size():
		print("Invalid choice index: ", choice_index)
		return {}
	
	var choice = active_event.choices[choice_index]
	var effects = choice.effects.duplicate()
	
	event_resolved.emit(active_event.id, choice_index)
	print("Event resolved: %s, Choice: %s" % [active_event.title, choice.text])
	
	active_event.is_active = false
	active_event = null
	
	return effects

func get_active_event() -> GameEvent:
	return active_event

func has_active_event() -> bool:
	return active_event != null

func get_triggered_events() -> Array:
	return triggered_events.duplicate()

func get_event_by_id(event_id: String) -> GameEvent:
	return available_events.get(event_id, null)

func reset_event(event_id: String):
	if available_events.has(event_id):
		var event = available_events[event_id]
		event.has_been_triggered = false
		event.is_active = false
		triggered_events.erase(event_id)

func get_events_by_stage(stage: int) -> Array:
	var events = []
	for event_id in available_events:
		var event = available_events[event_id]
		if event.stage == stage:
			events.append(event)
	return events

# Add event from replayability system to the pool
func add_event_to_pool(event_data: Dictionary):
	var event = GameEvent.new(event_data)
	available_events[event.id] = event

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("triggered_events"):
		triggered_events = state.triggered_events.duplicate()
