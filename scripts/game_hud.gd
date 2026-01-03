extends CanvasLayer

@onready var turn_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/TurnLabel
@onready var era_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/EraLabel
@onready var food_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var identity_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/IdentityContainer/IdentityLabel
@onready var secret_practices_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/IdentityContainer/SecretPracticesLabel
@onready var objectives_label = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ObjectivesText
@onready var end_turn_button = $MarginContainer/VBoxContainer/TopBar/RightPanel/VBoxContainer/EndTurnButton
@onready var action_menu_container = $MarginContainer/VBoxContainer/TopBar/RightPanel/VBoxContainer/ActionsScrollContainer/ActionsVBox
@onready var action_info_label = $MarginContainer/VBoxContainer/TopBar/RightPanel/VBoxContainer/ActionInfoScrollContainer/ActionInfoLabel

# Header labels
@onready var resources_title = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ResourcesContainer/ResourcesTitle
@onready var identity_title = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/IdentityContainer/IdentityTitle
@onready var actions_title = $MarginContainer/VBoxContainer/TopBar/RightPanel/VBoxContainer/ActionsTitle
@onready var objectives_title = $MarginContainer/VBoxContainer/TopBar/LeftPanel/VBoxContainer/ObjectivesTitle

var great_people_emergence
var cultural_identity
var game_manager
var action_menu
var ui_theme_manager
var keyboard_shortcuts_manager
var tooltip_system
var stage_manager
var expandable_objectives: Node = null  # Will be ExpandableLabel
var actions_expanded: bool = true  # Track if actions section is expanded

func _ready():
	update_turn(1)
	update_era("Genesis")
	update_resources(100, 100, 100)
	update_identity(100, 0)
	update_objectives("Begin your journey...")
	
	if end_turn_button:
		end_turn_button.pressed.connect(_on_end_turn_pressed)
		end_turn_button.tooltip_text = "End the current turn and process all turn-based effects."
	
	await get_tree().process_frame
	great_people_emergence = get_node_or_null("../GreatPeopleEmergence")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	game_manager = get_node_or_null("../GameManager")
	action_menu = get_node_or_null("../ActionMenu")
	stage_manager = get_node_or_null("../StageManager")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	keyboard_shortcuts_manager = get_node_or_null("../KeyboardShortcutsManager")
	tooltip_system = get_node_or_null("../TooltipSystem")
	
	if stage_manager:
		stage_manager.stage_changed.connect(_on_stage_changed)
		_update_era_from_stage()
	
	# Add keyboard shortcuts to buttons
	if keyboard_shortcuts_manager and end_turn_button:
		keyboard_shortcuts_manager.add_shortcut_to_button(end_turn_button, "end_turn")
	
	# Connect to theme manager
	if ui_theme_manager:
		ui_theme_manager.theme_changed.connect(_on_theme_changed)
		_apply_current_theme()
	
	if great_people_emergence:
		great_people_emergence.person_emerged.connect(_on_person_emerged)
	
	if cultural_identity:
		cultural_identity.identity_changed.connect(_on_identity_changed)
	
	if action_menu:
		action_menu.action_selected.connect(_on_action_selected)
	
	# Ensure scaling is applied after all nodes are ready
	await get_tree().process_frame
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)
	
	# Refresh action menu after everything is initialized
	await get_tree().create_timer(0.5).timeout
	_refresh_action_menu()
	
	# Setup expandable objectives
	_setup_expandable_objectives()
	
	# Add collapse/expand button for actions section
	_setup_actions_section_toggle()

func _setup_expandable_objectives():
	"""Replace static objectives label with expandable version"""
	if not objectives_label:
		return
	
	# Create expandable label
	var ExpandableLabel = load("res://scripts/expandable_label.gd")
	expandable_objectives = ExpandableLabel.new()
	expandable_objectives.max_lines_collapsed = 3
	expandable_objectives.show_more_text = "[Show More]"
	expandable_objectives.show_less_text = "[Show Less]"
	
	# Get parent and position
	var parent = objectives_label.get_parent()
	var index = objectives_label.get_index()
	
	# Remove old label and add expandable
	parent.remove_child(objectives_label)
	parent.add_child(expandable_objectives)
	parent.move_child(expandable_objectives, index)
	
	# Transfer initial text
	if objectives_label.text:
		expandable_objectives.set_text(objectives_label.text)
	
	# Apply scaling
	_scale_expandable_objectives()

