extends Node

signal fortification_constructed(location: Vector2i, type: String)
signal fortification_upgraded(location: Vector2i, new_level: int)
signal fortification_damaged(location: Vector2i, damage: int)
signal fortification_destroyed(location: Vector2i)
signal garrison_assigned(location: Vector2i, unit_count: int)
signal defensive_stance_activated(location: Vector2i, bonus: float)

enum FortificationType {
	BUNKER,           # Underground shelter, high defense
	WATCHTOWER,       # Early warning, vision bonus
	BARRICADE,        # Quick to build, moderate defense
	TUNNEL_NETWORK,   # Mobility and escape routes
	SUPPLY_CACHE,     # Resource storage
	FIELD_HOSPITAL,   # Heal wounded units
	COMMUNICATION_HUB # Coordinate resistance
}

enum DefensiveStrategy {
	HOLD_GROUND,
	LAYERED_DEFENSE,
	MOBILE_DEFENSE,
	GUERRILLA_DEFENSE,
	SCORCHED_EARTH
}

class Fortification:
	var location: Vector2i
	var fortification_type: FortificationType
	var level: int = 1  # 1-5
	var health: int = 100
	var max_health: int = 100
	var garrison: Array = []  # Array of units
	var supplies_stored: int = 0
	var construction_progress: float = 0.0
	var is_camouflaged: bool = false
	var detection_chance: float = 0.5
	
	func _init(p_location: Vector2i, p_type: FortificationType):
		location = p_location
		fortification_type = p_type
		_initialize_stats()
	
	func _initialize_stats():
		match fortification_type:
			FortificationType.BUNKER:
				max_health = 200
				detection_chance = 0.3
			FortificationType.WATCHTOWER:
				max_health = 80
				detection_chance = 0.8
			FortificationType.BARRICADE:
				max_health = 60
				detection_chance = 0.7
			FortificationType.TUNNEL_NETWORK:
				max_health = 100
				detection_chance = 0.2
			FortificationType.SUPPLY_CACHE:
				max_health = 50
				detection_chance = 0.4
			FortificationType.FIELD_HOSPITAL:
				max_health = 70
				detection_chance = 0.5
			FortificationType.COMMUNICATION_HUB:
				max_health = 90
				detection_chance = 0.6
		
		health = max_health
	
	func get_defense_bonus() -> float:
		var base_bonus = 1.0 + (level * 0.2)
		var health_factor = float(health) / max_health
		
		match fortification_type:
			FortificationType.BUNKER:
				base_bonus *= 1.5
			FortificationType.WATCHTOWER:
				base_bonus *= 1.1
			FortificationType.BARRICADE:
				base_bonus *= 1.2
			FortificationType.TUNNEL_NETWORK:
				base_bonus *= 1.3
			FortificationType.SUPPLY_CACHE:
				base_bonus *= 1.0
			FortificationType.FIELD_HOSPITAL:
				base_bonus *= 1.1
			FortificationType.COMMUNICATION_HUB:
				base_bonus *= 1.2
		
		return base_bonus * health_factor
	
	func get_garrison_capacity() -> int:
		var base_capacity = 10 * level
		
		match fortification_type:
			FortificationType.BUNKER:
				return base_capacity * 2
			FortificationType.TUNNEL_NETWORK:
				return base_capacity * 3
			_:
				return base_capacity
	
	func get_vision_range() -> int:
		if fortification_type == FortificationType.WATCHTOWER:
			return 5 + level
		return 2 + level
	
	func apply_damage(damage: int):
		health = max(0, health - damage)
	
	func repair(amount: int):
		health = min(max_health, health + amount)
	
	func is_destroyed() -> bool:
		return health <= 0
	
	func camouflage():
		is_camouflaged = true
		detection_chance *= 0.5

class DefensivePosition:
	var fortifications: Array = []  # Array of Fortification
	var center: Vector2i
	var defensive_strategy: DefensiveStrategy
	var defense_lines: int = 1
	var total_garrison: int = 0
	
	func _init(p_center: Vector2i):
		center = p_center
		defensive_strategy = DefensiveStrategy.HOLD_GROUND
	
	func get_total_defense_bonus() -> float:
		var total = 1.0
		for fort in fortifications:
			total += fort.get_defense_bonus() - 1.0
		
		# Strategy bonuses
		match defensive_strategy:
			DefensiveStrategy.LAYERED_DEFENSE:
				total *= 1.3
			DefensiveStrategy.HOLD_GROUND:
				total *= 1.2
			DefensiveStrategy.MOBILE_DEFENSE:
				total *= 1.1
			DefensiveStrategy.GUERRILLA_DEFENSE:
				total *= 1.15
			DefensiveStrategy.SCORCHED_EARTH:
				total *= 1.4
		
		return total
	
	func add_defense_line():
		defense_lines += 1

