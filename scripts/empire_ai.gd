extends Node

signal empire_discovered(empire_id: String)
signal territory_claimed(empire_id: String, pos: Vector2i)
signal war_declared(empire1_id: String, empire2_id: String)
signal war_ended(empire1_id: String, empire2_id: String)
signal alliance_formed(empire1_id: String, empire2_id: String)
signal alliance_broken(empire1_id: String, empire2_id: String)
signal cultural_action_taken(empire_id: String, action_type: String)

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
	var allies: Array  # Array of allied empire IDs
	var expansion_strategy: String = "balanced"  # balanced, aggressive, defensive, cultural
	var cultural_influence: float = 50.0
	var resources: Dictionary = {"wealth": 100, "military": 50, "culture": 50}
	var last_cultural_action: String = ""
	var ai_personality: Dictionary = {}
	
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
		allies = []
		_generate_personality()

	func _generate_personality():
		ai_personality = {
			"diplomatic": randf(),
			"economic": randf(),
			"militaristic": randf(),
			"cultural": randf(),
			"opportunistic": randf()
		}
		
		var max_trait = "balanced"
		var max_value = 0.5
		for trait_name in ["diplomatic", "economic", "militaristic", "cultural", "opportunistic"]:
			if ai_personality[trait_name] > max_value:
				max_value = ai_personality[trait_name]
				max_trait = trait_name
		
		if max_trait == "militaristic":
			expansion_strategy = "aggressive"
		elif max_trait == "cultural":
			expansion_strategy = "cultural"
		elif max_trait == "diplomatic":
			expansion_strategy = "defensive"


var empires: Dictionary = {}
var hidden_map_width: int = 40
var hidden_map_height: int = 30
var active_wars: Array = []
var active_alliances: Array = []
var cultural_dominance_system = null

func _ready():
	print("Empire AI initialized")
	await get_tree().process_frame
	cultural_dominance_system = get_node_or_null("../CulturalDominance")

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

func process_turn(visible_map, game_state: Dictionary = {}):
	for empire_id in empires:
		var empire = empires[empire_id]
		var decisions = make_strategic_decisions(empire, game_state)
		_execute_expansion(empire, visible_map, decisions)
		_execute_cultural_actions(empire, game_state, decisions)
		_check_player_contact(empire, visible_map)
		_update_empire_resources(empire)
		adjust_empire_behavior(empire, game_state)
	_process_empire_relations()
	check_alliance_formation()
	process_cultural_competition(game_state)


func make_strategic_decisions(empire: Empire, game_state: Dictionary) -> Dictionary:
	var decisions = {
		"expansion_priority": 0.5,
		"cultural_investment": 0.3,
		"military_buildup": 0.2,
		"diplomatic_focus": 0.4,
		"target_empires": []
	}
	
	decisions.expansion_priority = empire.ai_personality.get("militaristic", 0.5) * empire.expansion_rate
	decisions.cultural_investment = empire.ai_personality.get("cultural", 0.3)
	decisions.diplomatic_focus = empire.ai_personality.get("diplomatic", 0.4)
	
	if game_state.has("player_cultural_strength"):
		var player_strength = game_state.player_cultural_strength
		if player_strength > empire.cultural_influence:
			decisions.cultural_investment = min(1.0, decisions.cultural_investment + 0.3)
	
	if game_state.has("player_military_strength"):
		var player_military = game_state.player_military_strength
		if player_military > empire.resources.get("military", 50):
			decisions.military_buildup = min(1.0, decisions.military_buildup + 0.2)
	
	decisions.target_empires = _select_strategic_targets(empire, game_state)
	return decisions

func _select_strategic_targets(empire: Empire, game_state: Dictionary) -> Array:
	var targets = []
	for other_id in empires.keys():
		if other_id == empire.id:
			continue
		var other = empires[other_id]
		var relation = empire.relations.get(other_id, 0.0)
		if relation < -0.3:
			targets.append({"empire_id": other_id, "priority": abs(relation), "type": "hostile"})
		elif empire.ai_personality.get("opportunistic", 0.5) > 0.6:
			if other.controlled_tiles.size() < empire.controlled_tiles.size() * 0.5:
				targets.append({"empire_id": other_id, "priority": 0.4, "type": "opportunistic"})
	targets.sort_custom(func(a, b): return a.priority > b.priority)
	return targets

func _execute_expansion(empire: Empire, visible_map, decisions: Dictionary):
	var expand_chance = decisions.expansion_priority
	if randf() > expand_chance:
		return
	_expand_empire(empire, visible_map)

func _execute_cultural_actions(empire: Empire, game_state: Dictionary, decisions: Dictionary):
	if randf() > decisions.cultural_investment:
		return
	var actions = ["propaganda", "cultural_centers", "suppress_indigenous", "promote_assimilation"]
	var action = actions[randi() % actions.size()]
	empire.last_cultural_action = action
	empire.cultural_influence += randf_range(1.0, 5.0)
	cultural_action_taken.emit(empire.id, action)
	if cultural_dominance_system and empire.discovered_by_player:
		_apply_cultural_action_to_system(empire, action)

