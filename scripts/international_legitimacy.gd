extends Node

## International Legitimacy System
## Tracks international recognition and legitimacy for diplomatic autonomy victory
## Manages treaty obligations, bilateral relations, and UN membership eligibility

signal legitimacy_changed(new_value: float, old_value: float)
signal legitimacy_threshold_reached(threshold_type: String)
signal recognition_milestone(milestone: String)
signal treaty_signed(treaty_name: String)
signal treaty_violated(treaty_name: String)
signal un_membership_achieved()
signal diplomatic_action_unlocked(action_name: String)

# Legitimacy thresholds
const LEGITIMACY_RECOGNIZED = 75.0
const LEGITIMACY_EMERGING = 50.0
const LEGITIMACY_CONTESTED = 30.0
const LEGITIMACY_UNRECOGNIZED = 15.0

# Minimum requirements for diplomatic autonomy victory
const MIN_LEGITIMACY = 70.0
const MIN_SOVEREIGNTY = 60.0
const MIN_INTERNATIONAL_SUPPORT = 75.0
const MIN_GLOBAL_AWARENESS = 65.0
const MIN_DIPLOMATIC_MISSIONS = 5
const MIN_RECOGNITIONS = 3

# Treaty obligation tracking
class TreatyObligation:
	var name: String
	var compliance_level: float  # 0-100
	var legitimacy_bonus: float
	var signed_turn: int
	
	func _init(p_name: String, p_compliance: float = 100.0):
		name = p_name
		compliance_level = p_compliance
		legitimacy_bonus = p_compliance * 0.1
		signed_turn = 0

# Bilateral relations tracking
class BilateralRelation:
	var nation: String
	var relation_level: float  # 0-100
	var recognition_granted: bool
	
	func _init(p_nation: String, p_level: float = 50.0):
		nation = p_nation
		relation_level = p_level
		recognition_granted = false

var current_legitimacy: float = 0.0
var legitimacy_history: Array[Dictionary] = []
var last_legitimacy_status: String = "unrecognized"

# Tracking systems
var treaties: Dictionary = {}  # treaty_name -> TreatyObligation
var bilateral_relations: Dictionary = {}  # nation_name -> BilateralRelation
var international_incidents: Array[Dictionary] = []
var cultural_achievements: Array[Dictionary] = []
var un_membership_status: bool = false

# References to other systems
var diplomatic_system
var game_manager
var resource_manager
var stage_manager
var victory_system
var territorial_integrity

func _ready():
	print("International Legitimacy System initialized")
	await get_tree().process_frame
	
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	game_manager = get_node_or_null("../GameManager")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	victory_system = get_node_or_null("../VictorySystem")
	territorial_integrity = get_node_or_null("../TerritorialIntegrity")
	
	if diplomatic_system:
		diplomatic_system.international_support_changed.connect(_on_international_support_changed)
		diplomatic_system.recognition_gained.connect(_on_recognition_gained)
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)

## Calculate current international legitimacy (0-100)
func calculate_legitimacy() -> float:
	if not diplomatic_system:
		return 0.0
	
	var base_legitimacy = 0.0
	
	# International support is the primary factor (45% weight)
	base_legitimacy += diplomatic_system.international_support * 0.45
	
	# Global awareness contributes (25% weight)
	base_legitimacy += diplomatic_system.global_awareness * 0.25
	
	# Sovereignty level is crucial (30% weight)
	base_legitimacy += diplomatic_system.sovereignty_level * 0.30
	
	# Number of recognitions (15% weight)
	var recognition_score = min(diplomatic_system.recognized_by.size() * 10.0, 100.0)
	base_legitimacy += recognition_score * 0.15
	
	# Bonus from completed diplomatic missions
	var mission_bonus = min(diplomatic_system.completed_missions_count * 2.0, 15.0)
	base_legitimacy += mission_bonus
	
	# Treaty compliance bonus
	base_legitimacy += calculate_treaty_compliance()
	
	# Cultural diplomacy bonus
	base_legitimacy += get_cultural_diplomacy_bonus()
	
	# Penalty from incidents
	base_legitimacy += get_incident_penalty()
	
	# UN membership bonus
	if un_membership_status:
		base_legitimacy += 10.0
	
	return clampf(base_legitimacy, 0.0, 100.0)

