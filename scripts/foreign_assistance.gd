extends Node

# Foreign Military Assistance System
# Manages relationships with foreign powers, aid packages, and long-term consequences

signal assistance_offered(provider, package)
signal assistance_accepted(provider, package)
signal assistance_rejected(provider, package)
signal relationship_changed(provider, new_level)
signal aid_delivered(provider, package, resources)
signal condition_imposed(provider, condition)
signal condition_violated(condition)

# Foreign power types with different motivations
enum PowerType {
	IDEOLOGICAL_ALLY,      # Shares ideology, offers ideological support
	REGIONAL_RIVAL,        # Opposes colonizer for regional reasons
	GLOBAL_COMPETITOR,     # Global rival to colonial power
	OPPORTUNIST,           # Seeks influence regardless of ideology
	HUMANITARIAN           # Genuinely humanitarian (rare, limited aid)
}

# Aid package types
const ASSISTANCE_PACKAGES = {
	"weapons_small": {
		"name": "Small Arms Shipment",
		"description": "Basic firearms and ammunition for resistance fighters",
		"provider_types": [PowerType.IDEOLOGICAL_ALLY, PowerType.REGIONAL_RIVAL, PowerType.GLOBAL_COMPETITOR],
		"benefits": {
			"military_strength": 15,
			"resistance_power": 10,
			"morale": 5
		},
		"immediate_cost": {
			"political_capital": 10
		},
		"conditions": [
			{
				"type": "political_alignment",
				"description": "Must publicly support provider's ideology",
				"ongoing_cost": {"sovereignty": -5, "cultural_influence": -3}
			}
		],
		"dependency_risk": 15,
		"delivery_turns": 2
	},
	"weapons_heavy": {
		"name": "Heavy Weapons Package",
		"description": "Artillery, anti-armor weapons, and advanced equipment",
		"provider_types": [PowerType.GLOBAL_COMPETITOR, PowerType.REGIONAL_RIVAL],
		"benefits": {
			"military_strength": 35,
			"resistance_power": 25,
			"tactical_capability": 20
		},
		"immediate_cost": {
			"political_capital": 25,
			"international_reputation": -10
		},
		"conditions": [
			{
				"type": "military_advisors",
				"description": "Must accept foreign military advisors",
				"ongoing_cost": {"sovereignty": -15, "military_autonomy": -20}
			},
			{
				"type": "resource_concessions",
				"description": "Grant access to strategic resources",
				"ongoing_cost": {"sovereignty": -10, "economic_independence": -15}
			}
		],
		"dependency_risk": 35,
		"delivery_turns": 4
	},
	"training_program": {
		"name": "Military Training Program",
		"description": "Comprehensive training for resistance fighters",
		"provider_types": [PowerType.IDEOLOGICAL_ALLY, PowerType.GLOBAL_COMPETITOR],
		"benefits": {
			"military_strength": 20,
			"tactical_knowledge": 30,
			"unit_effectiveness": 25
		},
		"immediate_cost": {
			"political_capital": 20
		},
		"conditions": [
			{
				"type": "ideological_education",
				"description": "Fighters receive ideological indoctrination",
				"ongoing_cost": {"cultural_autonomy": -15, "sovereignty": -8}
			},
			{
				"type": "training_bases",
				"description": "Must allow training bases on territory",
				"ongoing_cost": {"sovereignty": -12, "territorial_control": -5}
			}
		],
		"dependency_risk": 25,
		"delivery_turns": 6
	},
	"direct_intervention": {
		"name": "Direct Military Intervention",
		"description": "Foreign troops join the fight directly",
		"provider_types": [PowerType.GLOBAL_COMPETITOR],
		"benefits": {
			"military_strength": 60,
			"immediate_power": 50,
			"victory_chance": 40
		},
		"immediate_cost": {
			"political_capital": 50,
			"international_reputation": -20
		},
		"conditions": [
			{
				"type": "permanent_bases",
				"description": "Foreign power gains permanent military bases",
				"ongoing_cost": {"sovereignty": -30, "territorial_control": -20}
			},
			{
				"type": "political_system",
				"description": "Must adopt provider's political system",
				"ongoing_cost": {"sovereignty": -40, "cultural_autonomy": -25}
			},
			{
				"type": "exclusive_alliance",
				"description": "Cannot seek aid from provider's rivals",
				"ongoing_cost": {"diplomatic_freedom": -50}
			}
		],
		"dependency_risk": 60,
		"delivery_turns": 3
	},
	"intelligence_support": {
		"name": "Intelligence Sharing",
		"description": "Access to intelligence networks and surveillance",
		"provider_types": [PowerType.GLOBAL_COMPETITOR, PowerType.REGIONAL_RIVAL, PowerType.OPPORTUNIST],
		"benefits": {
			"tactical_advantage": 30,
			"enemy_intelligence": 40,
			"operational_success": 20
		},
		"immediate_cost": {
			"political_capital": 15
		},
		"conditions": [
			{
				"type": "intelligence_sharing",
				"description": "Must share all intelligence with provider",
				"ongoing_cost": {"sovereignty": -10, "information_control": -20}
			},
			{
				"type": "surveillance_access",
				"description": "Provider monitors your communications",
				"ongoing_cost": {"privacy": -25, "sovereignty": -8}
			}
		],
		"dependency_risk": 20,
		"delivery_turns": 1
	},
	"humanitarian_aid": {
		"name": "Humanitarian Aid Package",
		"description": "Medical supplies, food, and non-military support",
		"provider_types": [PowerType.HUMANITARIAN, PowerType.IDEOLOGICAL_ALLY],
		"benefits": {
			"population_health": 20,
			"morale": 15,
			"international_support": 10
		},
		"immediate_cost": {
			"political_capital": 5
		},
		"conditions": [
			{
				"type": "transparency",
				"description": "Must allow international observers",
				"ongoing_cost": {"operational_security": -10}
			}
		],
		"dependency_risk": 5,
		"delivery_turns": 2
	},
	"financial_support": {
		"name": "Financial Aid Package",
		"description": "Direct financial support for resistance operations",
		"provider_types": [PowerType.GLOBAL_COMPETITOR, PowerType.OPPORTUNIST],
		"benefits": {
			"resources": 100,
			"operational_funding": 50,
			"economic_stability": 15
		},
		"immediate_cost": {
			"political_capital": 30
		},
		"conditions": [
			{
				"type": "economic_alignment",
				"description": "Must align economic policies with provider",
				"ongoing_cost": {"sovereignty": -20, "economic_independence": -30}
			},
			{
				"type": "debt_obligation",
				"description": "Massive debt to be repaid after independence",
				"ongoing_cost": {"future_sovereignty": -25}
			}
		],
		"dependency_risk": 40,
		"delivery_turns": 1
	}
}

