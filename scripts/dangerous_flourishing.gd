extends Node

# Dangerous Flourishing System
# Manages the tension between cultural success and colonial violence
# Players must carefully balance cultural growth with safety

signal flourishing_milestone_reached(milestone: String)
signal risk_warning(level: String, description: String)
signal suppression_event_triggered(event: Dictionary)
signal strategic_choice_required(choice: Dictionary)
signal flourishing_hidden_successfully(amount: float)

var flourishing_system
var extermination_risk
var cultural_output_system
var suppression_system
var resource_manager
var stage_manager

# Track flourishing visibility vs underground activities
var visible_flourishing: float = 0.0
var hidden_flourishing: float = 0.0
var total_flourishing: float = 0.0

# Risk management
var current_risk_level: float = 0.0
var risk_accumulation_rate: float = 1.0
var last_suppression_turn: int = -10

# Flourishing strategies
enum FlourishingStrategy {
	VISIBLE,      # High risk, high morale impact
	BALANCED,     # Moderate risk, moderate benefits
	UNDERGROUND   # Low risk, low morale impact
}

var current_strategy: FlourishingStrategy = FlourishingStrategy.BALANCED

# Milestones and their dangers
const FLOURISHING_MILESTONES = {
	"first_cultural_event": {
		"threshold": 20,
		"name": "First Cultural Event",
		"risk_increase": 5,
		"morale_bonus": 10,
		"description": "Your first public cultural celebration attracts attention"
	},
	"sustained_activity": {
		"threshold": 40,
		"name": "Sustained Cultural Activity",
		"risk_increase": 10,
		"morale_bonus": 15,
		"description": "Regular cultural activities becoming noticeable"
	},
	"cultural_renaissance": {
		"threshold": 60,
		"name": "Cultural Renaissance",
		"risk_increase": 20,
		"morale_bonus": 25,
		"description": "Cultural flourishing is impossible to hide"
	},
	"dangerous_peak": {
		"threshold": 80,
		"name": "Dangerous Peak",
		"risk_increase": 35,
		"morale_bonus": 30,
		"description": "Your success has made you a target"
	}
}

# Strategic choices when risk gets high
const RISK_MITIGATION_CHOICES = [
	{
		"id": "go_underground",
		"name": "Go Underground",
		"description": "Hide cultural activities to reduce risk",
		"risk_reduction": 30,
		"effects": {
			"morale": -15,
			"cultural_preservation": -10,
			"visibility": -40
		}
	},
	{
		"id": "strategic_retreat",
		"name": "Strategic Retreat",
		"description": "Temporarily reduce all cultural activities",
		"risk_reduction": 40,
		"effects": {
			"morale": -20,
			"cultural_output": -50,
			"visibility": -60
		}
	},
	{
		"id": "defiant_persistence",
		"name": "Defiant Persistence",
		"description": "Continue openly despite the danger",
		"risk_reduction": 0,
		"effects": {
			"morale": 10,
			"extermination_risk": 25,
			"resistance_inspiration": 15
		}
	},
	{
		"id": "diplomatic_shield",
		"name": "Seek Diplomatic Protection",
		"description": "Appeal to international community",
		"risk_reduction": 20,
		"effects": {
			"international_legitimacy": 15,
			"colonial_animosity": 10
		}
	}
]

func _ready():
	print("Dangerous Flourishing System initialized")

func initialize(fs, er, cos, ss, rm, sm):
	flourishing_system = fs
	extermination_risk = er
	cultural_output_system = cos
	suppression_system = ss
	resource_manager = rm
	stage_manager = sm

func process_turn(turn: int):
	# Only active during Colonial stage (Stage 2)
	if not stage_manager or stage_manager.get_current_stage() != 1:
		return
	
	# Calculate total flourishing
	_calculate_flourishing()
	
	# Update risk based on visibility
	_update_risk_level()
	
	# Check for milestones
	_check_milestones()
	
	# Evaluate if suppression should occur
	_evaluate_suppression(turn)
	
	# Apply strategy effects
	_apply_strategy_effects()

func _calculate_flourishing():
	visible_flourishing = 0.0
	hidden_flourishing = 0.0
	
	# Get cultural output
	if cultural_output_system:
		var vitality = cultural_output_system.get_cultural_vitality()
		
		# Split based on strategy
		match current_strategy:
			FlourishingStrategy.VISIBLE:
				visible_flourishing = vitality * 0.9
				hidden_flourishing = vitality * 0.1
			FlourishingStrategy.BALANCED:
				visible_flourishing = vitality * 0.5
				hidden_flourishing = vitality * 0.5
			FlourishingStrategy.UNDERGROUND:
				visible_flourishing = vitality * 0.2
				hidden_flourishing = vitality * 0.8
	
	total_flourishing = visible_flourishing + hidden_flourishing

