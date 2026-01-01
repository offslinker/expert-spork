extends GutTest

var game_hud_scene = preload("res://scenes/game_hud.tscn")
var game_hud

func before_each():
	game_hud = game_hud_scene.instantiate()
	add_child_autofree(game_hud)
	if not game_hud.is_node_ready():
		await game_hud.ready
	await get_tree().process_frame  # Wait for _ready() to complete

func test_hud_has_turn_label():
	assert_not_null(game_hud.turn_label, "HUD should have turn label")

func test_hud_has_resource_labels():
	assert_not_null(game_hud.food_label, "HUD should have food label")
	assert_not_null(game_hud.morale_label, "HUD should have morale label")
	assert_not_null(game_hud.education_label, "HUD should have education label")

func test_hud_has_objectives_label():
	assert_not_null(game_hud.objectives_label, "HUD should have objectives label")

func test_hud_has_end_turn_button():
	assert_not_null(game_hud.end_turn_button, "HUD should have end turn button")

func test_update_turn():
	game_hud.update_turn(5)
	assert_eq(game_hud.turn_label.text, "Turn: 5", "Turn label should update correctly")

func test_update_resources():
	game_hud.update_resources(50, 75, 90)
	assert_eq(game_hud.food_label.text, "Food: 50", "Food label should update correctly")
	assert_eq(game_hud.morale_label.text, "Morale: 75", "Morale label should update correctly")
	assert_eq(game_hud.education_label.text, "Education: 90", "Education label should update correctly")

func test_update_objectives():
	var test_text = "Test objective text"
	game_hud.update_objectives(test_text)
	assert_eq(game_hud.objectives_label.text, test_text, "Objectives label should update correctly")

func test_end_turn_button_signal():
	watch_signals(game_hud.end_turn_button)
	game_hud.end_turn_button.pressed.emit()
	assert_signal_emitted(game_hud.end_turn_button, "pressed")
