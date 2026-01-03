extends Node

signal turn_ended
signal turn_started(turn_number: int)
signal stage_transition_check(turn_number: int)

var current_turn: int = 1
var is_processing_turn: bool = false
var hud
var left_hud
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
var stage3_diplomatic
var dependency_system
var extermination_risk
var flourishing_system
var gameplay_balance
var save_system
var tutorial_system
var tutorial_popup
var territorial_integrity
var international_legitimacy
var morale_stability
var education_impact
var resistance_scaling
var modding_system
var mod_loader
var data_loader
var content_summary_generator
var event_state_tracker
var cultural_asset_visualization
var end_game_summary
var narrative_consequence
var ui_theme_manager
var cultural_output_system
var foundational_bonus_tracker
var dangerous_flourishing_system
var symbolic_core_loop
var periodic_event_system

# Playthrough content generated for replayability
var playthrough_content = {}
var playthrough_seed = 0

# Game end state tracking
var is_showing_end_summary = false

# Stage transition thresholds
const COLONIAL_STAGE_TURN = 11
const LIBERATION_STAGE_TURN = 21
const MAX_TURNS = 30

func _ready():
	print("Game Manager initialized")
	await get_tree().process_frame
	left_hud = get_node_or_null("../LeftHUD")
	var right_hud = get_node_or_null("../RightHUD")
	hud = right_hud if right_hud else left_hud  # Use right_hud as main reference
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
	stage3_diplomatic = get_node_or_null("../Stage3Diplomatic")
	dependency_system = get_node_or_null("../DependencySystem")
	extermination_risk = get_node_or_null("../ExterminationRisk")
	flourishing_system = get_node_or_null("../FlourishingSystem")
	gameplay_balance = get_node_or_null("../GameplayBalance")
	save_system = get_node_or_null("../SaveSystem")
	tutorial_system = get_node_or_null("../TutorialSystem")
	tutorial_popup = get_node_or_null("../TutorialPopup")
	territorial_integrity = get_node_or_null("../TerritorialIntegrity")
	international_legitimacy = get_node_or_null("../InternationalLegitimacy")
	morale_stability = get_node_or_null("../MoraleStability")
	education_impact = get_node_or_null("../EducationImpact")
	resistance_scaling = get_node_or_null("../ResistanceScaling")
	modding_system = get_node_or_null("../ModdingSystem")
	mod_loader = get_node_or_null("../ModLoader")
	data_loader = get_node_or_null("../DataLoader")
	content_summary_generator = get_node_or_null("../ContentSummaryGenerator")
	event_state_tracker = get_node_or_null("../EventStateTracker")
	cultural_asset_visualization = get_node_or_null("../Map/CulturalAssetVisualization")
	end_game_summary = get_node_or_null("../EndGameSummary")
	narrative_consequence = get_node_or_null("../NarrativeConsequence")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	cultural_output_system = get_node_or_null("../CulturalOutputSystem")
	foundational_bonus_tracker = get_node_or_null("../FoundationalBonusTracker")
	dangerous_flourishing_system = get_node_or_null("../DangerousFlourishingSystem")
	symbolic_core_loop = get_node_or_null("../SymbolicCoreLoop")
	periodic_event_system = get_node_or_null("../PeriodicEventSystem")
	
	# Setup UI theme manager
	if ui_theme_manager and stage_manager:
		ui_theme_manager.set_current_stage(stage_manager.current_stage)
		stage_manager.stage_changed.connect(_on_stage_changed_theme)
	
	# Setup modding system integration
	if mod_loader and modding_system and data_loader:
		mod_loader.setup(modding_system, data_loader)
		mod_loader.all_mods_loaded.connect(_on_mods_loaded)
		mod_loader.mod_load_error.connect(_on_mod_load_error)
	
	# Setup content summary generator
	if content_summary_generator and modding_system and data_loader:
		content_summary_generator.setup(modding_system, data_loader)
	
	if tutorial_popup and tutorial_system:
		tutorial_popup.set_tutorial_system(tutorial_system)
	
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
	
	# Connect periodic event system
	if periodic_event_system:
		periodic_event_system.periodic_event_triggered.connect(_on_periodic_event_triggered)
	
	if victory_system:
		victory_system.victory_achieved.connect(_on_victory_achieved)
		victory_system.defeat_triggered.connect(_on_defeat_triggered)
	
	# Connect morale stability system
	if morale_stability and resource_manager:
		morale_stability.resource_manager = resource_manager
		var territory_control = get_node_or_null("../TerritoryControl")
		if territory_control:
			morale_stability.territory_control = territory_control
		morale_stability.critical_unhappiness_detected.connect(_on_critical_unhappiness)
		morale_stability.initialize()
	
	# Connect education impact system
	if education_impact and resource_manager:
		education_impact.resource_manager = resource_manager
		education_impact.culture_system = culture_system
		education_impact.development_system = development_system
	
	# Connect cultural output system
	if cultural_output_system and resource_manager and culture_system and education_impact:
		var great_people = get_node_or_null("../GreatPeopleSystem")
		cultural_output_system.initialize(resource_manager, culture_system, education_impact, great_people)
	
	# Connect foundational bonus tracker
	if foundational_bonus_tracker and development_system and stage_manager and resource_manager:
		foundational_bonus_tracker.initialize(development_system, stage_manager, resource_manager)
	
	# Connect dangerous flourishing system
	if dangerous_flourishing_system and flourishing_system and extermination_risk and cultural_output_system:
		dangerous_flourishing_system.initialize(
			flourishing_system, 
			extermination_risk, 
			cultural_output_system,
			suppression_system,
			resource_manager,
			stage_manager
		)
	
	# Connect resistance scaling system
	if resistance_scaling and resource_manager:
		resistance_scaling.resource_manager = resource_manager
		resistance_scaling.suppression_system = suppression_system
		var resistance_movement_node = get_node_or_null("../ResistanceMovement")
		if resistance_movement_node:
			resistance_scaling.resistance_movement = resistance_movement_node
	
	# Connect end game summary
	if end_game_summary:
		end_game_summary.restart_requested.connect(_on_restart_requested)
		end_game_summary.main_menu_requested.connect(_on_main_menu_requested)
	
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
		
		# Initialize cultural visualization
		if cultural_asset_visualization:
			cultural_asset_visualization.setup(map, tile_renderer)
	
	start_turn()

