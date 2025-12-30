extends Node

# Cultural Dominance Competition System
# Models the struggle between indigenous culture and colonial influence
# Includes cultural reclamation mechanics to counter colonizer efforts

signal dominance_shifted(new_balance)
signal territory_culturally_reclaimed(territory)
signal territory_culturally_lost(territory)
signal cultural_clash_occurred(clash_data)
signal reclamation_success(area, method)
signal colonizer_cultural_push(intensity)

# Cultural influence types
enum InfluenceType {
	INDIGENOUS,
	COLONIAL,
	CONTESTED,
	HYBRID
}

# Reclamation methods
const RECLAMATION_METHODS = {
	"grassroots_revival": {
		"name": "Grassroots Cultural Revival",
		"description": "Community-led revival of traditional practices",
		"cost": {"resources": 20, "morale": 10},
		"effectiveness": 0.7,
		"time_required": 3,
		"benefits": {
			"indigenous_influence": 15,
			"community_cohesion": 12,
			"identity_strength": 10
		},
		"risk": 0.2
	},
	"educational_programs": {
		"name": "Cultural Education Programs",
		"description": "Systematic teaching of traditional culture",
		"cost": {"resources": 35, "education": 25},
		"effectiveness": 0.8,
		"time_required": 5,
		"benefits": {
			"indigenous_influence": 20,
			"cultural_preservation": 18,
			"youth_engagement": 15
		},
		"risk": 0.3
	},
	"public_ceremonies": {
		"name": "Public Cultural Ceremonies",
		"description": "Bold public displays of traditional culture",
		"cost": {"resources": 30, "morale": 15, "political_capital": 20},
		"effectiveness": 0.9,
		"time_required": 2,
		"benefits": {
			"indigenous_influence": 25,
			"visibility": 30,
			"morale": 20
		},
		"risk": 0.6
	},
	"media_campaigns": {
		"name": "Cultural Media Campaigns",
		"description": "Use media to promote indigenous culture",
		"cost": {"resources": 45, "political_capital": 25},
		"effectiveness": 0.75,
		"time_required": 4,
		"benefits": {
			"indigenous_influence": 22,
			"international_attention": 15,
			"modern_relevance": 18
		},
		"risk": 0.25
	},
	"cultural_institutions": {
		"name": "Establish Cultural Institutions",
		"description": "Create museums, cultural centers, archives",
		"cost": {"resources": 80, "political_capital": 40, "education": 30},
		"effectiveness": 0.95,
		"time_required": 8,
		"benefits": {
			"indigenous_influence": 35,
			"cultural_preservation": 30,
			"permanence": 25,
			"legitimacy": 20
		},
		"risk": 0.4
	},
	"counter_propaganda": {
		"name": "Counter Colonial Propaganda",
		"description": "Directly challenge colonizer's cultural narrative",
		"cost": {"resources": 40, "political_capital": 35},
		"effectiveness": 0.65,
		"time_required": 3,
		"benefits": {
			"indigenous_influence": 18,
			"colonial_influence": -15,
			"awareness": 20
		},
		"risk": 0.5
	},
	"cultural_festivals": {
		"name": "Traditional Festivals",
		"description": "Revive and celebrate traditional festivals",
		"cost": {"resources": 25, "morale": 8},
		"effectiveness": 0.7,
		"time_required": 2,
		"benefits": {
			"indigenous_influence": 20,
			"morale": 25,
			"community_joy": 15,
			"visibility": 18
		},
		"risk": 0.35
	},
	"language_revival": {
		"name": "Language Reclamation",
		"description": "Aggressive revival of indigenous language",
		"cost": {"resources": 50, "education": 40},
		"effectiveness": 0.85,
		"time_required": 10,
		"benefits": {
			"indigenous_influence": 30,
			"cultural_preservation": 25,
			"identity_strength": 20,
			"linguistic_sovereignty": 25
		},
		"risk": 0.4
	}
}

