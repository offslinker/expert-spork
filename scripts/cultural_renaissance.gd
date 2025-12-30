extends Node

# Cultural Renaissance Path Mechanics
# Implements soft power projection and cultural reclamation as liberation strategy
# Alternative to armed resistance with focus on culture, education, and international support

signal renaissance_started()
signal renaissance_milestone_reached(milestone)
signal soft_power_increased(category, amount)
signal cultural_influence_expanded(territory)
signal international_recognition_gained(level)
signal cultural_victory_achieved()

# Renaissance stages
enum RenaissanceStage {
	DORMANT,           # Cultural activities suppressed
	AWAKENING,         # Initial cultural revival
	FLOURISHING,       # Strong cultural presence
	ASCENDANT,         # Dominant cultural force
	VICTORIOUS         # Cultural liberation achieved
}

# Soft power categories
const SOFT_POWER_CATEGORIES = {
	"artistic": {
		"name": "Artistic Expression",
		"description": "Music, visual arts, performance",
		"activities": [
			{
				"name": "Underground Art Exhibitions",
				"cost": {"resources": 15, "morale": 5},
				"benefits": {"artistic_power": 10, "cultural_preservation": 5, "international_attention": 3},
				"risk": 0.2
			},
			{
				"name": "Traditional Music Performances",
				"cost": {"resources": 20, "morale": 3},
				"benefits": {"artistic_power": 12, "morale": 10, "identity_strength": 5},
				"risk": 0.25
			},
			{
				"name": "Cultural Theater Productions",
				"cost": {"resources": 30, "education": 10},
				"benefits": {"artistic_power": 15, "international_support": 8, "morale": 8},
				"risk": 0.3
			},
			{
				"name": "International Art Tours",
				"cost": {"resources": 50, "political_capital": 20},
				"benefits": {"artistic_power": 20, "international_recognition": 15, "funding": 30},
				"risk": 0.1
			}
		]
	},
	"literary": {
		"name": "Literary & Intellectual",
		"description": "Writing, poetry, scholarship",
		"activities": [
			{
				"name": "Underground Publishing",
				"cost": {"resources": 25, "education": 15},
				"benefits": {"literary_power": 12, "resistance_ideology": 10, "morale": 5},
				"risk": 0.3
			},
			{
				"name": "Poetry Circles",
				"cost": {"resources": 10, "morale": 5},
				"benefits": {"literary_power": 8, "cultural_preservation": 8, "identity_strength": 6},
				"risk": 0.15
			},
			{
				"name": "Historical Documentation",
				"cost": {"resources": 20, "education": 20},
				"benefits": {"literary_power": 10, "cultural_preservation": 15, "international_support": 5},
				"risk": 0.2
			},
			{
				"name": "International Publications",
				"cost": {"resources": 40, "education": 25, "political_capital": 15},
				"benefits": {"literary_power": 18, "international_recognition": 20, "diplomatic_support": 12},
				"risk": 0.15
			}
		]
	},
	"educational": {
		"name": "Educational Revival",
		"description": "Schools, language, knowledge transmission",
		"activities": [
			{
				"name": "Secret Language Schools",
				"cost": {"resources": 30, "education": 20},
				"benefits": {"educational_power": 15, "cultural_preservation": 20, "identity_strength": 10},
				"risk": 0.35
			},
			{
				"name": "Traditional Knowledge Circles",
				"cost": {"resources": 15, "morale": 5},
				"benefits": {"educational_power": 10, "cultural_preservation": 12, "wisdom": 8},
				"risk": 0.2
			},
			{
				"name": "Underground Universities",
				"cost": {"resources": 50, "education": 40},
				"benefits": {"educational_power": 25, "resistance_intellect": 20, "morale": 15},
				"risk": 0.4
			},
			{
				"name": "International Scholarship Programs",
				"cost": {"resources": 60, "political_capital": 25, "education": 30},
				"benefits": {"educational_power": 20, "international_recognition": 18, "diplomatic_capital": 15},
				"risk": 0.1
			}
		]
	},
	"diplomatic": {
		"name": "Diplomatic & Political",
		"description": "International advocacy and soft diplomacy",
		"activities": [
			{
				"name": "International Advocacy Campaigns",
				"cost": {"resources": 40, "political_capital": 30},
				"benefits": {"diplomatic_power": 20, "international_support": 15, "pressure_on_colonizer": 10},
				"risk": 0.15
			},
			{
				"name": "Cultural Exchange Programs",
				"cost": {"resources": 35, "political_capital": 20},
				"benefits": {"diplomatic_power": 15, "international_recognition": 12, "cultural_influence": 10},
				"risk": 0.1
			},
			{
				"name": "UN/International Petitions",
				"cost": {"resources": 50, "political_capital": 40},
				"benefits": {"diplomatic_power": 25, "international_pressure": 20, "legitimacy": 15},
				"risk": 0.2
			},
			{
				"name": "Sympathetic Media Campaigns",
				"cost": {"resources": 45, "political_capital": 25},
				"benefits": {"diplomatic_power": 18, "international_support": 18, "funding": 25},
				"risk": 0.12
			}
		]
	},
	"spiritual": {
		"name": "Spiritual & Religious",
		"description": "Traditional practices and spiritual heritage",
		"activities": [
			{
				"name": "Sacred Site Preservation",
				"cost": {"resources": 25, "morale": 10},
				"benefits": {"spiritual_power": 15, "cultural_preservation": 18, "identity_strength": 12},
				"risk": 0.25
			},
			{
				"name": "Underground Ceremonies",
				"cost": {"resources": 20, "morale": 5},
				"benefits": {"spiritual_power": 12, "morale": 15, "community_cohesion": 10},
				"risk": 0.3
			},
			{
				"name": "Spiritual Leadership Development",
				"cost": {"resources": 30, "education": 15},
				"benefits": {"spiritual_power": 14, "resistance_morale": 12, "wisdom": 10},
				"risk": 0.2
			},
			{
				"name": "Interfaith Dialogue",
				"cost": {"resources": 35, "political_capital": 15},
				"benefits": {"spiritual_power": 10, "international_support": 14, "tolerance": 8},
				"risk": 0.15
			}
		]
	}
}