func _on_turn_started(turn: int):
	if left_hud:
		left_hud.update_turn(turn)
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
	if left_hud and resource_manager:
		left_hud.update_resources(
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
	
	# Process morale stability system
	if morale_stability:
		morale_stability.process_turn()
	
	# Process education impact system
	if education_impact:
		education_impact.process_turn()
	
	# Process cultural output system
	if cultural_output_system:
		cultural_output_system.process_turn(current_turn)
	
	# Process dangerous flourishing system (Colonial stage only)
	if dangerous_flourishing_system:
		dangerous_flourishing_system.process_turn(current_turn)
	
	# Process resistance scaling system (only in Colonial and Liberation stages)
	if resistance_scaling and stage_manager:
		var current_stage = stage_manager.get_current_stage()
		if current_stage >= 1:  # Colonial or Liberation stage
			resistance_scaling.process_turn()
	
	# Process periodic events
	if periodic_event_system and stage_manager:
		periodic_event_system.process_turn(current_turn, stage_manager.get_current_stage())
	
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
	
	# Process diplomatic missions
	if diplomatic_system:
		diplomatic_system.process_turn()
	
	# Process Stage 3 diplomatic interactions
	if stage3_diplomatic and stage_manager and stage_manager.get_current_stage() == 2:
		var game_state = _get_game_state()
		stage3_diplomatic.process_turn(current_turn, game_state)
	
	# Check victory conditions (only in Liberation stage)
	if stage_manager and stage_manager.get_current_stage() == 2:  # LIBERATION
		if victory_system:
			_check_victory_conditions()
	
	# Track player performance for dynamic balance
	if gameplay_balance:
		gameplay_balance.track_player_performance(current_turn)
	
	# Notify HUD to refresh action menu
	if hud:
		hud.on_turn_ended()
	
	turn_ended.emit()
	
	current_turn += 1
	
	print("Turn ended. New turn: %d (MAX_TURNS: %d)" % [current_turn, MAX_TURNS])
	
	# Check if we've exceeded the maximum turn limit (AFTER incrementing)
	if current_turn > MAX_TURNS:
		print("Turn limit exceeded! Triggering game end...")
		_trigger_turn_limit_end()
		return  # Don't continue to next turn
	
	# Check for stage transitions (after turn increment)
	_check_stage_transition()
	
	# Increment turn in event state tracker
	if event_state_tracker:
		event_state_tracker.increment_turn()
	
	is_processing_turn = false
	start_turn()

func _check_stage_transition():
	if not stage_manager:
		return
	
	var current_stage = stage_manager.get_current_stage()
	
	# Transition to Colonial stage at turn 11
	if current_turn >= COLONIAL_STAGE_TURN and current_stage == 0:
		print("Transitioning to Colonial Stage")
		stage_manager.change_stage(1) # COLONIAL
		if gameplay_balance:
			gameplay_balance.apply_stage_balance(1)
		if hud:
			hud.show_notification("The colonial powers have arrived!\nYour culture is now under threat.")
	
	# Transition to Liberation stage at turn 21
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
	
	# Territorial integrity data
	if territorial_integrity:
		state["territorial_integrity"] = territorial_integrity.current_integrity
	else:
		state["territorial_integrity"] = 100.0
	
	# International legitimacy data
	if international_legitimacy:
		state["international_legitimacy"] = international_legitimacy.current_legitimacy
		state["recognition_count"] = international_legitimacy.bilateral_relations.size()
	else:
		state["international_legitimacy"] = 0.0
		state["recognition_count"] = 0
	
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
		# Don't call _trigger_game_over here - the signal handler will do it
		# Just emit the signal or let victory_system emit it
		# Actually, check_defeat_condition already emits the signal in victory_system
		# So we don't need to do anything here!
		pass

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

# Handle reaching maximum turn limit
func _trigger_turn_limit_end():
	print("=== TURN LIMIT REACHED ===")
	print("Turn limit reached (Turn %d). Evaluating final outcome..." % current_turn)
	print("end_game_summary available: %s" % ("YES" if end_game_summary else "NO"))
	
	# Get final game state
	var game_state = _get_game_state()
	print("Game state collected: ", game_state.keys())
	
	# Check if any victory conditions were met
	if victory_system:
		print("Checking victory system...")
		var victories = victory_system.get_achieved_victories(game_state)
		print("Victories found: ", victories.size())
		if victories.size() > 0:
			# Player achieved victory by turn 30
			var best_victory = victories[0]
			for victory in victories:
				if victory.score_weight > best_victory.score_weight:
					best_victory = victory
			print("Triggering victory: ", best_victory.type)
			_trigger_game_over("victory", best_victory.type)
			return
	
	# No victory achieved - evaluate based on performance
	print("No victory found, evaluating performance...")
	var outcome = _evaluate_final_outcome(game_state)
	print("Outcome: ", outcome)
	print("Calling _trigger_game_over...")
	_trigger_game_over(outcome.result, outcome.reason)

func _evaluate_final_outcome(game_state: Dictionary) -> Dictionary:
	"""Evaluate final outcome when turn limit is reached without clear victory/defeat"""
	var score = 0
	var reasons = []
	
	# Evaluate cultural identity
	if game_state.has("cultural_identity") and game_state.cultural_identity > 70:
		score += 30
		reasons.append("Strong cultural preservation")
	elif game_state.has("cultural_identity") and game_state.cultural_identity < 30:
		score -= 30
		reasons.append("Weak cultural identity")
	
	# Evaluate resources
	if game_state.has("morale") and game_state.morale > 60:
		score += 20
		reasons.append("Good morale")
	elif game_state.has("morale") and game_state.morale < 30:
		score -= 20
		reasons.append("Low morale")
	
	# Evaluate territorial control
	if game_state.has("territories_controlled"):
		var control_percent = (game_state.territories_controlled * 100.0) / game_state.get("total_territories", 1)
		if control_percent > 50:
			score += 25
			reasons.append("Majority territorial control")
		elif control_percent < 25:
			score -= 25
			reasons.append("Limited territorial control")
	
	# Evaluate diplomatic standing
	if game_state.has("international_support") and game_state.international_support > 50:
		score += 15
		reasons.append("Strong international support")
	
	# Determine outcome based on score
	var result = "defeat"
	var reason = "Time ran out. "
	
	if score >= 50:
		result = "victory"
		reason = "Successful resistance. " + ", ".join(reasons)
	elif score >= 0:
		result = "defeat"
		reason = "Incomplete liberation. " + ", ".join(reasons)
	else:
		result = "defeat"
		reason = "Failed resistance. " + ", ".join(reasons)
	
	return {"result": result, "reason": reason}

# Handle victory achievement
func _on_victory_achieved(victory_type: String, score: int):
	print("Victory achieved: %s (Score: %d)" % [victory_type, score])
	
	if hud:
		var victory_data = victory_system.VICTORY_TYPES.get(victory_type, {})
		var message = victory_data.get("flavor_text", "Victory!")
		hud.show_notification(message)
	
	# Trigger game over through unified path
	_trigger_game_over("victory", victory_type)

# Handle defeat trigger
func _on_defeat_triggered(reason: String):
	print("Defeat triggered: %s" % reason)
	
	if hud:
		hud.show_notification("Game Over: " + reason)
	
	# Trigger game over through unified path
	_trigger_game_over("defeat", reason)

# Trigger game over sequence
func _trigger_game_over(outcome: String, details: String):
	# Prevent multiple game over triggers
	if is_showing_end_summary:
		print("Game over already triggered, ignoring additional call")
		return
	
	is_processing_turn = true  # Stop turn processing
	
	print("=== GAME OVER ===")
	print("Outcome: ", outcome)
	print("Details: ", details)
	
	# Show end game summary with appropriate data
	if outcome == "victory":
		_show_end_game_summary(details, false)
	else:
		_show_end_game_summary("", true, details)

# Handle critical resource detection
func _on_critical_resource_detected(resource_type: String, value: float):
	if hud:
		var message = "WARNING: %s is critically low (%.1f)!" % [resource_type.capitalize(), value]
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.RESOURCE_LOSS)

