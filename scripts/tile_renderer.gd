extends Node2D

const TILE_SIZE = 96  # Increased from 32 to 96 (3x larger)
const TILE_SPACING = 2

# Color palette for simple stylized visuals
const COLORS = {
	"empty": Color(0.8, 0.75, 0.6),  # Beige/sand
	"forest": Color(0.2, 0.5, 0.2),  # Dark green
	"mountain": Color(0.5, 0.5, 0.5),  # Gray
	"water": Color(0.2, 0.4, 0.7),  # Blue
	"village_player": Color(0.8, 0.6, 0.2),  # Golden
	"village_neutral": Color(0.6, 0.6, 0.6),  # Gray
	"village_enemy": Color(0.7, 0.2, 0.2),  # Red
	"fog_hidden": Color(0.1, 0.1, 0.1, 0.9),  # Almost black
	"fog_explored": Color(0.3, 0.3, 0.3, 0.6),  # Dark gray semi-transparent
	"border": Color(0.3, 0.2, 0.1),  # Dark brown
	"cultural_influence": Color(0.2, 0.6, 0.8, 0.4),  # Blue tint for player culture
	"colonial_influence": Color(0.8, 0.2, 0.2, 0.4),  # Red tint for colonial
}

var map_ref: Node2D
var tile_visuals: Dictionary = {}  # Vector2i -> Dictionary of visual elements

func _ready():
	print("TileRenderer initialized")
	get_viewport().size_changed.connect(_center_map)

func initialize(map_node: Node2D):
	map_ref = map_node
	map_ref.tile_revealed.connect(_on_tile_revealed)
	map_ref.tile_hidden.connect(_on_tile_hidden)
	print("TileRenderer connected to Map")
	_center_map()

func _center_map():
	if not map_ref:
		return
	
	var viewport_size = get_viewport_rect().size
	var map_width = map_ref.map_width * (TILE_SIZE + TILE_SPACING)
	var map_height = map_ref.map_height * (TILE_SIZE + TILE_SPACING)
	
	# Center the map, accounting for HUD at top (approximately 400px)
	var hud_height = 400
	var available_height = viewport_size.y - hud_height
	
	position = Vector2(
		(viewport_size.x - map_width) / 2,
		hud_height + (available_height - map_height) / 2
	)

func render_full_map():
	if not map_ref:
		push_error("Map reference not set")
		return
	
	clear_visuals()
	
	for pos in map_ref.tiles:
		_create_tile_visual(pos)

func clear_visuals():
	for pos in tile_visuals:
		var visual = tile_visuals[pos]
		if visual.has("container") and is_instance_valid(visual.container):
			visual.container.queue_free()
	tile_visuals.clear()

func _create_tile_visual(pos: Vector2i):
	var tile = map_ref.get_tile(pos)
	if not tile:
		return
	
	var container = Node2D.new()
	container.position = Vector2(pos.x * (TILE_SIZE + TILE_SPACING), pos.y * (TILE_SIZE + TILE_SPACING))
	add_child(container)
	
	# Base terrain
	var base = ColorRect.new()
	base.size = Vector2(TILE_SIZE, TILE_SIZE)
	base.color = _get_terrain_color(tile.type)
	container.add_child(base)
	
	# Border
	var border = ColorRect.new()
	border.size = Vector2(TILE_SIZE, TILE_SIZE)
	border.color = Color.TRANSPARENT
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(border)
	
	# Village marker
	var village_marker = null
	if tile.type == map_ref.TileType.VILLAGE:
		village_marker = ColorRect.new()
		village_marker.size = Vector2(TILE_SIZE * 0.6, TILE_SIZE * 0.6)
		village_marker.position = Vector2(TILE_SIZE * 0.2, TILE_SIZE * 0.2)
		village_marker.color = _get_village_color(tile.owner_id)
		container.add_child(village_marker)
	
	# Cultural influence overlay
	var influence_overlay = ColorRect.new()
	influence_overlay.size = Vector2(TILE_SIZE, TILE_SIZE)
	influence_overlay.color = _get_influence_color(tile)
	influence_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(influence_overlay)
	
	# Fog overlay
	var fog = ColorRect.new()
	fog.size = Vector2(TILE_SIZE, TILE_SIZE)
	fog.color = _get_fog_color(tile.visibility)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(fog)
	
	tile_visuals[pos] = {
		"container": container,
		"base": base,
		"border": border,
		"village_marker": village_marker,
		"influence_overlay": influence_overlay,
		"fog": fog
	}

