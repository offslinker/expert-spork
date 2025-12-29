extends Node

# Resistance Movement System
# Handles procedural generation and management of resistance movements
# during the Colonial stage (Stage 2)

signal movement_created(movement)
signal movement_discovered(movement)
signal movement_action_completed(movement, action, result)
signal movement_disbanded(movement)

# Movement types with their characteristics
const MOVEMENT_TYPES = {
	"cultural": {
		"name_prefix": ["Keepers of", "Guardians of", "Defenders of"],
		"name_suffix": ["Heritage", "Tradition", "Memory", "Ways"],
		"description": "Preserves cultural practices through secret gatherings",
		"base_secrecy": 70,
		"growth_rate": 1.2
	},
	"intellectual": {
		"name_prefix": ["Circle of", "Society of", "Brotherhood of"],
		"name_suffix": ["Enlightenment", "Knowledge", "Truth", "Wisdom"],
		"description": "Educates people in forbidden history and language",
		"base_secrecy": 60,
		"growth_rate": 1.1
	},
	"underground": {
		"name_prefix": ["Shadow", "Silent", "Hidden"],
		"name_suffix": ["Resistance", "Network", "Alliance", "Coalition"],
		"description": "Coordinates sabotage and direct resistance",
		"base_secrecy": 85,
		"growth_rate": 1.0
	},
	"spiritual": {
		"name_prefix": ["Sacred", "Holy", "Divine"],
		"name_suffix": ["Covenant", "Order", "Circle", "Path"],
		"description": "Maintains spiritual practices and ceremonies",
		"base_secrecy": 75,
		"growth_rate": 1.15
	}
}

# Action templates for movements
const MOVEMENT_ACTIONS = {
	"cultural": [
		{
			"id": "secret_gathering",
			"name": "Hold Secret Gathering",
			"description": "Gather secretly to practice cultural traditions",
			"min_strength": 20,
			"discovery_risk": 30,
			"morale_bonus": 5
		},
		{
			"id": "preserve_artifacts",
			"name": "Preserve Cultural Artifacts",
			"description": "Hide and protect cultural artifacts from confiscation",
			"min_strength": 30,
			"discovery_risk": 20,
			"culture_bonus": 3
		}
	],
	"intellectual": [
		{
			"id": "teach_language",
			"name": "Teach Native Language",
			"description": "Secretly teach the native language to children",
			"min_strength": 25,
			"discovery_risk": 35,
			"education_bonus": 4
		},
		{
			"id": "spread_history",
			"name": "Spread True History",
			"description": "Distribute forbidden historical texts",
			"min_strength": 35,
			"discovery_risk": 40,
			"resistance_bonus": 5
		}
	],
	"underground": [
		{
			"id": "sabotage",
			"name": "Sabotage Infrastructure",
			"description": "Disrupt colonial infrastructure",
			"min_strength": 50,
			"discovery_risk": 60,
			"empire_damage": 10
		},
		{
			"id": "supply_network",
			"name": "Establish Supply Network",
			"description": "Create underground supply lines",
			"min_strength": 40,
			"discovery_risk": 45,
			"strength_bonus": 8
		}
	],
	"spiritual": [
		{
			"id": "ritual_ceremony",
			"name": "Perform Sacred Ritual",
			"description": "Conduct forbidden spiritual ceremonies",
			"min_strength": 30,
			"discovery_risk": 25,
			"morale_bonus": 6
		},
		{
			"id": "spiritual_guidance",
			"name": "Provide Spiritual Guidance",
			"description": "Offer hope and guidance to the oppressed",
			"min_strength": 20,
			"discovery_risk": 15,
			"resistance_bonus": 4
		}
	]
}

var active_movements = []
var rng = RandomNumberGenerator.new()

func _ready():
	rng.randomize()

# Generate a new resistance movement
func generate_movement(location = null, forced_type = null) -> Dictionary:
	var movement_type = forced_type if forced_type else _select_random_type()
	var type_data = MOVEMENT_TYPES[movement_type]
	
	var movement = {
		"id": _generate_id(),
		"name": _generate_name(movement_type),
		"type": movement_type,
		"description": type_data.description,
		"strength": rng.randi_range(10, 40),
		"secrecy": type_data.base_secrecy + rng.randi_range(-10, 10),
		"members": rng.randi_range(20, 100),
		"location": location if location else Vector2(rng.randi_range(0, 19), rng.randi_range(0, 14)),
		"founded_turn": 0,
		"discovered": false,
		"actions_taken": [],
		"growth_rate": type_data.growth_rate
	}
	
	active_movements.append(movement)
	emit_signal("movement_created", movement)
	
	return movement

