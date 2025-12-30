extends Node

signal tactic_executed(tactic_name: String, result: Dictionary)
signal terrain_advantage_gained(location: Vector2i, bonus: float)
signal hit_and_run_completed(casualties_inflicted: int, casualties_taken: int)
signal ambush_set(location: Vector2i)
signal raid_completed(resources_gained: Dictionary)

enum GuerrillaTactic {
	HIT_AND_RUN,
	AMBUSH,
	RAID,
	SABOTAGE,
	INFILTRATION,
	PSYCHOLOGICAL_WARFARE,
	TERRAIN_EXPLOITATION
}

enum TerrainType {
	FOREST,
	MOUNTAIN,
	URBAN,
	RURAL,
	RIVER,
	PLAINS
}

class GuerrillaOperation:
	var tactic: GuerrillaTactic
	var location: Vector2i
	var units_involved: Array = []
	var success_chance: float = 0.5
	var risk_level: float = 0.5
	var preparation_turns: int = 0
	var is_ready: bool = false
	
	func _init(p_tactic: GuerrillaTactic, p_location: Vector2i):
		tactic = p_tactic
		location = p_location
	
	func prepare():
		preparation_turns += 1
		if preparation_turns >= get_required_preparation():
			is_ready = true
			success_chance = min(0.95, success_chance + 0.1)
	
	func get_required_preparation() -> int:
		match tactic:
			GuerrillaTactic.HIT_AND_RUN:
				return 1
			GuerrillaTactic.AMBUSH:
				return 2
			GuerrillaTactic.RAID:
				return 1
			GuerrillaTactic.SABOTAGE:
				return 2
			GuerrillaTactic.INFILTRATION:
				return 3
			GuerrillaTactic.PSYCHOLOGICAL_WARFARE:
				return 1
			GuerrillaTactic.TERRAIN_EXPLOITATION:
				return 1
		return 1

class TerrainAdvantage:
	var terrain_type: TerrainType
	var combat_bonus: float = 1.0
	var concealment_bonus: float = 0.0
	var mobility_modifier: float = 1.0
	
	func _init(p_terrain: TerrainType):
		terrain_type = p_terrain
		_calculate_bonuses()
	
	func _calculate_bonuses():
		match terrain_type:
			TerrainType.FOREST:
				combat_bonus = 1.4
				concealment_bonus = 0.3
				mobility_modifier = 0.8
			TerrainType.MOUNTAIN:
				combat_bonus = 1.5
				concealment_bonus = 0.4
				mobility_modifier = 0.6
			TerrainType.URBAN:
				combat_bonus = 1.2
				concealment_bonus = 0.2
				mobility_modifier = 0.9
			TerrainType.RURAL:
				combat_bonus = 1.1
				concealment_bonus = 0.1
				mobility_modifier = 1.2
			TerrainType.RIVER:
				combat_bonus = 1.3
				concealment_bonus = 0.2
				mobility_modifier = 0.7
			TerrainType.PLAINS:
				combat_bonus = 0.8
				concealment_bonus = 0.0
				mobility_modifier = 1.3

var active_operations: Array = []
var terrain_knowledge: Dictionary = {}  # Vector2i -> TerrainType
var guerrilla_experience: int = 0
var local_support: float = 0.5  # 0.0 to 1.0
var enemy_alertness: float = 0.3  # 0.0 to 1.0

var military_resistance
var map_node
var resource_manager

func _ready():
	print("Guerrilla Tactics system initialized")
	await get_tree().process_frame
	
	military_resistance = get_node_or_null("../MilitaryResistance")
	map_node = get_node_or_null("../Map")
	resource_manager = get_node_or_null("../ResourceManager")

func plan_operation(tactic: GuerrillaTactic, location: Vector2i, units: Array) -> GuerrillaOperation:
	var operation = GuerrillaOperation.new(tactic, location)
	operation.units_involved = units
	
	# Calculate initial success chance
	operation.success_chance = calculate_success_chance(tactic, location, units)
	operation.risk_level = calculate_risk_level(tactic, location)
	
	active_operations.append(operation)
	print("Operation planned: %s at %v" % [GuerrillaTactic.keys()[tactic], location])
	
	return operation

