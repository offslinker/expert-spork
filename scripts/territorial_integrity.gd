extends Node

## Territorial Integrity Maintenance System
## Tracks and maintains territorial control for survival victory condition
## Monitors territory loss, population decline, and border integrity

signal integrity_changed(new_value: float, old_value: float)
signal integrity_threshold_breached(threshold_type: String, current_value: float)
signal core_territory_lost(territory_pos: Vector2i)
signal border_integrity_compromised(border_strength: float)
signal survival_victory_achievable(integrity_status: Dictionary)
signal survival_victory_threatened()

# Integrity thresholds
const INTEGRITY_STABLE = 75.0
const INTEGRITY_THREATENED = 50.0
const INTEGRITY_CRITICAL = 30.0
const INTEGRITY_COLLAPSING = 15.0

# Minimum requirements for survival victory
const MIN_TERRITORIES = 3
const MIN_POPULATION_TOTAL = 200
const MIN_NATIVE_CONTROL_PERCENT = 40.0
const MIN_CORE_TERRITORIES = 2

var current_integrity: float = 100.0
var integrity_history: Array[Dictionary] = []
var core_territories: Array[Vector2i] = []
var last_integrity_status: String = "stable"

# References to other systems
var territory_control
var resource_manager
var stage_manager
var game_manager
var victory_system

func _ready():
	print("Territorial Integrity System initialized")
	await get_tree().process_frame
	
	territory_control = get_node_or_null("../TerritoryControl")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	game_manager = get_node_or_null("../GameManager")
	victory_system = get_node_or_null("../VictorySystem")
	
	if territory_control:
		territory_control.territory_lost.connect(_on_territory_lost)
		territory_control.territory_reclaimed.connect(_on_territory_reclaimed)
		territory_control.loyalty_crisis.connect(_on_loyalty_crisis)
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)

## Calculate current territorial integrity (0-100)
func calculate_integrity() -> float:
	if not territory_control:
		return 100.0
	
	var territories = territory_control.get_all_territories()
	if territories.is_empty():
		return 0.0
	
	var total_score = 0.0
	var max_score = 0.0
	
	for territory in territories:
		var territory_score = 0.0
		max_score += 100.0
		
		# Base score from loyalty
		territory_score += territory.native_loyalty
		
		# Bonus for alignment
		match territory.cultural_alignment:
			territory_control.CulturalAlignment.NATIVE:
				territory_score += 20.0
			territory_control.CulturalAlignment.MIXED:
				territory_score += 5.0
			territory_control.CulturalAlignment.CONTESTED:
				territory_score -= 10.0
			territory_control.CulturalAlignment.COLONIAL:
				territory_score -= 30.0
		
		# Population weight
		var pop_factor = min(territory.population / 100.0, 1.5)
		territory_score *= pop_factor
		
		# Native practices strength
		territory_score *= (territory.native_practices_strength / 100.0)
		
		total_score += max(0.0, territory_score)
	
	var raw_integrity = (total_score / max_score) * 100.0
	
	# Apply border integrity modifier
	var border_modifier = calculate_border_integrity()
	raw_integrity *= (1.0 + border_modifier * 0.2)
	
	# Apply population threshold modifier
	if not check_population_threshold():
		raw_integrity *= 0.7
	
	return clampf(raw_integrity, 0.0, 100.0)

## Get integrity status classification
func get_integrity_status(integrity_value: float = -1.0) -> String:
	var check_value = integrity_value if integrity_value >= 0.0 else current_integrity
	
	if check_value >= INTEGRITY_STABLE:
		return "stable"
	elif check_value >= INTEGRITY_THREATENED:
		return "threatened"
	elif check_value >= INTEGRITY_CRITICAL:
		return "critical"
	else:
		return "collapsing"

## Check if minimum territory requirement is met
func check_minimum_territory_requirement() -> bool:
	if not territory_control:
		return false
	
	var native_territories = territory_control.get_territories_by_alignment(
		territory_control.CulturalAlignment.NATIVE
	)
	
	return native_territories.size() >= MIN_TERRITORIES

## Check if population threshold is met
func check_population_threshold() -> bool:
	if not territory_control:
		return false
	
	var total_native_population = 0
	var native_territories = territory_control.get_territories_by_alignment(
		territory_control.CulturalAlignment.NATIVE
	)
	
	for territory in native_territories:
		total_native_population += territory.population
	
	return total_native_population >= MIN_POPULATION_TOTAL