# Handle critical extermination risk
func _on_extermination_risk_critical(risk_level: float, trigger_type: String):
	if hud:
		var message = "DANGER: Colonial authorities are preparing %s!\nRisk Level: %.0f%%" % [
			trigger_type.replace("_", " ").capitalize(),
			risk_level
		]
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.RESOURCE_LOSS)

# Handle imminent extermination
func _on_extermination_imminent(severity: String):
	if hud:
		var message = "CRITICAL: Extermination forces are mobilizing!\nTake immediate action to reduce cultural visibility!"
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.RESOURCE_LOSS)

func _on_critical_unhappiness():
	if hud:
		var message = "WARNING: Population happiness is critically low!\nPeople are demoralized and losing hope."
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.RESOURCE_LOSS)
	
	# Apply additional effects for critical unhappiness
	if resource_manager:
		# Reduce productivity
		resource_manager.add_resource("food", -5.0)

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

# Serialize complete game state for saving
func serialize_game_state() -> Dictionary:
	var state = {}
	
	# Core game data
	state["current_turn"] = current_turn
	state["playthrough_seed"] = playthrough_seed
	
	# Stage
	if stage_manager:
		state["current_stage"] = stage_manager.get_current_stage()
	
	# Resources
	if resource_manager:
		state["resources"] = {
			"food": resource_manager.get_resource("food"),
			"morale": resource_manager.get_resource("morale"),
			"education": resource_manager.get_resource("education"),
			"resistance": resource_manager.get_resource("resistance")
		}
	
	# Culture system
	if culture_system:
		state["culture"] = {
			"acquired_traits": culture_system.get_acquired_traits(),
			"adopted_practices": culture_system.get_adopted_practices()
		}
	
	# Development
	if development_system:
		state["development"] = {
			"researched_technologies": development_system.get_researched_technologies(),
			"available_technologies": development_system.get_available_technologies()
		}
	
	# Great people
	if has_node("../GreatPeopleSystem"):
		var great_people_system = get_node("../GreatPeopleSystem")
		state["great_people"] = {
			"emerged_people": great_people_system.get_emerged_people(),
			"available_pool": great_people_system.get_available_pool()
		}
	
	# Cultural identity
	if cultural_identity:
		state["cultural_identity"] = {
			"identity_strength": cultural_identity.get_identity_strength(),
			"language_preservation": cultural_identity.get_language_preservation()
		}
	
	# Population conversion
	if population_conversion:
		state["population"] = {
			"unconverted_percentage": population_conversion.get_unconverted_percentage(),
			"conversion_rate": population_conversion.get_conversion_rate()
		}
	
	# Suppression system
	if suppression_system:
		state["suppression"] = {
			"suppression_level": suppression_system.get_suppression_level(),
			"suppressed_traits": suppression_system.get_suppressed_traits()
		}
	
	# Diplomatic system
	if diplomatic_system:
		state["diplomacy"] = diplomatic_system.get_diplomatic_state()
	
	# Dependency system
	if dependency_system:
		state["dependencies"] = {
			"military": dependency_system.dependency_levels.military,
			"economic": dependency_system.dependency_levels.economic,
			"total_debt": dependency_system.get_total_debt()
		}
	
	# Stage 3 systems
	if has_node("../Stage3System"):
		var stage3_system = get_node("../Stage3System")
		state["stage3"] = {
			"chosen_path": stage3_system.get_chosen_path(),
			"path_progress": stage3_system.get_current_progress()
		}
	
	# Military resistance (if active)
	if has_node("../MilitaryResistance"):
		var military_resistance = get_node("../MilitaryResistance")
		state["military_resistance"] = {
			"active_units": military_resistance.get_active_units(),
			"supply_points": military_resistance.get_supply_points()
		}
	
	# Cultural renaissance (if active)
	if has_node("../CulturalRenaissance"):
		var cultural_renaissance = get_node("../CulturalRenaissance")
		state["cultural_renaissance"] = {
			"cultural_output": cultural_renaissance.get_cultural_output(),
			"soft_power": cultural_renaissance.get_soft_power()
		}
	
	# Map state
	if map:
		state["map"] = {
			"revealed_tiles": map.get_revealed_tiles(),
			"village_data": map.get_village_data()
		}
	
	# Event system state
	if event_system:
		state["events"] = {
			"triggered_events": event_system.get_triggered_events()
		}
	
	# Territorial integrity
	if territorial_integrity:
		state["territorial_integrity"] = territorial_integrity.get_integrity_data()
	
	# International legitimacy
	if international_legitimacy:
		state["international_legitimacy"] = international_legitimacy.get_legitimacy_data()
	
	# Morale stability
	if morale_stability:
		state["morale_stability"] = morale_stability.get_save_data()
	
	# Education impact
	if education_impact:
		state["education_impact"] = education_impact.get_save_data()
	
	# Resistance scaling
	if resistance_scaling:
		state["resistance_scaling"] = resistance_scaling.get_save_data()
	
	# Event state tracker
	if event_state_tracker:
		state["event_state_tracker"] = event_state_tracker.save_state()
	
	# Periodic event system
	if periodic_event_system:
		state["periodic_event_system"] = periodic_event_system.save_state()
	
	# Cultural asset visualization
	if cultural_asset_visualization:
		state["cultural_visualization"] = cultural_asset_visualization.save_state()
	
	return state

