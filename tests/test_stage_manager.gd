extends GutTest

var stage_manager

func before_each():
	stage_manager = load("res://scripts/stage_manager.gd").new()
	add_child_autofree(stage_manager)

func test_initial_stage_is_genesis():
	var StageEnum = load("res://scripts/stage_manager.gd").Stage
	assert_eq(stage_manager.get_current_stage(), StageEnum.GENESIS, "Initial stage should be GENESIS")

func test_stage_change():
	var StageEnum = load("res://scripts/stage_manager.gd").Stage
	stage_manager.change_stage(StageEnum.COLONIAL)
	assert_eq(stage_manager.get_current_stage(), StageEnum.COLONIAL, "Stage should change to COLONIAL")

func test_stage_change_signal():
	var StageEnum = load("res://scripts/stage_manager.gd").Stage
	watch_signals(stage_manager)
	stage_manager.change_stage(StageEnum.LIBERATION)
	assert_signal_emitted(stage_manager, "stage_changed")

func test_get_stage_name():
	assert_eq(stage_manager.get_stage_name(), "GENESIS", "Stage name should be GENESIS")
