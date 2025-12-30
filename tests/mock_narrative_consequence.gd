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
