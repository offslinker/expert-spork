extends Control

# Consequence Tree Visualization
# Visual display of player choices and their consequences across game stages

signal node_selected(event_id: String, choice_index: int)
signal visualization_closed

# Reference to narrative consequence system
var consequence_tracker

# Tree structure for visualization
var tree_nodes: Dictionary = {}
var tree_connections: Array = []

# UI Elements
@onready var tree_container = $ScrollContainer/TreeDisplay
@onready var detail_panel = $DetailPanel
@onready var close_button = $CloseButton
@onready var legend_panel = $LegendPanel

# Visual styling
const NODE_SIZE = Vector2(180, 100)
const NODE_SPACING_X = 250
const NODE_SPACING_Y = 150
const CONNECTION_WIDTH = 2.0

# Color coding for consequence severity
const SEVERITY_COLORS = {
	"minor": Color(0.6, 0.8, 0.6),     # Light green
	"moderate": Color(0.9, 0.7, 0.3),  # Yellow
	"major": Color(0.9, 0.5, 0.3),     # Orange
	"critical": Color(0.9, 0.2, 0.2)   # Red
}

# Stage colors
const STAGE_COLORS = {
	0: Color(0.4, 0.6, 0.3),  # Genesis - Green
	1: Color(0.3, 0.3, 0.4),  # Colonial - Blue-gray
	2: Color(0.5, 0.3, 0.7)   # Liberation - Purple
}

class TreeNode:
	var event_id: String
	var choice_index: int
	var event_title: String
	var choice_text: String
	var stage: int
	var turn: int
	var position: Vector2
	var consequences: Array = []
	var parent_node: TreeNode = null
	var child_nodes: Array = []
	var severity: String = "minor"
	var is_resolved: bool = false
	var is_pending: bool = false
	
	func _init(event: String, choice: int, title: String, text: String, stg: int, trn: int):
		event_id = event
		choice_index = choice
		event_title = title
		choice_text = text
		stage = stg
		turn = trn

func _ready():
	if close_button:
		close_button.pressed.connect(_on_close_pressed)
	
	print("Consequence Tree Visualization initialized")

func setup(tracker):
	"""Setup the visualization with consequence tracker reference"""
	consequence_tracker = tracker
	_build_tree_structure()
	_render_tree()

func _build_tree_structure():
	"""Build tree structure from choice history and consequences"""
	if not consequence_tracker:
		return
	
	tree_nodes.clear()
	tree_connections.clear()
	
	var choice_history = consequence_tracker.choice_history
	var pending_consequences = consequence_tracker.pending_consequences
	var consequence_chains = consequence_tracker.consequence_chains
	
	# Create nodes for each choice made
	for i in range(choice_history.size()):
		var choice_record = choice_history[i]
		var event_id = choice_record.event_id
		var choice_index = choice_record.choice_index
		
		var node = TreeNode.new(
			event_id,
			choice_index,
			choice_record.get("event_title", event_id),
			choice_record.choice_data.get("text", "Unknown choice"),
			choice_record.stage,
			choice_record.turn
		)
		
		# Check if this choice has consequences
		var has_consequences = false
		for consequence_id in pending_consequences:
			var consequence = pending_consequences[consequence_id]
			if consequence.source_event == event_id:
				node.consequences.append(consequence_id)
				node.severity = consequence.severity
				node.is_pending = true
				has_consequences = true
		
		# Check consequence chains
		if consequence_chains.has(event_id):
			var chains = consequence_chains[event_id]
			for chain in chains:
				node.child_nodes.append(chain.unlocked_event_id)
		
		tree_nodes[event_id + "_" + str(choice_index)] = node
	
	# Build parent-child relationships
	_build_relationships()
	
	# Calculate positions
	_calculate_layout()
	
	print("Built tree with %d nodes" % tree_nodes.size())

func _build_relationships():
	"""Establish parent-child relationships between nodes"""
	for node_id in tree_nodes:
		var node = tree_nodes[node_id]
		
		# Find children based on consequence chains
		for child_event_id in node.child_nodes:
			# Find the child node
			for potential_child_id in tree_nodes:
				var potential_child = tree_nodes[potential_child_id]
				if potential_child.event_id == child_event_id:
					potential_child.parent_node = node
					tree_connections.append({
						"from": node_id,
						"to": potential_child_id,
						"type": "chain"
					})