## Check if player is eligible for survival victory
func check_survival_victory_eligibility() -> bool:
	if not territory_control or not resource_manager:
		return false
	
	# Must meet minimum territory requirement
	if not check_minimum_territory_requirement():
		return false
	
	# Must meet population threshold
	if not check_population_threshold():
		return false
	
	# Must maintain minimum integrity
	var integrity = calculate_integrity()
	if integrity < MIN_NATIVE_CONTROL_PERCENT:
		return false
	
	# Must hold at least some core territories
	var core_held = 0
	for core_pos in core_territories:
		var territory = territory_control.get_territory(core_pos)
		if territory and territory.cultural_alignment == territory_control.CulturalAlignment.NATIVE:
			core_held += 1
	
	if core_territories.size() > 0 and core_held < MIN_CORE_TERRITORIES:
		return false
	
	# Resources should be minimally stable
	var morale = resource_manager.resources.get("morale", 0)
	if morale < 30:
		return false
	
	return true

## Calculate border integrity (0.0-1.0) - higher if territories are contiguous
func calculate_border_integrity() -> float:
	if not territory_control:
		return 0.0
	
	var native_territories = territory_control.get_territories_by_alignment(
		territory_control.CulturalAlignment.NATIVE
	)
	
	if native_territories.size() <= 1:
		return 1.0  # Single territory has perfect integrity
	
	# Count adjacent native territories
	var adjacency_count = 0
	var max_adjacency = native_territories.size() * 4  # Max 4 neighbors per territory
	
	for territory in native_territories:
		var pos = territory.position
		var neighbors = [
			pos + Vector2i(1, 0),
			pos + Vector2i(-1, 0),
			pos + Vector2i(0, 1),
			pos + Vector2i(0, -1)
		]
		
		for neighbor_pos in neighbors:
			var neighbor = territory_control.get_territory(neighbor_pos)
			if neighbor and neighbor.cultural_alignment == territory_control.CulturalAlignment.NATIVE:
				adjacency_count += 1
	
	return float(adjacency_count) / float(max_adjacency)

## Record current integrity for historical tracking
func record_integrity_snapshot(integrity_value: float):
	var current_turn_val = 0
	if game_manager and "current_turn" in game_manager:
		current_turn_val = game_manager.current_turn
	else:
		# Use size of history as turn counter if game_manager not available
		current_turn_val = integrity_history.size()
	
	var snapshot = {
		"turn": current_turn_val,
		"integrity": integrity_value,
		"status": get_integrity_status(integrity_value),
		"native_territories": 0,
		"total_population": 0
	}
	
	if territory_control:
		var summary = territory_control.get_loyalty_summary()
		snapshot.native_territories = summary.native_territories
		snapshot.total_population = summary.total_population
	
	integrity_history.append(snapshot)
	
	# Keep only last 20 snapshots
	if integrity_history.size() > 20:
		integrity_history.pop_front()

## Get rate of integrity decline (positive = declining, negative = improving)
func get_integrity_decline_rate() -> float:
	if integrity_history.size() < 2:
		return 0.0
	
	var recent = integrity_history[integrity_history.size() - 1]
	var older_index = max(0, integrity_history.size() - 5)
	# Ensure we're comparing different snapshots
	if older_index >= integrity_history.size() - 1:
		older_index = 0
	var older = integrity_history[older_index]
	
	var turn_diff = recent.turn - older.turn
	if turn_diff == 0:
		# If turns are the same, use index difference as turns
		turn_diff = (integrity_history.size() - 1) - older_index
		if turn_diff == 0:
			turn_diff = 1  # Minimum 1 turn difference
	
	var integrity_diff = older.integrity - recent.integrity  # Positive = decline
	return integrity_diff / float(turn_diff)

