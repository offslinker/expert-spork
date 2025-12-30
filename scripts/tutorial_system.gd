extends Node

signal tutorial_shown(tutorial_id: String)
signal tutorial_completed(tutorial_id: String)
signal all_tutorials_dismissed

var completed_tutorials: Array = []
var current_tutorial: Dictionary = {}
var tutorials_enabled: bool = true

# Tutorial definitions
var tutorial_data: Dictionary = {
	"game_start": {
		"id": "game_start",
		"title": "Welcome to Rebel Rebel",
		"content": "You are the guardian of a small culture on the verge of great change.\n\nYour decisions will shape the survival and identity of your people through three critical stages:\n\n• Genesis: Build your culture and traditions\n• Colonial: Survive occupation and preserve identity\n• Liberation: Choose your path to freedom",
		"stage": -1,  # Shown at game start
		"show_once": true
	},
	
	"genesis_intro": {
		"id": "genesis_intro",
		"title": "Stage 1: Genesis",
		"content": "This is the time of cultural formation.\n\nFocus on:\n• Developing your economy and resources\n• Establishing cultural traditions and practices\n• Building education to preserve knowledge\n• Maintaining community morale\n\nThe foundations you build now will help you survive the challenges ahead.",
		"stage": 0,
		"show_once": true
	},
	
	"resources_basics": {
		"id": "resources_basics",
		"title": "Managing Resources",
		"content": "Three core resources sustain your people:\n\n• FOOD: Sustains population and enables growth\n• MORALE: Community spirit and willingness to act\n• EDUCATION: Knowledge preservation and advancement\n\nResources cascade - low food reduces morale, low morale reduces education effectiveness.\n\nBalance is key to survival.",
		"stage": 0,
		"show_once": true
	},
	
	"cultural_identity": {
		"id": "cultural_identity",
		"title": "Cultural Identity",
		"content": "Your Cultural Identity Strength represents how strongly your people maintain their traditions.\n\nHigh identity provides:\n• Resistance to cultural suppression\n• Better morale stability\n• Stronger community bonds\n\nBuild identity through cultural actions and spiritual practices.",
		"stage": 0,
		"show_once": true
	},
	
	"actions_system": {
		"id": "actions_system",
		"title": "Taking Actions",
		"content": "Each turn, you can take actions from the center panel.\n\nActions have:\n• COSTS: Resources required to perform the action\n• EFFECTS: Changes to your game state\n• COOLDOWNS: Turns before you can use it again\n\nChoose wisely - each action shapes your culture's future.\n\nHover over actions to see their details.",
		"stage": 0,
		"show_once": true
	},
	
	"colonial_intro": {
		"id": "colonial_intro",
		"title": "Stage 2: Colonial Occupation",
		"content": "A foreign empire has arrived.\n\nYour culture now faces:\n• Cultural suppression and forced assimilation\n• Resource extraction and economic hardship\n• Pressure to abandon traditional practices\n• Risk of cultural extinction\n\nYour goal: Survive with your identity intact.\n\nNew actions focus on preservation and resistance.",
		"stage": 1,
		"show_once": true
	},
	
	"suppression_mechanics": {
		"id": "suppression_mechanics",
		"title": "Cultural Suppression",
		"content": "The colonial empire will attempt to suppress your culture.\n\nSuppression effects:\n• Reduced cultural identity strength\n• Forced population conversion\n• Restrictions on traditional practices\n• Economic exploitation\n\nResistance actions draw attention - balance preservation with caution.\n\nSome practices must go underground to survive.",
		"stage": 1,
		"show_once": true
	},
	
	"secret_practices": {
		"id": "secret_practices",
		"title": "Secret Practices",
		"content": "When traditions are banned, they go underground.\n\nSecret Practices:\n• Hidden cultural activities\n• Maintain identity despite suppression\n• Risk detection if too visible\n• Emerge publicly when safe\n\nProtect your heritage in the shadows until liberation comes.",
		"stage": 1,
		"show_once": true
	},
	
	"liberation_intro": {
		"id": "liberation_intro",
		"title": "Stage 3: Path to Liberation",
		"content": "The world is changing. Your people sense opportunity.\n\nTwo paths diverge:\n\n• ARMED RESISTANCE: Fight for freedom through military struggle\n  - Risks: Reprisals, casualties, dependency on foreign aid\n  - Rewards: Rapid change, decisive action\n\n• CULTURAL RENAISSANCE: Win freedom through soft power\n  - Risks: Slower progress, continued suppression\n  - Rewards: Cultural preservation, international support\n\nYour previous choices influence which path is viable.\n\nChoose the path that honors your people's journey.",
		"stage": 2,
		"show_once": true
	},
	
	"military_path": {
		"id": "military_path",
		"title": "Armed Resistance",
		"content": "The path of the sword is swift but costly.\n\nMilitary actions:\n• Guerrilla raids disrupt colonial control\n• Recruitment builds fighting force\n• Fortifications provide defense\n\nBut beware:\n• Colonial reprisals target civilians\n• Foreign military aid creates dependency\n• Victory by arms may hollow cultural identity\n\nFight smart, not just hard.",
		"stage": 2,
		"show_once": true
	},
	
	"cultural_path": {
		"id": "cultural_path",
		"title": "Cultural Renaissance",
		"content": "The path of the pen is patient but powerful.\n\nCultural actions:\n• Festivals celebrate heritage publicly\n• Literature spreads national consciousness\n• Art moves international opinion\n\nBenefits:\n• Preserves cultural identity\n• Builds international support\n• Creates lasting foundation\n\nPatience and persistence win the long game.",
		"stage": 2,
		"show_once": true
	},
	
	"diplomatic_system": {
		"id": "diplomatic_system",
		"title": "International Diplomacy",
		"content": "The world is watching.\n\nDiplomatic actions:\n• Appeal to international community\n• Negotiate for autonomy\n• Build foreign recognition\n\nInternational support:\n• Reduces colonial reprisals\n• Enables peaceful transition\n• Provides legitimacy\n\nYour culture's story can inspire the world.",
		"stage": 2,
		"show_once": true
	},
	
	"victory_conditions": {
		"id": "victory_conditions",
		"title": "Paths to Victory",
		"content": "Multiple paths lead to success:\n\n• CULTURAL REBIRTH: High identity strength + international recognition\n• DIPLOMATIC AUTONOMY: Negotiate self-governance peacefully\n• DIGNIFIED SURVIVAL: Maintain cultural integrity through all stages\n• GLOBAL RECOGNITION: Become symbol of resistance worldwide\n\nDefeat comes only from:\n• Cultural extinction (identity reaches 0)\n• Complete population conversion\n• Total resource collapse\n\nYour people's spirit determines victory, not just territory.",
		"stage": 2,
		"show_once": true
	}
}

