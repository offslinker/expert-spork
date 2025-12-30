extends Node

# Stage 3 Diplomatic Interaction System
# Handles complex diplomatic interactions with foreign powers during liberation phase
# Includes negotiations, treaties, sanctions, and international pressure

signal negotiation_started(power_id, topic)
signal negotiation_completed(power_id, outcome)
signal treaty_proposed(power_id, treaty)
signal treaty_signed(power_id, treaty)
signal sanction_imposed(power_id, target, severity)
signal international_pressure_applied(target, intensity)
signal diplomatic_crisis(description)
signal alliance_formed(power_id)
signal alliance_broken(power_id, reason)

# Diplomatic interaction types
enum InteractionType {
	NEGOTIATION,
	TREATY,
	SANCTION_REQUEST,
	MILITARY_SUPPORT,
	ECONOMIC_AID,
	RECOGNITION,
	MEDIATION,
	ALLIANCE
}

# Negotiation topics
const NEGOTIATION_TOPICS = {
	"ceasefire": {
		"name": "Ceasefire Agreement",
		"description": "Negotiate temporary halt to hostilities",
		"difficulty": 60,
		"duration": 5,
		"benefits": {"morale": 15, "population_safety": 20, "international_support": 10},
		"costs": {"military_momentum": -20},
		"requirements": {"diplomatic_capital": 30, "international_support": 40}
	},
	"autonomy": {
		"name": "Autonomous Status",
		"description": "Negotiate for autonomous governance within colonial framework",
		"difficulty": 70,
		"duration": 8,
		"benefits": {"sovereignty": 30, "self_governance": 40, "cultural_freedom": 35},
		"costs": {"full_independence_delayed": true},
		"requirements": {"diplomatic_capital": 50, "international_support": 60}
	},
	"independence": {
		"name": "Full Independence",
		"description": "Negotiate complete independence from colonial power",
		"difficulty": 90,
		"duration": 12,
		"benefits": {"sovereignty": 100, "self_determination": 100},
		"costs": {"colonial_retaliation_risk": 80},
		"requirements": {"diplomatic_capital": 80, "international_support": 75, "military_strength": 60}
	},
	"resource_rights": {
		"name": "Resource Rights",
		"description": "Negotiate control over natural resources",
		"difficulty": 65,
		"duration": 6,
		"benefits": {"economic_independence": 40, "resources": 50},
		"costs": {"colonial_economic_pressure": 30},
		"requirements": {"diplomatic_capital": 40, "leverage": 50}
	},
	"cultural_protection": {
		"name": "Cultural Protection Agreement",
		"description": "Secure protection for cultural practices and language",
		"difficulty": 50,
		"duration": 4,
		"benefits": {"cultural_preservation": 45, "education_freedom": 30},
		"costs": {},
		"requirements": {"diplomatic_capital": 25, "international_support": 30}
	},
	"military_withdrawal": {
		"name": "Military Withdrawal",
		"description": "Negotiate withdrawal of colonial military forces",
		"difficulty": 85,
		"duration": 10,
		"benefits": {"sovereignty": 50, "territorial_control": 60},
		"costs": {"security_vacuum_risk": 40},
		"requirements": {"diplomatic_capital": 70, "international_support": 70, "military_strength": 50}
	}
}

# Treaty types
const TREATY_TYPES = {
	"non_aggression": {
		"name": "Non-Aggression Pact",
		"description": "Mutual agreement to avoid hostilities",
		"duration": 20,
		"benefits": {"stability": 30, "international_support": 15},
		"obligations": {"no_offensive_actions": true},
		"breaking_penalty": {"international_support": -40, "reputation": -50}
	},
	"trade_agreement": {
		"name": "Trade Agreement",
		"description": "Establish economic cooperation",
		"duration": -1,  # Indefinite
		"benefits": {"resources": 30, "economic_growth": 25},
		"obligations": {"trade_exclusivity": false, "tariff_limits": true},
		"breaking_penalty": {"economic_damage": -30, "diplomatic_capital": -20}
	},
	"mutual_defense": {
		"name": "Mutual Defense Treaty",
		"description": "Agree to defend each other if attacked",
		"duration": -1,
		"benefits": {"security": 50, "military_deterrence": 40},
		"obligations": {"military_commitment": true, "bases_allowed": true},
		"breaking_penalty": {"international_support": -60, "military_vulnerability": 50}
	},
	"cultural_exchange": {
		"name": "Cultural Exchange Program",
		"description": "Promote cultural understanding and exchange",
		"duration": 15,
		"benefits": {"cultural_influence": 20, "international_support": 25, "education": 15},
		"obligations": {"cultural_openness": true},
		"breaking_penalty": {"diplomatic_capital": -15}
	},
	"peace_treaty": {
		"name": "Comprehensive Peace Treaty",
		"description": "End state of war and establish peaceful relations",
		"duration": -1,
		"benefits": {"sovereignty": 80, "international_recognition": 60, "stability": 70},
		"obligations": {"territorial_concessions_possible": true, "reparations_possible": true},
		"breaking_penalty": {"international_support": -80, "war_resumption": true}
	}
}