# Deserialize and restore game state from save
func deserialize_game_state(state: Dictionary) -> bool:
	if state.is_empty():
		push_error("Cannot load empty game state")
		return false
	
	# Restore core data
	current_turn = state.get("current_turn", 1)
	playthrough_seed = state.get("playthrough_seed", 0)
	
	# Regenerate playthrough content with saved seed
	if playthrough_seed > 0:
		load_playthrough_with_seed(playthrough_seed)
	
	# Restore stage
	if state.has("current_stage") and stage_manager:
		stage_manager.change_stage(state.current_stage)
		if gameplay_balance:
			gameplay_balance.apply_stage_balance(state.current_stage)
	
	# Restore resources
	if state.has("resources") and resource_manager:
		for resource_type in state.resources.keys():
			resource_manager.set_resource(resource_type, state.resources[resource_type])
	
	# Restore culture
	if state.has("culture") and culture_system:
		culture_system.restore_state(state.culture)
	
	# Restore development
	if state.has("development") and development_system:
		development_system.restore_state(state.development)
	
	# Restore great people
	if state.has("great_people") and has_node("../GreatPeopleSystem"):
		var great_people_system = get_node("../GreatPeopleSystem")
		great_people_system.restore_state(state.great_people)
	
	# Restore cultural identity
	if state.has("cultural_identity") and cultural_identity:
		cultural_identity.restore_state(state.cultural_identity)
	
	# Restore population
	if state.has("population") and population_conversion:
		population_conversion.restore_state(state.population)
	
	# Restore suppression
	if state.has("suppression") and suppression_system:
		suppression_system.restore_state(state.suppression)
	
	# Restore diplomacy
	if state.has("diplomacy") and diplomatic_system:
		diplomatic_system.restore_state(state.diplomacy)
	
	# Restore dependencies
	if state.has("dependencies") and dependency_system:
		dependency_system.restore_state(state.dependencies)
	
	# Restore stage 3 data
	if state.has("stage3") and has_node("../Stage3System"):
		var stage3_system = get_node("../Stage3System")
		stage3_system.restore_state(state.stage3)
	
	# Restore military resistance
	if state.has("military_resistance") and has_node("../MilitaryResistance"):
		var military_resistance = get_node("../MilitaryResistance")
		military_resistance.restore_state(state.military_resistance)
	
	# Restore cultural renaissance
	if state.has("cultural_renaissance") and has_node("../CulturalRenaissance"):
		var cultural_renaissance = get_node("../CulturalRenaissance")
		cultural_renaissance.restore_state(state.cultural_renaissance)
	
	# Restore map
	if state.has("map") and map:
		map.restore_state(state.map)
		if tile_renderer:
			tile_renderer.render_full_map()
	
	# Restore events
	if state.has("events") and event_system:
		event_system.restore_state(state.events)
	
	# Restore territorial integrity
	if state.has("territorial_integrity") and territorial_integrity:
		territorial_integrity.set_integrity_data(state.territorial_integrity)
	
	# Restore international legitimacy
	if state.has("international_legitimacy") and international_legitimacy:
		international_legitimacy.set_legitimacy_data(state.international_legitimacy)
	
	# Restore morale stability
	if state.has("morale_stability") and morale_stability:
		morale_stability.load_save_data(state.morale_stability)
	
	# Restore education impact
	if state.has("education_impact") and education_impact:
		education_impact.load_save_data(state.education_impact)
	
	# Restore resistance scaling
	if state.has("resistance_scaling") and resistance_scaling:
		resistance_scaling.load_save_data(state.resistance_scaling)
	
	# Restore event state tracker
	if state.has("event_state_tracker") and event_state_tracker:
		event_state_tracker.load_state(state.event_state_tracker)
	
	# Restore periodic event system
	if state.has("periodic_event_system") and periodic_event_system:
		periodic_event_system.load_state(state.periodic_event_system)
	
	# Restore cultural visualization
	if state.has("cultural_visualization") and cultural_asset_visualization:
		cultural_asset_visualization.load_state(state.cultural_visualization)
	
	# Update UI
	if left_hud:
		left_hud.update_turn(current_turn)
		if resource_manager:
			left_hud.update_resources(
				int(resource_manager.get_resource("food")),
				int(resource_manager.get_resource("morale")),
				int(resource_manager.get_resource("education"))
			)
	if hud:
		_update_objectives_for_stage()
	
	print("Game state restored successfully")
	return true

