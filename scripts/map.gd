extends Node2D

signal tile_revealed(pos: Vector2i)
signal tile_hidden(pos: Vector2i)

enum TileType {
	EMPTY,
	VILLAGE,
	FOREST,
	MOUNTAIN,
	WATER
}

enum TileVisibility {
	HIDDEN,
	EXPLORED,
	VISIBLE
}

class Tile:
	var type: TileType
	var visibility: TileVisibility
	var owner_id: int = -1  # -1 = neutral, 0 = player, 1+ = empire id
	var cultural_influence: float = 0.0  # 0-100, player influence
	var colonial_influence: float = 0.0  # 0-100, colonial influence
	
	func _init(tile_type: TileType = TileType.EMPTY):
		type = tile_type
		visibility = TileVisibility.HIDDEN

var map_width: int = 20
var map_height: int = 15
var tiles: Dictionary = {}  # Vector2i -> Tile
var visible_radius: int = 3

func _ready():
	print("Map initialized: %dx%d" % [map_width, map_height])

func generate_map(seed_value: int = -1):
	if seed_value != -1:
		seed(seed_value)
	
	tiles.clear()
	
	# Generate basic terrain
	for x in range(map_width):
		for y in range(map_height):
			var pos = Vector2i(x, y)
			var tile_type = _generate_tile_type(pos)
			tiles[pos] = Tile.new(tile_type)
	
	# Place initial villages for player
	_place_starting_villages()
	
	print("Map generated with %d tiles" % tiles.size())

func _generate_tile_type(pos: Vector2i) -> TileType:
	var noise_value = randf()
	
	if noise_value < 0.1:
		return TileType.WATER
	elif noise_value < 0.25:
		return TileType.MOUNTAIN
	elif noise_value < 0.5:
		return TileType.FOREST
	else:
		return TileType.EMPTY

func _place_starting_villages():
	var center = Vector2i(map_width / 2, map_height / 2)
	
	# Place central village
	if tiles.has(center):
		tiles[center].type = TileType.VILLAGE
		tiles[center].owner_id = 0  # Player owns it
		tiles[center].cultural_influence = 100.0  # Strong player influence
		reveal_around(center, visible_radius)
	
	# Place 2-3 additional villages nearby
	var offsets = [Vector2i(-2, -1), Vector2i(2, 1), Vector2i(0, -2)]
	for offset in offsets:
		var pos = center + offset
		if tiles.has(pos) and tiles[pos].type != TileType.WATER:
			tiles[pos].type = TileType.VILLAGE
			tiles[pos].owner_id = 0
			tiles[pos].cultural_influence = 100.0

func reveal_around(center_pos: Vector2i, radius: int):
	for x in range(center_pos.x - radius, center_pos.x + radius + 1):
		for y in range(center_pos.y - radius, center_pos.y + radius + 1):
			var pos = Vector2i(x, y)
			if tiles.has(pos):
				var dist = pos.distance_to(center_pos)
				if dist <= radius:
					reveal_tile(pos)

func reveal_tile(pos: Vector2i):
	if not tiles.has(pos):
		return
	
	var tile = tiles[pos]
	if tile.visibility == TileVisibility.HIDDEN:
		tile.visibility = TileVisibility.VISIBLE
		tile_revealed.emit(pos)

func hide_tile(pos: Vector2i):
	if not tiles.has(pos):
		return
	
	var tile = tiles[pos]
	if tile.visibility == TileVisibility.VISIBLE:
		tile.visibility = TileVisibility.EXPLORED
		tile_hidden.emit(pos)

func get_tile(pos: Vector2i) -> Tile:
	return tiles.get(pos, null)

func is_tile_visible(pos: Vector2i) -> bool:
	var tile = get_tile(pos)
	return tile != null and tile.visibility == TileVisibility.VISIBLE

func get_visible_tiles() -> Array:
	var visible = []
	for pos in tiles:
		if tiles[pos].visibility == TileVisibility.VISIBLE:
			visible.append(pos)
	return visible

func get_player_villages() -> Array:
	var villages = []
	for pos in tiles:
		var tile = tiles[pos]
		if tile.type == TileType.VILLAGE and tile.owner_id == 0:
			villages.append(pos)
	return villages

func set_cultural_influence(pos: Vector2i, player_influence: float, colonial_influence: float):
	if not tiles.has(pos):
		return
	
	var tile = tiles[pos]
	tile.cultural_influence = clamp(player_influence, 0.0, 100.0)
	tile.colonial_influence = clamp(colonial_influence, 0.0, 100.0)

func add_cultural_influence(pos: Vector2i, player_delta: float, colonial_delta: float):
	if not tiles.has(pos):
		return
	
	var tile = tiles[pos]
	tile.cultural_influence = clamp(tile.cultural_influence + player_delta, 0.0, 100.0)
	tile.colonial_influence = clamp(tile.colonial_influence + colonial_delta, 0.0, 100.0)

func get_cultural_influence(pos: Vector2i) -> Dictionary:
	if not tiles.has(pos):
		return {"player": 0.0, "colonial": 0.0}
	
	var tile = tiles[pos]
	return {"player": tile.cultural_influence, "colonial": tile.colonial_influence}

func spread_cultural_influence(center_pos: Vector2i, radius: int, player_amount: float, colonial_amount: float):
	for x in range(center_pos.x - radius, center_pos.x + radius + 1):
		for y in range(center_pos.y - radius, center_pos.y + radius + 1):
			var pos = Vector2i(x, y)
			if tiles.has(pos):
				var dist = pos.distance_to(center_pos)
				if dist <= radius and dist > 0:
					# Influence decreases with distance
					var falloff = 1.0 - (dist / float(radius))
					add_cultural_influence(pos, player_amount * falloff, colonial_amount * falloff)

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("revealed_tiles"):
		for pos_array in state.revealed_tiles:
			var pos = Vector2i(pos_array[0], pos_array[1])
			if tiles.has(pos):
				tiles[pos].visible = true
	if state.has("village_data"):
		# Restore village-specific data if needed
		pass

func get_revealed_tiles() -> Array:
	var revealed = []
	for pos in tiles:
		if tiles[pos].visible:
			revealed.append([pos.x, pos.y])
	return revealed

func get_village_data() -> Dictionary:
	# Return tiles that are villages
	var village_data = {}
	for pos in tiles:
		if tiles[pos].type == TileType.VILLAGE:
			village_data[str(pos)] = {
				"type": tiles[pos].type,
				"owner_id": tiles[pos].owner_id,
				"cultural_influence": tiles[pos].cultural_influence,
				"colonial_influence": tiles[pos].colonial_influence
			}
	return village_data