func calculate_success_chance(tactic: GuerrillaTactic, location: Vector2i, units: Array) -> float:
	var base_chance = 0.5
	
	# Experience bonus
	var exp_bonus = min(0.3, guerrilla_experience * 0.001)
	
	# Local support bonus
	var support_bonus = local_support * 0.2
	
	# Terrain bonus
	var terrain_bonus = 0.0
	if terrain_knowledge.has(location):
		var terrain = TerrainAdvantage.new(terrain_knowledge[location])
		terrain_bonus = terrain.concealment_bonus
	
	# Enemy alertness penalty
	var alertness_penalty = enemy_alertness * 0.3
	
	# Unit strength factor
	var unit_strength = 0.0
	for unit in units:
		unit_strength += unit.get_combat_strength()
	var strength_factor = min(0.2, unit_strength * 0.01)
	
	# Tactic-specific modifiers
	var tactic_modifier = get_tactic_base_success(tactic)
	
	var total = base_chance + exp_bonus + support_bonus + terrain_bonus - alertness_penalty + strength_factor
	total *= tactic_modifier
	
	return clamp(total, 0.1, 0.95)

func get_tactic_base_success(tactic: GuerrillaTactic) -> float:
	match tactic:
		GuerrillaTactic.HIT_AND_RUN:
			return 1.2
		GuerrillaTactic.AMBUSH:
			return 1.0
		GuerrillaTactic.RAID:
			return 1.1
		GuerrillaTactic.SABOTAGE:
			return 0.9
		GuerrillaTactic.INFILTRATION:
			return 0.8
		GuerrillaTactic.PSYCHOLOGICAL_WARFARE:
			return 1.3
		GuerrillaTactic.TERRAIN_EXPLOITATION:
			return 1.1
	return 1.0

func calculate_risk_level(tactic: GuerrillaTactic, location: Vector2i) -> float:
	var base_risk = 0.5
	
	# Enemy alertness increases risk
	base_risk += enemy_alertness * 0.3
	
	# Local support reduces risk
	base_risk -= local_support * 0.2
	
	# Tactic-specific risk
	match tactic:
		GuerrillaTactic.HIT_AND_RUN:
			base_risk *= 0.8  # Lower risk
		GuerrillaTactic.AMBUSH:
			base_risk *= 0.9
		GuerrillaTactic.RAID:
			base_risk *= 1.1
		GuerrillaTactic.SABOTAGE:
			base_risk *= 1.0
		GuerrillaTactic.INFILTRATION:
			base_risk *= 1.3  # Higher risk
		GuerrillaTactic.PSYCHOLOGICAL_WARFARE:
			base_risk *= 0.6  # Low risk
		GuerrillaTactic.TERRAIN_EXPLOITATION:
			base_risk *= 0.7
	
	return clamp(base_risk, 0.1, 0.9)

func execute_operation(operation: GuerrillaOperation) -> Dictionary:
	if not operation.is_ready:
		return {"success": false, "error": "Operation not ready"}
	
	var roll = randf()
	var success = roll < operation.success_chance
	
	var result = {
		"success": success,
		"tactic": GuerrillaTactic.keys()[operation.tactic],
		"location": operation.location,
		"casualties": {},
		"gains": {},
		"effects": []
	}
	
	if success:
		result = execute_successful_operation(operation, result)
		increase_enemy_alertness(0.1)
		increase_local_support(0.05)
		guerrilla_experience += 10
	else:
		result = execute_failed_operation(operation, result)
		increase_enemy_alertness(0.2)
		increase_local_support(-0.02)
	
	active_operations.erase(operation)
	tactic_executed.emit(GuerrillaTactic.keys()[operation.tactic], result)
	
	return result

