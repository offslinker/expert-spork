extends Node

# Military Liberation Dependency System
# Tracks consequences of seeking military aid for liberation
# Models long-term dependencies, sovereignty erosion, and debt

signal aid_accepted(provider, aid_type)
signal dependency_increased(new_level)
signal consequence_triggered(consequence)
signal debt_incurred(debt)
signal sovereignty_changed(new_level)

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
