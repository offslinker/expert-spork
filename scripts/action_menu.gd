extends Node

signal action_selected(action_id: String)
signal action_completed(action_id: String, success: bool)

enum ActionCategory {
	DEVELOPMENT,
	CULTURAL,
	MILITARY,
	DIPLOMATIC,
	ECONOMIC,
	RESISTANCE
}

var stage_manager
var resource_manager
var culture_system
var development_system
var cultural_identity
var military_resistance
var diplomatic_system
var stage3_diplomatic
var stage3_system
var international_legitimacy

var available_actions: Array = []
var action_costs: Dictionary = {}
var action_cooldowns: Dictionary = {}

func _ready():
	await get_tree().process_frame
	_connect_systems()

func _connect_systems():
	stage_manager = get_node_or_null("../StageManager")
	if not stage_manager:
		stage_manager = get_node_or_null("StageManager")
	
	resource_manager = get_node_or_null("../ResourceManager")
	if not resource_manager:
		resource_manager = get_node_or_null("ResourceManager")
	
	culture_system = get_node_or_null("../CultureSystem")
	if not culture_system:
		culture_system = get_node_or_null("CultureSystem")
	
	development_system = get_node_or_null("../DevelopmentSystem")
	if not development_system:
		development_system = get_node_or_null("DevelopmentSystem")
	
	cultural_identity = get_node_or_null("../CulturalIdentity")
	if not cultural_identity:
		cultural_identity = get_node_or_null("CulturalIdentity")
	
	military_resistance = get_node_or_null("../MilitaryResistance")
	if not military_resistance:
		military_resistance = get_node_or_null("MilitaryResistance")
	
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	if not diplomatic_system:
		diplomatic_system = get_node_or_null("DiplomaticSystem")
	
	stage3_diplomatic = get_node_or_null("../Stage3Diplomatic")
	if not stage3_diplomatic:
		stage3_diplomatic = get_node_or_null("Stage3Diplomatic")
	
	stage3_system = get_node_or_null("../Stage3System")
	if not stage3_system:
		stage3_system = get_node_or_null("Stage3System")
	
	international_legitimacy = get_node_or_null("../InternationalLegitimacy")
	if not international_legitimacy:
		international_legitimacy = get_node_or_null("InternationalLegitimacy")
	
	if stage_manager and stage_manager.has_signal("stage_changed"):
		stage_manager.stage_changed.connect(_on_stage_changed)
		_refresh_available_actions()

func _on_stage_changed(_new_stage: int):
	_refresh_available_actions()

func _refresh_available_actions():
	available_actions.clear()
	
	if not stage_manager:
		return
	
	var current_stage = stage_manager.get_current_stage()
	
	match current_stage:
		0: # GENESIS
			_add_genesis_actions()
		1: # COLONIAL
			_add_colonial_actions()
		2: # LIBERATION
			_add_liberation_actions()

func _add_genesis_actions():
	# Development actions
	_add_action({
		"id": "develop_agriculture",
		"name": "Develop Agriculture",
		"description": "Improve farming techniques to increase food production",
		"category": ActionCategory.DEVELOPMENT,
		"costs": {"food": 10, "education": 5},
		"effects": {"food_generation": 5},
		"cooldown": 3
	})
	
	_add_action({
		"id": "establish_oral_traditions",
		"name": "Establish Oral Traditions",
		"description": "Create stories and songs to preserve cultural knowledge",
		"category": ActionCategory.CULTURAL,
		"costs": {"morale": 10},
		"effects": {"identity_strength": 5, "education": 3},
		"cooldown": 5
	})
	
	_add_action({
		"id": "create_spiritual_practice",
		"name": "Create Spiritual Practice",
		"description": "Develop a unique spiritual or religious practice",
		"category": ActionCategory.CULTURAL,
		"costs": {"morale": 15, "education": 10},
		"effects": {"identity_strength": 10},
		"cooldown": 8
	})
	
	_add_action({
		"id": "gather_communal_feast",
		"name": "Gather for Communal Feast",
		"description": "Strengthen community bonds through shared meals",
		"category": ActionCategory.CULTURAL,
		"costs": {"food": 20},
		"effects": {"morale": 15, "identity_strength": 3},
		"cooldown": 2
	})
	
	_add_action({
		"id": "apprentice_artisans",
		"name": "Train Apprentice Artisans",
		"description": "Pass down crafting skills to the next generation",
		"category": ActionCategory.DEVELOPMENT,
		"costs": {"education": 10, "morale": 5},
		"effects": {"education_generation": 3, "food": -5},
		"cooldown": 4
	})

