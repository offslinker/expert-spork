extends CanvasLayer

@onready var objectives_label = $RightPanel/VBoxContainer/ObjectivesText
@onready var end_turn_button = $RightPanel/VBoxContainer/EndTurnButton
@onready var action_menu_container = $RightPanel/VBoxContainer/ActionsScrollContainer/ActionsVBox
@onready var action_info_label = $RightPanel/VBoxContainer/ActionInfoLabel
@onready var actions_title = $RightPanel/VBoxContainer/ActionsTitle
@onready var objectives_title = $RightPanel/VBoxContainer/ObjectivesTitle

var game_manager
var action_menu
var ui_theme_manager
var keyboard_shortcuts_manager
var tooltip_system
var expandable_objectives: Node = null

func _ready():
	update_objectives("Begin your journey...")
	
	await get_tree().process_frame
	game_manager = get_node_or_null("../GameManager")
	action_menu = get_node_or_null("../ActionMenu")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	keyboard_shortcuts_manager = get_node_or_null("../KeyboardShortcutsManager")
	tooltip_system = get_node_or_null("../TooltipSystem")
	
	if keyboard_shortcuts_manager and end_turn_button:
		keyboard_shortcuts_manager.add_shortcut_to_button(end_turn_button, "end_turn")
	
	if ui_theme_manager:
		ui_theme_manager.theme_changed.connect(_on_theme_changed)
		_apply_current_theme()
	
	if action_menu:
		action_menu.action_selected.connect(_on_action_selected)
	
	# Ensure scaling is applied after all nodes are ready
	await get_tree().process_frame
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)
	
	await get_tree().create_timer(0.5).timeout
	_refresh_action_menu()
	_setup_expandable_objectives()

func _setup_expandable_objectives():
	if not objectives_label:
		return
	
	var ExpandableLabel = load("res://scripts/expandable_label.gd")
	expandable_objectives = ExpandableLabel.new()
	expandable_objectives.max_lines_collapsed = 3
	
	var parent = objectives_label.get_parent()
	var index = objectives_label.get_index()
	
	parent.remove_child(objectives_label)
	parent.add_child(expandable_objectives)
	parent.move_child(expandable_objectives, index)
	
	objectives_label.queue_free()

func update_objectives(text: String):
	if expandable_objectives:
		expandable_objectives.set_text(text)
	elif objectives_label:
		objectives_label.text = text

func show_notification(message: String):
	print("NOTIFICATION: ", message)
	# Update objectives with the notification message
	update_objectives(message)

func _refresh_action_menu():
	if not action_menu or not action_menu_container:
		return
	
	for child in action_menu_container.get_children():
		child.queue_free()
	
	var actions = action_menu.get_available_actions()
	for action in actions:
		var button = Button.new()
		button.text = action.name
		# Scale button minimum size
		var min_height = 36
		if ui_theme_manager:
			min_height = ui_theme_manager.get_scaled_font_size(36)
		button.custom_minimum_size = Vector2(0, min_height)
		button.tooltip_text = action.description
		button.pressed.connect(func(): action_menu.execute_action(action.id))
		button.mouse_entered.connect(func(): _on_action_hovered(action))
		
		if tooltip_system:
			tooltip_system.ensure_tooltip(button, action.description)
		
		action_menu_container.add_child(button)
		
		if ui_theme_manager:
			ui_theme_manager.apply_button_style(button, "action")

func _on_action_hovered(action: Dictionary):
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

func _unhandled_input(event):
	var tutorial_popup = get_node_or_null("../TutorialPopup")
	if tutorial_popup and tutorial_popup.visible:
		return
	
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
		var header_font_size = ui_theme_manager.get_scaled_font_size(26)
		var label_font_size = ui_theme_manager.get_scaled_font_size(20)
		var button_font_size = ui_theme_manager.get_scaled_font_size(22)
		
		# Apply to labels and buttons
		if action_info_label:
			action_info_label.add_theme_font_size_override("font_size", label_font_size)
		if end_turn_button:
			end_turn_button.add_theme_font_size_override("font_size", button_font_size)
		
		if expandable_objectives:
			expandable_objectives.apply_theme(label_font_size)
		elif objectives_label:
			objectives_label.add_theme_font_size_override("font_size", label_font_size)
		
		var header_color = Color(1.0, 0.95, 0.7)
		if actions_title:
			actions_title.add_theme_font_size_override("font_size", header_font_size)
			actions_title.add_theme_color_override("font_color", header_color)
		if objectives_title:
			objectives_title.add_theme_font_size_override("font_size", header_font_size)
			objectives_title.add_theme_color_override("font_color", header_color)

func _on_theme_changed():
	_apply_current_theme()
	_scale_ui()  # Re-apply scaling when theme changes

func _apply_current_theme():
	if not ui_theme_manager:
		return
	
	var colors = ui_theme_manager.get_stage_colors(ui_theme_manager.current_stage)
	
	if objectives_label:
		objectives_label.add_theme_color_override("font_color", colors.text)
	
	if end_turn_button:
		ui_theme_manager.apply_button_style(end_turn_button, "primary")
