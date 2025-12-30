extends Node

signal supply_line_identified(line_id: int, value: int)
signal disruption_planned(line_id: int, method: String, risk: float)
signal disruption_executed(result: Dictionary)
signal supply_line_severed(line_id: int)
signal enemy_retaliation_triggered(severity: int)
signal intelligence_gathered(line_id: int, info: Dictionary)

enum DisruptionMethod {
	SABOTAGE,         # Destroy infrastructure
	AMBUSH_CONVOY,    # Attack transport
	INFILTRATION,     # Internal sabotage
	POISON,           # Contaminate supplies
	MISINFORMATION,   # Mislead logistics
	BLOCKADE,         # Physical obstruction
	THEFT             # Steal supplies
}

enum SupplyLineType {
	ROAD,
	RAIL,
	RIVER,
	AIR,
	UNDERGROUND
}

class EnemySupplyLine:
	var id: int
	var start: Vector2i
	var end: Vector2i
	var supply_type: SupplyLineType
	var capacity: int = 100
	var current_flow: int = 100
	var security_level: float = 0.5  # 0.0 to 1.0
	var strategic_value: int = 50  # How important to enemy
	var is_discovered: bool = false
	var discovery_level: int = 0  # 0-3: none, basic, detailed, complete
	var disruption_level: float = 0.0  # 0.0 to 1.0
	var repair_rate: int = 10  # Per turn
	var protected: bool = false
	var patrol_strength: int = 50
	
	func _init(p_id: int, p_start: Vector2i, p_end: Vector2i):
		id = p_id
		start = p_start
		end = p_end
		_randomize_type()
	
	func _randomize_type():
		supply_type = SupplyLineType.values()[randi() % SupplyLineType.size()]
		_set_type_stats()
	
	func _set_type_stats():
		match supply_type:
			SupplyLineType.ROAD:
				capacity = 100
				security_level = 0.4
			SupplyLineType.RAIL:
				capacity = 200
				security_level = 0.6
			SupplyLineType.RIVER:
				capacity = 150
				security_level = 0.3
			SupplyLineType.AIR:
				capacity = 80
				security_level = 0.8
			SupplyLineType.UNDERGROUND:
				capacity = 60
				security_level = 0.9
	
	func get_effective_flow() -> int:
		var disruption_factor = 1.0 - disruption_level
		return int(current_flow * disruption_factor)
	
	func apply_disruption(amount: float):
		disruption_level = min(1.0, disruption_level + amount)
		if disruption_level >= 0.8:
			current_flow = 0
	
	func repair(amount: int):
		disruption_level = max(0.0, disruption_level - (amount * 0.01))
		if disruption_level < 0.2:
			current_flow = capacity
		else:
			current_flow = int(capacity * (1.0 - disruption_level))

class DisruptionOperation:
	var target_line_id: int
	var method: DisruptionMethod
	var risk_level: float = 0.5
	var reward_potential: int = 100
	var success_chance: float = 0.5
	var preparation_turns: int = 0
	var required_preparation: int = 1
	var units_assigned: Array = []
	var is_ready: bool = false
	
	func _init(p_target: int, p_method: DisruptionMethod):
		target_line_id = p_target
		method = p_method
		_calculate_requirements()
	
	func _calculate_requirements():
		match method:
			DisruptionMethod.SABOTAGE:
				required_preparation = 2
				risk_level = 0.6
			DisruptionMethod.AMBUSH_CONVOY:
				required_preparation = 1
				risk_level = 0.7
			DisruptionMethod.INFILTRATION:
				required_preparation = 3
				risk_level = 0.4
			DisruptionMethod.POISON:
				required_preparation = 2
				risk_level = 0.5
			DisruptionMethod.MISINFORMATION:
				required_preparation = 1
				risk_level = 0.3
			DisruptionMethod.BLOCKADE:
				required_preparation = 1
				risk_level = 0.8
			DisruptionMethod.THEFT:
				required_preparation = 2
				risk_level = 0.6
	
	func prepare():
		preparation_turns += 1
		if preparation_turns >= required_preparation:
			is_ready = true
			success_chance = min(0.9, success_chance + 0.1)

var enemy_supply_lines: Dictionary = {}  # int -> EnemySupplyLine
var active_disruptions: Array = []  # Array of DisruptionOperation
var intelligence_network: int = 50  # Ability to find supply lines
var disruption_expertise: int = 0  # Improves success rates
var enemy_alert_level: float = 0.3  # Enemy vigilance
var next_line_id: int = 0