# Renaissance milestones
const MILESTONES = [
	{
		"name": "Cultural Awakening",
		"threshold": 100,
		"effects": {"morale": 20, "international_attention": 10},
		"description": "The people rediscover their cultural heritage"
	},
	{
		"name": "International Recognition",
		"threshold": 250,
		"effects": {"international_support": 25, "diplomatic_capital": 30},
		"description": "Global community acknowledges your cultural significance"
	},
	{
		"name": "Cultural Ascendancy",
		"threshold": 400,
		"effects": {"sovereignty": 15, "colonizer_legitimacy": -20},
		"description": "Your culture becomes a regional/global force"
	},
	{
		"name": "Soft Power Dominance",
		"threshold": 600,
		"effects": {"sovereignty": 25, "colonizer_legitimacy": -35, "international_pressure": 40},
		"description": "Cultural influence surpasses colonial control"
	},
	{
		"name": "Cultural Liberation",
		"threshold": 800,
		"effects": {"independence": 100},
		"description": "Cultural renaissance achieves liberation"
	}
]

# International pressure effects
const PRESSURE_THRESHOLDS = [
	{
		"level": 30,
		"effects": ["International observers arrive", "Media attention increases"],
		"colonizer_response": "Defensive PR campaigns"
	},
	{
		"level": 50,
		"effects": ["Economic sanctions considered", "Diplomatic isolation begins"],
		"colonizer_response": "Minor concessions offered"
	},
	{
		"level": 70,
		"effects": ["Sanctions imposed", "International condemnation"],
		"colonizer_response": "Negotiations forced"
	},
	{
		"level": 90,
		"effects": ["Withdrawal pressure", "Loss of legitimacy"],
		"colonizer_response": "Retreat from occupation"
	}
]

var current_stage = RenaissanceStage.DORMANT
var soft_power_levels = {
	"artistic": 0,
	"literary": 0,
	"educational": 0,
	"diplomatic": 0,
	"spiritual": 0
}
var total_soft_power = 0
var international_recognition = 0
var cultural_territories = []
var active_activities = []
var milestones_achieved = []

var resource_manager
var cultural_identity
var suppression_system
var game_manager

func _ready():
	print("Cultural Renaissance system initialized")
	await get_tree().process_frame
	
	resource_manager = get_node_or_null("../ResourceManager")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	suppression_system = get_node_or_null("../SuppressionSystem")
	game_manager = get_node_or_null("../GameManager")

func start_renaissance() -> Dictionary:
	if current_stage != RenaissanceStage.DORMANT:
		return {"error": "Renaissance already active"}
	
	current_stage = RenaissanceStage.AWAKENING
	emit_signal("renaissance_started")
	
	return {
		"success": true,
		"message": "Cultural renaissance has begun",
		"stage": "AWAKENING"
	}