# Foreign powers with different characteristics
var foreign_powers = {}
var active_assistance = []
var relationship_levels = {}
var imposed_conditions = []
var delivery_queue = []

var dependency_system
var resource_manager
var game_manager

func _ready():
	print("Foreign Assistance system initialized")
	await get_tree().process_frame
	
	dependency_system = get_node_or_null("../DependencySystem")
	resource_manager = get_node_or_null("../ResourceManager")
	game_manager = get_node_or_null("../GameManager")
	
	_initialize_foreign_powers()

func _initialize_foreign_powers():
	foreign_powers = {
		"northern_empire": {
			"name": "Northern Empire",
			"type": PowerType.GLOBAL_COMPETITOR,
			"motivation": "Weaken colonial power's influence",
			"reliability": 0.7,
			"relationship": 50,
			"available_packages": ["weapons_heavy", "direct_intervention", "training_program", "financial_support"]
		},
		"eastern_alliance": {
			"name": "Eastern Alliance",
			"type": PowerType.IDEOLOGICAL_ALLY,
			"motivation": "Support liberation movements globally",
			"reliability": 0.8,
			"relationship": 60,
			"available_packages": ["weapons_small", "training_program", "humanitarian_aid"]
		},
		"southern_federation": {
			"name": "Southern Federation",
			"type": PowerType.REGIONAL_RIVAL,
			"motivation": "Oppose colonizer's regional dominance",
			"reliability": 0.6,
			"relationship": 40,
			"available_packages": ["weapons_small", "weapons_heavy", "intelligence_support"]
		},
		"western_coalition": {
			"name": "Western Coalition",
			"type": PowerType.OPPORTUNIST,
			"motivation": "Gain influence in region",
			"reliability": 0.5,
			"relationship": 30,
			"available_packages": ["intelligence_support", "financial_support"]
		},
		"international_aid": {
			"name": "International Aid Organizations",
			"type": PowerType.HUMANITARIAN,
			"motivation": "Reduce human suffering",
			"reliability": 0.9,
			"relationship": 70,
			"available_packages": ["humanitarian_aid"]
		}
	}
	
	for power in foreign_powers.keys():
		relationship_levels[power] = foreign_powers[power].relationship

