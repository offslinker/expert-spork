extends Node2D

# Cultural Asset Visualization System
# Displays cultural traits, spiritual practices, and great people on the game map

signal cultural_marker_clicked(asset_type: String, asset_id: String)
signal visualization_updated()

enum AssetType {
	CULTURAL_TRAIT,
	SPIRITUAL_PRACTICE,
	GREAT_PERSON,
	CULTURAL_CENTER,
	RESISTANCE_CELL
}

class CulturalMarker:
	var asset_type: AssetType
	var asset_id: String
	var position: Vector2i
	var strength: float  # 0.0 to 1.0
	var visual_node: Node2D
	var label_node: Label
	
	func _init(type: AssetType, id: String, pos: Vector2i, str: float = 1.0):
		asset_type = type
		asset_id = id
		position = pos
		strength = str

const MARKER_SIZE = 16
const LABEL_OFFSET = Vector2(0, -24)
const PULSE_SPEED = 2.0
const PULSE_AMPLITUDE = 0.2

# Color scheme for different asset types
const ASSET_COLORS = {
	AssetType.CULTURAL_TRAIT: Color(0.2, 0.8, 0.9, 0.8),  # Cyan
	AssetType.SPIRITUAL_PRACTICE: Color(0.9, 0.7, 0.2, 0.8),  # Gold
	AssetType.GREAT_PERSON: Color(0.9, 0.2, 0.8, 0.9),  # Magenta
	AssetType.CULTURAL_CENTER: Color(0.3, 0.9, 0.3, 0.7),  # Green
	AssetType.RESISTANCE_CELL: Color(0.8, 0.3, 0.3, 0.7)  # Red
}

var markers: Dictionary = {}  # asset_id -> CulturalMarker
var tile_renderer: Node2D
var map_ref: Node2D
var culture_system
var great_people_system
var time_elapsed: float = 0.0

var show_labels: bool = true
var show_connections: bool = true
var visualization_enabled: bool = true

func _ready():
	print("Cultural Asset Visualization initialized")

func setup(map_node: Node2D, tile_rend: Node2D):
	map_ref = map_node
	tile_renderer = tile_rend
	
	# Get references to systems
	culture_system = get_node_or_null("../CultureSystem")
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	
	# Connect to signals
	if culture_system:
		culture_system.trait_acquired.connect(_on_trait_acquired)
		culture_system.practice_adopted.connect(_on_practice_adopted)
	
	if great_people_system:
		great_people_system.person_emerged.connect(_on_person_emerged)
	
	print("Cultural visualization setup complete")

func _process(delta: float):
	if not visualization_enabled:
		return
	
	time_elapsed += delta
	
	# Pulse effect for markers
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.visual_node and is_instance_valid(marker.visual_node):
			var pulse = 1.0 + sin(time_elapsed * PULSE_SPEED + hash(marker_id)) * PULSE_AMPLITUDE
			marker.visual_node.scale = Vector2.ONE * pulse * marker.strength

func add_cultural_trait_marker(trait_id: String, position: Vector2i, strength: float = 1.0):
	if markers.has(trait_id):
		update_marker_strength(trait_id, strength)
		return
	
	var marker = CulturalMarker.new(AssetType.CULTURAL_TRAIT, trait_id, position, strength)
	_create_marker_visual(marker)
	markers[trait_id] = marker
	
	visualization_updated.emit()
	print("Added cultural trait marker: %s at %v" % [trait_id, position])

func add_spiritual_practice_marker(practice_id: String, position: Vector2i, strength: float = 1.0):
	if markers.has(practice_id):
		update_marker_strength(practice_id, strength)
		return
	
	var marker = CulturalMarker.new(AssetType.SPIRITUAL_PRACTICE, practice_id, position, strength)
	_create_marker_visual(marker)
	markers[practice_id] = marker
	
	visualization_updated.emit()
	print("Added spiritual practice marker: %s at %v" % [practice_id, position])

func add_great_person_marker(person_id: String, position: Vector2i, strength: float = 1.0):
	if markers.has(person_id):
		update_marker_position(person_id, position)
		return
	
	var marker = CulturalMarker.new(AssetType.GREAT_PERSON, person_id, position, strength)
	_create_marker_visual(marker)
	markers[person_id] = marker
	
	visualization_updated.emit()
	print("Added great person marker: %s at %v" % [person_id, position])

func add_cultural_center_marker(center_id: String, position: Vector2i, strength: float = 1.0):
	if markers.has(center_id):
		update_marker_strength(center_id, strength)
		return
	
	var marker = CulturalMarker.new(AssetType.CULTURAL_CENTER, center_id, position, strength)
	_create_marker_visual(marker)
	markers[center_id] = marker
	
	visualization_updated.emit()
	print("Added cultural center marker: %s at %v" % [center_id, position])

