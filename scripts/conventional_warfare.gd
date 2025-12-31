extends Node

## Conventional Warfare Impossibility System
## Enforces asymmetric warfare by making direct military confrontation impossible
## Players must use guerrilla tactics, sabotage, and indirect methods

signal conventional_battle_attempted(result: Dictionary)
signal overwhelming_force_encountered(empire_strength: float, player_strength: float)
signal tactical_retreat_required(reason: String)
signal guerrilla_advantage_gained(situation: String)

enum BattleOutcome {
	PLAYER_VICTORY,          # Only possible in very specific guerrilla situations
	STALEMATE,               # Rare, mostly defensive
	EMPIRE_MINOR_VICTORY,    # Player took some losses
	EMPIRE_MAJOR_VICTORY,    # Significant player losses
	PLAYER_ANNIHILATION      # Total destruction of player forces
}

enum EngagementType {
	CONVENTIONAL_DIRECT,     # Open battle - almost always disastrous
	GUERRILLA_AMBUSH,       # Player's best option
	DEFENSIVE_FORTIFIED,    # Can delay but not win
	SABOTAGE_OPERATION,     # Non-combat, still effective
	HIT_AND_RUN,           # Quick strikes
	ASYMMETRIC_TACTICS      # Mix of unconventional methods
}

const EMPIRE_BASE_STRENGTH_MULTIPLIER = 10.0  # Empire is 10x stronger base
const EMPIRE_TECHNOLOGY_ADVANTAGE = 5.0        # Empire has vastly superior tech
const EMPIRE_LOGISTICS_ADVANTAGE = 3.0         # Empire has better supply lines
const EMPIRE_TRAINING_ADVANTAGE = 2.0          # Empire has professional army

const PLAYER_GUERRILLA_BONUS = 8.0            # Player gets significant bonus in guerrilla warfare
const PLAYER_TERRAIN_KNOWLEDGE = 3.0          # Player knows the land intimately
const PLAYER_MORALE_FACTOR = 2.0              # Fighting for freedom

# Conventional battle is essentially impossible
const CONVENTIONAL_VICTORY_THRESHOLD = 0.01   # Less than 1% chance

var empire_military_strength: float = 1000.0
var empire_garrison_strength: float = 500.0
var empire_reinforcement_capacity: float = 200.0

var player_conventional_strength: float = 50.0
var player_guerrilla_strength: float = 150.0

var game_manager
var military_resistance
var resource_manager
var event_system

