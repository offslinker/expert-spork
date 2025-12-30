extends Node

# Diplomatic and International Support System
# Tracks diplomatic missions, international recognition, and global support
# Necessary for Global Recognition and Diplomatic Autonomy victory conditions

signal international_support_changed(new_value: float)
signal diplomatic_mission_completed(mission_id: String)
signal recognition_gained(source: String)
signal sovereignty_level_changed(new_level: int)

class DiplomaticMission:
	var id: String
	var name: String
	var description: String
	var target_nation: String
	var duration: int  # turns
	var turns_remaining: int
	var support_gain: float
	var cost: Dictionary
	var completed: bool
	
	func _init(p_id: String, p_name: String, p_desc: String, p_target: String, p_duration: int, p_support: float, p_cost: Dictionary):
		id = p_id
		name = p_name
		description = p_desc
		target_nation = p_target
		duration = p_duration
		turns_remaining = p_duration
		support_gain = p_support
		cost = p_cost
		completed = false

# State tracking
var international_support: float = 0.0  # 0-100
var global_awareness: float = 0.0  # 0-100
var diplomatic_capital: float = 50.0  # 0-100
var sovereignty_level: int = 100  # 0-100

# Mission tracking
var active_missions: Array = []
var completed_missions_count: int = 0
var recognized_by: Array = []  # Array of nation/organization names

# Recognition thresholds
const RECOGNITION_THRESHOLDS = {
	"minor_nations": 20,
	"regional_powers": 40,
	"major_powers": 60,
	"un_observer": 75,
	"full_independence": 90
}

func _ready():
	print("Diplomatic Support System initialized")

# Launch a diplomatic mission
func launch_mission(mission_id: String, target: String, duration: int = 5) -> bool:
	# Check if we have enough diplomatic capital
	var mission_cost = 10  # Base cost
	if diplomatic_capital < mission_cost:
		print("Not enough diplomatic capital for mission")
		return false
	
	var mission = DiplomaticMission.new(
		mission_id,
		"Mission to " + target,
		"Diplomatic outreach to gain support",
		target,
		duration,
		randf_range(5.0, 15.0),  # Random support gain
		{"diplomatic_capital": mission_cost}
	)
	
	active_missions.append(mission)
	diplomatic_capital -= mission_cost
	
	print("Launched diplomatic mission to ", target)
	return true

# Process active missions each turn
func process_turn():
	for mission in active_missions:
		if mission.completed:
			continue
		
		mission.turns_remaining -= 1
		
		if mission.turns_remaining <= 0:
			_complete_mission(mission)

func _complete_mission(mission: DiplomaticMission):
	mission.completed = true
	completed_missions_count += 1
	
	# Gain international support
	add_international_support(mission.support_gain)
	
	# Chance of recognition
	if randf() < 0.3:  # 30% chance
		add_recognition(mission.target_nation)
	
	emit_signal("diplomatic_mission_completed", mission.id)
	print("Diplomatic mission completed: ", mission.name)

# Add international support
func add_international_support(amount: float):
	international_support = clamp(international_support + amount, 0.0, 100.0)
	emit_signal("international_support_changed", international_support)

# Add recognition from a nation/organization
func add_recognition(source: String):
	if source not in recognized_by:
		recognized_by.append(source)
		add_international_support(5.0)  # Bonus support
		emit_signal("recognition_gained", source)
		print("Gained recognition from: ", source)

# Increase global awareness through events
func increase_awareness(amount: float, reason: String = ""):
	global_awareness = clamp(global_awareness + amount, 0.0, 100.0)
	
	# Awareness can translate to support
	if global_awareness > 50:
		add_international_support(amount * 0.2)
	
	if reason:
		print("Global awareness increased: ", reason)

# Gain diplomatic capital
func gain_diplomatic_capital(amount: float):
	diplomatic_capital = clamp(diplomatic_capital + amount, 0.0, 100.0)

