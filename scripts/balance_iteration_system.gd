extends Node

# Comprehensive Balance Iteration System
# Tracks gameplay metrics and suggests balance adjustments across all stages

var metrics = {
	"overall": {
		"total_games_played": 0,
		"total_victories": 0,
		"total_defeats": 0,
		"average_playtime_minutes": 0.0,
		"games_by_path": {
			"armed_resistance": 0,
			"cultural_renaissance": 0,
			"hybrid": 0
		},
		"victories_by_path": {
			"armed_resistance": 0,
			"cultural_renaissance": 0,
			"hybrid": 0
		}
	},
	"stage1": {
		"average_duration_turns": 0,
		"average_resources_at_end": {},
		"development_paths_chosen": {},
		"traits_selected": {}
	},
	"stage2": {
		"average_duration_turns": 0,
		"suppression_events_triggered": 0,
		"resistance_movements_formed": 0,
		"cultural_preservation_rate": 0.0,
		"collaboration_rate": 0.0
	},
	"stage3": {
		"path_selection": {},
		"average_turns_to_completion": {},
		"common_failure_points": {},
		"resource_bottlenecks": []
	}
}

var balance_issues = []
var suggestions = []
var playtest_sessions = []
var current_session = null

signal balance_issue_detected(issue: Dictionary)
signal balance_metrics_updated()
signal playtest_session_started(session_id: String)
signal playtest_session_ended(session_id: String, results: Dictionary)

func _ready():
	print("Comprehensive Balance Iteration System Initialized")

# Start a new playtest session
func start_playtest_session() -> String:
	var session_id = "playtest_" + str(Time.get_ticks_msec())
	
	current_session = {
		"id": session_id,
		"start_time": Time.get_ticks_msec(),
		"stage_data": {},
		"events_triggered": [],
		"choices_made": [],
		"resource_history": [],
		"victory_achieved": false,
		"failure_reason": "",
		"completion_time": 0
	}
	
	playtest_sessions.append(current_session)
	emit_signal("playtest_session_started", session_id)
	
	print("Playtest session started: ", session_id)
	return session_id

# Record stage completion
func record_stage_completion(stage: int, data: Dictionary):
	if not current_session:
		return
	
	current_session.stage_data["stage_" + str(stage)] = data.duplicate()
	
	# Update metrics
	match stage:
		1:
			_update_stage1_metrics(data)
		2:
			_update_stage2_metrics(data)
		3:
			_update_stage3_metrics(data)

# Record a choice made during gameplay
func record_choice(choice_id: String, context: Dictionary):
	if not current_session:
		return
	
	current_session.choices_made.append({
		"choice_id": choice_id,
		"context": context.duplicate(),
		"timestamp": Time.get_ticks_msec()
	})

# Record event triggered
func record_event(event_id: String, event_data: Dictionary):
	if not current_session:
		return
	
	current_session.events_triggered.append({
		"event_id": event_id,
		"data": event_data.duplicate(),
		"timestamp": Time.get_ticks_msec()
	})

# Record resource snapshot
func record_resources(resources: Dictionary):
	if not current_session:
		return
	
	current_session.resource_history.append({
		"resources": resources.duplicate(),
		"timestamp": Time.get_ticks_msec()
	})

# End playtest session
func end_playtest_session(victory: bool, failure_reason: String = ""):
	if not current_session:
		return
	
	current_session.victory_achieved = victory
	current_session.failure_reason = failure_reason
	current_session.completion_time = Time.get_ticks_msec() - current_session.start_time
	
	# Update overall metrics
	metrics.overall.total_games_played += 1
	if victory:
		metrics.overall.total_victories += 1
	else:
		metrics.overall.total_defeats += 1
	
	# Update average playtime
	var playtime_minutes = current_session.completion_time / 60000.0
	var prev_avg = metrics.overall.average_playtime_minutes
	var count = metrics.overall.total_games_played
	metrics.overall.average_playtime_minutes = (prev_avg * (count - 1) + playtime_minutes) / count
	
	# Analyze session for balance issues
	_analyze_session_balance()
	
	emit_signal("playtest_session_ended", current_session.id, current_session.duplicate())
	emit_signal("balance_metrics_updated")
	
	print("Playtest session ended: ", current_session.id, " (Victory: ", victory, ")")
	
	current_session = null

func _update_stage1_metrics(data: Dictionary):
	var duration = data.get("duration_turns", 0)
	var prev_avg = metrics.stage1.average_duration_turns
	var count = metrics.overall.total_games_played
	metrics.stage1.average_duration_turns = (prev_avg * max(count - 1, 0) + duration) / max(count, 1)
	
	# Track development paths
	var dev_path = data.get("development_path", "")
	if dev_path != "":
		metrics.stage1.development_paths_chosen[dev_path] = \
			metrics.stage1.development_paths_chosen.get(dev_path, 0) + 1
	
	# Track traits
	var traits = data.get("traits_selected", [])
	for trait_name in traits:
		metrics.stage1.traits_selected[trait_name] = \
			metrics.stage1.traits_selected.get(trait_name, 0) + 1