# Sanction types
const SANCTION_TYPES = {
	"economic": {
		"name": "Economic Sanctions",
		"description": "Restrict trade and financial transactions",
		"effectiveness": 0.7,
		"impact_on_target": {"resources": -30, "economic_strength": -25},
		"diplomatic_cost": 25
	},
	"military": {
		"name": "Arms Embargo",
		"description": "Prevent weapons and military equipment transfers",
		"effectiveness": 0.6,
		"impact_on_target": {"military_strength": -20, "supply_lines": -30},
		"diplomatic_cost": 30
	},
	"diplomatic": {
		"name": "Diplomatic Isolation",
		"description": "Exclude from international forums and recognition",
		"effectiveness": 0.5,
		"impact_on_target": {"international_support": -40, "diplomatic_capital": -35},
		"diplomatic_cost": 20
	},
	"comprehensive": {
		"name": "Comprehensive Sanctions",
		"description": "Full economic, military, and diplomatic isolation",
		"effectiveness": 0.8,
		"impact_on_target": {"resources": -50, "military_strength": -30, "international_support": -60},
		"diplomatic_cost": 50
	}
}

# State
var active_negotiations: Array = []
var signed_treaties: Array = []
var imposed_sanctions: Array = []
var foreign_power_relations: Dictionary = {}
var alliances: Array = []

# System references
var diplomatic_system
var foreign_assistance
var dependency_system
var game_manager

func _ready():
	await get_tree().process_frame
	
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	foreign_assistance = get_node_or_null("../ForeignAssistance")
	dependency_system = get_node_or_null("../DependencySystem")
	game_manager = get_node_or_null("../GameManager")
	
	_initialize_relations()

func _initialize_relations():
	# Initialize relations with key powers
	foreign_power_relations = {
		"colonial_power": {
			"name": "Colonial Empire",
			"relationship": -80,  # Hostile
			"willing_to_negotiate": false,
			"pressure_susceptible": true
		},
		"northern_empire": {
			"name": "Northern Empire",
			"relationship": 40,
			"willing_to_negotiate": true,
			"pressure_susceptible": false
		},
		"eastern_alliance": {
			"name": "Eastern Alliance",
			"relationship": 60,
			"willing_to_negotiate": true,
			"pressure_susceptible": false
		},
		"western_coalition": {
			"name": "Western Coalition",
			"relationship": 20,
			"willing_to_negotiate": true,
			"pressure_susceptible": true
		},
		"neutral_bloc": {
			"name": "Non-Aligned Nations",
			"relationship": 50,
			"willing_to_negotiate": true,
			"pressure_susceptible": false
		},
		"international_community": {
			"name": "International Community",
			"relationship": 30,
			"willing_to_negotiate": true,
			"pressure_susceptible": false
		}
	}

func start_negotiation(power_id: String, topic: String, game_state: Dictionary) -> Dictionary:
	"""Initiate negotiations with a foreign power"""
	
	if not NEGOTIATION_TOPICS.has(topic):
		return {"success": false, "error": "Unknown negotiation topic"}
	
	if not foreign_power_relations.has(power_id):
		return {"success": false, "error": "Unknown foreign power"}
	
	var topic_data = NEGOTIATION_TOPICS[topic]
	var power = foreign_power_relations[power_id]
	
	# Check requirements
	for req in topic_data.requirements.keys():
		var required = topic_data.requirements[req]
		var actual = game_state.get(req, 0)
		
		if actual < required:
			return {
				"success": false,
				"error": "Requirements not met",
				"missing": req,
				"required": required,
				"actual": actual
			}
	
	# Check if power is willing to negotiate
	if not power.willing_to_negotiate:
		return {"success": false, "error": "Power unwilling to negotiate"}
	
	# Create negotiation
	var negotiation = {
		"id": _generate_id(),
		"power_id": power_id,
		"power_name": power.name,
		"topic": topic,
		"topic_data": topic_data,
		"start_turn": game_state.get("current_turn", 0),
		"duration": topic_data.duration,
		"turns_remaining": topic_data.duration,
		"success_chance": _calculate_success_chance(power, topic_data, game_state),
		"completed": false,
		"outcome": null
	}
	
	active_negotiations.append(negotiation)
	
	emit_signal("negotiation_started", power_id, topic)
	
	return {
		"success": true,
		"negotiation": negotiation,
		"message": "Negotiation started with %s on %s" % [power.name, topic_data.name]
	}

