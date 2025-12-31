extends Node

# Military Liberation Dependency System
# Tracks consequences of seeking military aid for liberation
# Models long-term dependencies, sovereignty erosion, and debt

signal aid_accepted(provider, aid_type)
signal dependency_increased(new_level)
signal consequence_triggered(consequence)
signal debt_incurred(debt)
signal sovereignty_changed(new_level)
signal dependency_threshold_warning(threshold_name: String, current_level: int)

# Aid package types and their costs
const AID_PACKAGES = {
	"weapons": {
		"benefits": {"military_strength": 20, "resistance_power": 15},
		"costs": {"debt": 30, "military_dependency": 15},
		"description": "Modern weapons and equipment"
	},
	"military_training": {
		"benefits": {"military_strength": 15, "tactical_knowledge": 20},
		"costs": {"debt": 25, "military_dependency": 20, "cultural_influence": -10},
		"description": "Training programs for fighters"
	},
	"military_support": {
		"benefits": {"military_strength": 40, "immediate_power": 30},
		"costs": {"debt": 50, "military_dependency": 35, "sovereignty": -15},
		"description": "Direct military intervention"
	},
	"intelligence": {
		"benefits": {"tactical_advantage": 25, "information": 20},
		"costs": {"debt": 20, "political_dependency": 15},
		"description": "Intelligence sharing and surveillance"
	},
	"logistics": {
		"benefits": {"supply_lines": 30, "mobility": 15},
		"costs": {"debt": 35, "economic_dependency": 20},
		"description": "Logistical support and supply lines"
	}
}

# Long-term consequence types
const CONSEQUENCE_TYPES = [
	{
		"type": "military_bases",
		"threshold": 60,
		"severity": "major",
		"description": "Foreign power demands permanent military bases",
		"effects": {"sovereignty": -20, "military_dependency": 10}
	},
	{
		"type": "political_interference",
		"threshold": 50,
		"severity": "major",
		"description": "Foreign power influences internal politics",
		"effects": {"sovereignty": -15, "political_stability": -10}
	},
	{
		"type": "economic_control",
		"threshold": 55,
		"severity": "major",
		"description": "Foreign power gains control of key resources",
		"effects": {"sovereignty": -18, "economic_independence": -25}
	},
	{
		"type": "cultural_erosion",
		"threshold": 45,
		"severity": "moderate",
		"description": "Foreign military culture displaces native traditions",
		"effects": {"cultural_preservation": -15, "identity_strength": -10}
	},
	{
		"type": "perpetual_debt",
		"threshold": 70,
		"severity": "severe",
		"description": "Crushing debt ensures long-term dependence",
		"effects": {"sovereignty": -25, "economic_independence": -30}
	}
]

# Exit strategies to reduce dependency
const EXIT_STRATEGIES = [
	{
		"name": "Gradual Independence",
		"description": "Slowly build domestic capability to replace foreign support",
		"requirements": {"economic_strength": 60, "time": 20},
		"duration": 15,
		"success_chance": 70,
		"dependency_reduction": 40
	},
	{
		"name": "Alternative Partnerships",
		"description": "Diversify support sources to reduce single-power dependency",
		"requirements": {"diplomatic_capital": 50, "international_support": 60},
		"duration": 10,
		"success_chance": 60,
		"dependency_reduction": 30
	},
	{
		"name": "Debt Renegotiation",
		"description": "Negotiate better terms or debt forgiveness",
		"requirements": {"diplomatic_capital": 70, "leverage": 40},
		"duration": 8,
		"success_chance": 50,
		"dependency_reduction": 35
	},
	{
		"name": "Economic Development",
		"description": "Build economy to achieve financial independence",
		"requirements": {"resources": 100, "time": 25},
		"duration": 20,
		"success_chance": 75,
		"dependency_reduction": 50
	}
]

var active_agreements = []
var dependency_levels = {
	"military": 0,
	"economic": 0,
	"political": 0
}
var active_debts = []
var sovereignty_level = 100
var dependency_history = []
var stage_events = []
var current_turn = 0

# Dependency level thresholds
const DEPENDENCY_THRESHOLDS = {
	"low": 30,
	"moderate": 50,
	"high": 70,
	"critical": 85
}

# Debt interest rate per turn
const DEBT_INTEREST_RATE = 0.02  # 2% per turn

func _ready():
	pass