func _setup_actions_section_toggle():
	"""Add collapse/expand button for actions section"""
	if not actions_title:
		return
	
	# Create toggle button next to title
	var toggle_button = Button.new()
	toggle_button.text = "[-]"
	toggle_button.flat = true
	toggle_button.custom_minimum_size = Vector2(30, 0)
	toggle_button.tooltip_text = "Collapse/Expand actions section"
	toggle_button.pressed.connect(_toggle_actions_section)
	
	# Add button next to title
	var title_parent = actions_title.get_parent()
	if title_parent is HBoxContainer:
		title_parent.add_child(toggle_button)
	else:
		# Create HBoxContainer if title doesn't have one
		var hbox = HBoxContainer.new()
		var index = actions_title.get_index()
		title_parent.remove_child(actions_title)
		title_parent.add_child(hbox)
		title_parent.move_child(hbox, index)
		hbox.add_child(actions_title)
		hbox.add_child(toggle_button)

func _toggle_actions_section():
	"""Toggle visibility of actions section"""
	actions_expanded = not actions_expanded
	
	if action_menu_container:
		var scroll_container = action_menu_container.get_parent()
		if scroll_container:
			scroll_container.visible = actions_expanded
	
	# Update button text
	for child in get_tree().get_nodes_in_group("action_toggle_button"):
		if child is Button:
			child.text = "[-]" if actions_expanded else "[+]"

func _scale_expandable_objectives():
	"""Apply scaling to expandable objectives"""
	if not expandable_objectives or not ui_theme_manager:
		return
	
	var label_font_size = ui_theme_manager.get_scaled_font_size(20)
	expandable_objectives.apply_theme(label_font_size)

func _unhandled_input(event):
	# Don't process input if tutorial is visible
	var tutorial_popup = get_node_or_null("../TutorialPopup")
	if tutorial_popup and tutorial_popup.visible:
		return
	
	# Handle keyboard shortcuts
	if event.is_action_pressed("end_turn") or event.is_action_pressed("ui_accept"):
		if end_turn_button and end_turn_button.visible and not end_turn_button.disabled:
			get_viewport().set_input_as_handled()
			_on_end_turn_pressed()
	elif event.is_action_pressed("action_1"):
		_trigger_action_by_index(0)
	elif event.is_action_pressed("action_2"):
		_trigger_action_by_index(1)
	elif event.is_action_pressed("action_3"):
		_trigger_action_by_index(2)
	elif event.is_action_pressed("action_4"):
		_trigger_action_by_index(3)
	elif event.is_action_pressed("action_5"):
		_trigger_action_by_index(4)

func _trigger_action_by_index(index: int):
	"""Trigger action button by index"""
	if not action_menu_container:
		return
	
	var buttons = action_menu_container.get_children()
	if index < buttons.size():
		var button = buttons[index]
		if button is Button and button.visible and not button.disabled:
			get_viewport().set_input_as_handled()
			button.pressed.emit()

func _scale_ui():
	if ui_theme_manager:
		# Update viewport scale in theme manager
		var viewport_size = get_viewport().get_visible_rect().size
		ui_theme_manager.update_viewport_scale(viewport_size)
		
		# Get scaled font sizes from theme manager
		var title_font_size = ui_theme_manager.get_scaled_font_size(28)
		var header_font_size = ui_theme_manager.get_scaled_font_size(26)
		var label_font_size = ui_theme_manager.get_scaled_font_size(20)
		var button_font_size = ui_theme_manager.get_scaled_font_size(22)
		
		# Scale main labels
		turn_label.add_theme_font_size_override("font_size", title_font_size)
		if era_label:
			era_label.add_theme_font_size_override("font_size", label_font_size)
		food_label.add_theme_font_size_override("font_size", label_font_size)
		morale_label.add_theme_font_size_override("font_size", label_font_size)
		education_label.add_theme_font_size_override("font_size", label_font_size)
		identity_label.add_theme_font_size_override("font_size", label_font_size)
		secret_practices_label.add_theme_font_size_override("font_size", label_font_size)
		action_info_label.add_theme_font_size_override("font_size", label_font_size)
		end_turn_button.add_theme_font_size_override("font_size", button_font_size)
		
		# Scale expandable objectives if it exists
		if expandable_objectives:
			_scale_expandable_objectives()
		else:
			objectives_label.add_theme_font_size_override("font_size", label_font_size)
		
		# Scale header titles - make them stand out
		var header_color = Color(1.0, 0.95, 0.7)  # Light golden/cream color
		resources_title.add_theme_font_size_override("font_size", header_font_size)
		resources_title.add_theme_color_override("font_color", header_color)
		identity_title.add_theme_font_size_override("font_size", header_font_size)
		identity_title.add_theme_color_override("font_color", header_color)
		actions_title.add_theme_font_size_override("font_size", header_font_size)
		actions_title.add_theme_color_override("font_color", header_color)
		objectives_title.add_theme_font_size_override("font_size", header_font_size)
		objectives_title.add_theme_color_override("font_color", header_color)