func execute_successful_operation(operation: GuerrillaOperation, result: Dictionary) -> Dictionary:
	match operation.tactic:
		GuerrillaTactic.HIT_AND_RUN:
			result.gains["enemy_casualties"] = randi_range(10, 30)
			result.casualties["own"] = randi_range(2, 8)
			result.effects.append("Enemy morale decreased")
			hit_and_run_completed.emit(result.gains["enemy_casualties"], result.casualties["own"])
		
		GuerrillaTactic.AMBUSH:
			result.gains["enemy_casualties"] = randi_range(20, 50)
			result.casualties["own"] = randi_range(3, 12)
			result.gains["captured_supplies"] = randi_range(50, 150)
			result.effects.append("Supplies captured")
			if military_resistance:
				military_resistance.total_supplies += result.gains["captured_supplies"]
		
		GuerrillaTactic.RAID:
			result.gains["food"] = randi_range(30, 80)
			result.gains["supplies"] = randi_range(40, 100)
			result.casualties["own"] = randi_range(5, 15)
			result.effects.append("Resources plundered")
			raid_completed.emit(result.gains)
			if resource_manager:
				resource_manager.add_resource("food", result.gains["food"])
			if military_resistance:
				military_resistance.total_supplies += result.gains["supplies"]
		
		GuerrillaTactic.SABOTAGE:
			result.gains["infrastructure_damage"] = randi_range(50, 100)
			result.casualties["own"] = randi_range(0, 5)
			result.effects.append("Enemy infrastructure damaged")
			result.effects.append("Supply lines disrupted")
		
		GuerrillaTactic.INFILTRATION:
			result.gains["intelligence"] = randi_range(60, 100)
			result.casualties["own"] = randi_range(0, 3)
			result.effects.append("Intelligence gathered")
			result.effects.append("Enemy plans revealed")
			decrease_enemy_alertness(0.15)
		
		GuerrillaTactic.PSYCHOLOGICAL_WARFARE:
			result.gains["enemy_morale_damage"] = randi_range(20, 40)
			result.gains["local_support"] = 0.1
			result.casualties["own"] = 0
			result.effects.append("Enemy morale damaged")
			result.effects.append("Local support increased")
			increase_local_support(0.1)
		
		GuerrillaTactic.TERRAIN_EXPLOITATION:
			result.gains["positional_advantage"] = true
			result.casualties["own"] = randi_range(0, 5)
			result.effects.append("Terrain advantage secured")
			terrain_advantage_gained.emit(operation.location, 0.3)
	
	return result

func execute_failed_operation(operation: GuerrillaOperation, result: Dictionary) -> Dictionary:
	# Failed operations have higher casualties and no gains
	var base_casualties = randi_range(10, 25)
	var risk_multiplier = 1.0 + operation.risk_level
	
	result.casualties["own"] = int(base_casualties * risk_multiplier)
	result.effects.append("Operation failed - high casualties")
	
	# Apply casualties to units
	for unit in operation.units_involved:
		var unit_losses = min(unit.count, result.casualties["own"] / operation.units_involved.size())
		unit.count -= unit_losses
		unit.morale = max(0.3, unit.morale - 0.2)
	
	return result

func execute_hit_and_run(location: Vector2i, units: Array) -> Dictionary:
	var operation = plan_operation(GuerrillaTactic.HIT_AND_RUN, location, units)
	operation.is_ready = true
	return execute_operation(operation)

func set_ambush(location: Vector2i, units: Array) -> GuerrillaOperation:
	var operation = plan_operation(GuerrillaTactic.AMBUSH, location, units)
	ambush_set.emit(location)
	return operation

func conduct_raid(location: Vector2i, units: Array) -> Dictionary:
	var operation = plan_operation(GuerrillaTactic.RAID, location, units)
	operation.is_ready = true
	return execute_operation(operation)

func learn_terrain(location: Vector2i, terrain_type: TerrainType):
	terrain_knowledge[location] = terrain_type
	var advantage = TerrainAdvantage.new(terrain_type)
	terrain_advantage_gained.emit(location, advantage.combat_bonus)
	print("Terrain learned at %v: %s" % [location, TerrainType.keys()[terrain_type]])

func get_terrain_bonus(location: Vector2i) -> float:
	if not terrain_knowledge.has(location):
		return 1.0
	
	var terrain = TerrainAdvantage.new(terrain_knowledge[location])
	return terrain.combat_bonus

func increase_local_support(amount: float):
	local_support = clamp(local_support + amount, 0.0, 1.0)
	print("Local support: %.2f" % local_support)

func increase_enemy_alertness(amount: float):
	enemy_alertness = clamp(enemy_alertness + amount, 0.0, 1.0)
	print("Enemy alertness: %.2f" % enemy_alertness)

func decrease_enemy_alertness(amount: float):
	enemy_alertness = clamp(enemy_alertness - amount, 0.0, 1.0)
	print("Enemy alertness: %.2f" % enemy_alertness)

func process_turn():
	# Prepare ongoing operations
	for operation in active_operations:
		if not operation.is_ready:
			operation.prepare()
	
	# Gradually reduce enemy alertness
	decrease_enemy_alertness(0.05)
	
	# Local support changes based on success
	if guerrilla_experience > 100:
		increase_local_support(0.01)

func get_status() -> Dictionary:
	return {
		"active_operations": active_operations.size(),
		"guerrilla_experience": guerrilla_experience,
		"local_support": local_support,
		"enemy_alertness": enemy_alertness,
		"terrain_knowledge": terrain_knowledge.size()
	}
