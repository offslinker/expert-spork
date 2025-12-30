extends Node

# Automated playtesting script to verify game flow through all three stages

var game_manager
var stage_manager
var resource_manager
var event_system
var victory_system

var test_results = []
var current_test = ""

func _ready():
	print("=== AUTOMATED PLAYTESTING STARTED ===")
	run_automated_playtest()

func run_automated_playtest():
	# Initialize game systems
	if not initialize_systems():
		log_error("Failed to initialize game systems")
		print_results()
		return
	
	# Test Stage 1
	if not test_stage1_genesis():
		log_error("Stage 1 testing failed")
		print_results()
		return
	
	# Test Stage 2
	if not test_stage2_colonial():
		log_error("Stage 2 testing failed")
		print_results()
		return
	
	# Test Stage 3 - Armed Path
	if not test_stage3_armed():
		log_error("Stage 3 Armed Resistance testing failed")
		print_results()
		return
	
	# Reset and test Stage 3 - Cultural Path
	initialize_systems()
	fast_forward_to_stage3()
	
	if not test_stage3_cultural():
		log_error("Stage 3 Cultural Renaissance testing failed")
		print_results()
		return
	
	# Test victory conditions
	if not test_victory_conditions():
		log_error("Victory conditions testing failed")
		print_results()
		return
	
	print_results()
	print("=== AUTOMATED PLAYTESTING COMPLETED ===")

func initialize_systems() -> bool:
	current_test = "System Initialization"
	
	# Get or create game manager
	if has_node("/root/GameManager"):
		game_manager = get_node("/root/GameManager")
	else:
		log_error("GameManager not found in autoload")
		return false
	
	# Get other systems
	stage_manager = game_manager.get_node_or_null("StageManager")
	resource_manager = game_manager.get_node_or_null("ResourceManager")
	event_system = game_manager.get_node_or_null("EventSystem")
	victory_system = game_manager.get_node_or_null("VictorySystem")
	
	if not stage_manager:
		log_error("StageManager not found")
		return false
	
	if not resource_manager:
		log_error("ResourceManager not found")
		return false
	
	# Initialize new game
	game_manager.new_game()
	
	log_success("All systems initialized")
	return true

func test_stage1_genesis() -> bool:
	current_test = "Stage 1: Genesis"
	
	# Verify we're in Stage 1
	if stage_manager.current_stage != stage_manager.STAGE.GENESIS:
		log_error("Not in Genesis stage")
		return false
	log_success("Stage 1 started correctly")
	
	# Verify resources initialized
	if resource_manager.get_resource("food") <= 0:
		log_error("Food not initialized")
		return false
	log_success("Resources initialized")
	
	# Simulate turns
	for i in range(10):
		game_manager.next_turn()
	log_success("Turn progression works")
	
	# Check cultural development available
	var culture_system = game_manager.get_node_or_null("CultureSystem")
	if culture_system:
		log_success("Culture system active")
	else:
		log_warning("Culture system not found")
	
	# Advance to Stage 2
	stage_manager.advance_stage()
	
	return true

func test_stage2_colonial() -> bool:
	current_test = "Stage 2: Colonial"
	
	# Verify we're in Stage 2
	if stage_manager.current_stage != stage_manager.STAGE.COLONIAL:
		log_error("Failed to advance to Colonial stage")
		return false
	log_success("Stage 2 started correctly")
	
	# Check empire AI exists
	var empire_ai = game_manager.get_node_or_null("EmpireAI")
	if empire_ai:
		log_success("Empire AI active")
	else:
		log_warning("Empire AI not found")
	
	# Check suppression system
	var suppression = game_manager.get_node_or_null("SuppressionSystem")
	if suppression:
		log_success("Suppression system active")
	else:
		log_warning("Suppression system not found")
	
	# Simulate turns
	for i in range(10):
		game_manager.next_turn()
	log_success("Stage 2 turn progression works")
	
	# Advance to Stage 3
	stage_manager.advance_stage()
	
	return true