## Get legitimacy status classification
func get_legitimacy_status(legitimacy_value: float = -1.0) -> String:
	var check_value = legitimacy_value if legitimacy_value >= 0.0 else current_legitimacy
	
	if check_value >= LEGITIMACY_RECOGNIZED:
		return "recognized"
	elif check_value >= LEGITIMACY_EMERGING:
		return "emerging"
	elif check_value >= LEGITIMACY_CONTESTED:
		return "contested"
	else:
		return "unrecognized"

## Calculate regional legitimacy (from neighboring nations/region)
func calculate_regional_legitimacy() -> float:
	if not diplomatic_system:
		return 0.0
	
	var regional_support = 0.0
	var regional_count = 0
	
	# Check bilateral relations for regional nations
	for nation in bilateral_relations.keys():
		var relation = bilateral_relations[nation]
		# Assume first 5 nations are regional for simplicity
		if regional_count < 5:
			regional_support += relation.relation_level
			regional_count += 1
	
	if regional_count == 0:
		return 0.0
	
	return regional_support / regional_count

## Calculate global legitimacy (from major powers and international organizations)
func calculate_global_legitimacy() -> float:
	if not diplomatic_system:
		return 0.0
	
	var global_score = diplomatic_system.international_support * 0.6
	global_score += diplomatic_system.global_awareness * 0.4
	
	return clampf(global_score, 0.0, 100.0)

## Check if player is eligible for diplomatic autonomy victory
func check_autonomy_victory_eligibility() -> bool:
	if not diplomatic_system or not resource_manager:
		return false
	
	# Must have minimum legitimacy
	var legitimacy = calculate_legitimacy()
	if legitimacy < MIN_LEGITIMACY:
		return false
	
	# Must have sufficient sovereignty
	if diplomatic_system.sovereignty_level < MIN_SOVEREIGNTY:
		return false
	
	# Must have international support
	if diplomatic_system.international_support < MIN_INTERNATIONAL_SUPPORT:
		return false
	
	# Must have global awareness
	if diplomatic_system.global_awareness < MIN_GLOBAL_AWARENESS:
		return false
	
	# Must have completed enough missions
	if diplomatic_system.completed_missions_count < MIN_DIPLOMATIC_MISSIONS:
		return false
	
	# Must have minimum recognitions
	if diplomatic_system.recognized_by.size() < MIN_RECOGNITIONS:
		return false
	
	# Resources should be stable
	var morale = resource_manager.resources.get("morale", 0)
	if morale < 50:
		return false
	
	return true

## Check eligibility for UN membership
func check_un_membership_eligibility() -> bool:
	if not diplomatic_system:
		return false
	
	var legitimacy = calculate_legitimacy()
	
	return (legitimacy >= 80.0 and 
			diplomatic_system.sovereignty_level >= 85 and
			diplomatic_system.international_support >= 85.0 and
			diplomatic_system.recognized_by.size() >= 5)

## Add a treaty obligation
func add_treaty_obligation(treaty_name: String, compliance: float = 100.0):
	var treaty = TreatyObligation.new(treaty_name, compliance)
	treaty.signed_turn = game_manager.current_turn if game_manager else 0
	treaties[treaty_name] = treaty
	
	treaty_signed.emit(treaty_name)
	print("Signed treaty: ", treaty_name)

## Update treaty compliance
func update_treaty_compliance(treaty_name: String, compliance_change: float):
	if not treaties.has(treaty_name):
		return
	
	var treaty = treaties[treaty_name]
	treaty.compliance_level = clampf(treaty.compliance_level + compliance_change, 0.0, 100.0)
	treaty.legitimacy_bonus = treaty.compliance_level * 0.1
	
	if treaty.compliance_level < 50.0:
		treaty_violated.emit(treaty_name)