func _calculate_success_chance(power: Dictionary, topic_data: Dictionary, game_state: Dictionary) -> float:
	var base_chance = 50.0
	
	# Adjust for relationship
	base_chance += (power.relationship - 50) * 0.5
	
	# Adjust for international support
	var int_support = game_state.get("international_support", 0)
	base_chance += int_support * 0.3
	
	# Adjust for military strength (leverage)
	var mil_strength = game_state.get("military_strength", 0)
	base_chance += mil_strength * 0.2
	
	# Adjust for topic difficulty
	base_chance -= topic_data.difficulty * 0.5
	
	return clamp(base_chance, 10.0, 90.0)

func process_negotiations(current_turn: int, game_state: Dictionary) -> Array:
	"""Process active negotiations each turn"""
	var completed = []
	
	for negotiation in active_negotiations:
		if negotiation.completed:
			continue
		
		negotiation.turns_remaining -= 1
		
		if negotiation.turns_remaining <= 0:
			var outcome = _resolve_negotiation(negotiation, game_state)
			negotiation.outcome = outcome
			negotiation.completed = true
			completed.append(negotiation)
			
			emit_signal("negotiation_completed", negotiation.power_id, outcome)
	
	return completed

func _resolve_negotiation(negotiation: Dictionary, game_state: Dictionary) -> Dictionary:
	var success_roll = randf() * 100
	var success = success_roll < negotiation.success_chance
	
	var outcome = {
		"success": success,
		"topic": negotiation.topic,
		"power": negotiation.power_name
	}
	
	if success:
		outcome.message = "Negotiation successful!"
		outcome.benefits = negotiation.topic_data.benefits.duplicate()
		outcome.costs = negotiation.topic_data.costs.duplicate()
		
		# Apply benefits (would be handled by game manager)
		if diplomatic_system:
			diplomatic_system.add_international_support(10)
			diplomatic_system.gain_diplomatic_capital(15)
	else:
		outcome.message = "Negotiation failed"
		outcome.penalty = {"diplomatic_capital": -10, "morale": -5}
		
		# Damage relationship slightly
		_modify_relationship(negotiation.power_id, -5)
	
	return outcome

func propose_treaty(power_id: String, treaty_type: String, game_state: Dictionary) -> Dictionary:
	"""Propose a treaty to a foreign power"""
	
	if not TREATY_TYPES.has(treaty_type):
		return {"success": false, "error": "Unknown treaty type"}
	
	if not foreign_power_relations.has(power_id):
		return {"success": false, "error": "Unknown foreign power"}
	
	var treaty_data = TREATY_TYPES[treaty_type]
	var power = foreign_power_relations[power_id]
	
	# Check relationship threshold
	var min_relationship = 30
	if treaty_type == "mutual_defense":
		min_relationship = 60
	
	if power.relationship < min_relationship:
		return {
			"success": false,
			"error": "Relationship too poor for this treaty",
			"required": min_relationship,
			"actual": power.relationship
		}
	
	# Calculate acceptance chance
	var acceptance_chance = _calculate_treaty_acceptance(power, treaty_data, game_state)
	var accepted = randf() * 100 < acceptance_chance
	
	emit_signal("treaty_proposed", power_id, treaty_data)
	
	if accepted:
		var treaty = {
			"id": _generate_id(),
			"type": treaty_type,
			"power_id": power_id,
			"power_name": power.name,
			"data": treaty_data,
			"signed_turn": game_state.get("current_turn", 0),
			"duration": treaty_data.duration,
			"turns_remaining": treaty_data.duration,
			"active": true
		}
		
		signed_treaties.append(treaty)
		
		# Improve relationship
		_modify_relationship(power_id, 15)
		
		emit_signal("treaty_signed", power_id, treaty)
		
		return {
			"success": true,
			"accepted": true,
			"treaty": treaty,
			"message": "%s accepted the %s" % [power.name, treaty_data.name]
		}
	else:
		return {
			"success": true,
			"accepted": false,
			"message": "%s rejected the treaty proposal" % power.name
		}