func add_resistance_cell_marker(cell_id: String, position: Vector2i, strength: float = 1.0):
	if markers.has(cell_id):
		update_marker_strength(cell_id, strength)
		return
	
	var marker = CulturalMarker.new(AssetType.RESISTANCE_CELL, cell_id, position, strength)
	_create_marker_visual(marker)
	markers[cell_id] = marker
	
	visualization_updated.emit()
	print("Added resistance cell marker: %s at %v" % [cell_id, position])

func remove_marker(asset_id: String):
	if not markers.has(asset_id):
		return
	
	var marker = markers[asset_id]
	if marker.visual_node and is_instance_valid(marker.visual_node):
		marker.visual_node.queue_free()
	
	markers.erase(asset_id)
	visualization_updated.emit()
	print("Removed marker: %s" % asset_id)

func update_marker_position(asset_id: String, new_position: Vector2i):
	if not markers.has(asset_id):
		return
	
	var marker = markers[asset_id]
	marker.position = new_position
	
	if marker.visual_node and is_instance_valid(marker.visual_node):
		marker.visual_node.position = _world_position_from_tile(new_position)

func update_marker_strength(asset_id: String, new_strength: float):
	if not markers.has(asset_id):
		return
	
	var marker = markers[asset_id]
	marker.strength = clamp(new_strength, 0.0, 1.0)
	
	# Update visual based on strength
	if marker.visual_node and is_instance_valid(marker.visual_node):
		var color = ASSET_COLORS[marker.asset_type]
		color.a = marker.strength * 0.8 + 0.2  # Minimum alpha of 0.2
		_update_marker_color(marker.visual_node, color)

func toggle_labels(enabled: bool):
	show_labels = enabled
	
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.label_node and is_instance_valid(marker.label_node):
			marker.label_node.visible = enabled
	
	visualization_updated.emit()

func toggle_visualization(enabled: bool):
	visualization_enabled = enabled
	visible = enabled
	visualization_updated.emit()

func clear_all_markers():
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.visual_node and is_instance_valid(marker.visual_node):
			marker.visual_node.queue_free()
	
	markers.clear()
	visualization_updated.emit()
	print("Cleared all cultural markers")

func get_markers_at_position(position: Vector2i) -> Array:
	var result = []
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.position == position:
			result.append(marker)
	return result

func get_markers_by_type(asset_type: AssetType) -> Array:
	var result = []
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.asset_type == asset_type:
			result.append(marker)
	return result

func visualize_cultural_influence(cultural_data: Dictionary):
	# Visualize cultural influence spread across the map
	# cultural_data format: {position: Vector2i -> influence_strength: float}
	
	clear_markers_by_type(AssetType.CULTURAL_CENTER)
	
	for pos in cultural_data:
		var strength = cultural_data[pos]
		if strength > 0.3:  # Only show significant influence
			var center_id = "cultural_influence_%d_%d" % [pos.x, pos.y]
			add_cultural_center_marker(center_id, pos, strength)

func clear_markers_by_type(asset_type: AssetType):
	var to_remove = []
	for marker_id in markers:
		var marker = markers[marker_id]
		if marker.asset_type == asset_type:
			to_remove.append(marker_id)
	
	for marker_id in to_remove:
		remove_marker(marker_id)

# Private methods

func _create_marker_visual(marker: CulturalMarker):
	var container = Node2D.new()
	container.position = _world_position_from_tile(marker.position)
	add_child(container)
	
	# Create marker shape based on type
	var shape = _create_marker_shape(marker.asset_type)
	shape.modulate = ASSET_COLORS[marker.asset_type]
	container.add_child(shape)
	
	# Create label if enabled
	if show_labels:
		var label = Label.new()
		label.text = _get_marker_label(marker)
		label.position = LABEL_OFFSET
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 2)
		container.add_child(label)
		marker.label_node = label
	
	marker.visual_node = container

func _create_marker_shape(asset_type: AssetType) -> Control:
	var shape = ColorRect.new()
	
	match asset_type:
		AssetType.CULTURAL_TRAIT:
			# Diamond shape for traits
			shape.size = Vector2(MARKER_SIZE, MARKER_SIZE)
			shape.position = Vector2(-MARKER_SIZE/2, -MARKER_SIZE/2)
			shape.rotation = deg_to_rad(45)
		
		AssetType.SPIRITUAL_PRACTICE:
			# Circle-like for practices (using polygon would be better but ColorRect for simplicity)
			shape.size = Vector2(MARKER_SIZE * 1.2, MARKER_SIZE * 1.2)
			shape.position = Vector2(-MARKER_SIZE * 0.6, -MARKER_SIZE * 0.6)
		
		AssetType.GREAT_PERSON:
			# Star-like shape for great people
			shape.size = Vector2(MARKER_SIZE * 1.5, MARKER_SIZE * 1.5)
			shape.position = Vector2(-MARKER_SIZE * 0.75, -MARKER_SIZE * 0.75)
		
		AssetType.CULTURAL_CENTER:
			# Larger transparent circle for centers
			shape.size = Vector2(MARKER_SIZE * 2, MARKER_SIZE * 2)
			shape.position = Vector2(-MARKER_SIZE, -MARKER_SIZE)
		
		AssetType.RESISTANCE_CELL:
			# Triangle for resistance
			shape.size = Vector2(MARKER_SIZE, MARKER_SIZE)
			shape.position = Vector2(-MARKER_SIZE/2, -MARKER_SIZE/2)
	
	return shape