func _add_colonial_actions():
	# Keep some development actions
	_add_action({
		"id": "develop_agriculture",
		"name": "Develop Agriculture",
		"description": "Improve farming techniques despite colonial interference",
		"category": ActionCategory.DEVELOPMENT,
		"costs": {"food": 15, "education": 8},
		"effects": {"food_generation": 3},
		"cooldown": 4
	})
	
	# Cultural preservation actions
	_add_action({
		"id": "preserve_language",
		"name": "Preserve Native Language",
		"description": "Teach language in secret to resist cultural erasure",
		"category": ActionCategory.CULTURAL,
		"costs": {"education": 15, "morale": 10},
		"effects": {"identity_strength": 8, "suppression_attention": 5},
		"cooldown": 3
	})
	
	_add_action({
		"id": "hide_cultural_artifacts",
		"name": "Hide Cultural Artifacts",
		"description": "Protect sacred and cultural items from colonial authorities",
		"category": ActionCategory.CULTURAL,
		"costs": {"morale": 10},
		"effects": {"identity_strength": 5, "secret_practices": 1},
		"cooldown": 2
	})
	
	_add_action({
		"id": "establish_underground_school",
		"name": "Establish Underground School",
		"description": "Create secret educational institutions to resist colonial indoctrination",
		"category": ActionCategory.RESISTANCE,
		"costs": {"education": 20, "morale": 15},
		"effects": {"education_generation": 5, "identity_strength": 5, "suppression_attention": 10},
		"cooldown": 6
	})
	
	_add_action({
		"id": "passive_resistance",
		"name": "Organize Passive Resistance",
		"description": "Non-violent protests and civil disobedience",
		"category": ActionCategory.RESISTANCE,
		"costs": {"morale": 20},
		"effects": {"colonial_influence": -5, "suppression_attention": 15},
		"cooldown": 5
	})
	
	_add_action({
		"id": "spread_rumors",
		"name": "Spread Dissent",
		"description": "Quietly spread anti-colonial sentiment among the population",
		"category": ActionCategory.RESISTANCE,
		"costs": {"education": 10},
		"effects": {"morale": 5, "colonial_influence": -3, "suppression_attention": 8},
		"cooldown": 2
	})

func _add_liberation_actions():
	# Cultural renaissance path
	_add_action({
		"id": "cultural_festival",
		"name": "Organize Cultural Festival",
		"description": "Public celebration of traditional culture to build national identity",
		"category": ActionCategory.CULTURAL,
		"costs": {"food": 30, "morale": 20},
		"effects": {"identity_strength": 15, "morale": 10, "international_support": 5},
		"cooldown": 8
	})
	
	_add_action({
		"id": "publish_literature",
		"name": "Publish National Literature",
		"description": "Create and distribute works celebrating native culture and history",
		"category": ActionCategory.CULTURAL,
		"costs": {"education": 25},
		"effects": {"identity_strength": 10, "international_support": 8},
		"cooldown": 5
	})
	
	# Armed resistance path
	_add_action({
		"id": "guerrilla_raid",
		"name": "Conduct Guerrilla Raid",
		"description": "Strike at colonial supply lines and infrastructure",
		"category": ActionCategory.MILITARY,
		"costs": {"morale": 25, "food": 20},
		"effects": {"colonial_strength": -10, "reprisal_risk": 20},
		"cooldown": 4
	})
	
	_add_action({
		"id": "recruit_fighters",
		"name": "Recruit Freedom Fighters",
		"description": "Expand the resistance movement with new volunteers",
		"category": ActionCategory.MILITARY,
		"costs": {"morale": 30, "food": 25},
		"effects": {"military_strength": 10, "population": -5},
		"cooldown": 6
	})
	
	_add_action({
		"id": "fortify_position",
		"name": "Fortify Strategic Position",
		"description": "Improve defensive capabilities in key territories",
		"category": ActionCategory.MILITARY,
		"costs": {"food": 35, "education": 15},
		"effects": {"defense_strength": 10},
		"cooldown": 7
	})
	
	# Diplomatic actions
	_add_action({
		"id": "appeal_international",
		"name": "Appeal to International Community",
		"description": "Seek diplomatic recognition and support from foreign powers",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 30},
		"effects": {"international_support": 15, "diplomatic_recognition": 5},
		"cooldown": 8
	})
	
	_add_action({
		"id": "negotiate_autonomy",
		"name": "Negotiate for Autonomy",
		"description": "Attempt to secure self-governance through diplomatic channels",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 40, "morale": 20},
		"effects": {"autonomy_progress": 10, "colonial_relations": 5},
		"cooldown": 10
	})
	
	# Hybrid actions
	_add_action({
		"id": "establish_government",
		"name": "Establish Provisional Government",
		"description": "Create parallel governmental structures to demonstrate sovereignty",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 50, "morale": 40},
		"effects": {"autonomy_progress": 15, "international_support": 10, "identity_strength": 10},
		"cooldown": 12
	})
	
	# Diplomatic autonomy path actions
	_add_action({
		"id": "negotiate_ceasefire",
		"name": "Negotiate Ceasefire",
		"description": "Attempt to negotiate a temporary halt to hostilities",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 35},
		"effects": {"international_legitimacy": 10, "diplomatic_capital": 15},
		"cooldown": 10
	})
	
	_add_action({
		"id": "request_mediation",
		"name": "Request International Mediation",
		"description": "Ask neutral powers to mediate the conflict for peace",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 40},
		"effects": {"international_legitimacy": 15, "diplomatic_capital": 10},
		"cooldown": 12
	})
	
	_add_action({
		"id": "form_alliance",
		"name": "Form Strategic Alliance",
		"description": "Establish formal alliance with sympathetic foreign power",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 45, "morale": 25},
		"effects": {"international_support": 20, "sovereignty_level": 15},
		"cooldown": 15
	})
	
	_add_action({
		"id": "request_sanctions",
		"name": "Request Economic Sanctions",
		"description": "Lobby international community to sanction colonial power",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 50},
		"effects": {"international_support": 15, "colonial_strength": -5},
		"cooldown": 12
	})
	
	_add_action({
		"id": "build_legitimacy",
		"name": "Build International Legitimacy",
		"description": "Systematic diplomacy to gain recognition as legitimate government",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 35, "morale": 15},
		"effects": {"international_legitimacy": 20, "recognition_count": 1},
		"cooldown": 8
	})
	
	_add_action({
		"id": "negotiate_independence",
		"name": "Negotiate Full Independence",
		"description": "Enter high-level negotiations for complete independence",
		"category": ActionCategory.DIPLOMATIC,
		"costs": {"education": 60, "morale": 50},
		"effects": {"sovereignty_level": 25, "international_legitimacy": 15},
		"cooldown": 20
	})