func get_available_activities(category: String) -> Array:
	if not SOFT_POWER_CATEGORIES.has(category):
		return []
	
	return SOFT_POWER_CATEGORIES[category].activities.duplicate(true)

func initiate_activity(category: String, activity_name: String) -> Dictionary:
	if not SOFT_POWER_CATEGORIES.has(category):
		return {"error": "Invalid category"}
	
	var activities = SOFT_POWER_CATEGORIES[category].activities
	var activity = null
	
	for act in activities:
		if act.name == activity_name:
			activity = act.duplicate(true)
			break
	
	if not activity:
		return {"error": "Activity not found"}
	
	# Check if can afford
	if not _can_afford_costs(activity.cost):
		return {"error": "Cannot afford activity costs", "costs": activity.cost}
	
	# Pay costs
	_pay_costs(activity.cost)
	
	# Roll for discovery/suppression risk
	var discovered = false
	if suppression_system and suppression_system.is_active:
		var risk_roll = randf()
		var suppression_modifier = suppression_system.suppression_level * 0.3
		discovered = risk_roll < (activity.risk + suppression_modifier)
	
	if discovered:
		return _handle_discovery(category, activity)
	
	# Apply benefits
	_apply_benefits(activity.benefits, category)
	
	# Track activity
	active_activities.append({
		"category": category,
		"name": activity_name,
		"turn_initiated": 0  # Will be set by game manager
	})
	
	return {
		"success": true,
		"activity": activity_name,
		"benefits": activity.benefits,
		"discovered": false
	}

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

func _apply_benefits(benefits: Dictionary, category: String):
	if not resource_manager:
		return
	
	for benefit in benefits.keys():
		var amount = benefits[benefit]
		
		# Check if this is a soft power category
		if benefit.ends_with("_power"):
			var power_category = benefit.replace("_power", "")
			if soft_power_levels.has(power_category):
				soft_power_levels[power_category] += amount
				emit_signal("soft_power_increased", power_category, amount)
		
		# Special handling for international recognition
		elif benefit == "international_recognition":
			international_recognition += amount
			emit_signal("international_recognition_gained", international_recognition)
		
		# All other benefits go to resource manager
		else:
			resource_manager.add_resource(benefit, amount)
	
	# Update total soft power
	_recalculate_total_soft_power()
	
	# Check for milestones
	_check_milestones()

func _recalculate_total_soft_power():
	total_soft_power = 0
	for category in soft_power_levels.keys():
		total_soft_power += soft_power_levels[category]
	
	# Update stage based on total soft power
	_update_renaissance_stage()

func _update_renaissance_stage():
	var new_stage = current_stage
	
	if total_soft_power >= 600:
		new_stage = RenaissanceStage.VICTORIOUS
	elif total_soft_power >= 400:
		new_stage = RenaissanceStage.ASCENDANT
	elif total_soft_power >= 200:
		new_stage = RenaissanceStage.FLOURISHING
	elif total_soft_power >= 50:
		new_stage = RenaissanceStage.AWAKENING
	else:
		new_stage = RenaissanceStage.DORMANT
	
	if new_stage != current_stage:
		current_stage = new_stage
		print("Renaissance stage advanced to: ", RenaissanceStage.keys()[current_stage])

func _check_milestones():
	for milestone in MILESTONES:
		# Check if already achieved
		var already_achieved = false
		for achieved in milestones_achieved:
			if achieved.name == milestone.name:
				already_achieved = true
				break
		
		if already_achieved:
			continue
		
		# Check if threshold reached
		if total_soft_power >= milestone.threshold:
			milestones_achieved.append(milestone.duplicate())
			
			# Apply effects
			if resource_manager:
				for effect in milestone.effects.keys():
					resource_manager.add_resource(effect, milestone.effects[effect])
			
			emit_signal("renaissance_milestone_reached", milestone)
			print("Milestone achieved: ", milestone.name)

func _handle_discovery(category: String, activity: Dictionary) -> Dictionary:
	print("Activity discovered by colonial authorities: ", activity.name)
	
	# Trigger suppression response
	if suppression_system:
		suppression_system.increase_suppression(0.1)
	
	# Lose some benefits
	var reduced_benefits = {}
	for benefit in activity.benefits.keys():
		reduced_benefits[benefit] = int(activity.benefits[benefit] * 0.3)
	
	_apply_benefits(reduced_benefits, category)
	
	# Apply penalties
	if resource_manager:
		resource_manager.add_resource("morale", -15)
		resource_manager.add_resource("resources", -20)
	
	return {
		"success": false,
		"discovered": true,
		"activity": activity.name,
		"consequences": "Activity discovered - reduced benefits and increased suppression",
		"benefits": reduced_benefits
	}