func _get_marker_label(marker: CulturalMarker) -> String:
	match marker.asset_type:
		AssetType.CULTURAL_TRAIT:
			if culture_system and culture_system.available_traits.has(marker.asset_id):
				return culture_system.available_traits[marker.asset_id].name
			return "Trait"
		
		AssetType.SPIRITUAL_PRACTICE:
			if culture_system and culture_system.available_practices.has(marker.asset_id):
				return culture_system.available_practices[marker.asset_id].name
			return "Practice"
		
		AssetType.GREAT_PERSON:
			if great_people_system:
				var person = great_people_system.get_person(marker.asset_id)
				if person:
					return person.name
			return "Great Person"
		
		AssetType.CULTURAL_CENTER:
			return "Cultural Influence"
		
		AssetType.RESISTANCE_CELL:
			return "Resistance"
	
	return ""

func _world_position_from_tile(tile_pos: Vector2i) -> Vector2:
	# Assuming TILE_SIZE and TILE_SPACING from tile_renderer
	const TILE_SIZE = 32
	const TILE_SPACING = 2
	return Vector2(
		tile_pos.x * (TILE_SIZE + TILE_SPACING) + TILE_SIZE / 2,
		tile_pos.y * (TILE_SIZE + TILE_SPACING) + TILE_SIZE / 2
	)

func _update_marker_color(visual_node: Node2D, color: Color):
	for child in visual_node.get_children():
		if child is ColorRect:
			child.modulate = color
			break

# Signal handlers

func _on_trait_acquired(trait_id: String):
	# Auto-place trait marker at random village
	var village_pos = _find_player_village_position()
	if village_pos:
		add_cultural_trait_marker(trait_id, village_pos)

func _on_practice_adopted(practice_id: String):
	# Auto-place practice marker at random village
	var village_pos = _find_player_village_position()
	if village_pos:
		add_spiritual_practice_marker(practice_id, village_pos)

func _on_person_emerged(person_id: String):
	# Auto-place great person marker at random village
	var village_pos = _find_player_village_position()
	if village_pos:
		add_great_person_marker(person_id, village_pos)

func _find_player_village_position() -> Vector2i:
	if not map_ref:
		return Vector2i.ZERO
	
	# Find a village owned by player (owner_id == 0)
	var player_villages = []
	for pos in map_ref.tiles:
		var tile = map_ref.get_tile(pos)
		if tile and tile.type == map_ref.TileType.VILLAGE and tile.owner_id == 0:
			player_villages.append(pos)
	
	if player_villages.is_empty():
		return Vector2i.ZERO
	
	return player_villages[randi() % player_villages.size()]

# Save/Load support

func save_state() -> Dictionary:
	var marker_data = []
	for marker_id in markers:
		var marker = markers[marker_id]
		marker_data.append({
			"id": marker_id,
			"type": marker.asset_type,
			"position": {"x": marker.position.x, "y": marker.position.y},
			"strength": marker.strength
		})
	
	return {
		"markers": marker_data,
		"show_labels": show_labels,
		"show_connections": show_connections,
		"visualization_enabled": visualization_enabled
	}

func load_state(state: Dictionary):
	clear_all_markers()
	
	show_labels = state.get("show_labels", true)
	show_connections = state.get("show_connections", true)
	visualization_enabled = state.get("visualization_enabled", true)
	
	for marker_data in state.get("markers", []):
		var pos_dict = marker_data.position
		var position = Vector2i(pos_dict.x, pos_dict.y)
		var asset_type = marker_data.type
		var asset_id = marker_data.id
		var strength = marker_data.strength
		
		match asset_type:
			AssetType.CULTURAL_TRAIT:
				add_cultural_trait_marker(asset_id, position, strength)
			AssetType.SPIRITUAL_PRACTICE:
				add_spiritual_practice_marker(asset_id, position, strength)
			AssetType.GREAT_PERSON:
				add_great_person_marker(asset_id, position, strength)
			AssetType.CULTURAL_CENTER:
				add_cultural_center_marker(asset_id, position, strength)
			AssetType.RESISTANCE_CELL:
				add_resistance_cell_marker(asset_id, position, strength)
	
	print("Cultural visualization state loaded with %d markers" % markers.size())