# Save game through save system
func save_game(save_name: String) -> bool:
	if not save_system:
		push_error("Save system not available")
		return false
	
	var game_state = serialize_game_state()
	return save_system.save_game(save_name, game_state)

# Load game through save system
func load_game(save_name: String) -> bool:
	if not save_system:
		push_error("Save system not available")
		return false
	
	var game_state = save_system.load_game(save_name)
	if game_state.is_empty():
		return false
	
	return deserialize_game_state(game_state)

# Autosave
func autosave() -> bool:
	if not save_system:
		return false
	
	var game_state = serialize_game_state()
	return save_system.autosave(game_state)

# Mod system callbacks
func _on_mods_loaded(mod_count: int):
	print("ModLoader: %d mods loaded successfully" % mod_count)
	if mod_loader:
		var stats = mod_loader.get_content_stats()
		print("Content Registry Stats:")
		print("  Total content: ", stats.get("total_content", 0))
		print("  Loaded mods: ", stats.get("loaded_mods", 0))
		if stats.has("by_type"):
			for type_name in stats.by_type.keys():
				print("  %s: %d" % [type_name, stats.by_type[type_name]])

func _on_mod_load_error(mod_id: String, error_message: String):
	push_error("ModLoader Error for '%s': %s" % [mod_id, error_message])