func _ready():
	print("Conventional Warfare Impossibility System initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	military_resistance = get_node_or_null("../MilitaryResistance")
	resource_manager = get_node_or_null("../ResourceManager")
	event_system = get_node_or_null("../EventSystem")

func attempt_conventional_battle(location: Vector2i, player_forces: int) -> Dictionary:
	"""
	Players can attempt conventional battle, but it will almost always fail catastrophically.
	This teaches them the impossibility of direct confrontation.
	"""
	
	var empire_forces = _calculate_empire_forces_at_location(location)
	var player_strength = _calculate_player_conventional_strength(player_forces)
	var empire_strength = _calculate_empire_conventional_strength(empire_forces)
	
	# Empire is overwhelmingly superior
	var strength_ratio = player_strength / empire_strength
	
	# Warn player about overwhelming force
	overwhelming_force_encountered.emit(empire_strength, player_strength)
	
	var outcome: BattleOutcome
	var casualties_percent: float
	var morale_impact: int
	var description: String
	
	# Conventional battle is almost always disastrous
	if strength_ratio < 0.01:  # Less than 1% of empire strength
		outcome = BattleOutcome.PLAYER_ANNIHILATION
		casualties_percent = randf_range(80.0, 100.0)
		morale_impact = -30
		description = "Total annihilation. The empire's superior firepower and numbers decimated your forces. Conventional warfare is suicide."
	elif strength_ratio < 0.05:
		outcome = BattleOutcome.EMPIRE_MAJOR_VICTORY
		casualties_percent = randf_range(60.0, 85.0)
		morale_impact = -20
		description = "Devastating defeat. Your forces were crushed by the empire's military might. Direct confrontation is impossible."
	elif strength_ratio < 0.15:
		outcome = BattleOutcome.EMPIRE_MINOR_VICTORY
		casualties_percent = randf_range(40.0, 65.0)
		morale_impact = -15
		description = "Heavy losses. The empire's superior technology and training proved overwhelming. Avoid open battle."
	else:
		# Even in the 'best' case, it's still bad
		outcome = BattleOutcome.STALEMATE
		casualties_percent = randf_range(30.0, 50.0)
		morale_impact = -10
		description = "Pyrrhic stalemate. You inflicted some damage but at terrible cost. Conventional warfare is not viable."
	
	# Apply casualties
	var casualties = int(player_forces * casualties_percent / 100.0)
	
	# Update resources
	if resource_manager:
		resource_manager.add_morale(morale_impact)
	
	var result = {
		"outcome": outcome,
		"location": location,
		"player_forces_committed": player_forces,
		"empire_forces_encountered": empire_forces,
		"player_strength": player_strength,
		"empire_strength": empire_strength,
		"strength_ratio": strength_ratio,
		"casualties": casualties,
		"casualties_percent": casualties_percent,
		"morale_impact": morale_impact,
		"description": description,
		"lesson": "Conventional warfare against the empire is futile. Use guerrilla tactics."
	}
	
	conventional_battle_attempted.emit(result)
	
	# Force a tactical retreat event
	_trigger_tactical_retreat(result)
	
	return result

func attempt_guerrilla_engagement(location: Vector2i, player_forces: int, tactic: String) -> Dictionary:
	"""
	Guerrilla warfare is the viable path. Players have much better chances here.
	"""
	
	var empire_forces = _calculate_empire_forces_at_location(location)
	var player_strength = _calculate_player_guerrilla_strength(player_forces, tactic)
	var empire_strength = _calculate_empire_counter_guerrilla_strength(empire_forces)
	
	# In guerrilla warfare, player has significant advantages
	var strength_ratio = player_strength / empire_strength
	
	var outcome: BattleOutcome
	var casualties_percent: float
	var empire_casualties_percent: float
	var morale_impact: int
	var description: String
	
	# Guerrilla tactics have much better odds
	if strength_ratio > 1.5:
		outcome = BattleOutcome.PLAYER_VICTORY
		casualties_percent = randf_range(5.0, 15.0)
		empire_casualties_percent = randf_range(20.0, 40.0)
		morale_impact = 15
		description = "Successful ambush! Your guerrilla tactics caught the empire forces off-guard. Significant enemy casualties."
		guerrilla_advantage_gained.emit(tactic)
	elif strength_ratio > 1.0:
		outcome = BattleOutcome.PLAYER_VICTORY
		casualties_percent = randf_range(10.0, 25.0)
		empire_casualties_percent = randf_range(15.0, 30.0)
		morale_impact = 10
		description = "Victory through tactics! Your knowledge of the terrain and guerrilla warfare paid off."
		guerrilla_advantage_gained.emit(tactic)
	elif strength_ratio > 0.7:
		outcome = BattleOutcome.STALEMATE
		casualties_percent = randf_range(15.0, 30.0)
		empire_casualties_percent = randf_range(10.0, 20.0)
		morale_impact = 5
		description = "Tactical draw. You inflicted damage and escaped before reinforcements arrived."
	else:
		outcome = BattleOutcome.EMPIRE_MINOR_VICTORY
		casualties_percent = randf_range(25.0, 40.0)
		empire_casualties_percent = randf_range(5.0, 15.0)
		morale_impact = -5
		description = "Setback. The empire anticipated your tactics. Regroup and try different approach."
	
	var casualties = int(player_forces * casualties_percent / 100.0)
	var empire_casualties = int(empire_forces * empire_casualties_percent / 100.0)
	
	if resource_manager:
		resource_manager.add_morale(morale_impact)
	
	return {
		"outcome": outcome,
		"location": location,
		"tactic": tactic,
		"player_forces_committed": player_forces,
		"empire_forces_encountered": empire_forces,
		"player_strength": player_strength,
		"empire_strength": empire_strength,
		"strength_ratio": strength_ratio,
		"player_casualties": casualties,
		"empire_casualties": empire_casualties,
		"casualties_percent": casualties_percent,
		"empire_casualties_percent": empire_casualties_percent,
		"morale_impact": morale_impact,
		"description": description,
		"engagement_type": EngagementType.GUERRILLA_AMBUSH
	}

func can_attempt_conventional_battle() -> bool:
	# Technically they can try, but it will fail
	return true

func should_warn_about_conventional_battle(player_forces: int, location: Vector2i) -> Dictionary:
	"""
	Provide detailed warning before attempting conventional battle.
	"""
	var empire_forces = _calculate_empire_forces_at_location(location)
	var player_strength = _calculate_player_conventional_strength(player_forces)
	var empire_strength = _calculate_empire_conventional_strength(empire_forces)
	
	var strength_ratio = player_strength / empire_strength
	var estimated_casualties = 80.0 if strength_ratio < 0.1 else 60.0
	
	return {
		"should_warn": true,
		"warning_level": "CRITICAL",
		"player_strength": player_strength,
		"empire_strength": empire_strength,
		"strength_ratio": strength_ratio,
		"estimated_casualties_percent": estimated_casualties,
		"recommendation": "DO NOT ENGAGE IN CONVENTIONAL BATTLE",
		"alternative": "Use guerrilla tactics, ambushes, or sabotage instead",
		"message": "The empire's military superiority is absolute. Direct confrontation will result in catastrophic losses. Your only viable path is asymmetric warfare."
	}

func get_tactical_recommendations(location: Vector2i) -> Array[String]:
	"""
	Provide tactical advice for asymmetric warfare.
	"""
	var recommendations: Array[String] = [
		"Use hit-and-run tactics to avoid prolonged engagement",
		"Ambush small patrols and supply convoys, not main forces",
		"Exploit terrain knowledge and local support",
		"Strike at night when empire forces are vulnerable",
		"Target infrastructure and supply lines, not fortified positions",
		"Retreat before reinforcements arrive",
		"Build local support to gather intelligence",
		"Avoid predictable patterns in your attacks"
	]
	
	return recommendations

func _calculate_empire_forces_at_location(location: Vector2i) -> int:
	# Empire has overwhelming numbers everywhere
	var base_garrison = randi_range(200, 500)
	var patrol_forces = randi_range(50, 150)
	
	# Empire can quickly reinforce
	var reinforcement_range = empire_reinforcement_capacity
	
	return base_garrison + patrol_forces + int(reinforcement_range * randf_range(0.3, 0.7))

func _calculate_player_conventional_strength(forces: int) -> float:
	# Player is weak in conventional warfare
	var base_strength = forces * player_conventional_strength / 100.0
	
	# Very minimal advantages
	var morale_multiplier = 1.0 + (PLAYER_MORALE_FACTOR * 0.1)
	
	return base_strength * morale_multiplier

func _calculate_empire_conventional_strength(forces: int) -> float:
	# Empire is overwhelmingly powerful in conventional warfare
	var base_strength = forces * EMPIRE_BASE_STRENGTH_MULTIPLIER
	base_strength *= EMPIRE_TECHNOLOGY_ADVANTAGE
	base_strength *= EMPIRE_TRAINING_ADVANTAGE
	base_strength *= EMPIRE_LOGISTICS_ADVANTAGE
	
	return base_strength

func _calculate_player_guerrilla_strength(forces: int, tactic: String) -> float:
	# Player is much stronger in guerrilla warfare
	var base_strength = forces * player_guerrilla_strength / 100.0
	
	# Significant advantages in guerrilla context
	base_strength *= PLAYER_GUERRILLA_BONUS
	base_strength *= PLAYER_TERRAIN_KNOWLEDGE
	base_strength *= PLAYER_MORALE_FACTOR
	
	# Tactic bonuses
	match tactic:
		"ambush":
			base_strength *= 1.5
		"hit_and_run":
			base_strength *= 1.3
		"sabotage":
			base_strength *= 1.4
		"night_raid":
			base_strength *= 1.6
	
	return base_strength

func _calculate_empire_counter_guerrilla_strength(forces: int) -> float:
	# Empire is much weaker at counter-guerrilla operations
	var base_strength = forces * EMPIRE_BASE_STRENGTH_MULTIPLIER * 0.3
	
	# Technology helps less in guerrilla warfare
	base_strength *= (EMPIRE_TECHNOLOGY_ADVANTAGE * 0.4)
	
	return base_strength

func _trigger_tactical_retreat(battle_result: Dictionary):
	tactical_retreat_required.emit("Overwhelming empire forces - immediate withdrawal necessary")
	
	if event_system:
		# Could trigger a narrative event about the failed conventional battle
		pass

func get_empire_military_superiority_ratio() -> float:
	"""
	Returns how much stronger the empire is in conventional warfare.
	"""
	return EMPIRE_BASE_STRENGTH_MULTIPLIER * EMPIRE_TECHNOLOGY_ADVANTAGE * EMPIRE_TRAINING_ADVANTAGE

func is_conventional_warfare_viable() -> bool:
	"""
	Always returns false - this is the core game design principle.
	"""
	return false

func get_guerrilla_viability() -> float:
	"""
	Returns how viable guerrilla warfare is (0-100).
	"""
	var base_viability = 75.0
	
	# Factors that affect guerrilla viability
	if resource_manager:
		var morale = resource_manager.get_resource("morale")
		base_viability += (morale - 50.0) * 0.3
	
	return clampf(base_viability, 0.0, 100.0)
