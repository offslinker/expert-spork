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
var resource_cascading
var replayability_system
var culture_system
var event_system
var development_system
var victory_system
var cultural_identity
var population_conversion
var suppression_system
var diplomatic_system
var dependency_system
var extermination_risk
var flourishing_system
var gameplay_balance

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
	resource_cascading = get_node_or_null("../ResourceCascading")
	replayability_system = get_node_or_null("../ReplayabilitySystem")
	culture_system = get_node_or_null("../CultureSystem")
	event_system = get_node_or_null("../EventSystem")
	development_system = get_node_or_null("../DevelopmentSystem")
	victory_system = get_node_or_null("../VictorySystem")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	population_conversion = get_node_or_null("../PopulationConversion")
	suppression_system = get_node_or_null("../SuppressionSystem")
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	dependency_system = get_node_or_null("../DependencySystem")
	extermination_risk = get_node_or_null("../ExterminationRisk")
	flourishing_system = get_node_or_null("../FlourishingSystem")
	gameplay_balance = get_node_or_null("../GameplayBalance")
	
	if gameplay_balance and resource_manager and stage_manager:
		gameplay_balance.setup(resource_manager, stage_manager)
	
	if hud:
		turn_started.connect(_on_turn_started)
	
	if resource_manager:
		resource_manager.resource_changed.connect(_on_resource_changed)
	
	# Connect resource cascading system
	if resource_cascading and resource_manager:
		resource_cascading.resource_manager = resource_manager
		resource_cascading.critical_resource_detected.connect(_on_critical_resource_detected)
	
	# Connect extermination risk system
	if extermination_risk:
		extermination_risk.flourishing_system = flourishing_system
		extermination_risk.suppression_system = suppression_system
		extermination_risk.resource_manager = resource_manager
		extermination_risk.critical_risk_detected.connect(_on_extermination_risk_critical)
		extermination_risk.extermination_attempt_imminent.connect(_on_extermination_imminent)
	
	if victory_system:
		victory_system.victory_achieved.connect(_on_victory_achieved)
		victory_system.defeat_triggered.connect(_on_defeat_triggered)
	
	# Generate unique playthrough content for replayability
	_generate_playthrough_content()
	
	# Apply initial Genesis stage balance
	if gameplay_balance:
		gameplay_balance.apply_stage_balance(0)
	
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
	
	# Process resource manager turn effects
	if resource_manager:
		resource_manager.process_turn()
	
	# Apply cascading effects (food → morale → education → resistance)
	if resource_cascading:
		resource_cascading.apply_cascading_effects()
	
	# Process extermination risk (only in Colonial and Liberation stages)
	if stage_manager and extermination_risk:
		var current_stage = stage_manager.get_current_stage()
		if current_stage >= 1:  # Colonial or Liberation stage
			var game_state = _get_game_state()
			extermination_risk.process_turn(game_state)
			
			# Check for triggered suppressions
			var triggers = extermination_risk.check_risk_thresholds(game_state)
			if triggers.size() > 0:
				_apply_extermination_triggers(triggers)
	
	# Check for defeat conditions
	if victory_system:
		_check_defeat_conditions()
	
	# Check for stage transitions
	_check_stage_transition()
	
	# Process diplomatic missions
	if diplomatic_system:
		diplomatic_system.process_turn()
	
	# Check victory conditions (only in Liberation stage)
	if stage_manager and stage_manager.get_current_stage() == 2:  # LIBERATION
		if victory_system:
			_check_victory_conditions()
	
	# Track player performance for dynamic balance
	if gameplay_balance:
		gameplay_balance.track_player_performance(current_turn)
	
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
		if gameplay_balance:
			gameplay_balance.apply_stage_balance(1)
		if hud:
			hud.show_notification("The colonial powers have arrived!\nYour culture is now under threat.")
	
	# Transition to Liberation stage at turn 60
	elif current_turn >= LIBERATION_STAGE_TURN and current_stage == 1:
		print("Transitioning to Liberation Stage")
		stage_manager.change_stage(2) # LIBERATION
		if gameplay_balance:
			gameplay_balance.apply_stage_balance(2)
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

# Collect current game state for victory system
func _get_game_state() -> Dictionary:
	var state = {}
	
	# Resource data
	if resource_manager:
		state["morale"] = resource_manager.get_resource("morale")
		state["education_level"] = resource_manager.get_resource("education")
		state["food"] = resource_manager.get_resource("food")
	
	# Cultural data
	if culture_system:
		var traits = culture_system.get_acquired_traits()
		var practices = culture_system.get_adopted_practices()
		state["cultural_institutions"] = traits.size()
		state["spiritual_practices_maintained"] = practices.size()
	
	# Cultural identity and preservation
	if cultural_identity:
		state["cultural_preservation"] = cultural_identity.get_identity_strength()
		state["language_preservation"] = cultural_identity.get_language_preservation()
		state["identity_strength"] = cultural_identity.get_identity_strength()
	
	# Population data
	if population_conversion:
		state["population_survival"] = population_conversion.get_unconverted_percentage()
		state["language_speakers"] = population_conversion.get_unconverted_percentage()
	
	# Development data
	if development_system:
		state["artistic_works"] = development_system.get_researched_count()
	
	# Stage and turn data
	if stage_manager:
		state["current_stage"] = stage_manager.get_current_stage()
	state["current_turn"] = current_turn
	
	# Diplomatic and international support data
	if diplomatic_system:
		var diplomatic_state = diplomatic_system.get_diplomatic_state()
		state.merge(diplomatic_state)
	else:
		# Fallback values if system not present
		state["international_support"] = 50
		state["diplomatic_missions"] = 2
		state["global_awareness"] = 40
		state["independence_recognized"] = false
		state["sovereignty_level"] = 100
	
	# Update sovereignty based on dependencies
	if diplomatic_system and dependency_system:
		var dep_data = {
			"military_dependency": dependency_system.dependency_levels.military,
			"economic_dependency": dependency_system.dependency_levels.economic,
			"debt_level": dependency_system.get_total_debt()
		}
		diplomatic_system.update_sovereignty(dep_data)
	
	# Penalties and costs
	state["casualties"] = 0
	state["infrastructure_damage"] = 0
	state["debt_level"] = 0
	
	return state