# Show end game summary screen
func _show_end_game_summary(victory_type: String, is_defeat: bool, defeat_reason: String = ""):
	# Prevent recursive calls
	if is_showing_end_summary:
		print("Already showing end game summary, ignoring recursive call")
		return
	
	if not end_game_summary:
		print("End game summary not available")
		return
	
	is_showing_end_summary = true
	
	# Collect game data for summary
	var game_state = _get_game_state()
	# Calculate score directly without triggering game condition checks
	# (we're already in a game-over state, don't re-evaluate)
	var final_score = 0
	if victory_system and victory_system.has_method("calculate_victory_score"):
		var score_data = victory_system.calculate_victory_score(game_state)
		final_score = score_data.get("total_score", 0) if typeof(score_data) == TYPE_DICTIONARY else 0
	
	# Build summary data
	var summary_data = {
		"victory_type": victory_type,
		"final_score": final_score,
		"turns_played": current_turn,
		"stage_reached": stage_manager.current_stage if stage_manager else 0,
		"key_choices": _get_key_choices(),
		"great_people": _get_great_people_summary(),
		"final_stats": _get_final_stats(),
		"cultural_traits_preserved": _get_preserved_traits(),
		"territories_held": _get_territories_held(),
		"total_territories": _get_total_territories(),
		"achievements": _get_achievements({})  # Pass empty dict since we're not using final_outcome
	}
	
	# Add defeat reason if applicable
	if is_defeat:
		summary_data["defeat_reason"] = defeat_reason
	
	# Display summary
	end_game_summary.display_summary(summary_data)
	print("End game summary displayed")

