extends Node

# Comprehensive Balance Iteration System
# Tracks gameplay metrics and suggests balance adjustments

var metrics = {
	"overall": {
		"total_games_played": 0,
		"total_victories": 0,
		"total_defeats": 0,
		"average_playtime_minutes": 0.0
	}
}

var balance_issues = []
var suggestions = []

signal balance_issue_detected(issue: Dictionary)
signal balance_metrics_updated()

func _ready():
	print("Balance Iteration System Initialized")

func record_game_completion(total_playtime: float):
	metrics.overall.total_games_played += 1
	var prev_avg = metrics.overall.average_playtime_minutes
	var count = metrics.overall.total_games_played
	metrics.overall.average_playtime_minutes = (prev_avg * (count - 1) + total_playtime) / count
	
	analyze_overall_balance()
	balance_metrics_updated.emit()

func analyze_overall_balance():
	balance_issues.clear()
	suggestions.clear()
	
	if metrics.overall.total_games_played > 10:
		var victory_rate = float(metrics.overall.total_victories) / metrics.overall.total_games_played
		
		if victory_rate < 0.4:
			var issue = {
				"stage": "Overall",
				"type": "Overall Difficulty",
				"severity": "CRITICAL",
				"description": "Overall victory rate too low (%.1f%%)" % (victory_rate * 100),
				"suggestion": "Game may be too difficult - consider reducing challenge"
			}
			balance_issues.append(issue)
			suggestions.append(issue.suggestion)
			balance_issue_detected.emit(issue)

func get_metrics() -> Dictionary:
	return metrics.duplicate(true)

func get_balance_issues() -> Array:
	return balance_issues.duplicate()

func get_suggestions() -> Array:
	return suggestions.duplicate()

func generate_balance_report() -> String:
	var report = "=== BALANCE ITERATION REPORT ===\n\n"
	report += "GAMES PLAYED: %d\n" % metrics.overall.total_games_played
	report += "VICTORIES: %d\n" % metrics.overall.total_victories
	report += "DEFEATS: %d\n" % metrics.overall.total_defeats
	report += "AVERAGE PLAYTIME: %.1f minutes\n\n" % metrics.overall.average_playtime_minutes
	
	if balance_issues.is_empty():
		report += "--- NO BALANCE ISSUES DETECTED ---\n"
	else:
		report += "--- BALANCE ISSUES (%d) ---\n" % balance_issues.size()
		for issue in balance_issues:
			report += "\n[%s] %s - %s\n" % [issue.severity, issue.stage, issue.type]
			report += "  Issue: %s\n" % issue.description
			report += "  Suggestion: %s\n" % issue.suggestion
	
	report += "\n================================\n"
	return report

func print_balance_report():
	print(generate_balance_report())

func save_metrics(filepath: String = "user://balance_metrics.json"):
	var file = FileAccess.open(filepath, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(metrics, "\t"))
		file.close()
		print("Balance metrics saved to: " + filepath)
	else:
		push_error("Failed to save balance metrics")

func load_metrics(filepath: String = "user://balance_metrics.json"):
	if FileAccess.file_exists(filepath):
		var file = FileAccess.open(filepath, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()
			
			var json = JSON.new()
			var parse_result = json.parse(json_string)
			
			if parse_result == OK:
				metrics = json.data
				print("Balance metrics loaded from: " + filepath)
			else:
				push_error("Failed to parse balance metrics JSON")
		else:
			push_error("Failed to open balance metrics file")
	else:
		print("No saved balance metrics found")