## Identify core territories that are culturally significant
func identify_core_territories() -> Array[Vector2i]:
	if not territory_control:
		return []
	
	var territories = territory_control.get_all_territories()
	var scored_territories = []
	
	for territory in territories:
		var score = 0.0
		
		# Strong native practices = core territory
		score += territory.native_practices_strength
		
		# High population
		score += territory.population * 0.5
		
		# Native loyalty
		score += territory.native_loyalty
		
		scored_territories.append({
			"position": territory.position,
			"score": score,
			"territory": territory
		})
	
	# Sort by score
	scored_territories.sort_custom(func(a, b): return a.score > b.score)
	
	# Take top territories as core (at least 20% of all territories or min 3)
	var core_count = max(3, int(territories.size() * 0.2))
	var cores: Array[Vector2i] = []
	
	for i in range(min(core_count, scored_territories.size())):
		cores.append(scored_territories[i].position)
	
	return cores

## Update integrity and emit signals
func update_integrity():
	var old_integrity = current_integrity
	current_integrity = calculate_integrity()
	
	if abs(current_integrity - old_integrity) > 0.1:
		integrity_changed.emit(current_integrity, old_integrity)
	
	# Check for status changes
	var new_status = get_integrity_status()
	if new_status != last_integrity_status:
		_handle_status_change(new_status, last_integrity_status)
		last_integrity_status = new_status
	
	# Record snapshot
	record_integrity_snapshot(current_integrity)
	
	# Check survival victory eligibility
	if check_survival_victory_eligibility():
		survival_victory_achievable.emit({
			"integrity": current_integrity,
			"status": new_status,
			"territories": territory_control.get_loyalty_summary() if territory_control else {}
		})

func _handle_status_change(new_status: String, old_status: String):
	# Emit threshold breach signals
	match new_status:
		"threatened":
			if old_status == "stable":
				integrity_threshold_breached.emit("threatened", current_integrity)
		"critical":
			integrity_threshold_breached.emit("critical", current_integrity)
			survival_victory_threatened.emit()
		"collapsing":
			integrity_threshold_breached.emit("collapsing", current_integrity)

func _on_turn_ended():
	# Update core territories identification periodically
	if game_manager and game_manager.current_turn % 5 == 0:
		core_territories = identify_core_territories()
	
	# Update integrity
	update_integrity()

func _on_territory_lost(pos: Vector2i):
	# Check if a core territory was lost
	if pos in core_territories:
		core_territory_lost.emit(pos)
	
	# Update integrity immediately
	update_integrity()

func _on_territory_reclaimed(pos: Vector2i):
	# Update integrity immediately
	update_integrity()

func _on_loyalty_crisis(pos: Vector2i, loyalty: float):
	# Check if this affects integrity
	if pos in core_territories and loyalty < 30.0:
		border_integrity_compromised.emit(calculate_border_integrity())

## Get current integrity data for save/load
func get_integrity_data() -> Dictionary:
	return {
		"current_integrity": current_integrity,
		"integrity_history": integrity_history.duplicate(),
		"core_territories": core_territories.duplicate(),
		"last_status": last_integrity_status
	}

## Restore integrity data from save
func set_integrity_data(data: Dictionary):
	current_integrity = data.get("current_integrity", 100.0)
	integrity_history = data.get("integrity_history", [])
	core_territories = data.get("core_territories", [])
	last_integrity_status = data.get("last_status", "stable")

## Get human-readable integrity report
func get_integrity_report() -> String:
	var report = "Territorial Integrity Report\n"
	report += "============================\n\n"
	report += "Current Integrity: %.1f%%\n" % current_integrity
	report += "Status: %s\n" % get_integrity_status().capitalize()
	report += "Border Strength: %.1f%%\n" % (calculate_border_integrity() * 100.0)
	
	if territory_control:
		var summary = territory_control.get_loyalty_summary()
		report += "\nTerritories:\n"
		report += "  Native: %d\n" % summary.native_territories
		report += "  Mixed: %d\n" % summary.mixed_territories
		report += "  Contested: %d\n" % summary.contested_territories
		report += "  Colonial: %d\n" % summary.colonial_territories
		report += "  Total Population: %d\n" % summary.total_population
	
	report += "\nCore Territories: %d identified\n" % core_territories.size()
	
	var decline_rate = get_integrity_decline_rate()
	if decline_rate > 0.5:
		report += "\nWARNING: Integrity declining at %.1f per turn\n" % decline_rate
	elif decline_rate < -0.5:
		report += "\nIntegrity improving at %.1f per turn\n" % abs(decline_rate)
	
	report += "\nSurvival Victory Eligible: %s\n" % ("Yes" if check_survival_victory_eligibility() else "No")
	
	return report
