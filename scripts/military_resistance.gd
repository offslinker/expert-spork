extends Node

signal unit_recruited(unit_type: String, count: int)
signal unit_lost(unit_type: String, count: int)
signal supply_line_established(location: Vector2i)
signal supply_line_disrupted(location: Vector2i)
signal fortification_built(location: Vector2i, level: int)
signal engagement_result(result: Dictionary)

enum UnitType {
	GUERRILLA_FIGHTER,
	MILITIA,
	SCOUT,
	SABOTEUR,
	MEDIC
}

enum TacticType {
	GUERRILLA,
	DIRECT_ASSAULT,
	SABOTAGE,
	AMBUSH,
	DEFENSIVE
}

class MilitaryUnit:
	var type: UnitType
	var count: int
	var experience: int = 0
	var morale: float = 1.0
	var location: Vector2i
	var supplies: int = 100
	
	func _init(p_type: UnitType, p_count: int, p_location: Vector2i):
		type = p_type
		count = p_count
		location = p_location
	
	func get_combat_strength() -> float:
		var base_strength = count * get_unit_strength(type)
		var experience_bonus = 1.0 + (experience * 0.01)
		return base_strength * morale * experience_bonus
	
	static func get_unit_strength(unit_type: UnitType) -> float:
		match unit_type:
			UnitType.GUERRILLA_FIGHTER:
				return 1.5  # High combat effectiveness
			UnitType.MILITIA:
				return 1.0  # Basic combat
			UnitType.SCOUT:
				return 0.5  # Low combat, high utility
			UnitType.SABOTEUR:
				return 1.2  # Specialized
			UnitType.MEDIC:
				return 0.3  # Support role
		return 1.0
	
	func consume_supplies(amount: int):
		supplies = max(0, supplies - amount)
		if supplies < 30:
			morale = max(0.5, morale - 0.1)

class SupplyLine:
	var start: Vector2i
	var end: Vector2i
	var capacity: int = 100
	var active: bool = true
	var security_level: float = 0.5
	
	func _init(p_start: Vector2i, p_end: Vector2i):
		start = p_start
		end = p_end
	
	func get_supply_flow() -> int:
		if not active:
			return 0
		return int(capacity * security_level)

class Fortification:
	var location: Vector2i
	var level: int = 1  # 1-5
	var garrison: Array = []  # Array of MilitaryUnit
	
	func _init(p_location: Vector2i):
		location = p_location
	
	func get_defense_bonus() -> float:
		return 1.0 + (level * 0.2)

var units: Dictionary = {}  # UnitType -> MilitaryUnit instances
var supply_lines: Array = []  # Array of SupplyLine
var fortifications: Dictionary = {}  # Vector2i -> Fortification
var total_supplies: int = 500
var supply_per_turn: int = 50

var resource_manager
var map_node
var resistance_movement

func _ready():
	print("Military Resistance system initialized")
	await get_tree().process_frame
	
	if not resource_manager:
		resource_manager = get_node_or_null("../ResourceManager")
	if not map_node:
		map_node = get_node_or_null("../Map")
	if not resistance_movement:
		resistance_movement = get_node_or_null("../ResistanceMovement")

func recruit_unit(unit_type: UnitType, count: int, location: Vector2i) -> bool:
	var cost = calculate_recruitment_cost(unit_type, count)
	
	if not can_afford_recruitment(cost):
		print("Cannot afford to recruit units")
		return false
	
	pay_recruitment_cost(cost)
	
	var unit = MilitaryUnit.new(unit_type, count, location)
	if not units.has(unit_type):
		units[unit_type] = []
	units[unit_type].append(unit)
	
	unit_recruited.emit(UnitType.keys()[unit_type], count)
	print("Recruited %d %s at %v" % [count, UnitType.keys()[unit_type], location])
	return true

func calculate_recruitment_cost(unit_type: UnitType, count: int) -> Dictionary:
	var base_cost = {
		"food": 5,
		"morale": 2,
		"supplies": 10
	}
	
	match unit_type:
		UnitType.GUERRILLA_FIGHTER:
			return {
				"food": base_cost.food * count * 2,
				"morale": base_cost.morale * count,
				"supplies": base_cost.supplies * count * 2
			}
		UnitType.MILITIA:
			return {
				"food": base_cost.food * count,
				"morale": base_cost.morale * count,
				"supplies": base_cost.supplies * count
			}
		UnitType.SCOUT:
			return {
				"food": base_cost.food * count / 2,
				"morale": base_cost.morale * count / 2,
				"supplies": base_cost.supplies * count
			}
		UnitType.SABOTEUR:
			return {
				"food": base_cost.food * count * 1.5,
				"morale": base_cost.morale * count * 2,
				"supplies": base_cost.supplies * count * 1.5
			}
		UnitType.MEDIC:
			return {
				"food": base_cost.food * count,
				"morale": base_cost.morale * count,
				"supplies": base_cost.supplies * count * 0.5
			}
	
	return base_cost

