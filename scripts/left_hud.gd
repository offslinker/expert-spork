extends CanvasLayer

@onready var turn_label = $LeftPanel/VBoxContainer/TurnLabel
@onready var food_label = $LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var identity_label = $LeftPanel/VBoxContainer/IdentityContainer/IdentityLabel
@onready var secret_practices_label = $LeftPanel/VBoxContainer/IdentityContainer/SecretPracticesLabel
@onready var resources_title = $LeftPanel/VBoxContainer/ResourcesContainer/ResourcesTitle
@onready var identity_title = $LeftPanel/VBoxContainer/IdentityContainer/IdentityTitle

var cultural_identity
var ui_theme_manager

func _ready():
	update_turn(1)
	update_resources(100, 100, 100)
	update_identity(100, 0)
	
	await get_tree().process_frame
	cultural_identity = get_node_or_null("../CulturalIdentity")
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	
	if ui_theme_manager:
		ui_theme_manager.theme_changed.connect(_on_theme_changed)
		_apply_current_theme()
	
	if cultural_identity:
		cultural_identity.identity_changed.connect(_on_identity_changed)
	
	# Ensure scaling is applied after all nodes are ready
	await get_tree().process_frame
	_scale_ui()
	get_viewport().size_changed.connect(_scale_ui)

func update_turn(turn: int):
	if turn_label:
		turn_label.text = "Turn: %d" % turn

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
	# If no theme manager, the global theme (48px) will be used instead

func _on_theme_changed():
	_apply_current_theme()
	_scale_ui()  # Re-apply scaling when theme changes

func _apply_current_theme():
	pass  # Theme will be applied by UIThemeManager