# Colonizer cultural tactics
const COLONIZER_TACTICS = [
	{
		"name": "Cultural Assimilation Programs",
		"intensity": "moderate",
		"colonial_influence_gain": 20,
		"indigenous_influence_loss": 15,
		"description": "Systematic programs to replace indigenous culture"
	},
	{
		"name": "Educational Indoctrination",
		"intensity": "high",
		"colonial_influence_gain": 25,
		"indigenous_influence_loss": 20,
		"description": "Schools teach only colonial culture and history"
	},
	{
		"name": "Propaganda Campaigns",
		"intensity": "moderate",
		"colonial_influence_gain": 15,
		"indigenous_influence_loss": 10,
		"description": "Media promotes colonial superiority"
	},
	{
		"name": "Cultural Appropriation",
		"intensity": "low",
		"colonial_influence_gain": 10,
		"indigenous_influence_loss": 8,
		"description": "Co-opt indigenous culture for colonial benefit"
	},
	{
		"name": "Ban Traditional Practices",
		"intensity": "severe",
		"colonial_influence_gain": 18,
		"indigenous_influence_loss": 30,
		"description": "Outlaw indigenous cultural practices"
	},
	{
		"name": "Settler Culture Promotion",
		"intensity": "moderate",
		"colonial_influence_gain": 22,
		"indigenous_influence_loss": 12,
		"description": "Heavily promote settler culture as superior"
	}
]

# Territory cultural status
class TerritoryInfluence:
	var position: Vector2i
	var indigenous_strength: float = 50.0
	var colonial_strength: float = 50.0
	var population_alignment: float = 0.0  # -100 (fully colonial) to +100 (fully indigenous)
	var contested: bool = true
	
	func _init(pos: Vector2i):
		position = pos
	
	func get_dominant_influence() -> InfluenceType:
		if abs(indigenous_strength - colonial_strength) < 15:
			return InfluenceType.CONTESTED
		elif indigenous_strength > colonial_strength + 20:
			return InfluenceType.INDIGENOUS
		elif colonial_strength > indigenous_strength + 20:
			return InfluenceType.COLONIAL
		else:
			return InfluenceType.HYBRID
	
	func apply_indigenous_influence(amount: float):
		indigenous_strength = min(100.0, indigenous_strength + amount)
		colonial_strength = max(0.0, colonial_strength - (amount * 0.3))
		update_alignment()
	
	func apply_colonial_influence(amount: float):
		colonial_strength = min(100.0, colonial_strength + amount)
		indigenous_strength = max(0.0, indigenous_strength - (amount * 0.3))
		update_alignment()
	
	func update_alignment():
		population_alignment = indigenous_strength - colonial_strength
		contested = abs(population_alignment) < 30

var territories: Dictionary = {}  # Vector2i -> TerritoryInfluence
var global_indigenous_influence: float = 50.0
var global_colonial_influence: float = 50.0
var active_reclamation_efforts: Array = []
var cultural_clashes: Array = []

var resource_manager
var cultural_identity
var suppression_system
var colonial_centers
var map_node

func _ready():
	print("Cultural Dominance Competition system initialized")
	await get_tree().process_frame
	
	resource_manager = get_node_or_null("../ResourceManager")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	suppression_system = get_node_or_null("../SuppressionSystem")
	colonial_centers = get_node_or_null("../ColonialCenters")
	map_node = get_node_or_null("../Map")

func initialize_territory(position: Vector2i, initial_indigenous: float = 60.0):
	var territory = TerritoryInfluence.new(position)
	territory.indigenous_strength = initial_indigenous
	territory.colonial_strength = 100.0 - initial_indigenous
	territories[position] = territory
	
	return territory

func initiate_reclamation(territory: Vector2i, method_id: String) -> Dictionary:
	if not RECLAMATION_METHODS.has(method_id):
		return {"error": "Invalid reclamation method"}
	
	if not territories.has(territory):
		initialize_territory(territory)
	
	var method = RECLAMATION_METHODS[method_id]
	
	# Check costs
	if not _can_afford_costs(method.cost):
		return {"error": "Cannot afford reclamation effort", "costs": method.cost}
	
	# Pay costs
	_pay_costs(method.cost)
	
	# Create reclamation effort
	var effort = {
		"territory": territory,
		"method": method_id,
		"method_name": method.name,
		"turns_remaining": method.time_required,
		"effectiveness": method.effectiveness,
		"benefits": method.benefits,
		"risk": method.risk
	}
	
	active_reclamation_efforts.append(effort)
	
	# Immediate partial effect
	var immediate_influence = method.benefits.get("indigenous_influence", 0) * 0.3
	territories[territory].apply_indigenous_influence(immediate_influence)
	
	return {
		"success": true,
		"effort": effort,
		"message": "Reclamation effort started: " + method.name
	}