## Calculate total treaty compliance bonus
func calculate_treaty_compliance() -> float:
	var total_bonus = 0.0
	
	for treaty in treaties.values():
		total_bonus += treaty.legitimacy_bonus
	
	return min(total_bonus, 10.0)  # Cap at +10

## Set bilateral relation with a nation
func set_bilateral_relation(nation: String, level: float):
	if not bilateral_relations.has(nation):
		bilateral_relations[nation] = BilateralRelation.new(nation, level)
	else:
		bilateral_relations[nation].relation_level = clampf(level, 0.0, 100.0)
	
	# High relations can lead to recognition
	if level >= 70.0 and not bilateral_relations[nation].recognition_granted:
		if diplomatic_system and randf() < 0.4:
			diplomatic_system.add_recognition(nation)
			bilateral_relations[nation].recognition_granted = true

## Get average bilateral relations
func get_average_bilateral_relations() -> float:
	if bilateral_relations.is_empty():
		return 50.0
	
	var total = 0.0
	for relation in bilateral_relations.values():
		total += relation.relation_level
	
	return total / bilateral_relations.size()

## Record an international incident (positive or negative)
func record_incident(incident_type: String, legitimacy_impact: float):
	var incident = {
		"type": incident_type,
		"impact": legitimacy_impact,
		"turn": game_manager.current_turn if game_manager else 0
	}
	international_incidents.append(incident)
	
	# Keep only recent incidents (last 10)
	if international_incidents.size() > 10:
		international_incidents.pop_front()

## Get penalty/bonus from recent incidents
func get_incident_penalty() -> float:
	var total_impact = 0.0
	
	for incident in international_incidents:
		# Recent incidents have more weight
		var age = (game_manager.current_turn if game_manager else 0) - incident.turn
		var weight = max(0.0, 1.0 - (age / 20.0))  # Decay over 20 turns
		total_impact += incident.impact * weight
	
	return clampf(total_impact, -20.0, 20.0)

## Record a cultural achievement for diplomacy
func record_cultural_achievement(achievement_type: String, impact: float):
	var achievement = {
		"type": achievement_type,
		"impact": impact,
		"turn": game_manager.current_turn if game_manager else 0
	}
	cultural_achievements.append(achievement)
	
	# Notify diplomatic system
	if diplomatic_system:
		diplomatic_system.handle_cultural_achievement(achievement_type, impact)
	
	# Keep only recent achievements (last 15)
	if cultural_achievements.size() > 15:
		cultural_achievements.pop_front()

## Get bonus from cultural diplomacy
func get_cultural_diplomacy_bonus() -> float:
	var total_bonus = 0.0
	
	for achievement in cultural_achievements:
		# Recent achievements have more weight
		var age = (game_manager.current_turn if game_manager else 0) - achievement.turn
		var weight = max(0.0, 1.0 - (age / 15.0))  # Decay over 15 turns
		total_bonus += achievement.impact * weight * 0.3
	
	return min(total_bonus, 10.0)  # Cap at +10

## Record legitimacy snapshot for historical tracking
func record_legitimacy_snapshot(legitimacy_value: float):
	var current_turn_val = 0
	if game_manager and "current_turn" in game_manager:
		current_turn_val = game_manager.current_turn
	else:
		# Use size of history as turn counter if game_manager not available
		current_turn_val = legitimacy_history.size()
	
	var snapshot = {
		"turn": current_turn_val,
		"legitimacy": legitimacy_value,
		"status": get_legitimacy_status(legitimacy_value),
		"international_support": diplomatic_system.international_support if diplomatic_system else 0.0,
		"sovereignty": diplomatic_system.sovereignty_level if diplomatic_system else 0
	}
	
	legitimacy_history.append(snapshot)
	
	# Keep only last 20 snapshots
	if legitimacy_history.size() > 20:
		legitimacy_history.pop_front()

