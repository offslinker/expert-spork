extends Node2D

# Hidden Empire Map Viewer
# Visualizes empire borders, relations, and wars on the hidden map
# Only revealed progressively as player discovers empires

signal map_revealed(empire_id: String)
signal border_updated()

var empire_ai: Node = null
var tile_size: int = 16
var revealed_tiles: Dictionary = {}  # Vector2i -> empire_id
var border_tiles: Dictionary = {}  # empire_id -> Array[Vector2i]

# Visual settings
var empire_colors: Dictionary = {}
var border_thickness: int = 2
var show_relations: bool = false
var show_wars: bool = true

# Map dimensions (should match empire_ai)
var map_width: int = 40
var map_height: int = 30

func _ready():
	print("Hidden Map Viewer initialized")
	await get_tree().process_frame
	empire_ai = get_node_or_null("../EmpireAI")
	
	if empire_ai:
		empire_ai.empire_discovered.connect(_on_empire_discovered)
		empire_ai.territory_claimed.connect(_on_territory_claimed)
		empire_ai.war_declared.connect(_on_war_declared)
		empire_ai.war_ended.connect(_on_war_ended)

func _draw():
	if not empire_ai:
		return
	
	# Draw grid background
	_draw_grid()
	
	# Draw empire territories
	_draw_territories()
	
	# Draw borders
	_draw_borders()
	
	# Draw relations if enabled
	if show_relations:
		_draw_relations()
	
	# Draw wars if enabled
	if show_wars:
		_draw_wars()

func _draw_grid():
	var grid_color = Color(0.2, 0.2, 0.2, 0.3)
	for x in range(map_width + 1):
		draw_line(
			Vector2(x * tile_size, 0),
			Vector2(x * tile_size, map_height * tile_size),
			grid_color,
			1.0
		)
	
	for y in range(map_height + 1):
		draw_line(
			Vector2(0, y * tile_size),
			Vector2(map_width * tile_size, y * tile_size),
			grid_color,
			1.0
		)

func _draw_territories():
	for tile_pos in revealed_tiles:
		var empire_id = revealed_tiles[tile_pos]
		var color = empire_colors.get(empire_id, Color.WHITE)
		color.a = 0.4  # Semi-transparent
		
		var rect = Rect2(
			Vector2(tile_pos.x * tile_size, tile_pos.y * tile_size),
			Vector2(tile_size, tile_size)
		)
		draw_rect(rect, color)

func _draw_borders():
	for empire_id in border_tiles:
		var color = empire_colors.get(empire_id, Color.WHITE)
		var tiles = border_tiles[empire_id]
		
		for tile_pos in tiles:
			var rect = Rect2(
				Vector2(tile_pos.x * tile_size, tile_pos.y * tile_size),
				Vector2(tile_size, tile_size)
			)
			draw_rect(rect, color, false, border_thickness)

func _draw_relations():
	if not empire_ai:
		return
	
	var discovered_empires = empire_ai.get_discovered_empires()
	for i in range(discovered_empires.size()):
		for j in range(i + 1, discovered_empires.size()):
			var empire1 = discovered_empires[i]
			var empire2 = discovered_empires[j]
			
			var relation = empire1.relations.get(empire2.id, 0.0)
			if abs(relation) < 0.1:
				continue  # Skip neutral relations
			
			# Draw line between empire centers
			var center1 = _get_empire_center(empire1)
			var center2 = _get_empire_center(empire2)
			
			# Color based on relation: green = positive, red = negative
			var line_color = Color.GREEN if relation > 0 else Color.RED
			line_color.a = abs(relation)
			
			draw_line(center1, center2, line_color, 2.0)

func _draw_wars():
	if not empire_ai:
		return
	
	var active_wars = empire_ai.get_active_wars()
	for war in active_wars:
		var empire1_id = war[0]
		var empire2_id = war[1]
		
		var empire1 = empire_ai.get_empire(empire1_id)
		var empire2 = empire_ai.get_empire(empire2_id)
		
		if not empire1 or not empire2:
			continue
		
		# Only draw if both empires discovered
		if not empire1.discovered_by_player or not empire2.discovered_by_player:
			continue
		
		var center1 = _get_empire_center(empire1)
		var center2 = _get_empire_center(empire2)
		
		# Draw war indicator (dashed red line)
		var war_color = Color.RED
		_draw_dashed_line(center1, center2, war_color, 3.0, 10.0)

