extends Node

signal center_established(pos: Vector2i, center_data: Dictionary)
signal population_converted(pos: Vector2i, conversion_percent: float)
signal center_destroyed(pos: Vector2i)

class ColonialCenter:
	var position: Vector2i
	var strength: float = 50.0  # 0-100
	var influence_radius: int = 3
	var conversion_rate: float = 5.0  # % per turn
	var type: String = "outpost"  # outpost, settlement, city
	var population_converted: int = 0
	var established_turn: int = 0
	
	func _init(pos: Vector2i, turn: int):
		position = pos
		established_turn = turn

var game_manager
var stage_manager
var map_ref
var tile_renderer

var centers: Dictionary = {}  # Vector2i -> ColonialCenter
var total_population_converted: int = 0

func _ready():
	print("ColonialCenters initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	stage_manager = get_node_or_null("../StageManager")
	map_ref = get_node_or_null("../Map")
	tile_renderer = get_node_or_null("../Map/TileRenderer")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if stage_manager:
		stage_manager.stage_changed.connect(_on_stage_changed)

func _on_stage_changed(new_stage: int):
	if new_stage == 1:  # Colonial stage
		_establish_initial_centers()

func _establish_initial_centers():
	if not map_ref:
		return
	
	# Place 1-2 colonial centers near the edges of the map
	var edge_positions = _find_edge_positions()
	var num_centers = randi_range(1, 2)
	
	for i in range(num_centers):
		if i < edge_positions.size():
			establish_center(edge_positions[i])

func _find_edge_positions() -> Array:
	if not map_ref:
		return []
	
	var positions = []
	var width = map_ref.map_width
	var height = map_ref.map_height
	
	# Try to place on edges, avoiding water
	for attempt in range(10):
		var edge = randi() % 4
		var pos = Vector2i()
		
		match edge:
			0:  # Top
				pos = Vector2i(randi_range(2, width - 3), 0)
			1:  # Right
				pos = Vector2i(width - 1, randi_range(2, height - 3))
			2:  # Bottom
				pos = Vector2i(randi_range(2, width - 3), height - 1)
			3:  # Left
				pos = Vector2i(0, randi_range(2, height - 3))
		
		var tile = map_ref.get_tile(pos)
		if tile and tile.type != map_ref.TileType.WATER and not centers.has(pos):
			positions.append(pos)
			if positions.size() >= 3:
				break
	
	return positions

func establish_center(pos: Vector2i, center_type: String = "outpost") -> bool:
	if not map_ref or centers.has(pos):
		return false
	
	var tile = map_ref.get_tile(pos)
	if not tile or tile.type == map_ref.TileType.WATER:
		return false
	
	var turn = game_manager.get_current_turn() if game_manager else 0
	var center = ColonialCenter.new(pos, turn)
	center.type = center_type
	
	match center_type:
		"outpost":
			center.strength = 30.0
			center.influence_radius = 2
			center.conversion_rate = 3.0
		"settlement":
			center.strength = 60.0
			center.influence_radius = 3
			center.conversion_rate = 5.0
		"city":
			center.strength = 90.0
			center.influence_radius = 4
			center.conversion_rate = 8.0
	
	centers[pos] = center
	
	# Mark tile as colonial
	tile.owner_id = 1  # Colonial power
	tile.colonial_influence = center.strength
	
	# Spread initial influence
	_spread_center_influence(center)
	
	center_established.emit(pos, _center_to_dict(center))
	print("Colonial center established at ", pos)
	
	return true

func destroy_center(pos: Vector2i):
	if not centers.has(pos):
		return
	
	centers.erase(pos)
	
	# Clear colonial ownership
	var tile = map_ref.get_tile(pos)
	if tile:
		tile.owner_id = -1
	
	center_destroyed.emit(pos)
	print("Colonial center destroyed at ", pos)

func _on_turn_ended():
	if not stage_manager or stage_manager.get_current_stage() < 1:
		return
	
	for pos in centers:
		var center = centers[pos]
		_process_center_turn(center)

func _process_center_turn(center: ColonialCenter):
	# Spread influence
	_spread_center_influence(center)
	
	# Convert population
	_convert_population(center)
	
	# Grow center over time
	_grow_center(center)

func _spread_center_influence(center: ColonialCenter):
	if not map_ref:
		return
	
	var amount = center.strength * 0.3  # 30% of strength
	map_ref.spread_cultural_influence(center.position, center.influence_radius, 0.0, amount)
	
	# Update visuals if renderer available
	if tile_renderer:
		tile_renderer.refresh_all_influence()

func _convert_population(center: ColonialCenter):
	if not map_ref:
		return
	
	# Count villages in influence radius
	var villages_in_range = 0
	var converted_this_turn = 0
	
	for x in range(center.position.x - center.influence_radius, center.position.x + center.influence_radius + 1):
		for y in range(center.position.y - center.influence_radius, center.position.y + center.influence_radius + 1):
			var pos = Vector2i(x, y)
			var tile = map_ref.get_tile(pos)
			
			if tile and tile.type == map_ref.TileType.VILLAGE:
				var dist = pos.distance_to(center.position)
				if dist <= center.influence_radius:
					villages_in_range += 1
					
					# Chance to convert based on influence
					var influence = map_ref.get_cultural_influence(pos)
					if influence.colonial > influence.player:
						var conversion_chance = center.conversion_rate / 100.0
						if randf() < conversion_chance:
							converted_this_turn += 1
							center.population_converted += 1
							total_population_converted += 1
	
	if converted_this_turn > 0:
		population_converted.emit(center.position, center.conversion_rate)

func _grow_center(center: ColonialCenter):
	# Centers grow stronger over time
	center.strength = min(center.strength + 1.0, 100.0)
	
	# Upgrade center type based on strength and converted population
	if center.type == "outpost" and center.strength >= 60.0 and center.population_converted >= 10:
		center.type = "settlement"
		center.influence_radius = 3
		center.conversion_rate = 5.0
		print("Colonial center upgraded to settlement at ", center.position)
	
	elif center.type == "settlement" and center.strength >= 90.0 and center.population_converted >= 30:
		center.type = "city"
		center.influence_radius = 4
		center.conversion_rate = 8.0
		print("Colonial center upgraded to city at ", center.position)

func get_center(pos: Vector2i) -> ColonialCenter:
	return centers.get(pos, null)

func get_all_centers() -> Array:
	return centers.values()

func get_center_count() -> int:
	return centers.size()

func get_total_converted() -> int:
	return total_population_converted

func _center_to_dict(center: ColonialCenter) -> Dictionary:
	return {
		"position": center.position,
		"strength": center.strength,
		"type": center.type,
		"influence_radius": center.influence_radius,
		"conversion_rate": center.conversion_rate,
		"population_converted": center.population_converted,
		"established_turn": center.established_turn
	}

func weaken_center(pos: Vector2i, amount: float):
	if not centers.has(pos):
		return
	
	var center = centers[pos]
	center.strength = max(center.strength - amount, 0.0)
	
	if center.strength <= 0.0:
		destroy_center(pos)