func get_available_assistance(game_state: Dictionary) -> Array:
	var available = []
	
	for power_id in foreign_powers.keys():
		var power = foreign_powers[power_id]
		
		# Check if relationship is good enough
		if relationship_levels[power_id] < 30:
			continue
		
		for package_id in power.available_packages:
			if not ASSISTANCE_PACKAGES.has(package_id):
				continue
			
			var package = ASSISTANCE_PACKAGES[package_id].duplicate(true)
			package.provider_id = power_id
			package.provider_name = power.name
			package.package_id = package_id
			package.reliability = power.reliability
			
			available.append(package)
	
	return available

func request_assistance(provider_id: String, package_id: String) -> Dictionary:
	if not foreign_powers.has(provider_id):
		return {"error": "Unknown provider"}
	
	if not ASSISTANCE_PACKAGES.has(package_id):
		return {"error": "Unknown package"}
	
	var power = foreign_powers[provider_id]
	if not power.available_packages.has(package_id):
		return {"error": "Package not available from this provider"}
	
	var package = ASSISTANCE_PACKAGES[package_id].duplicate(true)
	package.provider_id = provider_id
	package.provider_name = power.name
	package.package_id = package_id
	
	# Check if player can afford immediate costs
	if not _can_afford_costs(package.immediate_cost):
		return {"error": "Cannot afford immediate costs", "costs": package.immediate_cost}
	
	# Offer made
	emit_signal("assistance_offered", power.name, package)
	
	return {
		"success": true,
		"package": package,
		"provider": power.name
	}

func accept_assistance(provider_id: String, package_id: String) -> Dictionary:
	var request_result = request_assistance(provider_id, package_id)
	
	if request_result.has("error"):
		return request_result
	
	var package = request_result.package
	
	# Pay immediate costs
	_pay_costs(package.immediate_cost)
	
	# Add to active assistance
	var assistance_record = {
		"provider_id": provider_id,
		"provider_name": package.provider_name,
		"package_id": package_id,
		"package_name": package.name,
		"benefits": package.benefits,
		"conditions": package.conditions,
		"dependency_risk": package.dependency_risk,
		"accepted_turn": 0,  # Will be set by game manager
		"delivery_turn": package.delivery_turns,
		"delivered": false
	}
	
	active_assistance.append(assistance_record)
	
	# Add to delivery queue
	delivery_queue.append({
		"assistance": assistance_record,
		"turns_remaining": package.delivery_turns
	})
	
	# Impose conditions
	for condition in package.conditions:
		var imposed = condition.duplicate(true)
		imposed.provider_id = provider_id
		imposed.package_id = package_id
		imposed_conditions.append(imposed)
		emit_signal("condition_imposed", provider_id, imposed)
	
	# Update dependency if system available
	if dependency_system:
		dependency_system.accept_aid_agreement(package.provider_name, package_id)
	
	# Improve relationship slightly
	_modify_relationship(provider_id, 5)
	
	emit_signal("assistance_accepted", package.provider_name, package)
	
	return {
		"success": true,
		"assistance": assistance_record,
		"message": "Assistance accepted - delivery in %d turns" % package.delivery_turns
	}

func reject_assistance(provider_id: String, package_id: String):
	var power = foreign_powers.get(provider_id, {})
	var package = ASSISTANCE_PACKAGES.get(package_id, {})
	
	# Slightly damage relationship
	_modify_relationship(provider_id, -3)
	
	emit_signal("assistance_rejected", power.get("name", ""), package.get("name", ""))