func _calculate_layout():
	"""Calculate positions for tree nodes using layered layout"""
	# Group nodes by turn (layer)
	var layers: Dictionary = {}
	
	for node_id in tree_nodes:
		var node = tree_nodes[node_id]
		var layer = node.turn
		
		if not layers.has(layer):
			layers[layer] = []
		layers[layer].append(node)
	
	# Position nodes
	var sorted_layers = layers.keys()
	sorted_layers.sort()
	
	var y_offset = 50.0
	for layer_index in range(sorted_layers.size()):
		var layer = sorted_layers[layer_index]
		var nodes_in_layer = layers[layer]
		
		# Center nodes horizontally
		var total_width = nodes_in_layer.size() * NODE_SPACING_X
		var x_offset = -total_width / 2.0 + NODE_SPACING_X / 2.0
		
		for i in range(nodes_in_layer.size()):
			var node = nodes_in_layer[i]
			node.position = Vector2(x_offset + i * NODE_SPACING_X, y_offset)
		
		y_offset += NODE_SPACING_Y

func _render_tree():
	"""Render the tree visualization"""
	if not tree_container:
		return
	
	# Clear existing visualization
	for child in tree_container.get_children():
		child.queue_free()
	
	# Create canvas for drawing connections
	var canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_connections.bind(canvas))
	tree_container.add_child(canvas)
	
	# Create visual nodes
	for node_id in tree_nodes:
		var node = tree_nodes[node_id]
		var visual_node = _create_visual_node(node, node_id)
		tree_container.add_child(visual_node)
	
	# Update canvas size for scrolling
	_update_canvas_size()
	
	# Redraw connections
	canvas.queue_redraw()

func _draw_connections(canvas: Control):
	"""Draw connections between nodes"""
	for connection in tree_connections:
		var from_id = connection["from"]
		var to_id = connection["to"]
		
		if not tree_nodes.has(from_id) or not tree_nodes.has(to_id):
			continue
		
		var from_node = tree_nodes[from_id]
		var to_node = tree_nodes[to_id]
		
		var from_pos = from_node.position + NODE_SIZE / 2
		var to_pos = to_node.position + NODE_SIZE / 2
		
		# Draw curved connection
		var color = _get_connection_color(connection["type"])
		canvas.draw_line(from_pos, to_pos, color, CONNECTION_WIDTH)
		
		# Draw arrow at endpoint
		_draw_arrow(canvas, from_pos, to_pos, color)

func _draw_arrow(canvas: Control, from: Vector2, to: Vector2, color: Color):
	"""Draw arrow head at connection endpoint"""
	var direction = (to - from).normalized()
	var arrow_size = 10.0
	var arrow_angle = PI / 6  # 30 degrees
	
	var left = to - direction.rotated(-arrow_angle) * arrow_size
	var right = to - direction.rotated(arrow_angle) * arrow_size
	
	canvas.draw_line(to, left, color, CONNECTION_WIDTH)
	canvas.draw_line(to, right, color, CONNECTION_WIDTH)

func _get_connection_color(connection_type: String) -> Color:
	"""Get color for connection type"""
	match connection_type:
		"chain":
			return Color(0.5, 0.5, 0.7, 0.8)
		_:
			return Color(0.4, 0.4, 0.4, 0.6)

func _create_visual_node(node: TreeNode, node_id: String) -> Control:
	"""Create visual representation of a tree node"""
	var panel = PanelContainer.new()
	panel.position = node.position
	panel.custom_minimum_size = NODE_SIZE
	
	# Style panel based on stage
	var stylebox = StyleBoxFlat.new()
	stylebox.bg_color = STAGE_COLORS.get(node.stage, Color(0.3, 0.3, 0.3))
	stylebox.border_color = SEVERITY_COLORS.get(node.severity, Color(0.5, 0.5, 0.5))
	stylebox.border_width_left = 3
	stylebox.border_width_right = 3
	stylebox.border_width_top = 3
	stylebox.border_width_bottom = 3
	stylebox.corner_radius_top_left = 8
	stylebox.corner_radius_top_right = 8
	stylebox.corner_radius_bottom_left = 8
	stylebox.corner_radius_bottom_right = 8
	panel.add_theme_stylebox_override("panel", stylebox)
	
	# Create content
	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(vbox)
	
	# Title
	var title_label = Label.new()
	title_label.text = node.event_title
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", Color.WHITE)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title_label)
	
	# Choice text
	var choice_label = Label.new()
	choice_label.text = node.choice_text.substr(0, 40) + ("..." if node.choice_text.length() > 40 else "")
	choice_label.add_theme_font_size_override("font_size", 10)
	choice_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	choice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(choice_label)
	
	# Turn info
	var turn_label = Label.new()
	turn_label.text = "Turn %d" % node.turn
	turn_label.add_theme_font_size_override("font_size", 9)
	turn_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(turn_label)
	
	# Status indicator
	if node.is_pending and node.consequences.size() > 0:
		var status_label = Label.new()
		status_label.text = "⚠ Pending: %d" % node.consequences.size()
		status_label.add_theme_font_size_override("font_size", 9)
		status_label.add_theme_color_override("font_color", SEVERITY_COLORS.get(node.severity, Color.WHITE))
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(status_label)
	
	# Make clickable
	var button = Button.new()
	button.flat = true
	button.set_anchors_preset(Control.PRESET_FULL_RECT)
	button.pressed.connect(_on_node_clicked.bind(node_id))
	panel.add_child(button)
	
	return panel