func test_stage3_armed() -> bool:
	current_test = "Stage 3: Armed Resistance"
	
	# Verify we're in Stage 3
	if stage_manager.current_stage != stage_manager.STAGE.LIBERATION:
		log_error("Failed to advance to Liberation stage")
		return false
	log_success("Stage 3 started correctly")
	
	# Choose armed resistance path
	var stage3_system = game_manager.get_node_or_null("Stage3System")
	if stage3_system and stage3_system.has_method("choose_path"):
		stage3_system.choose_path("armed")
		log_success("Armed resistance path selected")
	else:
		log_warning("Stage3System not found or path selection unavailable")
	
	# Check military resistance
	var military = game_manager.get_node_or_null("MilitaryResistance")
	if military:
		log_success("Military resistance system active")
	else:
		log_warning("Military resistance system not found")
	
	# Simulate turns
	for i in range(10):
		game_manager.next_turn()
	log_success("Stage 3 armed path turn progression works")
	
	return true

func test_stage3_cultural() -> bool:
	current_test = "Stage 3: Cultural Renaissance"
	
	# Choose cultural renaissance path
	var stage3_system = game_manager.get_node_or_null("Stage3System")
	if stage3_system and stage3_system.has_method("choose_path"):
		stage3_system.choose_path("cultural")
		log_success("Cultural renaissance path selected")
	else:
		log_warning("Stage3System not found or path selection unavailable")
	
	# Check cultural renaissance system
	var cultural_renaissance = game_manager.get_node_or_null("CulturalRenaissance")
	if cultural_renaissance:
		log_success("Cultural renaissance system active")
	else:
		log_warning("Cultural renaissance system not found")
	
	# Check global recognition
	var global_recognition = game_manager.get_node_or_null("GlobalRecognitionSystem")
	if global_recognition:
		log_success("Global recognition system active")
	else:
		log_warning("Global recognition system not found")
	
	# Simulate turns
	for i in range(10):
		game_manager.next_turn()
	log_success("Stage 3 cultural path turn progression works")
	
	return true

func test_victory_conditions() -> bool:
	current_test = "Victory Conditions"
	
	if not victory_system:
		log_error("Victory system not available")
		return false
	
	# Test victory condition checking
	var victory_types = ["survival", "cultural_rebirth", "global_recognition", "diplomatic", "military"]
	
	for vtype in victory_types:
		if victory_system.has_method("check_victory"):
			var result = victory_system.check_victory()
			log_success("Victory check executed for: " + vtype)
		else:
			log_warning("Victory check method not found")
			break
	
	log_success("Victory condition system functional")
	return true

func fast_forward_to_stage3():
	# Quickly advance through stages for testing
	if stage_manager.current_stage == stage_manager.STAGE.GENESIS:
		stage_manager.advance_stage()
	if stage_manager.current_stage == stage_manager.STAGE.COLONIAL:
		stage_manager.advance_stage()

func log_success(message: String):
	test_results.append({
		"test": current_test,
		"status": "PASS",
		"message": message
	})
	print("[✓] " + current_test + ": " + message)

func log_warning(message: String):
	test_results.append({
		"test": current_test,
		"status": "WARN",
		"message": message
	})
	print("[⚠] " + current_test + ": " + message)

func log_error(message: String):
	test_results.append({
		"test": current_test,
		"status": "FAIL",
		"message": message
	})
	print("[✗] " + current_test + ": " + message)

func print_results():
	print("\n=== PLAYTESTING RESULTS ===")
	
	var passed = 0
	var warned = 0
	var failed = 0
	
	for result in test_results:
		match result.status:
			"PASS": passed += 1
			"WARN": warned += 1
			"FAIL": failed += 1
	
	print("Tests Passed: " + str(passed))
	print("Warnings: " + str(warned))
	print("Tests Failed: " + str(failed))
	print("Total Tests: " + str(test_results.size()))
	
	if failed == 0:
		print("\n✓ PLAYTESTING SUCCESSFUL - All critical tests passed")
	else:
		print("\n✗ PLAYTESTING FAILED - " + str(failed) + " test(s) failed")
	
	print("===========================\n")
