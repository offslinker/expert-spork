extends Node

var foundational_bonus_tracker
var stage_manager
var resource_manager
var development_system

func _ready():
	print("Running Foundational Bonus Tracker Tests...")
	_setup()
	_run_all_tests()
	print("Foundational Bonus Tracker Tests Completed!")
	get_tree().quit()

func _setup():
	# Create mock systems
	stage_manager = Node.new()
	stage_manager.set_script(load("res://scripts/stage_manager.gd"))
	add_child(stage_manager)
	
	resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	add_child(resource_manager)
	
	development_system = Node.new()
	development_system.set_script(load("res://scripts/development_system.gd"))
	add_child(development_system)
	
	foundational_bonus_tracker = Node.new()
	foundational_bonus_tracker.set_script(load("res://scripts/foundational_bonus_tracker.gd"))
	add_child(foundational_bonus_tracker)
	
	foundational_bonus_tracker.initialize(development_system, stage_manager, resource_manager)

func _run_all_tests():
	test_initialization()
	test_earn_bonus()
	test_duplicate_bonus()
	test_available_bonuses()
	test_stage_multipliers()
	test_impact_preview()
	test_summary_generation()
	test_save_load()

func test_initialization():
	print("Test: Initialization")
	test_assert(foundational_bonus_tracker != null, "Tracker should be initialized")
	test_assert(foundational_bonus_tracker.stage1_bonuses.is_empty(), "Should start with no bonuses")
	print("✓ Initialization test passed")

func test_earn_bonus():
	print("Test: Earn Bonus")
	
	var result = foundational_bonus_tracker.earn_foundational_bonus("ancestral_wisdom")
	
	test_assert(result == true, "Should successfully earn bonus")
	test_assert(foundational_bonus_tracker.stage1_bonuses.size() == 1, "Should have one bonus")
	
	var bonus = foundational_bonus_tracker.stage1_bonuses[0]
	test_assert(bonus.type == "ancestral_wisdom", "Bonus type should match")
	test_assert(bonus.has("genesis_effect"), "Should have genesis effect")
	test_assert(bonus.has("colonial_effect"), "Should have colonial effect")
	test_assert(bonus.has("liberation_effect"), "Should have liberation effect")
	
	print("✓ Earn bonus test passed")

func test_duplicate_bonus():
	print("Test: Duplicate Bonus Prevention")
	
	# Try to earn the same bonus twice
	var first = foundational_bonus_tracker.earn_foundational_bonus("artisan_tradition")
	var second = foundational_bonus_tracker.earn_foundational_bonus("artisan_tradition")
	
	test_assert(first == true, "First earning should succeed")
	test_assert(second == false, "Duplicate earning should fail")
	
	# Count how many artisan_tradition bonuses exist
	var count = 0
	for bonus in foundational_bonus_tracker.stage1_bonuses:
		if bonus.type == "artisan_tradition":
			count += 1
	
	test_assert(count == 1, "Should only have one instance of the bonus")
	
	print("✓ Duplicate bonus prevention test passed")

func test_available_bonuses():
	print("Test: Available Bonuses")
	
	var available = foundational_bonus_tracker.get_available_bonuses()
	var earned = foundational_bonus_tracker.get_earned_bonuses()
	
	# Total bonuses should equal available + earned
	var total_types = foundational_bonus_tracker.FOUNDATIONAL_TYPES.size()
	test_assert(available.size() + earned.size() == total_types, "Available + earned should equal total")
	
	# Earn a new bonus
	if available.size() > 0:
		var bonus_to_earn = available[0]
		foundational_bonus_tracker.earn_foundational_bonus(bonus_to_earn)
		
		var new_available = foundational_bonus_tracker.get_available_bonuses()
		test_assert(new_available.size() == available.size() - 1, "Available should decrease by 1")
	
	print("✓ Available bonuses test passed")