func _get_key_choices() -> Array:
	"""Get key player choices from narrative consequence system"""
	if not narrative_consequence:
		return []
	
	var choices = []
	var history = narrative_consequence.choice_history
	
	# Get up to 10 most significant choices
	var max_choices = min(10, history.size())
	for i in range(max_choices):
		var choice = history[i]
		choices.append({
			"turn": choice.get("turn", 0),
			"event": choice.get("event_id", "Unknown Event"),
			"choice": choice.get("choice_data", {}).get("text", "Unknown Choice")
		})
	
	return choices

func _get_great_people_summary() -> Array:
	"""Get list of great people that emerged"""
	if not culture_system:
		return []
	
	var great_people_system = get_node_or_null("../GreatPeopleSystem")
	if not great_people_system:
		return []
	
	var people = []
	if great_people_system.has_method("get_emerged_people"):
		var emerged = great_people_system.get_emerged_people()
		for person_id in emerged:
			# person_id is a String, need to get the actual person object
			if great_people_system.has_method("get_person"):
				var person = great_people_system.get_person(person_id)
				if person:
					people.append({
						"name": person.name if "name" in person else "Unknown",
						"type": person.type if "type" in person else "unknown"
					})
			else:
				# Fallback: just use the ID
				people.append({
					"name": person_id,
					"type": "unknown"
				})
	
	return people