# Create an aid agreement
func create_aid_agreement(provider: String, aid_type: String) -> Dictionary:
	if not AID_PACKAGES.has(aid_type):
		return {}
	
	var package = AID_PACKAGES[aid_type]
	
	var agreement = {
		"id": _generate_id(),
		"provider": provider,
		"aid_type": aid_type,
		"description": package.description,
		"benefits": package.benefits,
		"costs": package.costs,
		"dependency_increase": package.costs.get("military_dependency", 0) + 
							   package.costs.get("economic_dependency", 0) + 
							   package.costs.get("political_dependency", 0),
		"signed": false
	}
	
	return agreement

# Accept an aid agreement
func accept_aid_agreement(provider: String, aid_type: String) -> Dictionary:
	var agreement = create_aid_agreement(provider, aid_type)
	if agreement.is_empty():
		return {}
	
	agreement.signed = true
	active_agreements.append(agreement)
	
	# Update dependencies
	var costs = agreement.costs
	dependency_levels.military += costs.get("military_dependency", 0)
	dependency_levels.economic += costs.get("economic_dependency", 0)
	dependency_levels.political += costs.get("political_dependency", 0)
	
	# Create debt obligation
	if costs.has("debt"):
		var debt = {
			"id": _generate_id(),
			"provider": provider,
			"amount": costs.debt,
			"aid_type": aid_type,
			"turns_active": 0
		}
		active_debts.append(debt)
		emit_signal("debt_incurred", debt)
	
	# Update sovereignty
	if costs.has("sovereignty"):
		sovereignty_level = max(0, sovereignty_level + costs.sovereignty)
		emit_signal("sovereignty_changed", sovereignty_level)
	
	emit_signal("aid_accepted", provider, aid_type)
	emit_signal("dependency_increased", get_total_dependency())
	
	return agreement

# Get total dependency level
func get_total_dependency() -> int:
	var total = dependency_levels.military + dependency_levels.economic + dependency_levels.political
	return min(100, total)

# Get dependency breakdown by category
func get_dependency_breakdown() -> Dictionary:
	var breakdown = {}
	
	# Group by provider
	for agreement in active_agreements:
		var provider = agreement.provider
		if not breakdown.has(provider):
			breakdown[provider] = {
				"military": 0,
				"economic": 0,
				"political": 0
			}
		
		var costs = agreement.costs
		breakdown[provider].military += costs.get("military_dependency", 0)
		breakdown[provider].economic += costs.get("economic_dependency", 0)
		breakdown[provider].political += costs.get("political_dependency", 0)
	
	return breakdown

# Calculate long-term consequences
func calculate_consequences(game_state: Dictionary) -> Array:
	var consequences = []
	
	var mil_dep = game_state.get("military_dependency", dependency_levels.military)
	var eco_dep = game_state.get("economic_dependency", dependency_levels.economic)
	var pol_dep = game_state.get("political_dependency", dependency_levels.political)
	
	var total_dep = mil_dep + eco_dep + pol_dep
	
	for consequence_def in CONSEQUENCE_TYPES:
		if total_dep >= consequence_def.threshold:
			var consequence = consequence_def.duplicate()
			consequences.append(consequence)
			emit_signal("consequence_triggered", consequence)
	
	return consequences

# Get active debts
func get_active_debts() -> Array:
	return active_debts.duplicate()

# Get repayment options for a debt
func get_repayment_options(debt: Dictionary) -> Array:
	return [
		{
			"method": "monetary",
			"cost": {"resources": debt.amount * 2},
			"dependency_change": -5,
			"description": "Pay debt with resources"
		},
		{
			"method": "concessions",
			"cost": {"sovereignty": -10, "territorial_control": -5},
			"dependency_change": -10,
			"description": "Grant concessions to creditor"
		},
		{
			"method": "labor",
			"cost": {"population_availability": -15, "time": 10},
			"dependency_change": 5,
			"description": "Provide labor or services"
		},
		{
			"method": "strategic_access",
			"cost": {"sovereignty": -15, "military_bases_allowed": 1},
			"dependency_change": 10,
			"description": "Grant strategic access or basing rights"
		}
	]

# Calculate current sovereignty level
func calculate_sovereignty_level(game_state: Dictionary) -> int:
	var base_sovereignty = 100
	
	# Reduce for military dependency
	var mil_dep = game_state.get("military_dependency", 0)
	base_sovereignty -= int(mil_dep * 0.5)
	
	# Reduce for foreign bases
	var foreign_bases = game_state.get("foreign_bases", 0)
	base_sovereignty -= foreign_bases * 10
	
	# Reduce for treaty obligations
	var treaties = game_state.get("treaty_obligations", 0)
	base_sovereignty -= treaties * 5
	
	# Reduce for debt
	var total_debt = 0
	for debt in active_debts:
		total_debt += debt.amount
	base_sovereignty -= int(total_debt / 10)
	
	sovereignty_level = clamp(base_sovereignty, 0, 100)
	return sovereignty_level