func update_turn(turn: int):
	turn_label.text = "Turn: %d" % turn
	turn_label.tooltip_text = "Current game turn. Stages change at specific turns."

func update_era(era_name: String):
	if era_label:
		era_label.text = "Era: %s" % era_name
		var tooltip_map = {
			"GENESIS": "Genesis Era (Turns 1-10): Establishing your foundation",
			"COLONIAL": "Colonial Era (Turns 11-20): Resisting oppression",
			"LIBERATION": "Liberation Era (Turns 21-30): Fighting for freedom"
		}
		era_label.tooltip_text = tooltip_map.get(era_name, "Current game era")

func _update_era_from_stage():
	if stage_manager:
		update_era(stage_manager.get_stage_name())

func _on_stage_changed(_new_stage):
	_update_era_from_stage()

func update_resources(food: int, morale: int, education: int):
	food_label.text = "Food: %d" % food
	morale_label.text = "Morale: %d" % morale
	education_label.text = "Education: %d" % education
	
	# Add tooltips
	food_label.tooltip_text = "Food resources sustain your population. Low food causes morale to drop."
	morale_label.tooltip_text = "Population morale. Affects productivity and resistance effectiveness."
	education_label.tooltip_text = "Education level. Increases cultural output and resistance capability."

func update_identity(strength_percent: int, secret_practices: int):
	identity_label.text = "Strength: %d%%" % strength_percent
	secret_practices_label.text = "Secret Practices: %d" % secret_practices
	
	# Add tooltips
	identity_label.tooltip_text = "Cultural identity strength. Represents preservation of traditions and values."
	secret_practices_label.tooltip_text = "Hidden cultural practices maintained despite suppression."
	
	# Color code based on strength using theme manager
	if ui_theme_manager:
		var color = ui_theme_manager.get_color_for_value(strength_percent)
		identity_label.add_theme_color_override("font_color", color)
	else:
		# Fallback to manual colors
		if strength_percent >= 80:
			identity_label.add_theme_color_override("font_color", Color.GREEN)
		elif strength_percent >= 50:
			identity_label.add_theme_color_override("font_color", Color.YELLOW)
		else:
			identity_label.add_theme_color_override("font_color", Color.RED)

func update_objectives(text: String):
	if expandable_objectives:
		expandable_objectives.set_text(text)
	elif objectives_label:
		objectives_label.text = text

func _on_person_emerged(person_id: String, person_data: Dictionary):
	var message = "Great Person Emerged!\n%s - %s\n%s" % [
		person_data.name,
		person_data.title,
		person_data.description
	]
	show_notification(message)

func show_notification(message: String):
	print("NOTIFICATION: ", message)
	# For now just update objectives, later can add a proper popup
	update_objectives(message)

func _on_identity_changed(new_strength: float):
	if cultural_identity:
		update_identity(
			cultural_identity.get_identity_percentage(),
			cultural_identity.get_secret_practices_count()
		)