var fortifications: Dictionary = {}  # Vector2i -> Fortification
var defensive_positions: Array = []  # Array of DefensivePosition
var total_construction_resources: int = 500
var construction_per_turn: int = 50

var resource_manager
var map_node
var military_resistance

func _ready():
	print("Fortification System initialized")
	await get_tree().process_frame
	
	resource_manager = get_node_or_null("../ResourceManager")
	map_node = get_node_or_null("../Map")
	military_resistance = get_node_or_null("../MilitaryResistance")

func construct_fortification(location: Vector2i, fort_type: FortificationType) -> Fortification:
	var cost = get_construction_cost(fort_type)
	
	if not can_afford_construction(cost):
		print("Cannot afford fortification construction")
		return null
	
	pay_construction_cost(cost)
	
	var fort = Fortification.new(location, fort_type)
	fortifications[location] = fort
	
	fortification_constructed.emit(location, FortificationType.keys()[fort_type])
	print("Fortification constructed at %v: %s" % [location, FortificationType.keys()[fort_type]])
	
	return fort

func get_construction_cost(fort_type: FortificationType) -> Dictionary:
	var base_cost = {
		"resources": 100,
		"labor": 50,
		"time": 2  # turns
	}
	
	match fort_type:
		FortificationType.BUNKER:
			return {
				"resources": base_cost.resources * 3,
				"labor": base_cost.labor * 2,
				"time": 4
			}
		FortificationType.WATCHTOWER:
			return {
				"resources": base_cost.resources,
				"labor": base_cost.labor,
				"time": 2
			}
		FortificationType.BARRICADE:
			return {
				"resources": base_cost.resources / 2,
				"labor": base_cost.labor / 2,
				"time": 1
			}
		FortificationType.TUNNEL_NETWORK:
			return {
				"resources": base_cost.resources * 2,
				"labor": base_cost.labor * 3,
				"time": 5
			}
		FortificationType.SUPPLY_CACHE:
			return {
				"resources": base_cost.resources,
				"labor": base_cost.labor / 2,
				"time": 1
			}
		FortificationType.FIELD_HOSPITAL:
			return {
				"resources": base_cost.resources * 1.5,
				"labor": base_cost.labor,
				"time": 2
			}
		FortificationType.COMMUNICATION_HUB:
			return {
				"resources": base_cost.resources * 1.5,
				"labor": base_cost.labor * 1.5,
				"time": 3
			}
	
	return base_cost

func can_afford_construction(cost: Dictionary) -> bool:
	return total_construction_resources >= cost.resources

func pay_construction_cost(cost: Dictionary):
	total_construction_resources -= cost.resources

func upgrade_fortification(location: Vector2i) -> bool:
	if not fortifications.has(location):
		return false
	
	var fort = fortifications[location]
	if fort.level >= 5:
		print("Fortification already at max level")
		return false
	
	var cost = get_upgrade_cost(fort)
	if not can_afford_construction(cost):
		print("Cannot afford upgrade")
		return false
	
	pay_construction_cost(cost)
	fort.level += 1
	fort.max_health = int(fort.max_health * 1.2)
	fort.health = fort.max_health
	
	fortification_upgraded.emit(location, fort.level)
	print("Fortification upgraded at %v to level %d" % [location, fort.level])
	
	return true

func get_upgrade_cost(fort: Fortification) -> Dictionary:
	var base_cost = get_construction_cost(fort.fortification_type)
	return {
		"resources": base_cost.resources * fort.level,
		"labor": base_cost.labor * fort.level,
		"time": base_cost.time
	}

func assign_garrison(location: Vector2i, units: Array) -> bool:
	if not fortifications.has(location):
		return false
	
	var fort = fortifications[location]
	var capacity = fort.get_garrison_capacity()
	
	var total_count = 0
	for unit in units:
		total_count += unit.count
	
	if total_count > capacity:
		print("Garrison exceeds capacity")
		return false
	
	fort.garrison = units
	garrison_assigned.emit(location, total_count)
	print("Garrison assigned to fortification at %v: %d units" % [location, total_count])
	
	return true