var guerrilla_tactics
var military_resistance
var resource_manager

func _ready():
	print("Supply Line Disruption system initialized")
	await get_tree().process_frame
	
	guerrilla_tactics = get_node_or_null("../GuerrillaTactics")
	military_resistance = get_node_or_null("../MilitaryResistance")
	resource_manager = get_node_or_null("../ResourceManager")
	
	# Generate some initial enemy supply lines
	_generate_initial_supply_lines()

func _generate_initial_supply_lines():
	for i in range(5):
		var start = Vector2i(randi() % 40, randi() % 30)
		var end = Vector2i(randi() % 40, randi() % 30)
		create_enemy_supply_line(start, end)

func create_enemy_supply_line(start: Vector2i, end: Vector2i) -> EnemySupplyLine:
	var line = EnemySupplyLine.new(next_line_id, start, end)
	line.strategic_value = randi_range(30, 100)
	enemy_supply_lines[next_line_id] = line
	next_line_id += 1
	
	print("Enemy supply line created: %d from %v to %v" % [line.id, start, end])
	return line

func scout_for_supply_lines(location: Vector2i, radius: int) -> Array:
	var discovered = []
	var success_chance = intelligence_network * 0.01
	
	for line_id in enemy_supply_lines:
		var line = enemy_supply_lines[line_id]
		if line.is_discovered:
			continue
		
		# Check if line is in range
		var dist_start = location.distance_to(line.start)
		var dist_end = location.distance_to(line.end)
		
		if dist_start <= radius or dist_end <= radius:
			if randf() < success_chance:
				line.is_discovered = true
				line.discovery_level = 1
				discovered.append(line)
				supply_line_identified.emit(line.id, line.strategic_value)
				print("Supply line discovered: %d (value: %d)" % [line.id, line.strategic_value])
	
	return discovered

func gather_intelligence(line_id: int, investigation_depth: int) -> Dictionary:
	if not enemy_supply_lines.has(line_id):
		return {"error": "Supply line not found"}
	
	var line = enemy_supply_lines[line_id]
	if not line.is_discovered:
		return {"error": "Supply line not discovered yet"}
	
	var intel = {
		"id": line_id,
		"type": SupplyLineType.keys()[line.supply_type],
		"capacity": 0,
		"security": 0.0,
		"value": 0,
		"patrol_strength": 0
	}
	
	# Deeper investigation reveals more
	if investigation_depth >= 1:
		intel.capacity = line.capacity
		line.discovery_level = max(line.discovery_level, 1)
	
	if investigation_depth >= 2:
		intel.security = line.security_level
		intel.patrol_strength = line.patrol_strength
		line.discovery_level = max(line.discovery_level, 2)
	
	if investigation_depth >= 3:
		intel.value = line.strategic_value
		intel.repair_rate = line.repair_rate
		line.discovery_level = max(line.discovery_level, 3)
	
	intelligence_gathered.emit(line_id, intel)
	return intel

func plan_disruption(line_id: int, method: DisruptionMethod) -> DisruptionOperation:
	if not enemy_supply_lines.has(line_id):
		print("Cannot plan disruption: supply line not found")
		return null
	
	var line = enemy_supply_lines[line_id]
	if not line.is_discovered:
		print("Cannot plan disruption: supply line not discovered")
		return null
	
	var operation = DisruptionOperation.new(line_id, method)
	operation.success_chance = calculate_success_chance(line, method)
	operation.risk_level = calculate_risk_level(line, method)
	operation.reward_potential = calculate_reward_potential(line, method)
	
	active_disruptions.append(operation)
	disruption_planned.emit(line_id, DisruptionMethod.keys()[method], operation.risk_level)
	
	print("Disruption planned: %s on line %d (risk: %.2f, reward: %d)" % 
		[DisruptionMethod.keys()[method], line_id, operation.risk_level, operation.reward_potential])
	
	return operation