func _ready():
	pass

func show_tutorial(tutorial_id: String):
	if not tutorials_enabled:
		return
	
	if not tutorial_data.has(tutorial_id):
		print("Tutorial not found: ", tutorial_id)
		return
	
	var tutorial = tutorial_data[tutorial_id]
	
	# Check if already completed and should only show once
	if tutorial.show_once and completed_tutorials.has(tutorial_id):
		return
	
	current_tutorial = tutorial
	tutorial_shown.emit(tutorial_id)

func complete_tutorial(tutorial_id: String):
	if not completed_tutorials.has(tutorial_id):
		completed_tutorials.append(tutorial_id)
	
	tutorial_completed.emit(tutorial_id)
	current_tutorial = {}

func show_stage_tutorials(stage: int):
	if not tutorials_enabled:
		return
	
	# Show intro tutorial for this stage
	for tutorial_id in tutorial_data:
		var tutorial = tutorial_data[tutorial_id]
		if tutorial.stage == stage and not completed_tutorials.has(tutorial_id):
			show_tutorial(tutorial_id)
			break

func get_tutorial(tutorial_id: String) -> Dictionary:
	if tutorial_data.has(tutorial_id):
		return tutorial_data[tutorial_id]
	return {}

func is_tutorial_completed(tutorial_id: String) -> bool:
	return completed_tutorials.has(tutorial_id)

func reset_tutorials():
	completed_tutorials.clear()
	current_tutorial = {}

func set_tutorials_enabled(enabled: bool):
	tutorials_enabled = enabled

func get_tutorials_for_stage(stage: int) -> Array:
	var stage_tutorials = []
	for tutorial_id in tutorial_data:
		var tutorial = tutorial_data[tutorial_id]
		if tutorial.stage == stage:
			stage_tutorials.append(tutorial)
	return stage_tutorials

func dismiss_all_tutorials():
	current_tutorial = {}
	all_tutorials_dismissed.emit()

func save_state() -> Dictionary:
	return {
		"completed_tutorials": completed_tutorials,
		"tutorials_enabled": tutorials_enabled
	}

func load_state(state: Dictionary):
	if state.has("completed_tutorials"):
		completed_tutorials = state.completed_tutorials
	if state.has("tutorials_enabled"):
		tutorials_enabled = state.tutorials_enabled