func create_defensive_position(center: Vector2i, strategy: DefensiveStrategy) -> DefensivePosition:
	var position = DefensivePosition.new(center)
	position.defensive_strategy = strategy
	defensive_positions.append(position)
	
	print("Defensive position created at %v with strategy: %s" % 
		[center, DefensiveStrategy.keys()[strategy]])
	
	return position

func add_to_defensive_position(position: DefensivePosition, fort_location: Vector2i) -> bool:
	if not fortifications.has(fort_location):
		return false
	
	var fort = fortifications[fort_location]
	if not position.fortifications.has(fort):
		position.fortifications.append(fort)
		return true
	
	return false

func activate_defensive_stance(location: Vector2i) -> float:
	if not fortifications.has(location):
		return 1.0
	
	var fort = fortifications[location]
	var bonus = fort.get_defense_bonus()
	
	defensive_stance_activated.emit(location, bonus)
	print("Defensive stance activated at %v (bonus: %.2f)" % [location, bonus])
	
	return bonus

func damage_fortification(location: Vector2i, damage: int):
	if not fortifications.has(location):
		return
	
	var fort = fortifications[location]
	fort.apply_damage(damage)
	
	fortification_damaged.emit(location, damage)
	print("Fortification at %v damaged: %d/%d HP" % [location, fort.health, fort.max_health])
	
	if fort.is_destroyed():
		destroy_fortification(location)

func destroy_fortification(location: Vector2i):
	if not fortifications.has(location):
		return
	
	fortifications.erase(location)
	fortification_destroyed.emit(location)
	print("Fortification at %v destroyed" % location)

func repair_fortification(location: Vector2i, resources: int) -> bool:
	if not fortifications.has(location):
		return false
	
	if total_construction_resources < resources:
		return false
	
	var fort = fortifications[location]
	total_construction_resources -= resources
	fort.repair(resources)
	
	print("Fortification at %v repaired: %d/%d HP" % [location, fort.health, fort.max_health])
	return true

func camouflage_fortification(location: Vector2i) -> bool:
	if not fortifications.has(location):
		return false
	
	var fort = fortifications[location]
	fort.camouflage()
	print("Fortification at %v camouflaged (detection: %.2f)" % [location, fort.detection_chance])
	
	return true

func get_total_defense_strength() -> float:
	var total = 0.0
	for location in fortifications:
		total += fortifications[location].get_defense_bonus()
	
	for position in defensive_positions:
		total += position.get_total_defense_bonus()
	
	return total

func get_fortification_at(location: Vector2i) -> Fortification:
	return fortifications.get(location)

func get_nearby_fortifications(location: Vector2i, radius: int) -> Array:
	var nearby = []
	for fort_location in fortifications:
		var distance = location.distance_to(fort_location)
		if distance <= radius:
			nearby.append(fortifications[fort_location])
	
	return nearby

func process_turn():
	# Add construction resources
	total_construction_resources += construction_per_turn
	
	# Heal field hospitals
	for location in fortifications:
		var fort = fortifications[location]
		if fort.fortification_type == FortificationType.FIELD_HOSPITAL:
			heal_nearby_units(location, fort.level * 5)
	
	# Resupply from supply caches
	for location in fortifications:
		var fort = fortifications[location]
		if fort.fortification_type == FortificationType.SUPPLY_CACHE:
			if military_resistance:
				military_resistance.total_supplies += fort.supplies_stored

func heal_nearby_units(hospital_location: Vector2i, heal_amount: int):
	if not fortifications.has(hospital_location):
		return
	
	var fort = fortifications[hospital_location]
	for unit in fort.garrison:
		# Heal morale
		if unit.has_method("heal"):
			unit.heal(heal_amount)

func get_status() -> Dictionary:
	var fort_counts = {}
	for type in FortificationType.values():
		fort_counts[FortificationType.keys()[type]] = 0
	
	for location in fortifications:
		var fort = fortifications[location]
		fort_counts[FortificationType.keys()[fort.fortification_type]] += 1
	
	return {
		"total_fortifications": fortifications.size(),
		"by_type": fort_counts,
		"defensive_positions": defensive_positions.size(),
		"construction_resources": total_construction_resources,
		"total_defense": get_total_defense_strength()
	}
