extends CanvasLayer

@onready var turn_label = $LeftPanel/VBoxContainer/TurnLabel
@onready var era_label = $LeftPanel/VBoxContainer/EraLabel
@onready var food_label = $LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var identity_label = $LeftPanel/VBoxContainer/IdentityContainer/IdentityLabel
@onready var secret_practices_label = $LeftPanel/VBoxContainer/IdentityContainer/SecretPracticesLabel
@onready var resources_title = $LeftPanel/VBoxContainer/ResourcesContainer/ResourcesTitle
@onready var identity_title = $LeftPanel/VBoxContainer/IdentityContainer/IdentityTitle
@onready var objectives_label = $LeftPanel/VBoxContainer/ObjectivesText
@onready var objectives_title = $LeftPanel/VBoxContainer/ObjectivesTitle

var cultural_identity
var ui_theme_manager
var stage_manager
var expandable_objectives: Node = null

func _ready():
	update_turn(1)
	update_era("Genesis")
	update_resources(100, 100, 100)
	update_identity(100, 0)
	update_objectives("Begin your journey...")
	
	await get_tree().process_frame
	cultural_identity = get_node_or_null("../CulturalIdentity")
	stage_manager = get_node_or_null("../StageManager")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	
	if stage_manager:
		stage_manager.stage_changed.connect(_on_stage_changed)
		_update_era_from_stage()
	
	if ui_theme_manager:
		ui_theme_manager.theme_changed.connect(_on_theme_changed)
		_apply_current_theme()
	
	if cultural_identity:
		cultural_identity.identity_changed.connect(_on_identity_changed)
	
	# Ensure scaling is applied after all nodes are ready
	await get_tree().process_frame
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)
	
	await get_tree().create_timer(0.5).timeout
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

func update_turn(turn: int):
	if turn_label:
		turn_label.text = "Turn: %d" % turn

func update_era(era_name: String):
	if era_label:
		era_label.text = "Era: %s" % era_name

func _update_era_from_stage():
	if stage_manager:
		update_era(stage_manager.get_stage_name())

func _on_stage_changed(_new_stage):
	_update_era_from_stage()

func update_resources(food: int, morale: int, education: int):
	if food_label:
		food_label.text = "Food: %d" % food
	if morale_label:
		morale_label.text = "Morale: %d" % morale
	if education_label:
		education_label.text = "Education: %d" % education

func update_identity(strength: float, secret_practices: int):
	if identity_label:
		identity_label.text = "Strength: %.0f%%" % strength
	if secret_practices_label:
		secret_practices_label.text = "Secret Practices: %d" % secret_practices

func _on_identity_changed(strength: float):
	update_identity(strength, 0)

func _scale_ui():
	if ui_theme_manager:
		# Update viewport scale in theme manager
		var viewport_size = get_viewport().get_visible_rect().size
		ui_theme_manager.update_viewport_scale(viewport_size)
		
		# Get scaled font sizes from theme manager
		var label_font_size = ui_theme_manager.get_scaled_font_size(16)
		var title_font_size = ui_theme_manager.get_scaled_font_size(18)
		
		# Apply to labels
		if turn_label:
			turn_label.add_theme_font_size_override("font_size", label_font_size)
		if era_label:
			era_label.add_theme_font_size_override("font_size", label_font_size)
		if food_label:
			food_label.add_theme_font_size_override("font_size", label_font_size)
		if morale_label:
			morale_label.add_theme_font_size_override("font_size", label_font_size)
		if education_label:
			education_label.add_theme_font_size_override("font_size", label_font_size)
		if identity_label:
			identity_label.add_theme_font_size_override("font_size", label_font_size)
		if secret_practices_label:
			secret_practices_label.add_theme_font_size_override("font_size", label_font_size)
		if resources_title:
			resources_title.add_theme_font_size_override("font_size", title_font_size)
		if identity_title:
			identity_title.add_theme_font_size_override("font_size", title_font_size)
		
		var header_color = Color(1.0, 0.95, 0.7)
		if objectives_title:
			objectives_title.add_theme_font_size_override("font_size", title_font_size)
			objectives_title.add_theme_color_override("font_color", header_color)
		
		if expandable_objectives:
			expandable_objectives.apply_theme(label_font_size)
		elif objectives_label:
			objectives_label.add_theme_font_size_override("font_size", label_font_size)
	# If no theme manager, the global theme (48px) will be used instead

func _on_theme_changed():
	_apply_current_theme()
	_scale_ui()  # Re-apply scaling when theme changes

func _apply_current_theme():
	pass  # Theme will be applied by UIThemeManager