func _refresh_action_menu():
	if not action_menu or not action_menu_container:
		return
	
	# Clear existing buttons
	for child in action_menu_container.get_children():
		child.queue_free()
	
	var actions = action_menu.get_available_actions()
	
	if actions.is_empty():
		var label = Label.new()
		label.text = "No actions available"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Apply scaling to dynamically created label
		if ui_theme_manager:
			var label_font_size = ui_theme_manager.get_scaled_font_size(20)
			label.add_theme_font_size_override("font_size", label_font_size)
		action_menu_container.add_child(label)
		return
	
	# Add buttons for each action
	var action_index = 0
	for action in actions:
		var button = Button.new()
		button.text = action.name
		
		# Add keyboard shortcut indicator for first 5 actions
		if action_index < 5 and keyboard_shortcuts_manager:
			var shortcut_key = "action_%d" % (action_index + 1)
			var shortcut_label = keyboard_shortcuts_manager.get_shortcut_label(shortcut_key)
			if not shortcut_label.is_empty():
				button.text += " [" + shortcut_label + "]"
		
		# Scale button minimum size
		var min_width = 200
		var min_height = 40
		if ui_theme_manager:
			min_width = ui_theme_manager.get_scaled_font_size(200)
			min_height = ui_theme_manager.get_scaled_font_size(40)
		button.custom_minimum_size = Vector2(min_width, min_height)
		button.pressed.connect(_on_action_button_pressed.bind(action.id))
		button.mouse_entered.connect(_on_action_button_hover.bind(action))
		
		# Apply button style which includes font size
		if ui_theme_manager:
			ui_theme_manager.apply_button_style(button, "action")
		
		# Add tooltip using tooltip system
		if tooltip_system:
			var tooltip = tooltip_system.get_tooltip_for_action(action.name, action.description, action.get("costs", {}))
			button.tooltip_text = tooltip
			
			# Add shortcut info to tooltip
			if action_index < 5 and keyboard_shortcuts_manager:
				var shortcut_key = "action_%d" % (action_index + 1)
				var shortcut_label = keyboard_shortcuts_manager.get_shortcut_label(shortcut_key)
				if not shortcut_label.is_empty():
					tooltip_system.add_keyboard_shortcut_to_tooltip(button, shortcut_label)
		else:
			# Fallback if tooltip system not available
			var tooltip = action.description
			if action.has("costs"):
				tooltip += "\n\nCosts: "
				var cost_parts = []
				for resource in action.costs:
					cost_parts.append("%s: %d" % [resource.capitalize(), action.costs[resource]])
				tooltip += ", ".join(cost_parts)
			
			# Add shortcut info to tooltip
			if action_index < 5 and keyboard_shortcuts_manager:
				var shortcut_key = "action_%d" % (action_index + 1)
				var shortcut_desc = keyboard_shortcuts_manager.get_shortcut_description(shortcut_key)
				if not shortcut_desc.is_empty():
					tooltip += "\n\nShortcut: " + keyboard_shortcuts_manager.get_shortcut_label(shortcut_key)
			
			button.tooltip_text = tooltip
		
		action_menu_container.add_child(button)
		action_index += 1

func _on_action_button_pressed(action_id: String):
	if action_menu:
		var success = action_menu.execute_action(action_id)
		if success:
			_refresh_action_menu()

func _on_action_button_hover(action: Dictionary):
	if action_info_label:
		var info_text = action.description + "\n\n"
		
		if action.has("costs"):
			info_text += "Costs:\n"
			for resource in action.costs:
				info_text += "  %s: %d\n" % [resource.capitalize(), action.costs[resource]]
		
		if action.has("effects"):
			info_text += "\nEffects:\n"
			for effect in action.effects:
				var value = action.effects[effect]
				var sign = "+" if value > 0 else ""
				info_text += "  %s: %s%d\n" % [effect.replace("_", " ").capitalize(), sign, value]
		
		if action.has("cooldown"):
			info_text += "\nCooldown: %d turns" % action.cooldown
		
		action_info_label.text = info_text

func _on_action_selected(_action_id: String):
	pass

func on_turn_ended():
	if action_menu:
		action_menu.process_turn()
	_refresh_action_menu()

func _on_end_turn_pressed():
	if game_manager and not game_manager.is_processing_turn:
		game_manager.end_turn()

func _on_theme_changed(stage: int):
	"""Handle theme change when stage transitions"""
	_apply_current_theme()
	_scale_ui()  # Re-apply scaling when theme changes
	print("HUD theme updated for stage %d" % stage)

func _apply_current_theme():
	"""Apply current theme to HUD elements"""
	if not ui_theme_manager:
		return
	
	var colors = ui_theme_manager.get_stage_colors(ui_theme_manager.current_stage)
	
	# Apply colors to resource labels
	if food_label:
		var food_color = ui_theme_manager.get_resource_color("food")
		food_label.add_theme_color_override("font_color", food_color)
	
	if morale_label:
		var morale_color = ui_theme_manager.get_resource_color("morale")
		morale_label.add_theme_color_override("font_color", morale_color)
	
	if education_label:
		var education_color = ui_theme_manager.get_resource_color("education")
		education_label.add_theme_color_override("font_color", education_color)
	
	if identity_label:
		var identity_color = ui_theme_manager.get_resource_color("identity")
		identity_label.add_theme_color_override("font_color", identity_color)
	
	# Apply theme to turn label
	if turn_label:
		turn_label.add_theme_color_override("font_color", colors.text)
		ui_theme_manager.apply_label_font_size(turn_label, "heading")
	
	# Apply theme to objectives label
	if objectives_label:
		objectives_label.add_theme_color_override("font_color", colors.text)
	
	# Apply theme to end turn button
	if end_turn_button:
		ui_theme_manager.apply_button_style(end_turn_button, "primary")