func _calculate_treaty_acceptance(power: Dictionary, treaty_data: Dictionary, game_state: Dictionary) -> float:
	var base_chance = 40.0
	
	# Relationship is primary factor
	base_chance += power.relationship * 0.8
	
	# International support helps
	base_chance += game_state.get("international_support", 0) * 0.3
	
	# Diplomatic capital
	base_chance += game_state.get("diplomatic_capital", 0) * 0.2
	
	return clamp(base_chance, 5.0, 95.0)

func request_sanctions(target_power: String, sanction_type: String, game_state: Dictionary) -> Dictionary:
	"""Request foreign powers to impose sanctions on target"""
	
	if not SANCTION_TYPES.has(sanction_type):
		return {"success": false, "error": "Unknown sanction type"}
	
	var sanction_data = SANCTION_TYPES[sanction_type]
	
	# Check diplomatic capital cost
	var diplomatic_capital = game_state.get("diplomatic_capital", 0)
	if diplomatic_capital < sanction_data.diplomatic_cost:
		return {
			"success": false,
			"error": "Insufficient diplomatic capital",
			"required": sanction_data.diplomatic_cost,
			"actual": diplomatic_capital
		}
	
	# Calculate how many powers will join
	var participating_powers = []
	for power_id in foreign_power_relations.keys():
		if power_id == target_power:
			continue
		
		var power = foreign_power_relations[power_id]
		
		# Calculate participation chance based on relationship and target's pressure susceptibility
		var participation_chance = power.relationship * 0.6
		participation_chance += game_state.get("international_support", 0) * 0.4
		
		if randf() * 100 < participation_chance:
			participating_powers.append(power_id)
	
	if participating_powers.is_empty():
		return {
			"success": false,
			"message": "No foreign powers willing to impose sanctions"
		}
	
	# Create sanction record
	var sanction = {
		"id": _generate_id(),
		"target": target_power,
		"type": sanction_type,
		"data": sanction_data,
		"participating_powers": participating_powers,
		"imposed_turn": game_state.get("current_turn", 0),
		"effectiveness": sanction_data.effectiveness * (participating_powers.size() / 6.0),
		"active": true
	}
	
	imposed_sanctions.append(sanction)
	
	# Pay diplomatic cost
	if diplomatic_system:
		diplomatic_system.diplomatic_capital -= sanction_data.diplomatic_cost
	
	emit_signal("sanction_imposed", participating_powers, target_power, sanction_type)
	
	return {
		"success": true,
		"sanction": sanction,
		"participating_count": participating_powers.size(),
		"message": "%d powers have imposed %s on %s" % [
			participating_powers.size(),
			sanction_data.name,
			target_power
		]
	}

func apply_international_pressure(target: String, issue: String, game_state: Dictionary) -> Dictionary:
	"""Apply international diplomatic pressure"""
	
	var int_support = game_state.get("international_support", 0)
	
	if int_support < 40:
		return {
			"success": false,
			"error": "Insufficient international support to apply pressure",
			"required": 40,
			"actual": int_support
		}
	
	var intensity = int_support * 0.8
	
	var target_data = foreign_power_relations.get(target, {})
	if target_data.get("pressure_susceptible", false):
		intensity *= 1.5
	
	emit_signal("international_pressure_applied", target, intensity)
	
	return {
		"success": true,
		"intensity": intensity,
		"impact": {
			"colonial_morale": -int(intensity * 0.3),
			"international_legitimacy": -int(intensity * 0.5),
			"negotiation_leverage": int(intensity * 0.4)
		},
		"message": "International pressure applied with intensity %.1f" % intensity
	}

func form_alliance(power_id: String, game_state: Dictionary) -> Dictionary:
	"""Form a formal alliance with a foreign power"""
	
	if not foreign_power_relations.has(power_id):
		return {"success": false, "error": "Unknown power"}
	
	var power = foreign_power_relations[power_id]
	
	# Requires very good relationship
	if power.relationship < 70:
		return {
			"success": false,
			"error": "Relationship insufficient for alliance",
			"required": 70,
			"actual": power.relationship
		}
	
	# Check if already allied
	for alliance in alliances:
		if alliance.power_id == power_id and alliance.active:
			return {"success": false, "error": "Already allied with this power"}
	
	var alliance = {
		"id": _generate_id(),
		"power_id": power_id,
		"power_name": power.name,
		"formed_turn": game_state.get("current_turn", 0),
		"benefits": {
			"military_support": 30,
			"diplomatic_backing": 40,
			"economic_cooperation": 25
		},
		"obligations": {
			"mutual_defense": true,
			"policy_alignment": true
		},
		"active": true
	}
	
	alliances.append(alliance)
	
	emit_signal("alliance_formed", power_id)
	
	return {
		"success": true,
		"alliance": alliance,
		"message": "Alliance formed with %s" % power.name
	}