# Update sovereignty level based on dependencies
func update_sovereignty(dependency_data: Dictionary):
	var base = 100
	
	# Reduce based on military dependency
	if dependency_data.has("military_dependency"):
		base -= int(dependency_data.military_dependency * 0.5)
	
	# Reduce based on economic dependency
	if dependency_data.has("economic_dependency"):
		base -= int(dependency_data.economic_dependency * 0.3)
	
	# Reduce based on debt
	if dependency_data.has("debt_level"):
		base -= int(dependency_data.debt_level * 0.2)
	
	sovereignty_level = clamp(base, 0, 100)
	emit_signal("sovereignty_level_changed", sovereignty_level)

# Check if recognition threshold reached
func check_recognition_level() -> String:
	if international_support >= RECOGNITION_THRESHOLDS.full_independence:
		return "full_independence"
	elif international_support >= RECOGNITION_THRESHOLDS.un_observer:
		return "un_observer"
	elif international_support >= RECOGNITION_THRESHOLDS.major_powers:
		return "major_powers"
	elif international_support >= RECOGNITION_THRESHOLDS.regional_powers:
		return "regional_powers"
	elif international_support >= RECOGNITION_THRESHOLDS.minor_nations:
		return "minor_nations"
	else:
		return "none"

# Check if independence is recognized
func is_independence_recognized() -> bool:
	return international_support >= RECOGNITION_THRESHOLDS.full_independence

# Get current state for victory system
func get_diplomatic_state() -> Dictionary:
	return {
		"international_support": international_support,
		"global_awareness": global_awareness,
		"diplomatic_missions": completed_missions_count,
		"recognition_count": recognized_by.size(),
		"sovereignty_level": sovereignty_level,
		"independence_recognized": is_independence_recognized(),
		"diplomatic_capital": diplomatic_capital
	}

# Get active missions count
func get_active_missions_count() -> int:
	var count = 0
	for mission in active_missions:
		if not mission.completed:
			count += 1
	return count

# Get recognition details
func get_recognition_details() -> Array:
	return recognized_by.duplicate()

# Cultural events that boost international support
func handle_cultural_achievement(achievement_type: String, magnitude: float):
	match achievement_type:
		"artistic_masterpiece":
			increase_awareness(magnitude * 2, "Artistic masterpiece gained international attention")
			add_international_support(magnitude)
		"literary_work":
			increase_awareness(magnitude * 1.5, "Literary work translated and distributed")
			add_international_support(magnitude * 0.7)
		"academic_achievement":
			increase_awareness(magnitude, "Academic achievement recognized globally")
			gain_diplomatic_capital(magnitude * 0.5)
		"cultural_festival":
			increase_awareness(magnitude * 0.8, "Cultural festival attracts international visitors")
			add_international_support(magnitude * 0.5)

# Handle suppression/atrocity events that increase international attention
func handle_suppression_event(severity: float):
	increase_awareness(severity * 3, "Colonial suppression draws international condemnation")
	add_international_support(severity * 0.8)
	gain_diplomatic_capital(severity * 0.3)

# Get progress towards next recognition tier
func get_recognition_progress() -> Dictionary:
	var current_level = check_recognition_level()
	var next_threshold = 0
	var next_level = ""
	
	for level in ["minor_nations", "regional_powers", "major_powers", "un_observer", "full_independence"]:
		if RECOGNITION_THRESHOLDS[level] > international_support:
			next_threshold = RECOGNITION_THRESHOLDS[level]
			next_level = level
			break
	
	return {
		"current_level": current_level,
		"next_level": next_level,
		"current_support": international_support,
		"next_threshold": next_threshold,
		"progress": (international_support / next_threshold * 100.0) if next_threshold > 0 else 100.0
	}

# Save/Load support  
func restore_state(state: Dictionary):
	if state.has("international_support"):
		international_support = state.international_support
	if state.has("diplomatic_missions"):
		completed_missions_count = state.diplomatic_missions
	if state.has("global_awareness"):
		global_awareness = state.global_awareness
	if state.has("sovereignty_level"):
		sovereignty_level = state.sovereignty_level
	if state.has("recognized_by"):
		recognized_by = state.get("recognized_by", [])
