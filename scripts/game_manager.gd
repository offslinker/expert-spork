extends Node

signal turn_ended
signal turn_started(turn_number: int)
signal stage_transition_check(turn_number: int)

var current_turn: int = 1
var is_processing_turn: bool = false
var hud
var audio_manager
var map
var tile_renderer
var stage_manager
var resource_manager

# Stage transition thresholds
const COLONIAL_STAGE_TURN = 30
const LIBERATION_STAGE_TURN = 60

func _ready():
	print("Game Manager initialized")
	await get_tree().process_frame
	hud = get_node_or_null("../GameHUD")
	audio_manager = get_node_or_null("../AudioManager")
	map = get_node_or_null("../Map")
	tile_renderer = get_node_or_null("../Map/TileRenderer")
	stage_manager = get_node_or_null("../StageManager")
	resource_manager = get_node_or_null("../ResourceManager")
	
	if hud:
		turn_started.connect(_on_turn_started)
	
	if resource_manager:
		resource_manager.resource_changed.connect(_on_resource_changed)
	
	# Initialize map and renderer
	if map and tile_renderer:
		map.generate_map()
		tile_renderer.initialize(map)
		tile_renderer.render_full_map()
	
	start_turn()

func _on_turn_started(turn: int):
	if hud:
		hud.update_turn(turn)
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.TURN_START)
	
	# Update objectives based on stage
	_update_objectives_for_stage()

func _update_objectives_for_stage():
	if not hud or not stage_manager:
		return
	
	var stage = stage_manager.get_current_stage()
	var objectives = ""
	
	match stage:
		0: # GENESIS
			objectives = "Develop your culture and prepare for the coming changes.\nBuild technologies, maintain morale, and preserve your traditions."
		1: # COLONIAL
			objectives = "Survive the colonial occupation.\nMaintain cultural identity while managing resources under suppression."
		2: # LIBERATION
			objectives = "Choose your path to freedom.\nPursue armed resistance or cultural renaissance to achieve liberation."
	
	hud.update_objectives(objectives)

func _on_resource_changed(resource_type: String, old_value: float, new_value: float):
	if hud and resource_manager:
		hud.update_resources(
			int(resource_manager.get_resource("food")),
			int(resource_manager.get_resource("morale")),
			int(resource_manager.get_resource("education"))
		)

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
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.TURN_END)
	
	# Check for stage transitions
	_check_stage_transition()
	
	turn_ended.emit()
	
	current_turn += 1
	is_processing_turn = false
	start_turn()

func _check_stage_transition():
	if not stage_manager:
		return
	
	var current_stage = stage_manager.get_current_stage()
	
	# Transition to Colonial stage at turn 30
	if current_turn >= COLONIAL_STAGE_TURN and current_stage == 0:
		print("Transitioning to Colonial Stage")
		stage_manager.change_stage(1) # COLONIAL
		if hud:
			hud.show_notification("The colonial powers have arrived!\nYour culture is now under threat.")
	
	# Transition to Liberation stage at turn 60
	elif current_turn >= LIBERATION_STAGE_TURN and current_stage == 1:
		print("Transitioning to Liberation Stage")
		stage_manager.change_stage(2) # LIBERATION
		if hud:
			hud.show_notification("The time for liberation has come!\nChoose your path to freedom.")

func get_current_turn() -> int:
	return current_turn