func _update_risk_level():
	# Risk is primarily driven by visible flourishing
	var base_risk = visible_flourishing * 0.8
	
	# Rapid growth increases risk
	if flourishing_system:
		# Check growth rate
		var growth_rate = _calculate_growth_rate()
		if growth_rate > 10:
			base_risk *= 1.3
	
	# Apply risk accumulation rate
	current_risk_level = base_risk * risk_accumulation_rate
	
	# Check for warning thresholds
	_check_risk_warnings()

func _calculate_growth_rate() -> float:
	if flourishing_system and flourishing_system.flourishing_history.size() >= 2:
		var history = flourishing_system.flourishing_history
		var current = history[-1]
		var previous = history[-2]
		return current - previous
	return 0.0

func _check_risk_warnings():
	if current_risk_level >= 80:
		risk_warning.emit("critical", "Colonial authorities are planning severe action")
	elif current_risk_level >= 65:
		risk_warning.emit("danger", "Increased surveillance and patrols detected")
	elif current_risk_level >= 50:
		risk_warning.emit("warning", "Colonial authorities are monitoring cultural activities")

func _check_milestones():
	for milestone_id in FLOURISHING_MILESTONES:
		var milestone = FLOURISHING_MILESTONES[milestone_id]
		
		if total_flourishing >= milestone.threshold and not _milestone_reached(milestone_id):
			_trigger_milestone(milestone_id, milestone)

func _milestone_reached(milestone_id: String) -> bool:
	# Check if this milestone was already reached
	# This would normally check a history array
	return false

func _trigger_milestone(milestone_id: String, milestone: Dictionary):
	print("Flourishing milestone: " + milestone.name)
	
	# Apply risk increase
	current_risk_level += milestone.risk_increase
	
	# Apply morale bonus
	if resource_manager:
		resource_manager.modify_resource("morale", milestone.morale_bonus)
	
	flourishing_milestone_reached.emit(milestone.name)
	
	# If risk is high, offer strategic choice
	if current_risk_level >= 60:
		_offer_strategic_choice()

func _offer_strategic_choice():
	# Present player with risk mitigation options
	var choice = {
		"title": "Cultural Activity Detected",
		"description": "Colonial authorities have noticed your cultural activities. How do you respond?",
		"options": RISK_MITIGATION_CHOICES,
		"urgency": "high" if current_risk_level >= 75 else "moderate"
	}
	
	strategic_choice_required.emit(choice)

func apply_strategic_choice(choice_id: String):
	for option in RISK_MITIGATION_CHOICES:
		if option.id == choice_id:
			# Apply risk reduction
			current_risk_level = max(0, current_risk_level - option.risk_reduction)
			
			# Apply effects
			_apply_choice_effects(option.effects)
			
			print("Strategic choice applied: " + option.name)
			return

func _apply_choice_effects(effects: Dictionary):
	if not resource_manager:
		return
	
	for effect_type in effects:
		var value = effects[effect_type]
		
		# Apply to resources where applicable
		if effect_type in ["morale", "food", "education"]:
			resource_manager.modify_resource(effect_type, value)
		elif effect_type == "extermination_risk":
			current_risk_level += value
		
		print("  Effect: %s %+.1f" % [effect_type, value])

func _evaluate_suppression(turn: int):
	# Don't suppress too frequently
	if turn - last_suppression_turn < 5:
		return
	
	# Check if risk warrants suppression
	if current_risk_level >= 70:
		var severity = _get_suppression_severity()
		_trigger_suppression(severity, turn)

func _get_suppression_severity() -> String:
	if current_risk_level >= 90:
		return "extermination"
	elif current_risk_level >= 80:
		return "severe"
	elif current_risk_level >= 70:
		return "moderate"
	else:
		return "minor"

func _trigger_suppression(severity: String, turn: int):
	var event = {
		"severity": severity,
		"turn": turn,
		"visible_flourishing": visible_flourishing,
		"risk_level": current_risk_level
	}
	
	# Apply suppression effects
	match severity:
		"minor":
			event["description"] = "Increased patrols in cultural districts"
			event["effects"] = {"morale": -5, "cultural_preservation": -3}
		"moderate":
			event["description"] = "Cultural activities banned in public spaces"
			event["effects"] = {"morale": -15, "cultural_preservation": -10, "visibility": -20}
		"severe":
			event["description"] = "Mass arrests of cultural leaders"
			event["effects"] = {"morale": -30, "cultural_preservation": -25, "education": -15}
		"extermination":
			event["description"] = "Systematic destruction of cultural sites"
			event["effects"] = {"morale": -50, "cultural_preservation": -40, "education": -25}
	
	# Apply effects
	if event.has("effects"):
		_apply_choice_effects(event.effects)
	
	# Reduce risk after suppression
	current_risk_level *= 0.6
	
	last_suppression_turn = turn
	suppression_event_triggered.emit(event)
	
	print("Suppression event: " + event.description)