func process_turn(current_turn: int):
	# Process deliveries
	var completed_deliveries = []
	
	for i in range(delivery_queue.size() - 1, -1, -1):
		var delivery = delivery_queue[i]
		delivery.turns_remaining -= 1
		
		if delivery.turns_remaining <= 0:
			# Deliver aid
			_deliver_assistance(delivery.assistance)
			completed_deliveries.append(delivery)
			delivery_queue.remove_at(i)
	
	# Apply ongoing condition costs
	for condition in imposed_conditions:
		_apply_ongoing_costs(condition.ongoing_cost)
	
	return completed_deliveries

func _deliver_assistance(assistance: Dictionary):
	assistance.delivered = true
	
	# Apply benefits
	var benefits = assistance.benefits
	
	if resource_manager:
		for resource in benefits.keys():
			resource_manager.add_resource(resource, benefits[resource])
	
	emit_signal("aid_delivered", assistance.provider_name, assistance.package_name, benefits)
	
	print("Aid delivered: %s from %s" % [assistance.package_name, assistance.provider_name])

func _can_afford_costs(costs: Dictionary) -> bool:
	if not resource_manager:
		return true
	
	for resource in costs.keys():
		if resource_manager.get_resource(resource) < costs[resource]:
			return false
	
	return true

func _pay_costs(costs: Dictionary):
	if not resource_manager:
		return
	
	for resource in costs.keys():
		resource_manager.add_resource(resource, -costs[resource])

func _apply_ongoing_costs(costs: Dictionary):
	if not resource_manager:
		return
	
	for resource in costs.keys():
		resource_manager.add_resource(resource, costs[resource])

func _modify_relationship(provider_id: String, change: int):
	if not relationship_levels.has(provider_id):
		return
	
	relationship_levels[provider_id] = clamp(relationship_levels[provider_id] + change, 0, 100)
	emit_signal("relationship_changed", provider_id, relationship_levels[provider_id])

func get_active_assistance() -> Array:
	return active_assistance.duplicate()

func get_imposed_conditions() -> Array:
	return imposed_conditions.duplicate()

func get_relationship_level(provider_id: String) -> int:
	return relationship_levels.get(provider_id, 0)

func get_total_dependency() -> int:
	var total = 0
	for assistance in active_assistance:
		total += assistance.dependency_risk
	return min(100, total)

func check_condition_violations(game_state: Dictionary) -> Array:
	var violations = []
	
	for condition in imposed_conditions:
		var violated = false
		
		match condition.type:
			"political_alignment":
				if game_state.get("aligned_with_" + condition.provider_id, false) == false:
					violated = true
			
			"exclusive_alliance":
				# Check if player has accepted aid from rival powers
				var has_rival_aid = false
				for assistance in active_assistance:
					if assistance.provider_id != condition.provider_id:
						var provider = foreign_powers.get(assistance.provider_id, {})
						if _are_rivals(condition.provider_id, assistance.provider_id):
							has_rival_aid = true
							break
				violated = has_rival_aid
		
		if violated:
			violations.append(condition)
			emit_signal("condition_violated", condition)
	
	return violations

func _are_rivals(power1_id: String, power2_id: String) -> bool:
	# Simple rivalry check - could be expanded with rivalry matrix
	var rivalries = {
		"northern_empire": ["western_coalition"],
		"western_coalition": ["northern_empire", "eastern_alliance"],
		"eastern_alliance": ["western_coalition"]
	}
	
	if rivalries.has(power1_id):
		return rivalries[power1_id].has(power2_id)
	
	return false

func get_dependency_consequences() -> Array:
	var total_dependency = get_total_dependency()
	var consequences = []
	
	if total_dependency > 70:
		consequences.append({
			"severity": "critical",
			"description": "Near-total dependence on foreign powers",
			"effects": "Severely compromised sovereignty and autonomy"
		})
	elif total_dependency > 50:
		consequences.append({
			"severity": "major",
			"description": "Heavy dependence on foreign support",
			"effects": "Significant loss of independence in decision-making"
		})
	elif total_dependency > 30:
		consequences.append({
			"severity": "moderate",
			"description": "Notable reliance on foreign assistance",
			"effects": "Some constraints on autonomous action"
		})
	
	return consequences

func get_power_details(provider_id: String) -> Dictionary:
	return foreign_powers.get(provider_id, {})

func get_package_details(package_id: String) -> Dictionary:
	return ASSISTANCE_PACKAGES.get(package_id, {})
