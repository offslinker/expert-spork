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
var replayability_system
var culture_system
var event_system
var development_system

# Playthrough content generated for replayability
var playthrough_content = {}
var playthrough_seed = 0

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
	replayability_system = get_node_or_null("../ReplayabilitySystem")
	culture_system = get_node_or_null("../CultureSystem")
	event_system = get_node_or_null("../EventSystem")
	development_system = get_node_or_null("../DevelopmentSystem")
	
	if hud:
		turn_started.connect(_on_turn_started)
	
	if resource_manager:
		resource_manager.resource_changed.connect(_on_resource_changed)
	
	# Generate unique playthrough content for replayability
	_generate_playthrough_content()
	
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

# Generate unique content for this playthrough using replayability system
func _generate_playthrough_content():
	if not replayability_system:
		print("Warning: ReplayabilitySystem not found - using default content")
		return
	
	# Use current time as seed or allow setting custom seed
	playthrough_seed = int(Time.get_ticks_msec())
	replayability_system.set_seed(playthrough_seed)
	
	# Generate varied content for this playthrough
	playthrough_content = replayability_system.generate_playthrough_content("normal")
	
	print("Playthrough generated with seed: ", playthrough_seed)
	print("  Traits: ", playthrough_content.traits.size())
	print("  Events: ", playthrough_content.events.size())
	print("  Challenges: ", playthrough_content.challenges.size())
	print("  Great People: ", playthrough_content.great_people.size())
	print("  Technologies: ", playthrough_content.technologies.size())
	
	# Apply playthrough-specific content to game systems
	_apply_playthrough_content()

# Apply the generated content to relevant game systems
func _apply_playthrough_content():
	# Apply traits to culture system
	if culture_system and playthrough_content.has("traits"):
		for trait_data in playthrough_content.traits:
			culture_system.add_available_trait(trait_data)
	
	# Set available events for event system
	if event_system and playthrough_content.has("events"):
		for event_data in playthrough_content.events:
			event_system.add_event_to_pool(event_data)
	
	# Set available technologies for development system  
	if development_system and playthrough_content.has("technologies"):
		for tech_data in playthrough_content.technologies:
			development_system.add_technology_option(tech_data)

# Get the current playthrough seed (for saving/loading)
func get_playthrough_seed() -> int:
	return playthrough_seed

# Load a playthrough with specific seed
func load_playthrough_with_seed(seed: int):
	playthrough_seed = seed
	if replayability_system:
		replayability_system.set_seed(seed)
		playthrough_content = replayability_system.generate_playthrough_content("normal")
		_apply_playthrough_content()