func _draw_dashed_line(from: Vector2, to: Vector2, color: Color, width: float, dash_length: float):
	var direction = (to - from).normalized()
	var distance = from.distance_to(to)
	var current_pos = from
	var drawn_length = 0.0
	var drawing = true
	
	while drawn_length < distance:
		var segment_length = min(dash_length, distance - drawn_length)
		var next_pos = current_pos + direction * segment_length
		
		if drawing:
			draw_line(current_pos, next_pos, color, width)
		
		current_pos = next_pos
		drawn_length += segment_length
		drawing = not drawing

func _get_empire_center(empire) -> Vector2:
	if empire.controlled_tiles.is_empty():
		return Vector2.ZERO
	
	var sum = Vector2.ZERO
	for tile_pos in empire.controlled_tiles:
		sum += Vector2(tile_pos.x * tile_size, tile_pos.y * tile_size)
	
	return sum / empire.controlled_tiles.size() + Vector2(tile_size / 2, tile_size / 2)

func _on_empire_discovered(empire_id: String):
	if not empire_ai:
		return
	
	var empire = empire_ai.get_empire(empire_id)
	if not empire:
		return
	
	# Store empire color
	empire_colors[empire_id] = empire.color
	
	# Reveal all tiles controlled by this empire
	for tile_pos in empire.controlled_tiles:
		revealed_tiles[tile_pos] = empire_id
	
	# Update borders
	_update_empire_borders(empire_id)
	
	map_revealed.emit(empire_id)
	queue_redraw()

func _on_territory_claimed(empire_id: String, pos: Vector2i):
	var empire = empire_ai.get_empire(empire_id)
	if not empire or not empire.discovered_by_player:
		return
	
	# Add to revealed tiles
	revealed_tiles[pos] = empire_id
	
	# Update borders for this empire and neighbors
	_update_empire_borders(empire_id)
	_update_neighboring_empire_borders(pos)
	
	queue_redraw()

func _on_war_declared(empire1_id: String, empire2_id: String):
	queue_redraw()

func _on_war_ended(empire1_id: String, empire2_id: String):
	queue_redraw()

func _update_empire_borders(empire_id: String):
	if not empire_ai:
		return
	
	var empire = empire_ai.get_empire(empire_id)
	if not empire:
		return
	
	var borders = []
	for tile_pos in empire.controlled_tiles:
		if _is_border_tile(tile_pos, empire_id):
			borders.append(tile_pos)
	
	border_tiles[empire_id] = borders
	border_updated.emit()

func _update_neighboring_empire_borders(pos: Vector2i):
	var neighbors = _get_adjacent_positions(pos)
	var updated_empires = {}
	
	for neighbor_pos in neighbors:
		if revealed_tiles.has(neighbor_pos):
			var neighbor_empire_id = revealed_tiles[neighbor_pos]
			if not updated_empires.has(neighbor_empire_id):
				_update_empire_borders(neighbor_empire_id)
				updated_empires[neighbor_empire_id] = true

func _is_border_tile(tile_pos: Vector2i, empire_id: String) -> bool:
	var neighbors = _get_adjacent_positions(tile_pos)
	
	for neighbor_pos in neighbors:
		# If neighbor is not owned by this empire, this is a border tile
		if not revealed_tiles.has(neighbor_pos):
			return true
		if revealed_tiles[neighbor_pos] != empire_id:
			return true
	
	return false

func _get_adjacent_positions(pos: Vector2i) -> Array:
	return [
		pos + Vector2i(1, 0),
		pos + Vector2i(-1, 0),
		pos + Vector2i(0, 1),
		pos + Vector2i(0, -1)
	]

# Toggle visibility of relations
func set_show_relations(enabled: bool):
	show_relations = enabled
	queue_redraw()

# Toggle visibility of wars
func set_show_wars(enabled: bool):
	show_wars = enabled
	queue_redraw()

# Get empire at position
func get_empire_at_position(pos: Vector2i) -> String:
	return revealed_tiles.get(pos, "")

# Get all revealed empires
func get_revealed_empire_ids() -> Array:
	var empire_ids = {}
	for empire_id in revealed_tiles.values():
		empire_ids[empire_id] = true
	return empire_ids.keys()

# Get border statistics for an empire
func get_border_info(empire_id: String) -> Dictionary:
	if not border_tiles.has(empire_id):
		return {}
	
	var borders = border_tiles[empire_id]
	var neighbor_counts = {}
	
	for border_pos in borders:
		var neighbors = _get_adjacent_positions(border_pos)
		for neighbor_pos in neighbors:
			if revealed_tiles.has(neighbor_pos):
				var neighbor_id = revealed_tiles[neighbor_pos]
				if neighbor_id != empire_id:
					neighbor_counts[neighbor_id] = neighbor_counts.get(neighbor_id, 0) + 1
	
	return {
		"border_length": borders.size(),
		"neighbors": neighbor_counts
	}