# Check for defeat conditions each turn
func _check_defeat_conditions():
	var game_state = _get_game_state()
	
	if victory_system.check_defeat_condition(game_state):
		var reason = victory_system.get_defeat_reason(game_state)
		_trigger_game_over("defeat", reason)

# Check for victory conditions (only in Liberation stage)
func _check_victory_conditions():
	var game_state = _get_game_state()
	var victories = victory_system.get_achieved_victories(game_state)
	
	if victories.size() > 0:
		# Get the highest-weighted victory
		var best_victory = victories[0]
		for victory in victories:
			if victory.score_weight > best_victory.score_weight:
				best_victory = victory
		
		_trigger_game_over("victory", best_victory.type)

# Handle victory achievement
func _on_victory_achieved(victory_type: String, score: int):
	print("Victory achieved: %s (Score: %d)" % [victory_type, score])
	
	if hud:
		var victory_data = victory_system.VICTORY_TYPES.get(victory_type, {})
		var message = victory_data.get("flavor_text", "Victory!")
		hud.show_notification(message)

# Handle defeat trigger
func _on_defeat_triggered(reason: String):
	print("Defeat triggered: %s" % reason)
	
	if hud:
		hud.show_notification("Game Over: " + reason)

# Trigger game over sequence
func _trigger_game_over(outcome: String, details: String):
	is_processing_turn = true  # Stop turn processing
	
	var game_state = _get_game_state()
	var final_outcome = victory_system.evaluate_game_outcome(game_state)
	
	print("=== GAME OVER ===")
	print("Outcome: ", outcome)
	print("Details: ", details)
	print("Final Score: ", final_outcome.score.total_score)
	print("Rank: ", final_outcome.score.rank)
	
	# Would show game over screen here
	if hud:
		var message = ""
		if outcome == "victory":
			var victory_data = victory_system.VICTORY_TYPES.get(details, {})
			message = victory_data.get("flavor_text", "Victory!")
		else:
			message = "Defeat: " + details
		
		message += "\n\nFinal Score: %d\nRank: %s" % [
			final_outcome.score.total_score,
			final_outcome.score.rank
		]
		hud.show_notification(message)

# Handle critical resource detection
func _on_critical_resource_detected(resource_type: String, value: float):
	if hud:
		var message = "WARNING: %s is critically low (%.1f)!" % [resource_type.capitalize(), value]
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.NEGATIVE)

# Handle critical extermination risk
func _on_extermination_risk_critical(risk_level: float, trigger_type: String):
	if hud:
		var message = "DANGER: Colonial authorities are preparing %s!\nRisk Level: %.0f%%" % [
			trigger_type.replace("_", " ").capitalize(),
			risk_level
		]
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.NEGATIVE)

# Handle imminent extermination
func _on_extermination_imminent(severity: String):
	if hud:
		var message = "CRITICAL: Extermination forces are mobilizing!\nTake immediate action to reduce cultural visibility!"
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.NEGATIVE)

# Apply effects from extermination triggers
func _apply_extermination_triggers(triggers: Array):
	if triggers.is_empty():
		return
	
	# Apply the most severe trigger
	var worst_trigger = triggers[-1]  # Triggers are ordered by threshold
	
	print("Extermination trigger activated: %s (%s)" % [
		worst_trigger.type,
		worst_trigger.severity
	])
	
	# Apply resource effects
	if resource_manager and worst_trigger.has("effects"):
		for effect_type in worst_trigger.effects.keys():
			if effect_type in ["morale", "education", "food", "resistance"]:
				resource_manager.add_resource(effect_type, worst_trigger.effects[effect_type])
	
	# Apply cultural preservation impact
	if cultural_identity and worst_trigger.effects.has("cultural_preservation"):
		var impact = worst_trigger.effects.cultural_preservation
		# Cultural identity system would handle this
		print("Cultural preservation impact: ", impact)
	
	# Apply population impact
	if population_conversion and worst_trigger.has("population_impact"):
		var casualties = worst_trigger.population_impact
		if casualties > 0:
			# Population conversion system could track casualties/losses
			print("Population casualties: ", casualties)
	
	# Show notification
	if hud:
		var message = "Colonial Response: %s\n%s" % [
			worst_trigger.type.replace("_", " ").capitalize(),
			worst_trigger.description
		]
		hud.show_notification(message)
