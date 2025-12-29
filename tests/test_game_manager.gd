extends GutTest

var game_manager

func before_each():
	game_manager = load("res://scripts/game_manager.gd").new()
	add_child_autofree(game_manager)

func test_initial_turn_is_one():
	assert_eq(game_manager.get_current_turn(), 1, "Initial turn should be 1")

func test_end_turn_increments():
	game_manager.end_turn()
	await wait_seconds(0.1)
	assert_eq(game_manager.get_current_turn(), 2, "Turn should increment to 2")

func test_turn_signals_emitted():
	watch_signals(game_manager)
	game_manager.end_turn()
	await wait_seconds(0.1)
	assert_signal_emitted(game_manager, "turn_ended")
	assert_signal_emitted(game_manager, "turn_started")

func test_multiple_turns():
	game_manager.end_turn()
	await wait_seconds(0.1)
	game_manager.end_turn()
	await wait_seconds(0.1)
	game_manager.end_turn()
	await wait_seconds(0.1)
	assert_eq(game_manager.get_current_turn(), 4, "After 3 end_turn calls, turn should be 4")