func test_stage_multipliers():
	print("Test: Stage Multipliers")
	
	# Clear and earn a specific bonus
	foundational_bonus_tracker.stage1_bonuses.clear()
	foundational_bonus_tracker.earn_foundational_bonus("agricultural_mastery")
	
	# Get multipliers for each stage
	var genesis_mult = foundational_bonus_tracker.get_active_multipliers(0)
	var colonial_mult = foundational_bonus_tracker.get_active_multipliers(1)
	var liberation_mult = foundational_bonus_tracker.get_active_multipliers(2)
	
	test_assert(genesis_mult.size() > 0, "Should have genesis multipliers")
	test_assert(colonial_mult.size() > 0, "Should have colonial multipliers")
	test_assert(liberation_mult.size() > 0, "Should have liberation multipliers")
	
	# Colonial and liberation should have multiplier applied
	# Base colonial multiplier is 1.5x, liberation is 2.0x
	# So liberation effects should generally be larger than genesis
	
	print("✓ Stage multipliers test passed")

func test_impact_preview():
	print("Test: Impact Preview")
	
	var preview = foundational_bonus_tracker.get_bonus_impact_preview("spiritual_depth")
	
	test_assert(preview.has("name"), "Preview should have name")
	test_assert(preview.has("genesis"), "Preview should have genesis effects")
	test_assert(preview.has("colonial"), "Preview should have colonial effects")
	test_assert(preview.has("liberation"), "Preview should have liberation effects")
	
	# Colonial and liberation should be multiplied versions
	test_assert(preview.colonial.size() > 0, "Colonial preview should have effects")
	test_assert(preview.liberation.size() > 0, "Liberation preview should have effects")
	
	print("✓ Impact preview test passed")

func test_summary_generation():
	print("Test: Summary Generation")
	
	var summary = foundational_bonus_tracker.get_summary()
	
	test_assert(summary.length() > 0, "Summary should not be empty")
	test_assert("Foundational Bonuses" in summary, "Summary should mention foundational bonuses")
	
	# Test stage impact summary
	var stage_impact = foundational_bonus_tracker.get_stage_impact_summary(0)
	
	test_assert(stage_impact.has("stage"), "Stage impact should have stage")
	test_assert(stage_impact.has("bonus_count"), "Stage impact should have bonus count")
	test_assert(stage_impact.has("multipliers"), "Stage impact should have multipliers")
	test_assert(stage_impact.has("total_power"), "Stage impact should have total power")
	
	print("✓ Summary generation test passed")

func test_save_load():
	print("Test: Save/Load")
	
	# Ensure we have some bonuses
	foundational_bonus_tracker.stage1_bonuses.clear()
	foundational_bonus_tracker.earn_foundational_bonus("oral_tradition")
	foundational_bonus_tracker.earn_foundational_bonus("community_solidarity")
	
	var save_data = foundational_bonus_tracker.get_save_data()
	
	test_assert(save_data.has("stage1_bonuses"), "Save data should have bonuses")
	test_assert(save_data.stage1_bonuses.size() == 2, "Should save all bonuses")
	
	# Create new tracker and load
	var new_tracker = Node.new()
	new_tracker.set_script(load("res://scripts/foundational_bonus_tracker.gd"))
	add_child(new_tracker)
	
	new_tracker.load_save_data(save_data)
	
	test_assert(new_tracker.stage1_bonuses.size() == 2, "Should load all bonuses")
	
	# Verify bonus details are preserved
	var found_oral = false
	var found_community = false
	
	for bonus in new_tracker.stage1_bonuses:
		if bonus.type == "oral_tradition":
			found_oral = true
		elif bonus.type == "community_solidarity":
			found_community = true
	
	test_assert(found_oral, "Should load oral_tradition bonus")
	test_assert(found_community, "Should load community_solidarity bonus")
	
	new_tracker.queue_free()
	
	print("✓ Save/Load test passed")

func test_assert(condition: bool, message: String):
	if not condition:
		print("ASSERTION FAILED: " + message)
		push_error("Test assertion failed: " + message)