func _apply_strategy_effects():
	# Different strategies have different benefits and costs
	match current_strategy:
		FlourishingStrategy.VISIBLE:
			# High morale but high risk
			if resource_manager:
				resource_manager.modify_resource("morale", 2)
			risk_accumulation_rate = 1.5
		
		FlourishingStrategy.BALANCED:
			# Moderate everything
			risk_accumulation_rate = 1.0
		
		FlourishingStrategy.UNDERGROUND:
			# Lower morale but much safer
			if resource_manager:
				resource_manager.modify_resource("morale", -1)
			risk_accumulation_rate = 0.5

func set_flourishing_strategy(strategy: FlourishingStrategy):
	current_strategy = strategy
	
	var strategy_name = FlourishingStrategy.keys()[strategy]
	print("Flourishing strategy set to: " + strategy_name)

func hide_cultural_activities(amount: float):
	# Move visible flourishing to hidden
	var to_hide = min(amount, visible_flourishing)
	visible_flourishing -= to_hide
	hidden_flourishing += to_hide
	
	# Reduce risk
	current_risk_level *= 0.8
	
	flourishing_hidden_successfully.emit(to_hide)

func get_flourishing_status() -> Dictionary:
	return {
		"visible": visible_flourishing,
		"hidden": hidden_flourishing,
		"total": total_flourishing,
		"risk_level": current_risk_level,
		"strategy": FlourishingStrategy.keys()[current_strategy],
		"danger_level": _get_danger_descriptor()
	}

func _get_danger_descriptor() -> String:
	if current_risk_level >= 85:
		return "Extreme Danger"
	elif current_risk_level >= 70:
		return "High Danger"
	elif current_risk_level >= 50:
		return "Moderate Danger"
	elif current_risk_level >= 30:
		return "Low Danger"
	else:
		return "Safe"

func get_recommended_strategy() -> FlourishingStrategy:
	# Recommend strategy based on risk level
	if current_risk_level >= 70:
		return FlourishingStrategy.UNDERGROUND
	elif current_risk_level >= 45:
		return FlourishingStrategy.BALANCED
	else:
		return FlourishingStrategy.VISIBLE

func get_risk_breakdown() -> Dictionary:
	return {
		"base_risk": visible_flourishing * 0.8,
		"accumulation_rate": risk_accumulation_rate,
		"current_total": current_risk_level,
		"turns_since_suppression": get_current_turn() - last_suppression_turn,
		"strategy_modifier": _get_strategy_modifier()
	}

func get_current_turn() -> int:
	var game_manager = get_node_or_null("/root/Main/GameManager")
	if game_manager:
		return game_manager.current_turn
	return 0

func _get_strategy_modifier() -> float:
	match current_strategy:
		FlourishingStrategy.VISIBLE:
			return 1.5
		FlourishingStrategy.BALANCED:
			return 1.0
		FlourishingStrategy.UNDERGROUND:
			return 0.5
	return 1.0

func get_save_data() -> Dictionary:
	return {
		"visible_flourishing": visible_flourishing,
		"hidden_flourishing": hidden_flourishing,
		"total_flourishing": total_flourishing,
		"current_risk_level": current_risk_level,
		"risk_accumulation_rate": risk_accumulation_rate,
		"last_suppression_turn": last_suppression_turn,
		"current_strategy": current_strategy
	}

func load_save_data(data: Dictionary):
	if data.has("visible_flourishing"):
		visible_flourishing = data.visible_flourishing
	if data.has("hidden_flourishing"):
		hidden_flourishing = data.hidden_flourishing
	if data.has("total_flourishing"):
		total_flourishing = data.total_flourishing
	if data.has("current_risk_level"):
		current_risk_level = data.current_risk_level
	if data.has("risk_accumulation_rate"):
		risk_accumulation_rate = data.risk_accumulation_rate
	if data.has("last_suppression_turn"):
		last_suppression_turn = data.last_suppression_turn
	if data.has("current_strategy"):
		current_strategy = data.current_strategy