func break_alliance(power_id: String, reason: String) -> Dictionary:
	"""Break an existing alliance"""
	
	var found = false
	for alliance in alliances:
		if alliance.power_id == power_id and alliance.active:
			alliance.active = false
			alliance.broken_reason = reason
			found = true
			
			# Severe relationship damage
			_modify_relationship(power_id, -40)
			
			emit_signal("alliance_broken", power_id, reason)
			
			return {
				"success": true,
				"message": "Alliance with %s broken: %s" % [alliance.power_name, reason],
				"penalties": {
					"international_support": -25,
					"diplomatic_capital": -30,
					"military_support_lost": 30
				}
			}
	
	return {"success": false, "error": "No active alliance with this power"}

func get_mediation(conflict_parties: Array, game_state: Dictionary) -> Dictionary:
	"""Request international mediation for conflict"""
	
	var int_support = game_state.get("international_support", 0)
	
	if int_support < 50:
		return {
			"success": false,
			"error": "Insufficient international support for mediation",
			"required": 50,
			"actual": int_support
		}
	
	# Find suitable mediators
	var mediators = []
	for power_id in foreign_power_relations.keys():
		var power = foreign_power_relations[power_id]
		if power.relationship > 40 and power_id not in conflict_parties:
			mediators.append(power_id)
	
	if mediators.is_empty():
		return {"success": false, "error": "No suitable mediators available"}
	
	var selected_mediator = mediators[randi() % mediators.size()]
	
	return {
		"success": true,
		"mediator": selected_mediator,
		"mediator_name": foreign_power_relations[selected_mediator].name,
		"benefits": {
			"ceasefire_chance": 60,
			"negotiation_bonus": 25,
			"international_legitimacy": 20
		},
		"message": "%s has agreed to mediate" % foreign_power_relations[selected_mediator].name
	}

func _modify_relationship(power_id: String, change: int):
	if foreign_power_relations.has(power_id):
		foreign_power_relations[power_id].relationship = clamp(
			foreign_power_relations[power_id].relationship + change,
			-100, 100
		)

func _generate_id() -> String:
	return "diplo_" + str(randi())

func get_active_negotiations() -> Array:
	return active_negotiations.filter(func(n): return not n.completed)

func get_active_treaties() -> Array:
	return signed_treaties.filter(func(t): return t.active)

func get_active_sanctions() -> Array:
	return imposed_sanctions.filter(func(s): return s.active)

func get_active_alliances() -> Array:
	return alliances.filter(func(a): return a.active)

func get_relationship(power_id: String) -> int:
	return foreign_power_relations.get(power_id, {}).get("relationship", 0)

func get_all_relationships() -> Dictionary:
	var relationships = {}
	for power_id in foreign_power_relations.keys():
		relationships[power_id] = {
			"name": foreign_power_relations[power_id].name,
			"relationship": foreign_power_relations[power_id].relationship
		}
	return relationships

func process_turn(current_turn: int, game_state: Dictionary):
	# Process negotiations
	var completed_negotiations = process_negotiations(current_turn, game_state)
	
	# Update treaty durations
	for treaty in signed_treaties:
		if treaty.active and treaty.duration > 0:
			treaty.turns_remaining -= 1
			if treaty.turns_remaining <= 0:
				treaty.active = false

func get_diplomatic_state() -> Dictionary:
	return {
		"active_negotiations_count": get_active_negotiations().size(),
		"signed_treaties_count": get_active_treaties().size(),
		"active_sanctions_count": get_active_sanctions().size(),
		"alliances_count": get_active_alliances().size(),
		"relationships": get_all_relationships()
	}

func restore_state(state: Dictionary):
	if state.has("active_negotiations"):
		active_negotiations = state.active_negotiations
	if state.has("signed_treaties"):
		signed_treaties = state.signed_treaties
	if state.has("imposed_sanctions"):
		imposed_sanctions = state.imposed_sanctions
	if state.has("alliances"):
		alliances = state.alliances
	if state.has("foreign_power_relations"):
		foreign_power_relations = state.foreign_power_relations