func _update_stage2_metrics(data: Dictionary):
	var duration = data.get("duration_turns", 0)
	var prev_avg = metrics.stage2.average_duration_turns
	var count = metrics.overall.total_games_played
	metrics.stage2.average_duration_turns = (prev_avg * max(count - 1, 0) + duration) / max(count, 1)
	
	metrics.stage2.suppression_events_triggered += data.get("suppression_events", 0)
	metrics.stage2.resistance_movements_formed += data.get("resistance_movements", 0)
	
	var preservation = data.get("cultural_preservation_final", 0.0)
	var prev_pres = metrics.stage2.cultural_preservation_rate
	metrics.stage2.cultural_preservation_rate = (prev_pres * max(count - 1, 0) + preservation) / max(count, 1)

func _update_stage3_metrics(data: Dictionary):
	var path = data.get("path_chosen", "unknown")
	
	# Track path selection
	metrics.stage3.path_selection[path] = \
		metrics.stage3.path_selection.get(path, 0) + 1
	
	# Track completion time
	var turns = data.get("turns_to_completion", 0)
	if not metrics.stage3.average_turns_to_completion.has(path):
		metrics.stage3.average_turns_to_completion[path] = turns
	else:
		var prev_avg = metrics.stage3.average_turns_to_completion[path]
		var count = metrics.stage3.path_selection[path]
		metrics.stage3.average_turns_to_completion[path] = \
			(prev_avg * (count - 1) + turns) / count
	
	# Track failure points
	if data.has("failure_point"):
		var failure = data.failure_point
		if not metrics.stage3.common_failure_points.has(failure):
			metrics.stage3.common_failure_points[failure] = 0
		metrics.stage3.common_failure_points[failure] += 1

func _analyze_session_balance():
	if not current_session:
		return
	
	# Check for resource bottlenecks
	_check_resource_bottlenecks()
	
	# Check stage progression pacing
	_check_stage_pacing()
	
	# Check victory/defeat balance
	_check_overall_balance()
	
	# Check path balance
	_check_path_balance()

func _check_resource_bottlenecks():
	if current_session.resource_history.size() < 5:
		return
	
	# Analyze resource trends
	var critical_count = {"food": 0, "morale": 0, "education": 0}
	
	for snapshot in current_session.resource_history:
		var resources = snapshot.resources
		for resource in critical_count.keys():
			if resources.get(resource, 50) < 20:
				critical_count[resource] += 1
	
	# If any resource was critical for >60% of game
	for resource in critical_count.keys():
		var critical_rate = float(critical_count[resource]) / current_session.resource_history.size()
		if critical_rate > 0.6:
			var issue = {
				"stage": "Overall",
				"type": "Resource Bottleneck",
				"severity": "HIGH",
				"description": "%s was critically low for %.0f%% of gameplay" % [resource, critical_rate * 100],
				"suggestion": "Increase %s generation or reduce consumption" % resource
			}
			balance_issues.append(issue)
			suggestions.append(issue.suggestion)
			emit_signal("balance_issue_detected", issue)

func _check_stage_pacing():
	# Check if stages feel too long or too short
	if metrics.stage1.average_duration_turns > 15:
		var issue = {
			"stage": "Stage 1",
			"type": "Pacing",
			"severity": "MEDIUM",
			"description": "Stage 1 averaging %.1f turns - may feel too long" % metrics.stage1.average_duration_turns,
			"suggestion": "Consider reducing Stage 1 duration or adding more mid-stage events"
		}
		balance_issues.append(issue)
		suggestions.append(issue.suggestion)
	
	if metrics.stage2.average_duration_turns < 8:
		var issue = {
			"stage": "Stage 2",
			"type": "Pacing",
			"severity": "MEDIUM",
			"description": "Stage 2 averaging %.1f turns - may feel too short" % metrics.stage2.average_duration_turns,
			"suggestion": "Consider extending Stage 2 or adding more colonial events"
		}
		balance_issues.append(issue)
		suggestions.append(issue.suggestion)

func _check_overall_balance():
	if metrics.overall.total_games_played > 10:
		var victory_rate = float(metrics.overall.total_victories) / metrics.overall.total_games_played
		
		if victory_rate < 0.3:
			var issue = {
				"stage": "Overall",
				"type": "Difficulty",
				"severity": "CRITICAL",
				"description": "Victory rate too low (%.1f%%)" % (victory_rate * 100),
				"suggestion": "Game is too difficult - reduce challenge or provide more player tools"
			}
			balance_issues.append(issue)
			suggestions.append(issue.suggestion)
			emit_signal("balance_issue_detected", issue)
		
		elif victory_rate > 0.8:
			var issue = {
				"stage": "Overall",
				"type": "Difficulty",
				"severity": "HIGH",
				"description": "Victory rate too high (%.1f%%)" % (victory_rate * 100),
				"suggestion": "Game may be too easy - increase challenge"
			}
			balance_issues.append(issue)
			suggestions.append(issue.suggestion)
			emit_signal("balance_issue_detected", issue)