## Get rate of legitimacy improvement
func get_legitimacy_improvement_rate() -> float:
	if legitimacy_history.size() < 2:
		return 0.0
	
	var recent = legitimacy_history[legitimacy_history.size() - 1]
	var older = legitimacy_history[max(0, legitimacy_history.size() - 5)]
	
	var turn_diff = recent.turn - older.turn
	if turn_diff == 0:
		return 0.0
	
	var legitimacy_diff = recent.legitimacy - older.legitimacy
	return legitimacy_diff / float(turn_diff)

## Get available diplomatic actions based on legitimacy
func get_available_diplomatic_actions() -> Array[String]:
	var actions: Array[String] = []
	var legitimacy = current_legitimacy
	
	# Basic actions always available
	actions.append("send_diplomat")
	actions.append("cultural_exchange")
	
	# Actions unlocked at different legitimacy levels
	if legitimacy >= 30.0:
		actions.append("trade_mission")
	
	if legitimacy >= 50.0:
		actions.append("sign_treaty")
		actions.append("international_conference")
	
	if legitimacy >= 70.0:
		actions.append("apply_un_observer")
		actions.append("bilateral_alliance")
	
	if legitimacy >= 85.0:
		actions.append("apply_un_membership")
		actions.append("host_summit")
	
	return actions

## Calculate score for diplomatic autonomy victory
func calculate_autonomy_victory_score() -> float:
	if not diplomatic_system:
		return 0.0
	
	# Ensure current_legitimacy is up to date
	var legitimacy_to_use = current_legitimacy
	if legitimacy_to_use == 0.0:
		legitimacy_to_use = calculate_legitimacy()
	
	var score = 0.0
	
	# Legitimacy score (40% weight)
	score += legitimacy_to_use * 0.4
	
	# Sovereignty score (25% weight)
	score += diplomatic_system.sovereignty_level * 0.25
	
	# International support (20% weight)
	score += diplomatic_system.international_support * 0.2
	
	# Treaty compliance (10% weight)
	var treaty_score = calculate_treaty_compliance() * 10.0  # Scale to 0-100
	score += treaty_score * 0.1
	
	# Bilateral relations (5% weight)
	score += get_average_bilateral_relations() * 0.05
	
	return clampf(score, 0.0, 100.0)

## Update legitimacy and emit signals
func update_legitimacy():
	var old_legitimacy = current_legitimacy
	current_legitimacy = calculate_legitimacy()
	
	if abs(current_legitimacy - old_legitimacy) > 0.1:
		legitimacy_changed.emit(current_legitimacy, old_legitimacy)
	
	# Check for status changes
	var new_status = get_legitimacy_status()
	if new_status != last_legitimacy_status:
		_handle_status_change(new_status, last_legitimacy_status)
		last_legitimacy_status = new_status
	
	# Record snapshot
	record_legitimacy_snapshot(current_legitimacy)
	
	# Check for UN membership eligibility
	if not un_membership_status and check_un_membership_eligibility():
		un_membership_status = true
		un_membership_achieved.emit()
		recognition_milestone.emit("un_membership")

func _handle_status_change(new_status: String, old_status: String):
	# Emit threshold signals
	legitimacy_threshold_reached.emit(new_status)
	
	# Check for milestone achievements
	match new_status:
		"emerging":
			recognition_milestone.emit("emerging_nation")
		"recognized":
			recognition_milestone.emit("internationally_recognized")

func _on_turn_ended():
	# Update legitimacy each turn
	update_legitimacy()
	
	# Check available diplomatic actions
	var actions = get_available_diplomatic_actions()
	for action in actions:
		if action not in _unlocked_actions:
			_unlocked_actions.append(action)
			diplomatic_action_unlocked.emit(action)

var _unlocked_actions: Array[String] = []

func _on_international_support_changed(new_value: float):
	# Immediately update legitimacy when support changes
	update_legitimacy()

