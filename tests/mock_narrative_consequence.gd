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
