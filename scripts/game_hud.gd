extends CanvasLayer

@onready var turn_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/TurnLabel
@onready var food_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var identity_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/IdentityContainer/IdentityLabel
@onready var secret_practices_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/IdentityContainer/SecretPracticesLabel
@onready var objectives_label = $MarginContainer/HBoxContainer/RightPanel/VBoxContainer/ObjectivesText
@onready var end_turn_button = $MarginContainer/HBoxContainer/RightPanel/VBoxContainer/EndTurnButton

var great_people_emergence
var cultural_identity
var game_manager

func _ready():
	update_turn(1)
	update_resources(100, 100, 100)
	update_identity(100, 0)
	update_objectives("Begin your journey...")
	
	if end_turn_button:
		end_turn_button.pressed.connect(_on_end_turn_pressed)
	
	await get_tree().process_frame
	great_people_emergence = get_node_or_null("../GreatPeopleEmergence")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	game_manager = get_node_or_null("../GameManager")
	
	if great_people_emergence:
		great_people_emergence.person_emerged.connect(_on_person_emerged)
	
	if cultural_identity:
		cultural_identity.identity_changed.connect(_on_identity_changed)

func update_turn(turn: int):
	turn_label.text = "Turn: %d" % turn

func update_resources(food: int, morale: int, education: int):
	food_label.text = "Food: %d" % food
	morale_label.text = "Morale: %d" % morale
	education_label.text = "Education: %d" % education

func update_identity(strength_percent: int, secret_practices: int):
	identity_label.text = "Strength: %d%%" % strength_percent
	secret_practices_label.text = "Secret Practices: %d" % secret_practices
	
	# Color code based on strength
	if strength_percent >= 80:
		identity_label.add_theme_color_override("font_color", Color.GREEN)
	elif strength_percent >= 50:
		identity_label.add_theme_color_override("font_color", Color.YELLOW)
	else:
		identity_label.add_theme_color_override("font_color", Color.RED)

func update_objectives(text: String):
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

func _input(event):
	if event.is_action_pressed("ui_accept"):
		_on_end_turn_pressed()

func _on_end_turn_pressed():
	if game_manager and not game_manager.is_processing_turn:
		game_manager.end_turn()