func _on_node_clicked(node_id: String):
	"""Handle node click to show details"""
	if not tree_nodes.has(node_id):
		return
	
	var node = tree_nodes[node_id]
	_show_node_details(node)
	node_selected.emit(node.event_id, node.choice_index)

func _show_node_details(node: TreeNode):
	"""Show detailed information about a node"""
	if not detail_panel:
		return
	
	# Clear existing details
	for child in detail_panel.get_children():
		child.queue_free()
	
	var vbox = VBoxContainer.new()
	detail_panel.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = node.event_title
	title.add_theme_font_size_override("font_size", 16)
	vbox.add_child(title)
	
	# Choice
	var choice = Label.new()
	choice.text = "Choice: " + node.choice_text
	choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(choice)
	
	# Stage and turn
	var meta = Label.new()
	meta.text = "Stage %d, Turn %d" % [node.stage, node.turn]
	meta.add_theme_font_size_override("font_size", 12)
	vbox.add_child(meta)
	
	# Consequences
	if node.consequences.size() > 0:
		var consequences_label = Label.new()
		consequences_label.text = "\nPending Consequences:"
		consequences_label.add_theme_font_size_override("font_size", 14)
		vbox.add_child(consequences_label)
		
		for consequence_id in node.consequences:
			if consequence_tracker and consequence_tracker.pending_consequences.has(consequence_id):
				var consequence = consequence_tracker.pending_consequences[consequence_id]
				
				var cons_text = Label.new()
				cons_text.text = "• %s (Turn %d)" % [consequence.get("narrative", "Unknown"), consequence.get("trigger_turn", 0)]
				cons_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				cons_text.add_theme_color_override("font_color", SEVERITY_COLORS.get(consequence.get("severity", "minor"), Color.WHITE))
				vbox.add_child(cons_text)
	
	detail_panel.show()

func _update_canvas_size():
	"""Update canvas size based on node positions"""
	if tree_nodes.size() == 0:
		return
	
	var max_x = 0.0
	var max_y = 0.0
	
	for node_id in tree_nodes:
		var node = tree_nodes[node_id]
		max_x = max(max_x, node.position.x + NODE_SIZE.x)
		max_y = max(max_y, node.position.y + NODE_SIZE.y)
	
	if tree_container:
		tree_container.custom_minimum_size = Vector2(max_x + 100, max_y + 100)

func refresh():
	"""Refresh the visualization with current data"""
	if consequence_tracker:
		_build_tree_structure()
		_render_tree()

func _on_close_pressed():
	"""Handle close button press"""
	visualization_closed.emit()
	hide()

func get_choice_path_to_node(node_id: String) -> Array:
	"""Get the full path of choices leading to a node"""
	if not tree_nodes.has(node_id):
		return []
	
	var path = []
	var current_node = tree_nodes[node_id]
	
	while current_node:
		path.insert(0, {
			"event_id": current_node.event_id,
			"choice_index": current_node.choice_index,
			"turn": current_node.turn
		})
		current_node = current_node.parent_node
	
	return path

func highlight_consequence_path(consequence_id: String):
	"""Highlight all nodes in a consequence chain"""
	# Implementation for highlighting specific paths
	pass

func export_tree_data() -> Dictionary:
	"""Export tree structure as data for analysis"""
	var export_data = {
		"nodes": [],
		"connections": tree_connections.duplicate()
	}
	
	for node_id in tree_nodes:
		var node = tree_nodes[node_id]
		export_data.nodes.append({
			"id": node_id,
			"event_id": node.event_id,
			"choice_index": node.choice_index,
			"stage": node.stage,
			"turn": node.turn,
			"severity": node.severity,
			"has_consequences": node.consequences.size() > 0
		})
	
	return export_data
