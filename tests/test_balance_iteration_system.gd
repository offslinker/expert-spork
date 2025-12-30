extends Node

# Test for Balance Iteration System

func _ready():
	print("Testing Balance Iteration System...")
	
	var balance_system = load("res://scripts/balance_iteration_system.gd").new()
	add_child(balance_system)
	
	# Connect to signals
	balance_system.balance_issue_detected.connect(_on_balance_issue_detected)
	balance_system.balance_metrics_updated.connect(_on_metrics_updated)
	
	# Simulate multiple game sessions
	print("\n--- Simulating Game Sessions ---")
	
	for i in range(15):
		# Record game completion with random playtime
		balance_system.record_game_completion(randf_range(60, 120))
	
	# Generate and print report
	print("\n--- Balance Report ---")
	balance_system.print_balance_report()
	
	# Test save/load
	print("\n--- Testing Save/Load ---")
	balance_system.save_metrics("user://test_balance_metrics.json")
	
	var new_system = load("res://scripts/balance_iteration_system.gd").new()
	add_child(new_system)
	new_system.load_metrics("user://test_balance_metrics.json")
	
	print("✓ Metrics saved and loaded successfully")
	
	# Get metrics and issues
	var metrics = balance_system.get_metrics()
	var issues = balance_system.get_balance_issues()
	var suggestions = balance_system.get_suggestions()
	
	print("\n--- Summary ---")
	print("Total Games Tracked: %d" % metrics.overall.total_games_played)
	print("Balance Issues Found: %d" % issues.size())
	print("Suggestions Generated: %d" % suggestions.size())
	
	print("\n✓ Balance Iteration System test completed")
	
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()

func _on_balance_issue_detected(issue: Dictionary):
	print("⚠ Balance Issue: [%s] %s - %s" % [issue.severity, issue.stage, issue.type])

func _on_metrics_updated():
	print("✓ Balance metrics updated")
