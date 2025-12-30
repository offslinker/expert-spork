extends Node

# Mock NarrativeConsequence for testing

var choice_history: Array = []
var pending_consequences: Dictionary = {}
var resolved_consequences: Array = []
var consequence_chains: Dictionary = {}

func _init():
	choice_history = []
	pending_consequences = {}
	resolved_consequences = []
	consequence_chains = {}

func get_choices_by_stage(stage: int) -> Array:
	var choices = []
	for choice in choice_history:
		if choice.get("stage", -1) == stage:
			choices.append(choice)
	return choices

func has_made_choice(event_id: String) -> bool:
	for choice in choice_history:
		if choice.get("event_id", "") == event_id:
			return true
	return false

func get_narrative_summary() -> Dictionary:
	return {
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
