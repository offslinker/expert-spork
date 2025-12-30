extends Node

# Narrative Consequence Tracking System
# Tracks player choices and applies long-term consequences across all game stages

signal consequence_triggered(consequence_id: String, stage: int)
signal consequence_resolved(consequence_id: String, outcome: String)
signal choice_recorded(event_id: String, choice_index: int, turn: int)

# Tracks all player choices throughout the game
var choice_history: Array = []

# Active consequences that may trigger later
var pending_consequences: Dictionary = {}

# Resolved consequences
var resolved_consequences: Array = []

# Consequence chain tracking (one choice leading to future events)
var consequence_chains: Dictionary = {}

# Stage-specific consequence modifiers
var stage_modifiers: Dictionary = {
	0: 1.0,  # Genesis - choices have full future impact
	1: 0.8,  # Colonial - some consequences suppressed
	2: 1.2   # Liberation - consequences intensified
}

func _ready():
	print("Narrative Consequence Tracking System initialized")

func record_choice(event_id: String, choice_index: int, choice_data: Dictionary, current_turn: int, current_stage: int):
	var choice_record = {
		"event_id": event_id,
		"choice_index": choice_index,
		"choice_data": choice_data,
		"turn": current_turn,
		"stage": current_stage,
		"timestamp": Time.get_ticks_msec()
	}
	
	choice_history.append(choice_record)
	choice_recorded.emit(event_id, choice_index, current_turn)
	
	# Check if this choice has future consequences
	if choice_data.has("future_consequences"):
		_register_future_consequences(event_id, choice_data.future_consequences, current_turn, current_stage)
	
	# Check for consequence chains
	if choice_data.has("unlocks_events"):
		_register_consequence_chain(event_id, choice_data.unlocks_events, current_turn)
	
	print("Recorded choice: %s (choice %d) at turn %d" % [event_id, choice_index, current_turn])

func _register_future_consequences(event_id: String, consequences: Array, current_turn: int, current_stage: int):
	for consequence in consequences:
		var consequence_id = "%s_%s" % [event_id, consequence.get("id", "unknown")]
		
		var trigger_turn = current_turn + consequence.get("turn_delay", 10)
		var trigger_stage = consequence.get("trigger_stage", -1)  # -1 means any stage
		
		pending_consequences[consequence_id] = {
			"source_event": event_id,
			"trigger_turn": trigger_turn,
			"trigger_stage": trigger_stage,
			"effects": consequence.get("effects", {}),
			"narrative": consequence.get("narrative", ""),
			"severity": consequence.get("severity", "minor"),
			"can_be_prevented": consequence.get("can_be_prevented", false),
			"prevention_conditions": consequence.get("prevention_conditions", {}),
			"registered_turn": current_turn,
			"registered_stage": current_stage
		}
		
		print("  Registered future consequence: %s (triggers at turn %d)" % [consequence_id, trigger_turn])

func _register_consequence_chain(event_id: String, unlocked_events: Array, current_turn: int):
	if not consequence_chains.has(event_id):
		consequence_chains[event_id] = []
	
	for unlocked_event in unlocked_events:
		var chain_entry = {
			"unlocked_event_id": unlocked_event,
			"unlocked_at_turn": current_turn
		}
		consequence_chains[event_id].append(chain_entry)
		print("  Consequence chain: %s unlocks %s" % [event_id, unlocked_event])

func process_turn(current_turn: int, current_stage: int, game_state: Dictionary):
	var triggered_consequences = []
	
	# Check pending consequences
	for consequence_id in pending_consequences.keys():
		var consequence = pending_consequences[consequence_id]
		
		# Check if it should trigger this turn
		var should_trigger = false
		
		# Turn-based trigger
		if current_turn >= consequence.trigger_turn:
			# Stage-specific trigger
			if consequence.trigger_stage == -1 or consequence.trigger_stage == current_stage:
				should_trigger = true
		
		# Check prevention conditions
		if should_trigger and consequence.can_be_prevented:
			if _check_prevention_conditions(consequence.prevention_conditions, game_state):
				should_trigger = false
				print("Consequence %s prevented by game state" % consequence_id)
				_resolve_consequence(consequence_id, "prevented")
				continue
		
		if should_trigger:
			triggered_consequences.append(consequence_id)
	
	# Trigger consequences
	for consequence_id in triggered_consequences:
		_trigger_consequence(consequence_id, current_stage, game_state)
	
	return triggered_consequences

func _check_prevention_conditions(conditions: Dictionary, game_state: Dictionary) -> bool:
	# Check if player has met conditions to prevent this consequence
	
	# Resource thresholds
	if conditions.has("min_morale"):
		if game_state.get("morale", 0) < conditions.min_morale:
			return false
	
	if conditions.has("min_education"):
		if game_state.get("education", 0) < conditions.min_education:
			return false
	
	if conditions.has("min_resistance"):
		if game_state.get("resistance", 0) < conditions.min_resistance:
			return false
	
	# Trait requirements
	if conditions.has("required_traits"):
		var has_all_traits = true
		for required_trait in conditions.required_traits:
			if not game_state.get("active_traits", []).has(required_trait):
				has_all_traits = false
				break
		if not has_all_traits:
			return false
	
	# All conditions met - can prevent
	return true

