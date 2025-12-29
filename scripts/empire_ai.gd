extends Node

signal empire_discovered(empire_id: String)
signal territory_claimed(empire_id: String, pos: Vector2i)
signal war_declared(empire1_id: String, empire2_id: String)
signal war_ended(empire1_id: String, empire2_id: String)

class Empire:
	var id: String
	var name: String
	var aggression: float  # 0.0 to 1.0
	var expansion_rate: float
	var controlled_tiles: Array  # Array of Vector2i
	var discovered_by_player: bool
	var color: Color
	var relations: Dictionary  # empire_id -> relation value (-1.0 to 1.0)
	var at_war_with: Array  # Array of empire IDs
	
	func _init(p_id: String, p_name: String, p_aggression: float = 0.5, p_expansion_rate: float = 0.3):
		id = p_id
		name = p_name
		aggression = p_aggression
		expansion_rate = p_expansion_rate
		controlled_tiles = []
		discovered_by_player = false
		color = Color(randf(), randf(), randf())
		relations = {}
		at_war_with = []

var empires: Dictionary = {}
var hidden_map_width: int = 40
var hidden_map_height: int = 30
var active_wars: Array = []

func _ready():
	print("Empire AI initialized")

func create_empire(empire_id: String, empire_name: String, aggression: float, expansion_rate: float, starting_pos: Vector2i = Vector2i(-1, -1)) -> Empire:
	var empire = Empire.new(empire_id, empire_name, aggression, expansion_rate)
	empires[empire_id] = empire
	
	# If starting position not provided, place at edge of hidden map
	if starting_pos == Vector2i(-1, -1):
		starting_pos = _get_edge_position()
	
	empire.controlled_tiles.append(starting_pos)
	print("Empire created: %s at %v" % [empire_name, starting_pos])
	return empire

func _get_edge_position() -> Vector2i:
	var edge = randi() % 4
	match edge:
		0:  # Top
			return Vector2i(randi() % hidden_map_width, 0)
		1:  # Right
			return Vector2i(hidden_map_width - 1, randi() % hidden_map_height)
		2:  # Bottom
			return Vector2i(randi() % hidden_map_width, hidden_map_height - 1)
		_:  # Left
			return Vector2i(0, randi() % hidden_map_height)

func process_turn(visible_map):
	for empire_id in empires:
		var empire = empires[empire_id]
		_expand_empire(empire, visible_map)
		_check_player_contact(empire, visible_map)
	
	_process_empire_relations()

func _expand_empire(empire: Empire, visible_map):
	if randf() > empire.expansion_rate:
		return
	
	# Try to claim adjacent tiles
	var expansion_candidates = []
	for tile_pos in empire.controlled_tiles:
		var neighbors = _get_adjacent_positions(tile_pos)
		for neighbor in neighbors:
			if _is_valid_expansion_target(neighbor, empire):
				expansion_candidates.append(neighbor)
	
	if expansion_candidates.is_empty():
		return
	
	var new_tile = expansion_candidates[randi() % expansion_candidates.size()]
	empire.controlled_tiles.append(new_tile)
	territory_claimed.emit(empire.id, new_tile)

func _get_adjacent_positions(pos: Vector2i) -> Array:
	return [
		pos + Vector2i(1, 0),
		pos + Vector2i(-1, 0),
		pos + Vector2i(0, 1),
		pos + Vector2i(0, -1)
	]

func _is_valid_expansion_target(pos: Vector2i, empire: Empire) -> bool:
	# Check if within hidden map bounds
	if pos.x < 0 or pos.x >= hidden_map_width or pos.y < 0 or pos.y >= hidden_map_height:
		return false
	
	# Check if already owned by this empire
	if pos in empire.controlled_tiles:
		return false
	
	# Check if owned by another empire
	for other_empire_id in empires:
		if other_empire_id == empire.id:
			continue
		var other_empire = empires[other_empire_id]
		if pos in other_empire.controlled_tiles:
			# Could trigger conflict
			return false
	
	return true