func _get_terrain_color(tile_type) -> Color:
	match tile_type:
		map_ref.TileType.EMPTY:
			return COLORS.empty
		map_ref.TileType.FOREST:
			return COLORS.forest
		map_ref.TileType.MOUNTAIN:
			return COLORS.mountain
		map_ref.TileType.WATER:
			return COLORS.water
		map_ref.TileType.VILLAGE:
			return COLORS.empty
		_:
			return COLORS.empty

func _get_village_color(owner_id: int) -> Color:
	if owner_id == 0:
		return COLORS.village_player
	elif owner_id == -1:
		return COLORS.village_neutral
	else:
		return COLORS.village_enemy

func _get_fog_color(visibility) -> Color:
	match visibility:
		map_ref.TileVisibility.HIDDEN:
			return COLORS.fog_hidden
		map_ref.TileVisibility.EXPLORED:
			return COLORS.fog_explored
		map_ref.TileVisibility.VISIBLE:
			return Color.TRANSPARENT
		_:
			return COLORS.fog_hidden

func _get_influence_color(tile) -> Color:
	var player_influence = tile.cultural_influence
	var colonial_influence = tile.colonial_influence
	
	# Show the dominant influence
	if player_influence > colonial_influence and player_influence > 20.0:
		var alpha = (player_influence / 100.0) * 0.4
		return Color(COLORS.cultural_influence.r, COLORS.cultural_influence.g, COLORS.cultural_influence.b, alpha)
	elif colonial_influence > player_influence and colonial_influence > 20.0:
		var alpha = (colonial_influence / 100.0) * 0.4
		return Color(COLORS.colonial_influence.r, COLORS.colonial_influence.g, COLORS.colonial_influence.b, alpha)
	
	return Color.TRANSPARENT

func update_tile_visual(pos: Vector2i):
	if not tile_visuals.has(pos):
		_create_tile_visual(pos)
		return
	
	var tile = map_ref.get_tile(pos)
	if not tile:
		return
	
	var visual = tile_visuals[pos]
	
	# Update base color
	if visual.has("base") and is_instance_valid(visual.base):
		visual.base.color = _get_terrain_color(tile.type)
	
	# Update village marker
	if tile.type == map_ref.TileType.VILLAGE:
		if not visual.has("village_marker") or not is_instance_valid(visual.village_marker):
			var marker = ColorRect.new()
			marker.size = Vector2(TILE_SIZE * 0.6, TILE_SIZE * 0.6)
			marker.position = Vector2(TILE_SIZE * 0.2, TILE_SIZE * 0.2)
			visual.container.add_child(marker)
			visual.village_marker = marker
		visual.village_marker.color = _get_village_color(tile.owner_id)
	elif visual.has("village_marker") and is_instance_valid(visual.village_marker):
		visual.village_marker.queue_free()
		visual.village_marker = null
	
	# Update influence overlay
	if visual.has("influence_overlay") and is_instance_valid(visual.influence_overlay):
		visual.influence_overlay.color = _get_influence_color(tile)
	
	# Update fog
	if visual.has("fog") and is_instance_valid(visual.fog):
		visual.fog.color = _get_fog_color(tile.visibility)

func _on_tile_revealed(pos: Vector2i):
	update_tile_visual(pos)

func _on_tile_hidden(pos: Vector2i):
	update_tile_visual(pos)

func highlight_tile(pos: Vector2i, color: Color = COLORS.border):
	if not tile_visuals.has(pos):
		return
	
	var visual = tile_visuals[pos]
	if visual.has("border") and is_instance_valid(visual.border):
		# Create a border effect by drawing a frame
		visual.border.color = Color.TRANSPARENT
		# Simple approach: we'll add a thicker border later if needed

func clear_highlight(pos: Vector2i):
	if not tile_visuals.has(pos):
		return
	
	var visual = tile_visuals[pos]
	if visual.has("border") and is_instance_valid(visual.border):
		visual.border.color = Color.TRANSPARENT

func update_influence_visual(pos: Vector2i):
	if not tile_visuals.has(pos):
		return
	
	var tile = map_ref.get_tile(pos)
	if not tile:
		return
	
	var visual = tile_visuals[pos]
	if visual.has("influence_overlay") and is_instance_valid(visual.influence_overlay):
		visual.influence_overlay.color = _get_influence_color(tile)

func refresh_all_influence():
	for pos in tile_visuals:
		update_influence_visual(pos)