func process_turn(current_turn: int):
	# Process ongoing reclamation efforts
	var completed_efforts = []
	
	for i in range(active_reclamation_efforts.size() - 1, -1, -1):
		var effort = active_reclamation_efforts[i]
		effort.turns_remaining -= 1
		
		if effort.turns_remaining <= 0:
			# Complete the reclamation
			var success = _complete_reclamation(effort)
			if success:
				completed_efforts.append(effort)
			active_reclamation_efforts.remove_at(i)
	
	# Colonizer responds with cultural tactics
	_process_colonizer_cultural_tactics()
	
	# Calculate global dominance
	_update_global_dominance()
	
	# Check for cultural clashes
	_check_cultural_clashes()
	
	return completed_efforts

func _complete_reclamation(effort: Dictionary) -> bool:
	var territory = effort.territory
	
	if not territories.has(territory):
		return false
	
	# Risk check
	var risk_roll = randf()
	var suppression_modifier = 0.0
	if suppression_system and suppression_system.is_active:
		suppression_modifier = suppression_system.suppression_level * 0.2
	
	if risk_roll < (effort.risk + suppression_modifier):
		# Effort discovered/disrupted
		print("Reclamation effort disrupted: ", effort.method_name)
		
		# Reduced benefits
		for benefit in effort.benefits.keys():
			var amount = effort.benefits[benefit] * 0.3
			if benefit == "indigenous_influence":
				territories[territory].apply_indigenous_influence(amount)
			elif benefit != "colonial_influence":
				if resource_manager:
					resource_manager.add_resource(benefit, amount)
		
		return false
	
	# Success - apply full benefits
	for benefit in effort.benefits.keys():
		var amount = effort.benefits[benefit]
		
		if benefit == "indigenous_influence":
			territories[territory].apply_indigenous_influence(amount * effort.effectiveness)
		elif benefit == "colonial_influence":
			# Negative value to reduce colonial influence
			territories[territory].apply_colonial_influence(amount)
		else:
			if resource_manager:
				resource_manager.add_resource(benefit, amount)
	
	# Check if territory culturally reclaimed
	var influence = territories[territory]
	if influence.get_dominant_influence() == InfluenceType.INDIGENOUS:
		emit_signal("territory_culturally_reclaimed", territory)
		emit_signal("reclamation_success", territory, effort.method_name)
	
	print("Reclamation successful: ", effort.method_name, " at ", territory)
	return true

func _process_colonizer_cultural_tactics():
	# Colonizer attempts cultural domination
	if not suppression_system or not suppression_system.is_active:
		return
	
	# Choose a tactic based on suppression level
	var intensity_index = int(suppression_system.suppression_level * (COLONIZER_TACTICS.size() - 1))
	intensity_index = clamp(intensity_index, 0, COLONIZER_TACTICS.size() - 1)
	
	var tactic = COLONIZER_TACTICS[intensity_index]
	
	# Apply to random territories
	var target_count = randi() % 3 + 1
	var territory_keys = territories.keys()
	
	for i in range(min(target_count, territory_keys.size())):
		var random_territory = territory_keys[randi() % territory_keys.size()]
		var territory = territories[random_territory]
		
		territory.apply_colonial_influence(tactic.colonial_influence_gain)
		
		# Check if territory lost to colonial influence
		if territory.get_dominant_influence() == InfluenceType.COLONIAL:
			emit_signal("territory_culturally_lost", random_territory)
	
	emit_signal("colonizer_cultural_push", tactic.intensity)

func _update_global_dominance():
	var total_indigenous = 0.0
	var total_colonial = 0.0
	var territory_count = territories.size()
	
	if territory_count == 0:
		return
	
	for territory in territories.values():
		total_indigenous += territory.indigenous_strength
		total_colonial += territory.colonial_strength
	
	global_indigenous_influence = total_indigenous / territory_count
	global_colonial_influence = total_colonial / territory_count
	
	var balance = global_indigenous_influence - global_colonial_influence
	emit_signal("dominance_shifted", balance)