func calculate_success_chance(line: EnemySupplyLine, method: DisruptionMethod) -> float:
	var base_chance = 0.5
	
	# Knowledge improves chances
	var knowledge_bonus = line.discovery_level * 0.1
	
	# Expertise bonus
	var expertise_bonus = min(0.3, disruption_expertise * 0.002)
	
	# Enemy alertness penalty
	var alert_penalty = enemy_alert_level * 0.2
	
	# Security penalty
	var security_penalty = line.security_level * 0.3
	
	# Method-specific modifiers
	var method_modifier = 1.0
	match method:
		DisruptionMethod.SABOTAGE:
			method_modifier = 0.9
		DisruptionMethod.AMBUSH_CONVOY:
			method_modifier = 0.8
		DisruptionMethod.INFILTRATION:
			method_modifier = 1.0
		DisruptionMethod.POISON:
			method_modifier = 0.85
		DisruptionMethod.MISINFORMATION:
			method_modifier = 1.1
		DisruptionMethod.BLOCKADE:
			method_modifier = 0.7
		DisruptionMethod.THEFT:
			method_modifier = 0.9
	
	var total = (base_chance + knowledge_bonus + expertise_bonus - alert_penalty - security_penalty) * method_modifier
	return clamp(total, 0.1, 0.95)

func calculate_risk_level(line: EnemySupplyLine, method: DisruptionMethod) -> float:
	var base_risk = 0.5
	
	# Strategic value increases risk (more protected)
	var value_risk = line.strategic_value * 0.005
	
	# Security increases risk
	var security_risk = line.security_level * 0.3
	
	# Patrol strength increases risk
	var patrol_risk = line.patrol_strength * 0.002
	
	# Enemy alertness increases risk
	var alert_risk = enemy_alert_level * 0.2
	
	# Method-specific risk adjustments
	var method_risk = 0.0
	match method:
		DisruptionMethod.SABOTAGE:
			method_risk = 0.1
		DisruptionMethod.AMBUSH_CONVOY:
			method_risk = 0.2
		DisruptionMethod.INFILTRATION:
			method_risk = -0.1
		DisruptionMethod.POISON:
			method_risk = 0.0
		DisruptionMethod.MISINFORMATION:
			method_risk = -0.2
		DisruptionMethod.BLOCKADE:
			method_risk = 0.3
		DisruptionMethod.THEFT:
			method_risk = 0.1
	
	var total = base_risk + value_risk + security_risk + patrol_risk + alert_risk + method_risk
	return clamp(total, 0.1, 0.9)

func calculate_reward_potential(line: EnemySupplyLine, method: DisruptionMethod) -> int:
	var base_reward = line.strategic_value
	
	# Disruption effectiveness varies by method
	match method:
		DisruptionMethod.SABOTAGE:
			base_reward = int(base_reward * 1.5)  # High damage
		DisruptionMethod.AMBUSH_CONVOY:
			base_reward = int(base_reward * 1.0)
		DisruptionMethod.INFILTRATION:
			base_reward = int(base_reward * 1.2)
		DisruptionMethod.POISON:
			base_reward = int(base_reward * 1.3)
		DisruptionMethod.MISINFORMATION:
			base_reward = int(base_reward * 0.8)
		DisruptionMethod.BLOCKADE:
			base_reward = int(base_reward * 0.9)
		DisruptionMethod.THEFT:
			base_reward = int(base_reward * 1.1)
	
	return base_reward

func execute_disruption(operation: DisruptionOperation) -> Dictionary:
	if not operation.is_ready:
		return {"success": false, "error": "Operation not ready"}
	
	if not enemy_supply_lines.has(operation.target_line_id):
		return {"success": false, "error": "Target line not found"}
	
	var line = enemy_supply_lines[operation.target_line_id]
	var roll = randf()
	var success = roll < operation.success_chance
	
	var result = {
		"success": success,
		"method": DisruptionMethod.keys()[operation.method],
		"line_id": operation.target_line_id,
		"risk_level": operation.risk_level,
		"casualties": 0,
		"supplies_gained": 0,
		"disruption_caused": 0.0,
		"intelligence_bonus": 0,
		"retaliation": false
	}
	
	if success:
		result = execute_successful_disruption(operation, line, result)
		disruption_expertise += 10
	else:
		result = execute_failed_disruption(operation, line, result)
	
	# Enemy responds
	if result.retaliation:
		trigger_enemy_retaliation(line, operation.risk_level)
	
	active_disruptions.erase(operation)
	disruption_executed.emit(result)
	
	return result