# Get factors affecting sovereignty
func get_sovereignty_factors(game_state: Dictionary) -> Array:
	var factors = []
	
	if game_state.get("military_dependency", 0) > 50:
		factors.append({
			"name": "Military Dependency",
			"impact": -int(game_state.military_dependency * 0.5),
			"description": "Reliance on foreign military support"
		})
	
	if game_state.get("foreign_bases", 0) > 0:
		factors.append({
			"name": "Foreign Military Bases",
			"impact": -game_state.foreign_bases * 10,
			"description": "Foreign military presence on sovereign territory"
		})
	
	if active_debts.size() > 0:
		var total_debt = 0
		for debt in active_debts:
			total_debt += debt.amount
		factors.append({
			"name": "Foreign Debt",
			"impact": -int(total_debt / 10),
			"description": "Financial obligations to foreign powers"
		})
	
	return factors

# Get available exit strategies
func get_exit_strategies(game_state: Dictionary) -> Array:
	var available = []
	
	for strategy in EXIT_STRATEGIES:
		var can_attempt = true
		
		# Check requirements
		for req_key in strategy.requirements.keys():
			var required = strategy.requirements[req_key]
			var actual = game_state.get(req_key, 0)
			
			if actual < required:
				can_attempt = false
				break
		
		if can_attempt:
			available.append(strategy.duplicate())
	
	return available

# Attempt an exit strategy
func attempt_exit_strategy(game_state: Dictionary, strategy: Dictionary) -> Dictionary:
	var success_roll = randf() * 100
	var success = success_roll < strategy.success_chance
	
	var result = {
		"success": success,
		"strategy": strategy.name
	}
	
	if success:
		# Reduce dependencies
		var reduction = strategy.dependency_reduction
		dependency_levels.military = max(0, dependency_levels.military - int(reduction * 0.4))
		dependency_levels.economic = max(0, dependency_levels.economic - int(reduction * 0.3))
		dependency_levels.political = max(0, dependency_levels.political - int(reduction * 0.3))
		
		result.message = "Successfully reduced dependency through " + strategy.name
		result.dependency_reduction = reduction
	else:
		result.message = "Exit strategy failed - dependency persists"
		result.dependency_reduction = 0
	
	return result

# Private helper functions
func _generate_id() -> String:
	return "dep_" + str(randi())

# Cross-stage tracking
func get_dependency_state() -> Dictionary:
	return {
		"active_agreements": active_agreements.duplicate(true),
		"dependency_levels": dependency_levels.duplicate(),
		"active_debts": active_debts.duplicate(true),
		"sovereignty_level": sovereignty_level,
		"dependency_history": dependency_history.duplicate(true),
		"stage_events": stage_events.duplicate(true),
		"current_turn": current_turn
	}

func load_dependency_state(state: Dictionary):
	active_agreements = state.get("active_agreements", [])
	dependency_levels = state.get("dependency_levels", {"military": 0, "economic": 0, "political": 0})
	active_debts = state.get("active_debts", [])
	sovereignty_level = state.get("sovereignty_level", 100)
	dependency_history = state.get("dependency_history", [])
	stage_events = state.get("stage_events", [])
	current_turn = state.get("current_turn", 0)

# Consequence timeline tracking
func get_consequence_timeline() -> Dictionary:
	var timeline = {
		"current_turn": current_turn,
		"future_consequences": [],
		"active_consequences": []
	}
	
	var total_dep = get_total_dependency()
	
	# Predict future consequences based on current trajectory
	for consequence_def in CONSEQUENCE_TYPES:
		if total_dep >= consequence_def.threshold - 10 and total_dep < consequence_def.threshold:
			timeline.future_consequences.append({
				"type": consequence_def.type,
				"turns_until": int((consequence_def.threshold - total_dep) / 2),  # Estimate
				"severity": consequence_def.severity
			})
		elif total_dep >= consequence_def.threshold:
			timeline.active_consequences.append(consequence_def)
	
	return timeline

# Dependency decay over time
func process_turn_decay():
	current_turn += 1
	
	# Natural decay if no new agreements (small amounts)
	var decay_rate = 0.5
	dependency_levels.military = max(0, dependency_levels.military - decay_rate)
	dependency_levels.economic = max(0, dependency_levels.economic - decay_rate)
	dependency_levels.political = max(0, dependency_levels.political - decay_rate)
	
	# Update debt ages
	for debt in active_debts:
		debt.turns_active += 1

