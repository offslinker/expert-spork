extends Node

# Mock ConsequenceTracker for testing

var choice_history: Array = []
var pending_consequences: Dictionary = {}
var consequence_chains: Dictionary = {}

func _init():
	choice_history = []
	pending_consequences = {}
	consequence_chains = {}