func _check_path_balance():
	if metrics.stage3.path_selection.size() < 2:
		return
	
	# Check if one path is overwhelmingly chosen
	var total_paths = 0
	for count in metrics.stage3.path_selection.values():
		total_paths += count
	
	for path in metrics.stage3.path_selection.keys():
		var selection_rate = float(metrics.stage3.path_selection[path]) / total_paths
		
		if selection_rate > 0.75:
			var issue = {
				"stage": "Stage 3",
				"type": "Path Balance",
				"severity": "MEDIUM",
				"description": "%s path chosen %.0f%% of the time" % [path, selection_rate * 100],
				"suggestion": "Other paths may be underpowered or unappealing - review incentives"
			}
			balance_issues.append(issue)
			suggestions.append(issue.suggestion)

func get_metrics() -> Dictionary:
	return metrics.duplicate(true)

func get_balance_issues() -> Array:
	return balance_issues.duplicate()

func get_suggestions() -> Array:
	return suggestions.duplicate()

func generate_balance_report() -> String:
	var report = "=== COMPREHENSIVE BALANCE ITERATION REPORT ===\n\n"
	
	# Overall metrics
	report += "--- OVERALL METRICS ---\n"
	report += "Games Played: %d\n" % metrics.overall.total_games_played
	report += "Victories: %d (%.1f%%)\n" % [
		metrics.overall.total_victories,
		(float(metrics.overall.total_victories) / max(metrics.overall.total_games_played, 1)) * 100
	]
	report += "Defeats: %d (%.1f%%)\n" % [
		metrics.overall.total_defeats,
		(float(metrics.overall.total_defeats) / max(metrics.overall.total_games_played, 1)) * 100
	]
	report += "Average Playtime: %.1f minutes\n\n" % metrics.overall.average_playtime_minutes
	
	# Stage 1 metrics
	report += "--- STAGE 1: GENESIS ---\n"
	report += "Average Duration: %.1f turns\n" % metrics.stage1.average_duration_turns
	if metrics.stage1.development_paths_chosen.size() > 0:
		report += "Development Paths:\n"
		for path in metrics.stage1.development_paths_chosen.keys():
			report += "  - %s: %d times\n" % [path, metrics.stage1.development_paths_chosen[path]]
	report += "\n"
	
	# Stage 2 metrics
	report += "--- STAGE 2: COLONIAL ---\n"
	report += "Average Duration: %.1f turns\n" % metrics.stage2.average_duration_turns
	report += "Suppression Events: %d\n" % metrics.stage2.suppression_events_triggered
	report += "Resistance Movements: %d\n" % metrics.stage2.resistance_movements_formed
	report += "Avg Cultural Preservation: %.1f%%\n\n" % (metrics.stage2.cultural_preservation_rate * 100)
	
	# Stage 3 metrics
	report += "--- STAGE 3: LIBERATION ---\n"
	if metrics.stage3.path_selection.size() > 0:
		report += "Path Selection:\n"
		for path in metrics.stage3.path_selection.keys():
			var count = metrics.stage3.path_selection[path]
			var avg_turns = metrics.stage3.average_turns_to_completion.get(path, 0)
			report += "  - %s: %d times (avg %.1f turns)\n" % [path, count, avg_turns]
	report += "\n"
	
	# Balance issues
	if balance_issues.is_empty():
		report += "--- NO BALANCE ISSUES DETECTED ---\n"
	else:
		report += "--- BALANCE ISSUES (%d) ---\n" % balance_issues.size()
		for issue in balance_issues:
			report += "\n[%s] %s - %s\n" % [issue.severity, issue.stage, issue.type]
			report += "  Issue: %s\n" % issue.description
			report += "  Suggestion: %s\n" % issue.suggestion
	
	# Recommendations
	report += "\n--- RECOMMENDATIONS ---\n"
	if suggestions.is_empty():
		report += "No specific recommendations at this time\n"
	else:
		for i in range(suggestions.size()):
			report += "%d. %s\n" % [i + 1, suggestions[i]]
	
	report += "\n=============================================\n"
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

func reset_metrics():
	metrics = {
		"overall": {
			"total_games_played": 0,
			"total_victories": 0,
			"total_defeats": 0,
			"average_playtime_minutes": 0.0,
			"games_by_path": {},
			"victories_by_path": {}
		},
		"stage1": {
			"average_duration_turns": 0,
			"average_resources_at_end": {},
			"development_paths_chosen": {},
			"traits_selected": {}
		},
		"stage2": {
			"average_duration_turns": 0,
			"suppression_events_triggered": 0,
			"resistance_movements_formed": 0,
			"cultural_preservation_rate": 0.0,
			"collaboration_rate": 0.0
		},
		"stage3": {
			"path_selection": {},
			"average_turns_to_completion": {},
			"common_failure_points": {},
			"resource_bottlenecks": []
		}
	}
	balance_issues.clear()
	suggestions.clear()
	playtest_sessions.clear()
	print("Balance metrics reset")

# Get playtest sessions for analysis
func get_playtest_sessions() -> Array:
	return playtest_sessions.duplicate()

# Get specific session data
func get_session(session_id: String) -> Dictionary:
	for session in playtest_sessions:
		if session.id == session_id:
			return session.duplicate()
	return {}