func execute_successful_disruption(operation: DisruptionOperation, line: EnemySupplyLine, result: Dictionary) -> Dictionary:
	var disruption_amount = 0.3 + (randf() * 0.4)  # 0.3 to 0.7
	
	match operation.method:
		DisruptionMethod.SABOTAGE:
			disruption_amount = 0.6 + (randf() * 0.3)  # High disruption
			result.casualties = randi_range(0, 10)
		
		DisruptionMethod.AMBUSH_CONVOY:
			disruption_amount = 0.4 + (randf() * 0.2)
			result.supplies_gained = randi_range(50, 150)
			result.casualties = randi_range(5, 15)
			if military_resistance:
				military_resistance.total_supplies += result.supplies_gained
		
		DisruptionMethod.INFILTRATION:
			disruption_amount = 0.3 + (randf() * 0.2)
			result.intelligence_bonus = randi_range(20, 50)
			intelligence_network += result.intelligence_bonus
		
		DisruptionMethod.POISON:
			disruption_amount = 0.5 + (randf() * 0.3)
			result.casualties = 0  # Indirect
		
		DisruptionMethod.MISINFORMATION:
			disruption_amount = 0.2 + (randf() * 0.2)
			result.intelligence_bonus = randi_range(10, 30)
		
		DisruptionMethod.BLOCKADE:
			disruption_amount = 0.4 + (randf() * 0.2)
			result.casualties = randi_range(10, 20)
		
		DisruptionMethod.THEFT:
			disruption_amount = 0.3 + (randf() * 0.2)
			result.supplies_gained = randi_range(30, 100)
			if military_resistance:
				military_resistance.total_supplies += result.supplies_gained
	
	line.apply_disruption(disruption_amount)
	result.disruption_caused = disruption_amount
	
	# Check if line is severed
	if line.disruption_level >= 0.8:
		supply_line_severed.emit(line.id)
		print("Enemy supply line severed!")
	
	# Retaliation chance based on risk
	if randf() < operation.risk_level * 0.5:
		result.retaliation = true
	
	# Increase enemy alertness slightly
	increase_enemy_alertness(0.05)
	
	return result

func execute_failed_disruption(operation: DisruptionOperation, line: EnemySupplyLine, result: Dictionary) -> Dictionary:
	# Failed operations have higher casualties and alert enemies more
	result.casualties = int(randi_range(15, 40) * operation.risk_level)
	result.retaliation = true
	
	# Significantly increase enemy alertness
	increase_enemy_alertness(0.2)
	
	# Enemy improves security
	line.security_level = min(1.0, line.security_level + 0.1)
	line.patrol_strength += 10
	
	return result

func trigger_enemy_retaliation(line: EnemySupplyLine, risk_level: float):
	var severity = int(risk_level * 10) + randi_range(1, 5)
	enemy_retaliation_triggered.emit(severity)
	print("Enemy retaliation triggered! Severity: %d" % severity)
	
	# Apply consequences through resource manager if available
	if resource_manager:
		resource_manager.add_resource("morale", -severity * 2)

func increase_enemy_alertness(amount: float):
	enemy_alert_level = clamp(enemy_alert_level + amount, 0.0, 1.0)
	print("Enemy alert level: %.2f" % enemy_alert_level)

func process_turn():
	# Prepare ongoing operations
	for operation in active_disruptions:
		if not operation.is_ready:
			operation.prepare()
	
	# Enemy repairs supply lines
	for line_id in enemy_supply_lines:
		var line = enemy_supply_lines[line_id]
		if line.disruption_level > 0:
			line.repair(line.repair_rate)
	
	# Gradually reduce enemy alertness
	enemy_alert_level = max(0.0, enemy_alert_level - 0.03)
	
	# Intelligence network may discover new lines
	if intelligence_network > 70:
		# Chance to auto-discover nearby lines
		for line_id in enemy_supply_lines:
			var line = enemy_supply_lines[line_id]
			if not line.is_discovered and randf() < 0.1:
				line.is_discovered = true
				supply_line_identified.emit(line.id, line.strategic_value)

func get_status() -> Dictionary:
	var discovered_lines = 0
	var severed_lines = 0
	var total_disruption = 0.0
	
	for line_id in enemy_supply_lines:
		var line = enemy_supply_lines[line_id]
		if line.is_discovered:
			discovered_lines += 1
		if line.disruption_level >= 0.8:
			severed_lines += 1
		total_disruption += line.disruption_level
	
	return {
		"total_enemy_lines": enemy_supply_lines.size(),
		"discovered_lines": discovered_lines,
		"severed_lines": severed_lines,
		"active_disruptions": active_disruptions.size(),
		"intelligence_network": intelligence_network,
		"disruption_expertise": disruption_expertise,
		"enemy_alert_level": enemy_alert_level,
		"average_disruption": total_disruption / max(1, enemy_supply_lines.size())
	}
