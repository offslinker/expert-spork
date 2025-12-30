extends Node

signal turn_ended
signal turn_started(turn_number: int)

var current_turn: int = 1
var is_processing_turn: bool = false
var hud
var audio_manager
var map
var tile_renderer

func _ready():
	print("Game Manager initialized")
	await get_tree().process_frame
	hud = get_node_or_null("../GameHUD")
	audio_manager = get_node_or_null("../AudioManager")
	map = get_node_or_null("../Map")
	tile_renderer = get_node_or_null("../Map/TileRenderer")
	
	if hud:
		turn_started.connect(_on_turn_started)
	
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
	
	turn_ended.emit()
	
	current_turn += 1
	is_processing_turn = false
	start_turn()

func get_current_turn() -> int:
	return current_turn
