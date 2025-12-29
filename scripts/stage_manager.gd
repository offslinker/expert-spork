extends Node

enum Stage {
	GENESIS,
	COLONIAL,
	LIBERATION
}

signal stage_changed(new_stage: Stage)

var current_stage: Stage = Stage.GENESIS

func _ready():
	print("Stage Manager initialized - Starting at Genesis")

func change_stage(new_stage: Stage):
	if current_stage == new_stage:
		return
	
	current_stage = new_stage
	print("Stage changed to: ", Stage.keys()[new_stage])
	stage_changed.emit(new_stage)

func get_current_stage() -> Stage:
	return current_stage

func get_stage_name() -> String:
	return Stage.keys()[current_stage]