func calculate_international_pressure() -> int:
	var pressure = 0
	
	# Base pressure from soft power
	pressure += int(total_soft_power / 10)
	
	# Additional pressure from international recognition
	pressure += international_recognition
	
	# Bonus from diplomatic soft power
	pressure += soft_power_levels.diplomatic
	
	return min(100, pressure)

func get_pressure_effects() -> Array:
	var pressure = calculate_international_pressure()
	var effects = []
	
	for threshold in PRESSURE_THRESHOLDS:
		if pressure >= threshold.level:
			effects.append(threshold)
	
	return effects

func expand_cultural_influence(territory: Vector2i) -> bool:
	if territory in cultural_territories:
		return false
	
	cultural_territories.append(territory)
	emit_signal("cultural_influence_expanded", territory)
	
	return true

func get_renaissance_status() -> Dictionary:
	return {
		"stage": RenaissanceStage.keys()[current_stage],
		"total_soft_power": total_soft_power,
		"soft_power_breakdown": soft_power_levels.duplicate(),
		"international_recognition": international_recognition,
		"international_pressure": calculate_international_pressure(),
		"cultural_territories": cultural_territories.size(),
		"active_activities": active_activities.size(),
		"milestones_achieved": milestones_achieved.size()
	}

func get_victory_progress() -> float:
	# Victory achieved at 800 soft power
	return min(100.0, (total_soft_power / 800.0) * 100.0)

func check_victory_conditions() -> bool:
	# Cultural renaissance victory conditions:
	# 1. Total soft power >= 800
	# 2. International recognition >= 80
	# 3. International pressure >= 90
	
	var soft_power_met = total_soft_power >= 800
	var recognition_met = international_recognition >= 80
	var pressure_met = calculate_international_pressure() >= 90
	
	if soft_power_met and recognition_met and pressure_met:
		emit_signal("cultural_victory_achieved")
		return true
	
	return false

func get_category_strength(category: String) -> int:
	return soft_power_levels.get(category, 0)

func get_all_categories() -> Dictionary:
	var categories = {}
	
	for cat in SOFT_POWER_CATEGORIES.keys():
		categories[cat] = {
			"name": SOFT_POWER_CATEGORIES[cat].name,
			"description": SOFT_POWER_CATEGORIES[cat].description,
			"strength": soft_power_levels[cat],
			"activities_count": SOFT_POWER_CATEGORIES[cat].activities.size()
		}
	
	return categories

func get_recommended_activities(game_state: Dictionary) -> Array:
	var recommendations = []
	
	# Recommend based on current strengths and weaknesses
	var weakest_category = ""
	var weakest_value = 999999
	
	for category in soft_power_levels.keys():
		if soft_power_levels[category] < weakest_value:
			weakest_value = soft_power_levels[category]
			weakest_category = category
	
	# Recommend activities from weakest category
	if weakest_category and SOFT_POWER_CATEGORIES.has(weakest_category):
		var activities = SOFT_POWER_CATEGORIES[weakest_category].activities
		for activity in activities:
			if _can_afford_costs(activity.cost):
				recommendations.append({
					"category": weakest_category,
					"activity": activity,
					"reason": "Strengthen weak area: " + SOFT_POWER_CATEGORIES[weakest_category].name
				})
	
	# Recommend high-impact international activities if resources available
	if game_state.get("resources", 0) >= 60 and game_state.get("political_capital", 0) >= 30:
		recommendations.append({
			"category": "diplomatic",
			"activity": "International Advocacy Campaigns",
			"reason": "High impact on international pressure"
		})
	
	return recommendations

func process_turn():
	# Passive soft power decay if no activities
	if active_activities.size() == 0:
		for category in soft_power_levels.keys():
			soft_power_levels[category] = max(0, soft_power_levels[category] - 2)
	
	# Recalculate totals
	_recalculate_total_soft_power()
	
	# Check victory conditions
	check_victory_conditions()

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("soft_power"):
		total_soft_power = state.soft_power
	if state.has("international_recognition"):
		international_recognition = state.international_recognition

func get_cultural_output() -> float:
	# Cultural output is calculated from soft power
	return total_soft_power

func get_soft_power() -> float:
	return total_soft_power
