extends GutTest

var tutorial_system_script = preload("res://scripts/tutorial_system.gd")
var tutorial_system

func before_each():
	tutorial_system = tutorial_system_script.new()
	add_child_autofree(tutorial_system)

func test_tutorial_system_initializes():
	assert_not_null(tutorial_system, "Tutorial system should initialize")

func test_has_tutorial_data():
	assert_gt(tutorial_system.tutorial_data.size(), 0, "Should have tutorial data")

func test_game_start_tutorial_exists():
	assert_true(tutorial_system.tutorial_data.has("game_start"), "Should have game start tutorial")

func test_genesis_tutorials_exist():
	assert_true(tutorial_system.tutorial_data.has("genesis_intro"), "Should have genesis intro")
	assert_true(tutorial_system.tutorial_data.has("resources_basics"), "Should have resources tutorial")
	assert_true(tutorial_system.tutorial_data.has("cultural_identity"), "Should have identity tutorial")
	assert_true(tutorial_system.tutorial_data.has("actions_system"), "Should have actions tutorial")

func test_colonial_tutorials_exist():
	assert_true(tutorial_system.tutorial_data.has("colonial_intro"), "Should have colonial intro")
	assert_true(tutorial_system.tutorial_data.has("suppression_mechanics"), "Should have suppression tutorial")
	assert_true(tutorial_system.tutorial_data.has("secret_practices"), "Should have secret practices tutorial")

func test_liberation_tutorials_exist():
	assert_true(tutorial_system.tutorial_data.has("liberation_intro"), "Should have liberation intro")
	assert_true(tutorial_system.tutorial_data.has("military_path"), "Should have military path tutorial")
	assert_true(tutorial_system.tutorial_data.has("cultural_path"), "Should have cultural path tutorial")
	assert_true(tutorial_system.tutorial_data.has("diplomatic_system"), "Should have diplomatic tutorial")
	assert_true(tutorial_system.tutorial_data.has("victory_conditions"), "Should have victory tutorial")

func test_tutorial_has_required_fields():
	var tutorial = tutorial_system.get_tutorial("game_start")
	assert_true(tutorial.has("id"), "Tutorial should have id")
	assert_true(tutorial.has("title"), "Tutorial should have title")
	assert_true(tutorial.has("content"), "Tutorial should have content")
	assert_true(tutorial.has("stage"), "Tutorial should have stage")

func test_show_tutorial_emits_signal():
	watch_signals(tutorial_system)
	tutorial_system.show_tutorial("game_start")
	assert_signal_emitted(tutorial_system, "tutorial_shown", "Should emit tutorial_shown")

func test_complete_tutorial_adds_to_completed():
	tutorial_system.complete_tutorial("game_start")
	assert_true(tutorial_system.is_tutorial_completed("game_start"), "Should mark tutorial as completed")

func test_complete_tutorial_emits_signal():
	watch_signals(tutorial_system)
	tutorial_system.complete_tutorial("game_start")
	assert_signal_emitted(tutorial_system, "tutorial_completed", "Should emit tutorial_completed")

func test_show_once_tutorials_dont_repeat():
	tutorial_system.show_tutorial("game_start")
	tutorial_system.complete_tutorial("game_start")
	
	watch_signals(tutorial_system)
	tutorial_system.show_tutorial("game_start")
	assert_signal_not_emitted(tutorial_system, "tutorial_shown", "Should not show completed show_once tutorial")

func test_get_tutorials_for_stage():
	var genesis_tutorials = tutorial_system.get_tutorials_for_stage(0)
	assert_gt(genesis_tutorials.size(), 0, "Should have genesis tutorials")
	
	for tutorial in genesis_tutorials:
		assert_eq(tutorial.stage, 0, "All tutorials should be for genesis stage")

func test_disable_tutorials():
	tutorial_system.set_tutorials_enabled(false)
	watch_signals(tutorial_system)
	tutorial_system.show_tutorial("game_start")
	assert_signal_not_emitted(tutorial_system, "tutorial_shown", "Should not show tutorials when disabled")

func test_reset_tutorials():
	tutorial_system.complete_tutorial("game_start")
	tutorial_system.complete_tutorial("genesis_intro")
	
	tutorial_system.reset_tutorials()
	assert_false(tutorial_system.is_tutorial_completed("game_start"), "Should clear completed tutorials")
	assert_false(tutorial_system.is_tutorial_completed("genesis_intro"), "Should clear completed tutorials")

func test_save_and_load_state():
	tutorial_system.complete_tutorial("game_start")
	tutorial_system.complete_tutorial("genesis_intro")
	tutorial_system.set_tutorials_enabled(false)
	
	var state = tutorial_system.save_state()
	
	var new_tutorial_system = tutorial_system_script.new()
	add_child_autofree(new_tutorial_system)
	new_tutorial_system.load_state(state)
	
	assert_true(new_tutorial_system.is_tutorial_completed("game_start"), "Should restore completed tutorials")
	assert_true(new_tutorial_system.is_tutorial_completed("genesis_intro"), "Should restore completed tutorials")
	assert_false(new_tutorial_system.tutorials_enabled, "Should restore enabled state")

func test_show_stage_tutorials():
	watch_signals(tutorial_system)
	tutorial_system.show_stage_tutorials(0)
	assert_signal_emitted(tutorial_system, "tutorial_shown", "Should emit signal for stage tutorials")

func test_tutorial_content_is_descriptive():
	var tutorial = tutorial_system.get_tutorial("game_start")
	assert_gt(tutorial.content.length(), 50, "Tutorial content should be substantial")

func test_all_tutorials_have_unique_ids():
	var tutorial_ids = []
	for tutorial_id in tutorial_system.tutorial_data:
		assert_false(tutorial_ids.has(tutorial_id), "Tutorial IDs should be unique")
		tutorial_ids.append(tutorial_id)
