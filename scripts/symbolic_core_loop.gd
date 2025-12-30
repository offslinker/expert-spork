extends Node

# Symbolic Core Loop System
# Implements the "Observe, Endure, Resist, Transform" thematic framework
# This overlays the three game stages with symbolic meaning

enum Phase {
	OBSERVE,   # Genesis - Understanding the world, building culture
	ENDURE,    # Colonial - Surviving suppression, maintaining identity
	RESIST,    # Liberation - Active opposition to oppression
	TRANSFORM  # Post-Liberation - Reshaping society and culture
}

signal phase_entered(phase: Phase)
signal symbolic_moment_triggered(moment_type: String, description: String)

var current_phase: Phase = Phase.OBSERVE
var phase_progress: Dictionary = {
	"observe_moments": [],
	"endure_moments": [],
	"resist_moments": [],
	"transform_moments": []
}

# Track symbolic achievements in each phase
var symbolic_achievements: Dictionary = {
	Phase.OBSERVE: [],
	Phase.ENDURE: [],
	Phase.RESIST: [],
	Phase.TRANSFORM: []
}

func _ready():
	print("Symbolic Core Loop System initialized")
	print("Beginning with OBSERVE phase - Building understanding")

# Map game stages to symbolic phases
func update_from_game_stage(stage_index: int):
	match stage_index:
		0:  # GENESIS
			transition_to_phase(Phase.OBSERVE)
		1:  # COLONIAL (early)
			transition_to_phase(Phase.ENDURE)
		2:  # LIBERATION
			transition_to_phase(Phase.RESIST)

func transition_to_phase(new_phase: Phase):
	if current_phase == new_phase:
		return
	
	var phase_names = ["OBSERVE", "ENDURE", "RESIST", "TRANSFORM"]
	print("Symbolic transition: %s → %s" % [phase_names[current_phase], phase_names[new_phase]])
	
	current_phase = new_phase
	phase_entered.emit(new_phase)
	
	# Trigger narrative moment for phase transition
	trigger_phase_transition_moment(new_phase)

func trigger_phase_transition_moment(phase: Phase):
	var moment_text = ""
	match phase:
		Phase.OBSERVE:
			moment_text = "Your people begin to observe the world around them, seeking wisdom in nature and ancestors."
		Phase.ENDURE:
			moment_text = "The time has come to endure. Your culture faces suppression, but identity persists."
		Phase.RESIST:
			moment_text = "No longer passive observers or silent sufferers. Now is the time to resist."
		Phase.TRANSFORM:
			moment_text = "Through resistance comes transformation. Your people reshape their destiny."
	
	symbolic_moment_triggered.emit("phase_transition", moment_text)

# Record significant symbolic moments
func record_symbolic_moment(moment_type: String, description: String):
	var phase_key = get_phase_key(current_phase)
	phase_progress[phase_key].append({
		"type": moment_type,
		"description": description,
		"turn": get_parent().current_turn if get_parent() else 0
	})
	
	symbolic_moment_triggered.emit(moment_type, description)

func get_phase_key(phase: Phase) -> String:
	match phase:
		Phase.OBSERVE:
			return "observe_moments"
		Phase.ENDURE:
			return "endure_moments"
		Phase.RESIST:
			return "resist_moments"
		Phase.TRANSFORM:
			return "transform_moments"
	return "observe_moments"

# OBSERVE phase mechanics
func handle_observation_moment(observation_type: String):
	match observation_type:
		"spiritual_discovery":
			record_symbolic_moment("observation", "The elders discover a sacred site, deepening spiritual understanding.")
			add_achievement(Phase.OBSERVE, "spiritual_awakening")
		"cultural_practice":
			record_symbolic_moment("observation", "A new cultural practice emerges from observing natural cycles.")
			add_achievement(Phase.OBSERVE, "cultural_foundation")
		"ancestral_wisdom":
			record_symbolic_moment("observation", "Ancient wisdom is uncovered, connecting past to present.")
			add_achievement(Phase.OBSERVE, "wisdom_keeper")