func _get_final_stats() -> Dictionary:
	"""Get final game statistics"""
	var stats = {}
	
	if resource_manager:
		stats["morale"] = int(resource_manager.get_resource("morale"))
		stats["education_level"] = int(resource_manager.get_resource("education"))
	
	if cultural_identity:
		stats["cultural_preservation"] = cultural_identity.get_identity_percentage()
	
	if population_conversion:
		stats["population_survival"] = int(population_conversion.get_unconverted_percentage())
	
	var territory_control = get_node_or_null("../TerritoryControl")
	if territory_control:
		var total = _get_total_territories()
		var held = _get_territories_held()
		stats["territorial_control"] = int((float(held) / float(total)) * 100.0) if total > 0 else 0
	
	if international_legitimacy:
		stats["international_support"] = int(international_legitimacy.current_legitimacy)
	
	stats["independence"] = stage_manager.current_stage == 2 if stage_manager else false
	
	return stats

func _get_preserved_traits() -> Array:
	"""Get preserved cultural traits"""
	if not culture_system:
		return []
	
	var traits = []
	if culture_system.has_method("get_active_traits"):
		var active_traits = culture_system.get_active_traits()
		for trait_item in active_traits:
			traits.append(trait_item.get("name", "Unknown Trait"))
	
	return traits

func _get_territories_held() -> int:
	"""Get number of territories under player control"""
	var territory_control = get_node_or_null("../TerritoryControl")
	if territory_control and territory_control.has_method("get_controlled_territories"):
		return territory_control.get_controlled_territories().size()
	return 0

func _get_total_territories() -> int:
	"""Get total number of territories"""
	if map and map.has_method("get_total_territories"):
		return map.get_total_territories()
	return 12  # Default fallback

func _get_achievements(final_outcome: Dictionary) -> Array:
	"""Get achievements based on game outcome"""
	var achievements = []
	
	# Add victory-specific achievements
	if final_outcome.has("victories"):
		for victory in final_outcome.victories:
			achievements.append(victory.get("name", "Unknown Achievement"))
	
	# Add milestone achievements
	if current_turn >= LIBERATION_STAGE_TURN:
		achievements.append("Reached Liberation Era")
	
	if _get_territories_held() >= _get_total_territories():
		achievements.append("Full Territorial Control")
	
	if resource_manager and resource_manager.get_resource("morale") >= 80:
		achievements.append("High Morale Maintained")
	
	return achievements

func _on_restart_requested():
	"""Handle restart request from end game summary"""
	print("Restarting game...")
	# Reset game state
	current_turn = 1
	is_processing_turn = false
	is_showing_end_summary = false
	
	# Hide summary
	if end_game_summary:
		end_game_summary.hide_summary()
	
	# Restart the game
	get_tree().reload_current_scene()

func _on_main_menu_requested():
	"""Handle main menu request from end game summary"""
	print("Returning to main menu...")
	is_showing_end_summary = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_stage_changed_theme(new_stage: int):
	"""Handle stage change for theme updates"""
	if ui_theme_manager:
		ui_theme_manager.set_current_stage(new_stage)
		print("UI theme updated for stage %d" % new_stage)
	
	# Update symbolic core loop with stage change
	if symbolic_core_loop:
		symbolic_core_loop.update_from_game_stage(new_stage)

func _on_periodic_event_triggered(event_data: Dictionary):
	"""Handle periodic narrative events"""
	if hud:
		var message = "%s\n\n%s" % [event_data.title, event_data.description]
		hud.show_notification(message)
	
	if audio_manager:
		audio_manager.play_sfx(audio_manager.SFX.EVENT)
