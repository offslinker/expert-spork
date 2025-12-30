extends CanvasLayer

@onready var turn_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/TurnLabel
@onready var food_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/FoodLabel
@onready var morale_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/MoraleLabel
@onready var education_label = $MarginContainer/HBoxContainer/LeftPanel/VBoxContainer/ResourcesContainer/EducationLabel
@onready var objectives_label = $MarginContainer/HBoxContainer/RightPanel/VBoxContainer/ObjectivesText

func _ready():
	update_turn(1)
	update_resources(100, 100, 100)
	update_objectives("Begin your journey...")

func update_turn(turn: int):
	turn_label.text = "Turn: %d" % turn

func update_resources(food: int, morale: int, education: int):
	food_label.text = "Food: %d" % food
	morale_label.text = "Morale: %d" % morale
	education_label.text = "Education: %d" % education

func update_objectives(text: String):
	objectives_label.text = text
