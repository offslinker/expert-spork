extends Node

# Stage 3 Liberation System
# Handles the choice between armed resistance and cultural renaissance paths
# Each path has different requirements, stages, and long-term consequences

signal path_selected(path_name)
signal path_stage_completed(path_name, stage)
signal path_completed(path_name, outcome)
signal consequence_triggered(consequence)

# Path definitions with requirements and stages
const PATHS = {
	"armed_resistance": {
		"name": "Armed Resistance",
		"description": "Pursue military liberation with external support",
		"requirements": {
			"resistance_strength": 50,
			"military_support": 40,
			"population_morale": 50
		},
		"stages": [
			{
				"name": "Organize Militia",
				"description": "Convert resistance movements into organized fighting force",
				"duration": 5,
				"requirements": {"resistance_strength": 50}
			},
			{
				"name": "Secure Arms",
				"description": "Obtain weapons and military equipment",
				"duration": 4,
				"requirements": {"military_support": 45, "international_support": 30}
			},
			{
				"name": "Training Campaign",
				"description": "Train fighters in guerrilla warfare tactics",
				"duration": 6,
				"requirements": {"resistance_strength": 60}
			},
			{
				"name": "Strategic Operations",
				"description": "Launch coordinated attacks on colonial forces",
				"duration": 8,
				"requirements": {"resistance_strength": 70, "military_support": 50}
			},
			{
				"name": "Final Liberation",
				"description": "Drive out colonial forces and secure independence",
				"duration": 10,
				"requirements": {"resistance_strength": 80, "military_support": 60}
			}
		],
		"consequences": {
			"short_term": [
				"High casualties among population",
				"Infrastructure damage from conflict",
				"International attention and support"
			],
			"long_term": [
				"Dependency on foreign military allies",
				"Militarized society and politics",
				"Trauma and division from civil conflict",
				"Rapid but unstable independence"
			],
			"risks": [
				"Failed uprising leading to severe reprisals",
				"Debt to foreign powers for military aid",
				"Internal power struggles post-independence"
			]
		}
	},
	"cultural_renaissance": {
		"name": "Cultural Renaissance",
		"description": "Achieve liberation through cultural revival and international pressure",
		"requirements": {
			"cultural_preservation": 60,
			"education_level": 50,
			"international_support": 45
		},
		"stages": [
			{
				"name": "Cultural Awakening",
				"description": "Revive and celebrate suppressed cultural practices openly",
				"duration": 6,
				"requirements": {"cultural_preservation": 60}
			},
			{
				"name": "Educational Renaissance",
				"description": "Establish schools teaching native language and history",
				"duration": 7,
				"requirements": {"education_level": 55, "cultural_preservation": 65}
			},
			{
				"name": "International Campaign",
				"description": "Build global awareness and sympathy for your cause",
				"duration": 8,
				"requirements": {"international_support": 55, "education_level": 60}
			},
			{
				"name": "Diplomatic Pressure",
				"description": "Coordinate international sanctions against colonial power",
				"duration": 10,
				"requirements": {"international_support": 70}
			},
			{
				"name": "Negotiated Independence",
				"description": "Achieve recognition and self-governance through diplomacy",
				"duration": 12,
				"requirements": {"international_support": 80, "cultural_preservation": 80}
			}
		],
		"consequences": {
			"short_term": [
				"Slower path to independence",
				"Lower casualties and destruction",
				"Strong cultural identity maintained"
			],
			"long_term": [
				"Genuine cultural autonomy preserved",
				"Educated population with strong identity",
				"Better international standing",
				"Gradual but stable independence"
			],
			"risks": [
				"Colonial power may not yield to pressure",
				"Cultural suppression may intensify",
				"Loss of momentum over long campaign"
			]
		}
	}
}

var current_path = null
var path_progress = {}
var active_stages = {}

func _ready():
	pass

# Get available paths based on current game state
func get_available_paths(game_state: Dictionary) -> Array:
	var available = []
	
	for path_name in PATHS.keys():
		if check_path_requirements(game_state, path_name):
			available.append(path_name)
	
	return available

# Check if path requirements are met
func check_path_requirements(game_state: Dictionary, path_name: String) -> bool:
	if not PATHS.has(path_name):
		return false
	
	var requirements = PATHS[path_name].requirements
	
	for req_key in requirements.keys():
		var required_value = requirements[req_key]
		var current_value = game_state.get(req_key, 0)
		
		if current_value < required_value:
			return false
	
	return true

# Get detailed information about a path
func get_path_details(path_name: String) -> Dictionary:
	return PATHS.get(path_name, {})

# Get consequences for a specific path
func get_path_consequences(path_name: String) -> Dictionary:
	var path = PATHS.get(path_name, {})
	return path.get("consequences", {})

# Initialize a chosen path
func initialize_path(game_state: Dictionary, path_name: String) -> bool:
	if not check_path_requirements(game_state, path_name):
		return false
	
	current_path = path_name
	path_progress[path_name] = {
		"current_stage": 0,
		"stage_progress": 0,
		"completion": 0,
		"started_turn": 0
	}
	
	emit_signal("path_selected", path_name)
	return true