func can_afford_recruitment(cost: Dictionary) -> bool:
	if not resource_manager:
		return false
	
	for resource in cost:
		if resource == "supplies":
			if total_supplies < cost[resource]:
				return false
		else:
			if resource_manager.get_resource(resource) < cost[resource]:
				return false
	return true

func pay_recruitment_cost(cost: Dictionary):
	if not resource_manager:
		return
	
	for resource in cost:
		if resource == "supplies":
			total_supplies -= cost[resource]
		else:
			resource_manager.add_resource(resource, -cost[resource])

func establish_supply_line(start: Vector2i, end: Vector2i) -> bool:
	var line = SupplyLine.new(start, end)
	supply_lines.append(line)
	
	supply_line_established.emit(end)
	print("Supply line established from %v to %v" % [start, end])
	return true

func disrupt_supply_line(index: int):
	if index < 0 or index >= supply_lines.size():
		return
	
	supply_lines[index].active = false
	supply_line_disrupted.emit(supply_lines[index].end)
	print("Supply line disrupted")

func build_fortification(location: Vector2i) -> bool:
	if fortifications.has(location):
		# Upgrade existing
		fortifications[location].level = min(5, fortifications[location].level + 1)
	else:
		fortifications[location] = Fortification.new(location)
	
	var level = fortifications[location].level
	fortification_built.emit(location, level)
	print("Fortification built/upgraded at %v to level %d" % [location, level])
	return true

func conduct_engagement(attacking_units: Array, defending_force_strength: float, tactic: TacticType) -> Dictionary:
	var total_attack_strength = 0.0
	for unit in attacking_units:
		total_attack_strength += unit.get_combat_strength()
	
	# Apply tactic modifiers
	var tactic_modifier = get_tactic_modifier(tactic)
	total_attack_strength *= tactic_modifier
	
	# Calculate outcome
	var strength_ratio = total_attack_strength / defending_force_strength
	var success = strength_ratio > 1.0
	
	# Apply casualties
	var casualty_rate = 0.2 if success else 0.4
	if tactic == TacticType.GUERRILLA:
		casualty_rate *= 0.5  # Lower casualties in guerrilla warfare
	
	var casualties = {}
	for unit in attacking_units:
		var lost = int(unit.count * casualty_rate)
		unit.count -= lost
		casualties[UnitType.keys()[unit.type]] = lost
		
		if unit.count > 0:
			unit.experience += 5 if success else 2
			unit.morale += 0.1 if success else -0.15
			unit.morale = clamp(unit.morale, 0.3, 1.0)
	
	var result = {
		"success": success,
		"casualties": casualties,
		"tactic": TacticType.keys()[tactic],
		"strength_ratio": strength_ratio
	}
	
	engagement_result.emit(result)
	return result

func get_tactic_modifier(tactic: TacticType) -> float:
	match tactic:
		TacticType.GUERRILLA:
			return 1.3  # Good for hit-and-run
		TacticType.DIRECT_ASSAULT:
			return 1.0  # Straightforward
		TacticType.SABOTAGE:
			return 0.8  # Low direct combat, high disruption
		TacticType.AMBUSH:
			return 1.5  # High effectiveness if successful
		TacticType.DEFENSIVE:
			return 0.9  # Lower attack, higher defense
	return 1.0

func process_turn():
	# Resupply
	total_supplies += supply_per_turn
	
	# Distribute supplies through supply lines
	for line in supply_lines:
		if line.active:
			total_supplies += line.get_supply_flow()
	
	# Consume supplies for all units
	for unit_type in units:
		for unit in units[unit_type]:
			var consumption = unit.count * 2
			if total_supplies >= consumption:
				total_supplies -= consumption
				unit.consume_supplies(consumption)
			else:
				unit.consume_supplies(total_supplies)
				total_supplies = 0
				unit.morale = max(0.3, unit.morale - 0.2)

func get_total_strength() -> float:
	var total = 0.0
	for unit_type in units:
		for unit in units[unit_type]:
			total += unit.get_combat_strength()
	return total

func get_unit_count(unit_type: UnitType) -> int:
	if not units.has(unit_type):
		return 0
	
	var total = 0
	for unit in units[unit_type]:
		total += unit.count
	return total

func get_supply_status() -> Dictionary:
	return {
		"total": total_supplies,
		"per_turn": supply_per_turn,
		"consumption": calculate_total_consumption(),
		"supply_lines": supply_lines.size()
	}

func calculate_total_consumption() -> int:
	var total = 0
	for unit_type in units:
		for unit in units[unit_type]:
			total += unit.count * 2
	return total

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("active_units"):
		units = state.active_units.duplicate(true)
	if state.has("supply_points"):
		total_supplies = state.supply_points

func get_active_units() -> Dictionary:
	return units.duplicate(true)

func get_supply_points() -> int:
	return total_supplies