func _add_action(action_data: Dictionary):
	available_actions.append(action_data)
	if action_data.has("costs"):
		action_costs[action_data.id] = action_data.costs
	if action_data.has("cooldown"):
		action_cooldowns[action_data.id] = 0

func get_available_actions() -> Array:
	return available_actions.filter(func(action): return _is_action_available(action))

func _is_action_available(action: Dictionary) -> bool:
	# Check cooldown
	if action_cooldowns.has(action.id) and action_cooldowns[action.id] > 0:
		return false
	
	# Check resource costs
	if action.has("costs") and resource_manager:
		for resource in action.costs:
			var cost = action.costs[resource]
			if not _has_enough_resource(resource, cost):
				return false
	
	return true

func _has_enough_resource(resource: String, amount: int) -> bool:
	if not resource_manager:
		return true
	
	match resource:
		"food":
			return resource_manager.get_resource("food") >= amount
		"morale":
			return resource_manager.get_resource("morale") >= amount
		"education":
			return resource_manager.get_resource("education") >= amount
	
	return true

func execute_action(action_id: String) -> bool:
	var action = _find_action(action_id)
	if not action:
		return false
	
	if not _is_action_available(action):
		return false
	
	# Pay costs
	if action.has("costs"):
		_pay_costs(action.costs)
	
	# Handle special diplomatic autonomy actions
	var success = true
	match action_id:
		"negotiate_ceasefire":
			if stage3_diplomatic:
				var game_state = _get_game_state_for_diplomacy()
				var result = stage3_diplomatic.start_negotiation("colonial_power", "ceasefire", game_state)
				success = result.get("success", false)
		"request_mediation":
			if stage3_diplomatic:
				var game_state = _get_game_state_for_diplomacy()
				var result = stage3_diplomatic.get_mediation(["colonial_power"], game_state)
				success = result.get("success", false)
		"form_alliance":
			if stage3_diplomatic:
				var game_state = _get_game_state_for_diplomacy()
				# Try to form alliance with sympathetic power
				var powers = ["northern_empire", "eastern_alliance", "neutral_bloc"]
				for power_id in powers:
					var result = stage3_diplomatic.form_alliance(power_id, game_state)
					if result.get("success", false):
						success = true
						break
				success = false if not success else true
		"request_sanctions":
			if stage3_diplomatic:
				var game_state = _get_game_state_for_diplomacy()
				var result = stage3_diplomatic.request_sanctions("colonial_power", "economic", game_state)
				success = result.get("success", false)
		"negotiate_independence":
			if stage3_diplomatic:
				var game_state = _get_game_state_for_diplomacy()
				var result = stage3_diplomatic.start_negotiation("colonial_power", "independence", game_state)
				success = result.get("success", false)
		_:
			# Apply standard effects for non-special actions
			if action.has("effects"):
				_apply_effects(action.effects)
	
	# Set cooldown
	if action.has("cooldown"):
		action_cooldowns[action_id] = action.cooldown
	
	action_selected.emit(action_id)
	action_completed.emit(action_id, success)
	
	return success