# Update movement growth based on conditions
func update_movement_growth(movement: Dictionary, conditions: Dictionary):
	if movement.discovered:
		# Discovered movements suffer
		movement.strength = max(0, movement.strength - rng.randi_range(5, 15))
		movement.members = max(0, movement.members - rng.randi_range(10, 30))
		movement.secrecy = min(100, movement.secrecy + rng.randi_range(10, 20))
		return
	
	var oppression = conditions.get("oppression_level", 50)
	var suppression = conditions.get("cultural_suppression", 50)
	var morale = conditions.get("public_morale", 50)
	
	# Calculate growth factor
	var growth_factor = movement.growth_rate
	
	# High oppression increases recruitment
	if oppression > 70:
		growth_factor *= 1.3
	elif oppression > 50:
		growth_factor *= 1.1
	
	# Low morale increases recruitment
	if morale < 30:
		growth_factor *= 1.2
	
	# Cultural suppression affects cultural/spiritual movements more
	if suppression > 70 and (movement.type == "cultural" or movement.type == "spiritual"):
		growth_factor *= 1.25
	
	# Apply growth
	var member_growth = int(movement.members * (growth_factor - 1.0) * randf_range(0.5, 1.5))
	movement.members = min(1000, movement.members + member_growth)
	
	# Strength grows with members but capped
	if movement.members > 100:
		movement.strength = min(100, movement.strength + rng.randi_range(1, 3))

# Get available actions for a movement
func get_available_actions(movement: Dictionary) -> Array:
	var available = []
	var actions = MOVEMENT_ACTIONS.get(movement.type, [])
	
	for action in actions:
		if movement.strength >= action.min_strength:
			available.append(action)
	
	return available

# Execute a movement action
func execute_action(movement: Dictionary, action: Dictionary) -> Dictionary:
	var result = {
		"success": false,
		"consequences": {},
		"discovered": false
	}
	
	# Check if discovered during action
	var discovery_chance = action.discovery_risk * (1.0 - movement.secrecy / 100.0)
	if rng.randf() * 100 < discovery_chance:
		result.discovered = true
		movement.discovered = true
		movement.secrecy = max(0, movement.secrecy - 20)
		emit_signal("movement_discovered", movement)
	else:
		result.success = true
		
		# Apply bonuses
		if action.has("morale_bonus"):
			result.consequences["morale"] = action.morale_bonus
		if action.has("culture_bonus"):
			result.consequences["culture"] = action.culture_bonus
		if action.has("education_bonus"):
			result.consequences["education"] = action.education_bonus
		if action.has("resistance_bonus"):
			result.consequences["resistance"] = action.resistance_bonus
		if action.has("empire_damage"):
			result.consequences["empire_damage"] = action.empire_damage
		if action.has("strength_bonus"):
			movement.strength = min(100, movement.strength + action.strength_bonus)
	
	movement.actions_taken.append({
		"action_id": action.id,
		"turn": 0,
		"success": result.success
	})
	
	emit_signal("movement_action_completed", movement, action, result)
	
	return result

# Calculate discovery chance for a movement
func calculate_discovery_chance(movement: Dictionary) -> float:
	var base_chance = 100.0 - movement.secrecy
	
	# More members = higher visibility
	if movement.members > 200:
		base_chance += 20
	elif movement.members > 100:
		base_chance += 10
	
	# Recent actions increase discovery
	var recent_actions = 0
	for action_record in movement.actions_taken:
		if action_record.turn > movement.founded_turn - 5:  # Last 5 turns
			recent_actions += 1
	
	base_chance += recent_actions * 5
	
	return clamp(base_chance, 0, 100)

# Check if movement is discovered this turn
func check_discovery(movement: Dictionary) -> bool:
	if movement.discovered:
		return false
	
	var chance = calculate_discovery_chance(movement)
	if rng.randf() * 100 < chance:
		movement.discovered = true
		emit_signal("movement_discovered", movement)
		return true
	
	return false

# Apply suppression to a movement
func apply_suppression(movement: Dictionary, suppression: Dictionary):
	var intensity = suppression.get("intensity", 50)
	var targeted = suppression.get("targeted", false)
	
	if targeted and movement.discovered:
		# Severe impact on discovered movements
		movement.strength = max(0, movement.strength - rng.randi_range(15, 30))
		movement.members = max(0, movement.members - rng.randi_range(30, 60))
		
		# Chance of disbanding
		if movement.strength < 10 or movement.members < 10:
			_disband_movement(movement)
	else:
		# General suppression
		var damage = int(intensity / 10)
		movement.strength = max(0, movement.strength - rng.randi_range(0, damage))
		movement.members = max(0, movement.members - rng.randi_range(0, damage * 2))
		
		# Increase secrecy as response
		movement.secrecy = min(100, movement.secrecy + rng.randi_range(5, 15))

# Get all active movements
func get_active_movements() -> Array:
	return active_movements.duplicate()

# Get movement by ID
func get_movement(movement_id: String) -> Dictionary:
	for movement in active_movements:
		if movement.id == movement_id:
			return movement
	return {}

# Private helper functions
func _select_random_type() -> String:
	var types = MOVEMENT_TYPES.keys()
	return types[rng.randi_range(0, types.size() - 1)]

func _generate_name(movement_type: String) -> String:
	var type_data = MOVEMENT_TYPES[movement_type]
	var prefix = type_data.name_prefix[rng.randi_range(0, type_data.name_prefix.size() - 1)]
	var suffix = type_data.name_suffix[rng.randi_range(0, type_data.name_suffix.size() - 1)]
	return prefix + " " + suffix

func _generate_id() -> String:
	return "movement_" + str(rng.randi())

func _disband_movement(movement: Dictionary):
	active_movements.erase(movement)
	emit_signal("movement_disbanded", movement)
