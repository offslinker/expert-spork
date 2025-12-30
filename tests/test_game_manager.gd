extends GutTest

var game_manager
var stage_manager

func before_each():
	game_manager = load("res://scripts/game_manager.gd").new()
	add_child_autofree(game_manager)
	
	stage_manager = load("res://scripts/stage_manager.gd").new()
	stage_manager.name = "StageManager"
	game_manager.add_child(stage_manager)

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

func test_stage_transition_to_colonial():
	game_manager.stage_manager = stage_manager
	game_manager.current_turn = 29
	
	assert_eq(stage_manager.get_current_stage(), 0, "Should start in Genesis")
	
	game_manager.end_turn()
	await wait_seconds(0.1)
	
	assert_eq(stage_manager.get_current_stage(), 1, "Should transition to Colonial at turn 30")

func test_stage_transition_to_liberation():
	game_manager.stage_manager = stage_manager
	game_manager.current_turn = 59
	stage_manager.change_stage(1) # Start in colonial
	
	assert_eq(stage_manager.get_current_stage(), 1, "Should start in Colonial")
	
	game_manager.end_turn()
	await wait_seconds(0.1)
	
	assert_eq(stage_manager.get_current_stage(), 2, "Should transition to Liberation at turn 60")

func test_processing_turn_flag():
	assert_false(game_manager.is_processing_turn, "Should not be processing initially")
	
	# Directly test the flag during processing would require async, 
	# but we can test it prevents double calls
	game_manager.is_processing_turn = true
	var before_turn = game_manager.get_current_turn()
	game_manager.end_turn()
	assert_eq(game_manager.get_current_turn(), before_turn, "Should not advance turn while processing")