# Debt interest accumulation
func process_debt_interest():
	for debt in active_debts:
		var interest = debt.amount * DEBT_INTEREST_RATE
		debt.amount += interest
		print("Debt to %s increased by %.1f (interest)" % [debt.provider, interest])

func get_total_debt() -> float:
	var total = 0.0
	for debt in active_debts:
		total += debt.amount
	return total

# Dependency warnings
func get_dependency_warnings() -> Dictionary:
	var total_dep = get_total_dependency()
	var warnings = {
		"approaching_threshold": false,
		"risk_level": "low",
		"threshold_name": "",
		"distance_to_next": 0
	}
	
	if total_dep >= DEPENDENCY_THRESHOLDS.critical:
		warnings.risk_level = "critical"
		warnings.threshold_name = "critical"
	elif total_dep >= DEPENDENCY_THRESHOLDS.high:
		warnings.risk_level = "high"
		warnings.threshold_name = "high"
		warnings.approaching_threshold = true
		warnings.distance_to_next = DEPENDENCY_THRESHOLDS.critical - total_dep
	elif total_dep >= DEPENDENCY_THRESHOLDS.moderate:
		warnings.risk_level = "moderate"
		warnings.threshold_name = "moderate"
		warnings.approaching_threshold = true
		warnings.distance_to_next = DEPENDENCY_THRESHOLDS.high - total_dep
	elif total_dep >= DEPENDENCY_THRESHOLDS.low:
		warnings.risk_level = "low"
		warnings.threshold_name = "low"
		warnings.distance_to_next = DEPENDENCY_THRESHOLDS.moderate - total_dep
	
	# Emit warning signal if approaching threshold
	if warnings.approaching_threshold and warnings.distance_to_next < 10:
		dependency_threshold_warning.emit(warnings.threshold_name, total_dep)
	
	return warnings

# Historical tracking
func record_historical_snapshot(turn: int):
	var snapshot = {
		"turn": turn,
		"total_dependency": get_total_dependency(),
		"military_dependency": dependency_levels.military,
		"economic_dependency": dependency_levels.economic,
		"political_dependency": dependency_levels.political,
		"sovereignty": sovereignty_level,
		"active_agreements_count": active_agreements.size(),
		"total_debt": get_total_debt()
	}
	
	dependency_history.append(snapshot)
	
	# Keep only last 50 snapshots
	if dependency_history.size() > 50:
		dependency_history.remove_at(0)

func get_dependency_history() -> Array:
	return dependency_history.duplicate()

# Sovereignty impact breakdown
func get_sovereignty_impact_breakdown(game_state: Dictionary) -> Dictionary:
	var breakdown = {
		"military_impact": 0,
		"economic_impact": 0,
		"political_impact": 0,
		"debt_impact": 0,
		"bases_impact": 0,
		"total_sovereignty_loss": 0
	}
	
	# Military dependency impact
	var mil_dep = game_state.get("military_dependency", dependency_levels.military)
	breakdown.military_impact = int(mil_dep * 0.5)
	
	# Economic dependency impact
	var eco_dep = game_state.get("economic_dependency", dependency_levels.economic)
	breakdown.economic_impact = int(eco_dep * 0.3)
	
	# Political dependency impact
	var pol_dep = game_state.get("political_dependency", dependency_levels.political)
	breakdown.political_impact = int(pol_dep * 0.4)
	
	# Debt impact
	var total_debt = get_total_debt()
	breakdown.debt_impact = int(total_debt / 10)
	
	# Foreign bases impact
	var foreign_bases = game_state.get("foreign_bases", 0)
	breakdown.bases_impact = foreign_bases * 10
	
	# Total loss
	breakdown.total_sovereignty_loss = (breakdown.military_impact + 
									   breakdown.economic_impact + 
									   breakdown.political_impact + 
									   breakdown.debt_impact + 
									   breakdown.bases_impact)
	
	return breakdown

# Conditional consequences
func calculate_conditional_consequences(game_state: Dictionary) -> Array:
	var consequences = calculate_consequences(game_state)
	
	# Add resource-specific consequences if applicable
	if game_state.get("has_natural_resources", false):
		var total_dep = get_total_dependency()
		if total_dep >= 55:
			consequences.append({
				"type": "resource_extraction_rights",
				"severity": "major",
				"description": "Foreign power demands extraction rights for natural resources",
				"effects": {"sovereignty": -15, "economic_independence": -20}
			})
	
	# Add visibility-based consequences
	if game_state.get("international_visibility", 0) < 40:
		var total_dep = get_total_dependency()
		if total_dep >= 60:
			consequences.append({
				"type": "hidden_dependency",
				"severity": "moderate",
				"description": "Low visibility allows foreign power to exert hidden influence",
				"effects": {"sovereignty": -10, "autonomy": -15}
			})
	
	return consequences