func _apply_cultural_action_to_system(empire: Empire, action: String):
	match action:
		"cultural_centers":
			for tile in empire.controlled_tiles.slice(0, min(3, empire.controlled_tiles.size())):
				if cultural_dominance_system.territories.has(tile):
					cultural_dominance_system.territories[tile].apply_colonial_influence(5.0)
		"suppress_indigenous":
			var territories = cultural_dominance_system.territories.keys()
			if territories.size() > 0:
				var random_territory = territories[randi() % territories.size()]
				cultural_dominance_system.territories[random_territory].apply_colonial_influence(8.0)
		"promote_assimilation":
			var territories = cultural_dominance_system.territories.keys()
			for i in range(min(2, territories.size())):
				var territory = territories[randi() % territories.size()]
				cultural_dominance_system.territories[territory].apply_colonial_influence(3.0)

func _update_empire_resources(empire: Empire):
	var territory_count = empire.controlled_tiles.size()
	empire.resources["wealth"] = empire.resources.get("wealth", 0) + territory_count * 0.5
	empire.resources["military"] = empire.resources.get("military", 0) + territory_count * 0.3 * empire.ai_personality.get("militaristic", 0.5)
	empire.resources["culture"] = empire.resources.get("culture", 0) + territory_count * 0.2 * empire.ai_personality.get("cultural", 0.3)
	if territory_count > 20:
		empire.resources["military"] *= 0.98
		empire.resources["wealth"] *= 0.97

func adjust_empire_behavior(empire: Empire, game_state: Dictionary):
	if game_state.has("player_military_strength"):
		var player_strength = game_state.player_military_strength
		var empire_strength = empire.resources.get("military", 50)
		if player_strength > empire_strength * 1.5:
			empire.aggression = max(0.2, empire.aggression - 0.1)
		elif empire_strength > player_strength * 1.5:
			empire.aggression = min(0.9, empire.aggression + 0.1)
	var wealth = empire.resources.get("wealth", 100)
	if wealth > 200:
		empire.expansion_rate = min(0.8, empire.expansion_rate + 0.05)
	elif wealth < 50:
		empire.expansion_rate = max(0.1, empire.expansion_rate - 0.05)

func process_cultural_competition(game_state: Dictionary):
	if not cultural_dominance_system:
		return
	for empire_id in empires:
		var empire = empires[empire_id]
		if not empire.discovered_by_player:
			continue
		if empire.ai_personality.get("cultural", 0.3) > 0.5:
			var cultural_power = empire.cultural_influence * 0.1
			empire.last_cultural_action = "cultural_influence"
			emit_signal("cultural_action_taken", empire_id, "influence")
			if game_state.has("player_territories"):
				var player_territories = game_state.player_territories
				for territory in player_territories:
					if cultural_dominance_system.territories.has(territory):
						cultural_dominance_system.territories[territory].apply_colonial_influence(cultural_power)

func check_alliance_formation():
	var empire_ids = empires.keys()
	for i in range(empire_ids.size()):
		for j in range(i + 1, empire_ids.size()):
			var empire1 = empires[empire_ids[i]]
			var empire2 = empires[empire_ids[j]]
			if empire2.id in empire1.allies or empire2.id in empire1.at_war_with:
				continue
			var relation = empire1.relations.get(empire2.id, 0.0)
			var diplomatic_tendency = (empire1.ai_personality.get("diplomatic", 0.5) + empire2.ai_personality.get("diplomatic", 0.5)) / 2.0
			if relation > 0.6 and diplomatic_tendency > 0.6 and randf() < 0.1:
				_form_alliance(empire1.id, empire2.id)

func _form_alliance(empire1_id: String, empire2_id: String):
	var empire1 = empires[empire1_id]
	var empire2 = empires[empire2_id]
	empire1.allies.append(empire2_id)
	empire2.allies.append(empire1_id)
	active_alliances.append([empire1_id, empire2_id])
	alliance_formed.emit(empire1_id, empire2_id)
	print("Alliance formed: %s and %s" % [empire1.name, empire2.name])

func _break_alliance(empire1_id: String, empire2_id: String):
	var empire1 = empires[empire1_id]
	var empire2 = empires[empire2_id]
	empire1.allies.erase(empire2_id)
	empire2.allies.erase(empire1_id)
	active_alliances.erase([empire1_id, empire2_id])
	active_alliances.erase([empire2_id, empire1_id])
	alliance_broken.emit(empire1_id, empire2_id)
	print("Alliance broken: %s and %s" % [empire1.name, empire2.name])

func get_active_alliances() -> Array:
	return active_alliances.duplicate()

func get_empire_ai_status(empire_id: String) -> Dictionary:
	var empire = get_empire(empire_id)
	if not empire:
		return {}
	return {
		"name": empire.name,
		"expansion_strategy": empire.expansion_strategy,
		"cultural_influence": empire.cultural_influence,
		"aggression": empire.aggression,
		"expansion_rate": empire.expansion_rate,
		"territory_count": empire.controlled_tiles.size(),
		"resources": empire.resources.duplicate(),
		"allies": empire.allies.duplicate(),
		"at_war_with": empire.at_war_with.duplicate(),
		"personality": empire.ai_personality.duplicate(),
		"last_cultural_action": empire.last_cultural_action
	}

func get_all_empires_status() -> Array:
	var statuses = []
	for empire_id in empires.keys():
		statuses.append(get_empire_ai_status(empire_id))
	return statuses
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