func _on_recognition_gained(source: String):
	# Update bilateral relation for recognizing nation
	set_bilateral_relation(source, 80.0)
	update_legitimacy()

## Get current legitimacy data for save/load
func get_legitimacy_data() -> Dictionary:
	return {
		"current_legitimacy": current_legitimacy,
		"legitimacy_history": legitimacy_history.duplicate(),
		"last_status": last_legitimacy_status,
		"treaties": _serialize_treaties(),
		"bilateral_relations": _serialize_bilateral_relations(),
		"international_incidents": international_incidents.duplicate(),
		"cultural_achievements": cultural_achievements.duplicate(),
		"un_membership_status": un_membership_status,
		"unlocked_actions": _unlocked_actions.duplicate()
	}

## Restore legitimacy data from save
func set_legitimacy_data(data: Dictionary):
	current_legitimacy = data.get("current_legitimacy", 0.0)
	legitimacy_history = data.get("legitimacy_history", [])
	last_legitimacy_status = data.get("last_status", "unrecognized")
	international_incidents = data.get("international_incidents", [])
	cultural_achievements = data.get("cultural_achievements", [])
	un_membership_status = data.get("un_membership_status", false)
	_unlocked_actions = data.get("unlocked_actions", [])
	
	if data.has("treaties"):
		_deserialize_treaties(data.treaties)
	if data.has("bilateral_relations"):
		_deserialize_bilateral_relations(data.bilateral_relations)

func _serialize_treaties() -> Array:
	var result = []
	for treaty_name in treaties.keys():
		var treaty = treaties[treaty_name]
		result.append({
			"name": treaty.name,
			"compliance": treaty.compliance_level,
			"signed_turn": treaty.signed_turn
		})
	return result

func _deserialize_treaties(data: Array):
	treaties.clear()
	for treaty_data in data:
		var treaty = TreatyObligation.new(treaty_data.name, treaty_data.compliance)
		treaty.signed_turn = treaty_data.signed_turn
		treaties[treaty_data.name] = treaty

func _serialize_bilateral_relations() -> Array:
	var result = []
	for nation in bilateral_relations.keys():
		var relation = bilateral_relations[nation]
		result.append({
			"nation": relation.nation,
			"level": relation.relation_level,
			"recognition": relation.recognition_granted
		})
	return result

func _deserialize_bilateral_relations(data: Array):
	bilateral_relations.clear()
	for relation_data in data:
		var relation = BilateralRelation.new(relation_data.nation, relation_data.level)
		relation.recognition_granted = relation_data.recognition
		bilateral_relations[relation_data.nation] = relation

## Get human-readable legitimacy report
func get_legitimacy_report() -> String:
	var report = "International Legitimacy Report\n"
	report += "================================\n\n"
	report += "Current Legitimacy: %.1f%%\n" % current_legitimacy
	report += "Status: %s\n" % get_legitimacy_status().capitalize()
	
	if diplomatic_system:
		report += "International Support: %.1f%%\n" % diplomatic_system.international_support
		report += "Sovereignty Level: %d%%\n" % diplomatic_system.sovereignty_level
		report += "Recognitions: %d\n" % diplomatic_system.recognized_by.size()
	
	report += "\nTreaties: %d signed\n" % treaties.size()
	report += "Bilateral Relations: %d nations\n" % bilateral_relations.size()
	report += "UN Membership: %s\n" % ("Yes" if un_membership_status else "No")
	
	var improvement_rate = get_legitimacy_improvement_rate()
	if improvement_rate > 0.5:
		report += "\nLegitimacy improving at %.1f per turn\n" % improvement_rate
	elif improvement_rate < -0.5:
		report += "\nWARNING: Legitimacy declining at %.1f per turn\n" % abs(improvement_rate)
	
	report += "\nDiplomatic Autonomy Victory Eligible: %s\n" % ("Yes" if check_autonomy_victory_eligibility() else "No")
	
	return report
