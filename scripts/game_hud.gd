extends CanvasLayer

@onready var turn_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/TurnLabel
@onready var food_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var objectives_label = $MarginContainer/HBoxContainer/RightPanel/VBoxContainer/ObjectivesText

var great_people_emergence

func _ready():
	update_turn(1)
	update_resources(100, 100, 100)
	update_objectives("Begin your journey...")
	
	await get_tree().process_frame
	great_people_emergence = get_node_or_null("../GreatPeopleEmergence")
	if great_people_emergence:
		great_people_emergence.person_emerged.connect(_on_person_emerged)

func update_turn(turn: int):
	turn_label.text = "Turn: %d" % turn

func update_resources(food: int, morale: int, education: int):
	food_label.text = "Food: %d" % food
	morale_label.text = "Morale: %d" % morale
	education_label.text = "Education: %d" % education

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