func _check_cultural_clashes():
	# Identify contested territories where cultural clash occurs
	for pos in territories.keys():
		var territory = territories[pos]
		
		if territory.contested and abs(territory.population_alignment) < 20:
			# High tension cultural clash
			var clash = {
				"territory": pos,
				"indigenous_strength": territory.indigenous_strength,
				"colonial_strength": territory.colonial_strength,
				"tension_level": 100 - abs(territory.population_alignment)
			}
			
			cultural_clashes.append(clash)
			emit_signal("cultural_clash_occurred", clash)

func get_territory_status(position: Vector2i) -> Dictionary:
	if not territories.has(position):
		return {}
	
	var territory = territories[position]
	return {
		"position": position,
		"indigenous_strength": territory.indigenous_strength,
		"colonial_strength": territory.colonial_strength,
		"dominant_influence": InfluenceType.keys()[territory.get_dominant_influence()],
		"population_alignment": territory.population_alignment,
		"contested": territory.contested
	}

func get_all_territories_status() -> Array:
	var statuses = []
	for pos in territories.keys():
		statuses.append(get_territory_status(pos))
	return statuses

func get_global_dominance_balance() -> Dictionary:
	return {
		"indigenous_influence": global_indigenous_influence,
		"colonial_influence": global_colonial_influence,
		"balance": global_indigenous_influence - global_colonial_influence,
		"indigenous_territories": count_territories_by_influence(InfluenceType.INDIGENOUS),
		"colonial_territories": count_territories_by_influence(InfluenceType.COLONIAL),
		"contested_territories": count_territories_by_influence(InfluenceType.CONTESTED)
	}

func count_territories_by_influence(influence_type: InfluenceType) -> int:
	var count = 0
	for territory in territories.values():
		if territory.get_dominant_influence() == influence_type:
			count += 1
	return count

func get_available_reclamation_methods(game_state: Dictionary) -> Array:
	var available = []
	
	for method_id in RECLAMATION_METHODS.keys():
		var method = RECLAMATION_METHODS[method_id].duplicate(true)
		method.id = method_id
		method.can_afford = _can_afford_costs(method.cost)
		available.append(method)
	
	return available

func get_cultural_clash_zones() -> Array:
	return cultural_clashes.duplicate()

func calculate_cultural_victory_progress() -> float:
	# Cultural victory requires dominance across most territories
	var indigenous_territories = count_territories_by_influence(InfluenceType.INDIGENOUS)
	var total_territories = territories.size()
	
	if total_territories == 0:
		return 0.0
	
	var territory_percentage = (indigenous_territories * 100.0) / total_territories
	var global_balance = global_indigenous_influence - global_colonial_influence
	
	# Combine territory control and global influence
	var progress = (territory_percentage * 0.6) + (max(0, global_balance) * 0.4)
	
	return min(100.0, progress)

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

func get_reclamation_recommendations(territory: Vector2i) -> Array:
	if not territories.has(territory):
		return []
	
	var territory_data = territories[territory]
	var recommendations = []
	
	# Recommend based on territory status
	if territory_data.colonial_strength > 70:
		recommendations.append({
			"method": "counter_propaganda",
			"reason": "Strong colonial influence requires direct challenge"
		})
		recommendations.append({
			"method": "grassroots_revival",
			"reason": "Build indigenous support from ground up"
		})
	elif territory_data.contested:
		recommendations.append({
			"method": "public_ceremonies",
			"reason": "Bold display can tip balance"
		})
		recommendations.append({
			"method": "cultural_festivals",
			"reason": "Celebrate culture publicly in contested area"
		})
	else:
		recommendations.append({
			"method": "cultural_institutions",
			"reason": "Solidify indigenous dominance permanently"
		})
	
	return recommendations

func get_colonizer_next_likely_tactics() -> Array:
	if not suppression_system:
		return []
	
	var likely_tactics = []
	var suppression = suppression_system.suppression_level
	
	# Predict based on current suppression level
	for tactic in COLONIZER_TACTICS:
		var likelihood = 0.0
		
		if tactic.intensity == "severe" and suppression > 0.7:
			likelihood = 0.8
		elif tactic.intensity == "high" and suppression > 0.5:
			likelihood = 0.7
		elif tactic.intensity == "moderate" and suppression > 0.3:
			likelihood = 0.6
		else:
			likelihood = 0.3
		
		likely_tactics.append({
			"tactic": tactic.name,
			"likelihood": likelihood,
			"impact": tactic.colonial_influence_gain
		})
	
	return likely_tactics