func _find_action(action_id: String) -> Dictionary:
	for action in available_actions:
		if action.id == action_id:
			return action
	return {}

func _pay_costs(costs: Dictionary):
	if not resource_manager:
		return
	
	for resource in costs:
		var amount = costs[resource]
		match resource:
			"food":
				resource_manager.add_resource("food", -amount)
			"morale":
				resource_manager.add_resource("morale", -amount)
			"education":
				resource_manager.add_resource("education", -amount)

func _apply_effects(effects: Dictionary):
	for effect in effects:
		var value = effects[effect]
		
		match effect:
			"food_generation":
				if resource_manager:
					# Create a modifier using the nested class
					var modifier = resource_manager.ResourceModifier.new(
						"action_food_gen_%d" % Time.get_ticks_msec(),
						value,
						false,
						"action"
					)
					resource_manager.add_modifier("food", modifier)
			"education_generation":
				if resource_manager:
					# Create a modifier using the nested class
					var modifier = resource_manager.ResourceModifier.new(
						"action_edu_gen_%d" % Time.get_ticks_msec(),
						value,
						false,
						"action"
					)
					resource_manager.add_modifier("education", modifier)
			"identity_strength":
				if cultural_identity:
					if value > 0:
						cultural_identity.restore_identity(value)
					else:
						cultural_identity.erode_identity(-value)
			"morale":
				if resource_manager:
					resource_manager.add_resource("morale", value)
			"food":
				if resource_manager:
					resource_manager.add_resource("food", value)
			"education":
				if resource_manager:
					resource_manager.add_resource("education", value)
			"secret_practices":
				if cultural_identity and value > 0:
					# Adopt a secret practice (value indicates count)
					for i in range(int(value)):
						cultural_identity.adopt_secret_practice("action_generated_%d" % i)
			"international_support":
				if diplomatic_system:
					diplomatic_system.add_international_support(value)
			"international_legitimacy":
				if international_legitimacy:
					international_legitimacy.update_legitimacy()
			"diplomatic_capital":
				if diplomatic_system:
					diplomatic_system.gain_diplomatic_capital(value)
			"sovereignty_level":
				if diplomatic_system:
					diplomatic_system.sovereignty_level = min(100, diplomatic_system.sovereignty_level + value)
			"recognition_count":
				if diplomatic_system and value > 0:
					# Add recognition from a random power
					var powers = ["Northern Empire", "Eastern Alliance", "Western Coalition", "Non-Aligned Nations"]
					diplomatic_system.add_recognition(powers[randi() % powers.size()])
			"colonial_strength":
				# Negative value reduces colonial power
				pass  # This would be handled by empire AI system

func process_turn():
	# Reduce cooldowns
	for action_id in action_cooldowns:
		if action_cooldowns[action_id] > 0:
			action_cooldowns[action_id] -= 1

func get_action_details(action_id: String) -> Dictionary:
	return _find_action(action_id)

func get_actions_by_category(category: ActionCategory) -> Array:
	return available_actions.filter(func(action): return action.category == category)

func _get_game_state_for_diplomacy() -> Dictionary:
	var state = {}
	
	# Current turn
	state["current_turn"] = 1  # Would be set by game manager
	
	# Diplomatic resources
	if diplomatic_system:
		state["diplomatic_capital"] = diplomatic_system.diplomatic_capital
		state["international_support"] = diplomatic_system.international_support
	else:
		state["diplomatic_capital"] = 50
		state["international_support"] = 50
	
	# International legitimacy
	if international_legitimacy:
		state["international_legitimacy"] = international_legitimacy.current_legitimacy
	else:
		state["international_legitimacy"] = 0
	
	# Military strength (for leverage in negotiations)
	state["military_strength"] = 50  # Default, would come from military system
	state["leverage"] = 50
	
	return state