# Get current progress of a path
func get_path_progress(path_name: String) -> Dictionary:
	return path_progress.get(path_name, {})

# Advance the path based on events and conditions
func advance_path(path_name: String, conditions: Dictionary) -> Dictionary:
	if not path_progress.has(path_name):
		return {"error": "Path not initialized"}
	
	var progress = path_progress[path_name]
	var path = PATHS[path_name]
	var stages = path.stages
	
	if progress.current_stage >= stages.size():
		return {"completed": true}
	
	var current_stage = stages[progress.current_stage]
	
	# Check if stage requirements are still met
	var requirements_met = true
	for req_key in current_stage.requirements.keys():
		if conditions.get(req_key, 0) < current_stage.requirements[req_key]:
			requirements_met = false
			break
	
	if not requirements_met:
		return {"error": "Requirements not met", "stalled": true}
	
	# Progress the stage
	progress.stage_progress += 1
	
	# Check if stage is complete
	if progress.stage_progress >= current_stage.duration:
		progress.current_stage += 1
		progress.stage_progress = 0
		emit_signal("path_stage_completed", path_name, current_stage.name)
		
		# Check if entire path is complete
		if progress.current_stage >= stages.size():
			_complete_path(path_name)
			return {"completed": true, "path": path_name}
	
	# Update completion percentage
	var total_duration = 0
	var completed_duration = 0
	for i in range(stages.size()):
		var stage = stages[i]
		total_duration += stage.duration
		if i < progress.current_stage:
			completed_duration += stage.duration
		elif i == progress.current_stage:
			completed_duration += progress.stage_progress
	
	progress.completion = int((completed_duration * 100.0) / total_duration)
	
	return {"progress": progress.completion, "stage": current_stage.name}

# Check if hybrid approach (both paths) is viable
func check_hybrid_approach(game_state: Dictionary) -> bool:
	# Hybrid requires meeting minimum thresholds for both paths
	# but at reduced levels
	
	var armed_viable = (
		game_state.get("resistance_strength", 0) >= 40 and
		game_state.get("military_support", 0) >= 30
	)
	
	var cultural_viable = (
		game_state.get("cultural_preservation", 0) >= 50 and
		game_state.get("education_level", 0) >= 40 and
		game_state.get("international_support", 0) >= 35
	)
	
	return armed_viable and cultural_viable

# Get consequences of hybrid approach
func get_hybrid_consequences(game_state: Dictionary) -> Dictionary:
	if not check_hybrid_approach(game_state):
		return {}
	
	return {
		"description": "Balance armed resistance with cultural preservation",
		"short_term": [
			"Divided focus and resources",
			"Moderate casualties and damage",
			"Strong identity maintained while fighting"
		],
		"long_term": [
			"Best of both approaches if managed well",
			"Risk of achieving neither goal completely",
			"Complex post-independence challenges",
			"Potential for balanced, resilient society"
		],
		"requirements": {
			"constant_balance": true,
			"high_leadership": true,
			"sufficient_resources": true
		}
	}

# Get current stage details
func get_current_stage(path_name: String) -> Dictionary:
	if not path_progress.has(path_name):
		return {}
	
	var progress = path_progress[path_name]
	var path = PATHS.get(path_name, {})
	var stages = path.get("stages", [])
	
	if progress.current_stage < stages.size():
		return stages[progress.current_stage]
	
	return {}

# Get next stage preview
func get_next_stage(path_name: String) -> Dictionary:
	if not path_progress.has(path_name):
		return {}
	
	var progress = path_progress[path_name]
	var path = PATHS.get(path_name, {})
	var stages = path.get("stages", [])
	
	var next_stage_index = progress.current_stage + 1
	if next_stage_index < stages.size():
		return stages[next_stage_index]
	
	return {}

# Complete a path
func _complete_path(path_name: String):
	var path = PATHS.get(path_name, {})
	var consequences = path.get("consequences", {})
	
	emit_signal("path_completed", path_name, consequences)
	
	# Trigger long-term consequences
	for consequence in consequences.get("long_term", []):
		emit_signal("consequence_triggered", consequence)

# Calculate success chance for current stage
func calculate_stage_success_chance(path_name: String, game_state: Dictionary) -> float:
	var current_stage = get_current_stage(path_name)
	if current_stage.is_empty():
		return 0.0
	
	var success_chance = 50.0  # Base chance
	
	# Check how well requirements are exceeded
	for req_key in current_stage.requirements.keys():
		var required = current_stage.requirements[req_key]
		var actual = game_state.get(req_key, 0)
		
		if actual >= required:
			var excess = actual - required
			success_chance += min(excess / 2.0, 25.0)  # Up to 25% bonus per requirement
	
	return clamp(success_chance, 0.0, 100.0)

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("chosen_path"):
		current_path = state.chosen_path
	if state.has("path_progress"):
		path_progress = state.path_progress

func get_chosen_path() -> String:
	return current_path if current_path else ""

func get_current_progress() -> float:
	if current_path and path_progress.has(current_path):
		return path_progress[current_path]
	return 0.0