# Stage event marking
func mark_stage_event(stage_name: String, turn: int):
	stage_events.append({
		"stage": stage_name,
		"turn": turn,
		"dependency_at_time": get_total_dependency(),
		"sovereignty_at_time": sovereignty_level
	})

func get_post_liberation_consequences() -> Array:
	var consequences = []
	var total_dep = get_total_dependency()
	
	# Consequences that persist after liberation
	if total_dep >= 70:
		consequences.append({
			"type": "neo_colonial_dependency",
			"description": "Despite liberation, foreign power maintains significant control",
			"ongoing_effects": {"sovereignty": -20, "true_independence": false}
		})
	
	if total_dep >= 50:
		consequences.append({
			"type": "economic_subordination",
			"description": "Post-liberation economy remains subordinate to foreign interests",
			"ongoing_effects": {"economic_independence": -30}
		})
	
	if total_dep >= 30:
		consequences.append({
			"type": "lingering_influence",
			"description": "Foreign power retains notable influence over domestic affairs",
			"ongoing_effects": {"policy_autonomy": -15}
		})
	
	if get_total_debt() > 100:
		consequences.append({
			"type": "debt_trap",
			"description": "Crushing debt burden constrains post-liberation development",
			"ongoing_effects": {"development_capacity": -40, "policy_autonomy": -25}
		})
	
	if get_total_debt() > 40:
		consequences.append({
			"type": "debt_burden",
			"description": "Debt obligations limit post-liberation economic choices",
			"ongoing_effects": {"development_capacity": -20}
		})
	
	return consequences

# Debt repayment
func repay_debt(debt_id: String, amount: float) -> bool:
	for i in range(active_debts.size()):
		if active_debts[i].id == debt_id:
			# Duplicate to make it writable
			var debt = active_debts[i].duplicate(true)
			debt.amount -= amount
			
			# Remove if fully repaid
			if debt.amount <= 0:
				print("Debt to %s fully repaid!" % debt.provider)
				active_debts.remove_at(i)
			else:
				# Update the debt in the array
				active_debts[i] = debt
			
			return true
	
	return false

# Trend analysis
func analyze_dependency_trend() -> Dictionary:
	if dependency_history.size() < 2:
		return {"direction": "insufficient_data", "rate": 0.0}
	
	var recent = dependency_history.slice(-5) if dependency_history.size() >= 5 else dependency_history
	
	var trend_sum = 0.0
	for i in range(1, recent.size()):
		trend_sum += recent[i].total_dependency - recent[i-1].total_dependency
	
	var avg_change = trend_sum / (recent.size() - 1)
	
	var direction = "stable"
	if avg_change > 2:
		direction = "increasing"
	elif avg_change < -2:
		direction = "decreasing"
	
	return {
		"direction": direction,
		"rate": avg_change,
		"recent_snapshots": recent.size()
	}

# Provider influence
func get_provider_influence_level(provider: String) -> float:
	var influence = 0.0
	
	for agreement in active_agreements:
		if agreement.provider == provider:
			influence += agreement.dependency_increase
	
	# Factor in active debts to this provider
	for debt in active_debts:
		if debt.provider == provider:
			influence += debt.amount / 10.0
	
	return min(100, influence)

# Emergency aid packages
func create_emergency_aid_package(situation: String, aid_type: String) -> Dictionary:
	var base_package = create_aid_agreement(situation, aid_type)
	
	if base_package.is_empty():
		return {}
	
	# Duplicate to make it writable
	base_package = base_package.duplicate(true)
	
	# Emergency multiplier increases costs
	var emergency_multiplier = 1.5
	
	base_package.emergency_multiplier = emergency_multiplier
	base_package.is_emergency = true
	
	# Increase dependency costs
	for cost_type in base_package.costs.keys():
		if cost_type.ends_with("dependency"):
			base_package.costs[cost_type] = int(base_package.costs[cost_type] * emergency_multiplier)
	
	if base_package.costs.has("debt"):
		base_package.costs.debt = int(base_package.costs.debt * emergency_multiplier)
	
	return base_package

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("military"):
		dependency_levels.military = state.military
	if state.has("economic"):
		dependency_levels.economic = state.economic
	# Note: total_debt is calculated from active_debts, not stored directly