func _check_player_contact(empire: Empire, visible_map):
	if empire.discovered_by_player:
		return
	
	# Check if any empire tiles are visible to player
	for tile_pos in empire.controlled_tiles:
		if visible_map.is_tile_visible(tile_pos):
			empire.discovered_by_player = true
			empire_discovered.emit(empire.id)
			print("Player discovered empire: ", empire.name)
			break

func _process_empire_relations():
	var empire_ids = empires.keys()
	
	for i in range(empire_ids.size()):
		for j in range(i + 1, empire_ids.size()):
			var empire1 = empires[empire_ids[i]]
			var empire2 = empires[empire_ids[j]]
			
			_update_relation(empire1, empire2)
			_check_war_conditions(empire1, empire2)

func _update_relation(empire1: Empire, empire2: Empire):
	if not empire1.relations.has(empire2.id):
		empire1.relations[empire2.id] = 0.0
	if not empire2.relations.has(empire1.id):
		empire2.relations[empire1.id] = 0.0
	
	# Relations drift based on proximity and aggression
	var proximity = _calculate_proximity(empire1, empire2)
	if proximity > 0:
		# Close empires develop relations (could be positive or negative)
		var drift = (randf() - 0.5) * 0.1
		empire1.relations[empire2.id] += drift
		empire2.relations[empire1.id] += drift
		
		# Clamp between -1 and 1
		empire1.relations[empire2.id] = clamp(empire1.relations[empire2.id], -1.0, 1.0)
		empire2.relations[empire1.id] = clamp(empire2.relations[empire1.id], -1.0, 1.0)

func _calculate_proximity(empire1: Empire, empire2: Empire) -> float:
	if empire1.controlled_tiles.is_empty() or empire2.controlled_tiles.is_empty():
		return 0.0
	
	var min_distance = INF
	for tile1 in empire1.controlled_tiles:
		for tile2 in empire2.controlled_tiles:
			var dist = tile1.distance_to(tile2)
			if dist < min_distance:
				min_distance = dist
	
	return 1.0 / (1.0 + min_distance)

func _check_war_conditions(empire1: Empire, empire2: Empire):
	# Check if already at war
	if empire2.id in empire1.at_war_with:
		# Consider peace
		if randf() < 0.05:  # 5% chance to end war each turn
			end_war(empire1.id, empire2.id)
		return
	
	# Check if should start war
	var relation = empire1.relations.get(empire2.id, 0.0)
	var avg_aggression = (empire1.aggression + empire2.aggression) / 2.0
	var war_threshold = -0.5 - (avg_aggression * 0.3)
	
	if relation < war_threshold and randf() < avg_aggression * 0.1:
		declare_war(empire1.id, empire2.id)

func declare_war(empire1_id: String, empire2_id: String):
	var empire1 = empires[empire1_id]
	var empire2 = empires[empire2_id]
	
	empire1.at_war_with.append(empire2_id)
	empire2.at_war_with.append(empire1_id)
	
	active_wars.append([empire1_id, empire2_id])
	war_declared.emit(empire1_id, empire2_id)
	print("War declared: %s vs %s" % [empire1.name, empire2.name])

func end_war(empire1_id: String, empire2_id: String):
	var empire1 = empires[empire1_id]
	var empire2 = empires[empire2_id]
	
	empire1.at_war_with.erase(empire2_id)
	empire2.at_war_with.erase(empire1_id)
	
	active_wars.erase([empire1_id, empire2_id])
	active_wars.erase([empire2_id, empire1_id])
	war_ended.emit(empire1_id, empire2_id)
	print("War ended: %s vs %s" % [empire1.name, empire2.name])

func get_empire(empire_id: String) -> Empire:
	return empires.get(empire_id, null)

func get_discovered_empires() -> Array:
	var discovered = []
	for empire_id in empires:
		if empires[empire_id].discovered_by_player:
			discovered.append(empires[empire_id])
	return discovered

func get_active_wars() -> Array:
	return active_wars.duplicate()
