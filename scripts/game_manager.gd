extends Node

signal turn_ended
signal turn_started(turn_number: int)

var current_turn: int = 1
var is_processing_turn: bool = false

func _ready():
	print("Game Manager initialized")
	start_turn()

func start_turn():
	if is_processing_turn:
		return
	
	print("Turn %d started" % current_turn)
	turn_started.emit(current_turn)

func end_turn():
	if is_processing_turn:
		return
	
	is_processing_turn = true
	print("Turn %d ended" % current_turn)
	turn_ended.emit()
	
	current_turn += 1
	is_processing_turn = false
	start_turn()

func get_current_turn() -> int:
	return current_turn