# ENDURE phase mechanics
func handle_endurance_moment(endurance_type: String):
	match endurance_type:
		"cultural_preservation":
			record_symbolic_moment("endurance", "Despite suppression, secret gatherings preserve cultural memory.")
			add_achievement(Phase.ENDURE, "memory_keeper")
		"silent_defiance":
			record_symbolic_moment("endurance", "In silence and subtle acts, identity refuses to be erased.")
			add_achievement(Phase.ENDURE, "quiet_resistance")
		"hidden_teaching":
			record_symbolic_moment("endurance", "Knowledge passes to the next generation in whispered lessons.")
			add_achievement(Phase.ENDURE, "cultural_survival")

# RESIST phase mechanics
func handle_resistance_moment(resistance_type: String):
	match resistance_type:
		"open_defiance":
			record_symbolic_moment("resistance", "The people openly reject colonial authority.")
			add_achievement(Phase.RESIST, "brave_defiance")
		"cultural_revival":
			record_symbolic_moment("resistance", "Forbidden practices return to public life as act of resistance.")
			add_achievement(Phase.RESIST, "cultural_reclamation")
		"unified_action":
			record_symbolic_moment("resistance", "Disparate groups unite under common cause of liberation.")
			add_achievement(Phase.RESIST, "united_front")

# TRANSFORM phase mechanics
func handle_transformation_moment(transformation_type: String):
	match transformation_type:
		"new_identity":
			record_symbolic_moment("transformation", "The culture transforms, stronger for what it has endured.")
			add_achievement(Phase.TRANSFORM, "renewed_identity")
		"global_recognition":
			record_symbolic_moment("transformation", "The world recognizes your people's right to self-determination.")
			add_achievement(Phase.TRANSFORM, "international_standing")
		"cultural_renaissance":
			record_symbolic_moment("transformation", "A flowering of arts, philosophy, and culture emerges.")
			add_achievement(Phase.TRANSFORM, "cultural_golden_age")

func add_achievement(phase: Phase, achievement_id: String):
	if not symbolic_achievements[phase].has(achievement_id):
		symbolic_achievements[phase].append(achievement_id)

func get_phase_achievements(phase: Phase) -> Array:
	return symbolic_achievements[phase]

func get_total_achievements() -> int:
	var total = 0
	for phase in symbolic_achievements:
		total += symbolic_achievements[phase].size()
	return total

# Get narrative summary of journey through phases
func get_journey_narrative() -> String:
	var narrative = "Your people's journey:\n\n"
	
	if symbolic_achievements[Phase.OBSERVE].size() > 0:
		narrative += "OBSERVE: You watched, learned, and built foundations.\n"
		narrative += "  Achievements: %d\n" % symbolic_achievements[Phase.OBSERVE].size()
	
	if symbolic_achievements[Phase.ENDURE].size() > 0:
		narrative += "ENDURE: You survived oppression and preserved identity.\n"
		narrative += "  Achievements: %d\n" % symbolic_achievements[Phase.ENDURE].size()
	
	if symbolic_achievements[Phase.RESIST].size() > 0:
		narrative += "RESIST: You stood against injustice and fought for freedom.\n"
		narrative += "  Achievements: %d\n" % symbolic_achievements[Phase.RESIST].size()
	
	if symbolic_achievements[Phase.TRANSFORM].size() > 0:
		narrative += "TRANSFORM: You reshaped your world and secured your future.\n"
		narrative += "  Achievements: %d\n" % symbolic_achievements[Phase.TRANSFORM].size()
	
	return narrative

# Save/load support
func get_save_data() -> Dictionary:
	return {
		"current_phase": current_phase,
		"phase_progress": phase_progress,
		"symbolic_achievements": symbolic_achievements
	}

func load_save_data(data: Dictionary):
	if data.has("current_phase"):
		current_phase = data.current_phase
	if data.has("phase_progress"):
		phase_progress = data.phase_progress
	if data.has("symbolic_achievements"):
		symbolic_achievements = data.symbolic_achievements