func _trigger_consequence(consequence_id: String, current_stage: int, game_state: Dictionary):
	var consequence = pending_consequences[consequence_id]
	
	# Apply stage modifier to effects
	var stage_modifier = stage_modifiers.get(current_stage, 1.0)
	var modified_effects = {}
	
	for resource in consequence.effects.keys():
		var base_effect = consequence.effects[resource]
		modified_effects[resource] = base_effect * stage_modifier
	
	# Store triggered consequence
	consequence["triggered_stage"] = current_stage
	consequence["modified_effects"] = modified_effects
	
	consequence_triggered.emit(consequence_id, current_stage)
	
	print("Triggered consequence: %s at stage %d" % [consequence_id, current_stage])
	print("  Effects: ", modified_effects)
	print("  Narrative: ", consequence.narrative)
	
	# Move to resolved
	_resolve_consequence(consequence_id, "triggered")
	
	# Return effects to apply
	return modified_effects

func _resolve_consequence(consequence_id: String, outcome: String):
	if pending_consequences.has(consequence_id):
		var consequence = pending_consequences[consequence_id]
		consequence["resolution"] = outcome
		consequence["resolved_at"] = Time.get_ticks_msec()
		
		resolved_consequences.append(consequence)
		pending_consequences.erase(consequence_id)
		
		consequence_resolved.emit(consequence_id, outcome)

func get_choice_history() -> Array:
	return choice_history.duplicate()

func get_choices_by_stage(stage: int) -> Array:
	var stage_choices = []
	for choice in choice_history:
		if choice.stage == stage:
			stage_choices.append(choice)
	return stage_choices

func get_pending_consequences() -> Dictionary:
	return pending_consequences.duplicate()

func get_resolved_consequences() -> Array:
	return resolved_consequences.duplicate()

func has_made_choice(event_id: String) -> bool:
	for choice in choice_history:
		if choice.event_id == event_id:
			return true
	return false

func get_choice_for_event(event_id: String) -> Dictionary:
	for choice in choice_history:
		if choice.event_id == event_id:
			return choice.duplicate()
	return {}

func is_event_unlocked(event_id: String) -> bool:
	# Check if this event is unlocked by a consequence chain
	for source_event in consequence_chains.keys():
		for chain_entry in consequence_chains[source_event]:
			if chain_entry.unlocked_event_id == event_id:
				return true
	return false

func get_narrative_summary() -> Dictionary:
	var summary = {
		"total_choices": choice_history.size(),
		"choices_by_stage": {
			0: get_choices_by_stage(0).size(),
			1: get_choices_by_stage(1).size(),
			2: get_choices_by_stage(2).size()
		},
		"pending_consequences": pending_consequences.size(),
		"resolved_consequences": resolved_consequences.size(),
		"consequence_chains": consequence_chains.size()
	}
	
	return summary

func calculate_narrative_weight() -> float:
	# Calculate how much the player's choices have impacted the narrative
	var weight = 0.0
	
	# Each choice adds weight
	weight += choice_history.size() * 0.5
	
	# Triggered consequences add more weight
	for consequence in resolved_consequences:
		if consequence.get("resolution") == "triggered":
			match consequence.get("severity", "minor"):
				"minor":
					weight += 1.0
				"moderate":
					weight += 2.0
				"major":
					weight += 5.0
				"critical":
					weight += 10.0
	
	# Prevented consequences show player agency
	for consequence in resolved_consequences:
		if consequence.get("resolution") == "prevented":
			weight += 3.0
	
	return weight

func get_most_impactful_choices(count: int = 5) -> Array:
	# Return the choices that led to the most significant consequences
	var scored_choices = []
	
	for choice in choice_history:
		var score = 0.0
		
		# Check what consequences this choice created
		for consequence in resolved_consequences:
			if consequence.source_event == choice.event_id:
				match consequence.get("severity", "minor"):
					"minor":
						score += 1.0
					"moderate":
						score += 3.0
					"major":
						score += 7.0
					"critical":
						score += 15.0
		
		scored_choices.append({
			"choice": choice,
			"impact_score": score
		})
	
	# Sort by impact score
	scored_choices.sort_custom(func(a, b): return a.impact_score > b.impact_score)
	
	# Return top N
	var result = []
	for i in range(min(count, scored_choices.size())):
		result.append(scored_choices[i])
	
	return result

func clear_history():
	choice_history.clear()
	pending_consequences.clear()
	resolved_consequences.clear()
	consequence_chains.clear()
	print("Narrative consequence history cleared")

func export_narrative_data() -> Dictionary:
	return {
		"choice_history": choice_history,
		"pending_consequences": pending_consequences,
		"resolved_consequences": resolved_consequences,
		"consequence_chains": consequence_chains,
		"summary": get_narrative_summary(),
		"narrative_weight": calculate_narrative_weight()
	}

func import_narrative_data(data: Dictionary):
	if data.has("choice_history"):
		choice_history = data.choice_history
	if data.has("pending_consequences"):
		pending_consequences = data.pending_consequences
	if data.has("resolved_consequences"):
		resolved_consequences = data.resolved_consequences
	if data.has("consequence_chains"):
		consequence_chains = data.consequence_chains
	
	print("Imported narrative data: %d choices, %d pending consequences" % [choice_history.size(), pending_consequences.size()])
