extends Node

signal happiness_changed(old_value: float, new_value: float)
signal stability_level_changed(level: String)
signal critical_unhappiness_detected
signal high_morale_achieved

var resource_manager
var territory_control

# Population happiness (0-100)
var population_happiness: float = 60.0

# Happiness factors weights
const FOOD_WEIGHT = 0.35
const MORALE_WEIGHT = 0.30
const EDUCATION_WEIGHT = 0.20
const TERRITORY_WEIGHT = 0.15

# Stability thresholds
const HIGH_STABILITY_THRESHOLD = 70.0
const MEDIUM_STABILITY_THRESHOLD = 40.0
const LOW_STABILITY_THRESHOLD = 20.0

# Natural happiness decay/growth rates
const BASE_DECAY_RATE = 0.5
const PROSPERITY_GROWTH_RATE = 1.0

# Impact multipliers
const SUPPRESSION_IMPACT_MULTIPLIER = 0.8
const CULTURAL_ACTIVITY_MULTIPLIER = 1.2

func _ready():
	print("Morale Stability System initialized")

func initialize():
	population_happiness = 60.0
	print("Population happiness initialized to %.1f" % population_happiness)

func set_population_happiness(value: float):
	var old_value = population_happiness
	population_happiness = clampf(value, 0.0, 100.0)
	
	if abs(old_value - population_happiness) > 0.1:
		happiness_changed.emit(old_value, population_happiness)
		_check_stability_level_change(old_value, population_happiness)

func get_population_happiness() -> float:
	return population_happiness

func calculate_happiness_factors() -> Dictionary:
	if not resource_manager:
		return {}
	
	var food = resource_manager.get_resource("food")
	var morale = resource_manager.get_resource("morale")
	var education = resource_manager.get_resource("education")
	
	var food_max = resource_manager.resource_limits["food"].max
	var morale_max = resource_manager.resource_limits["morale"].max
	var education_max = resource_manager.resource_limits["education"].max
	
	return {
		"food_satisfaction": (food / food_max) * 100.0,
		"morale_level": (morale / morale_max) * 100.0,
		"education_access": (education / education_max) * 100.0,
		"territory_happiness": calculate_average_territory_happiness()
	}

func update_population_happiness():
	var factors = calculate_happiness_factors()
	
	if factors.is_empty():
		return
	
	# Calculate weighted happiness from factors
	var target_happiness = (
		factors.food_satisfaction * FOOD_WEIGHT +
		factors.morale_level * MORALE_WEIGHT +
		factors.education_access * EDUCATION_WEIGHT +
		factors.territory_happiness * TERRITORY_WEIGHT
	)
	
	# Gradually move toward target happiness
	var change = (target_happiness - population_happiness) * 0.3
	set_population_happiness(population_happiness + change)

func calculate_average_territory_happiness() -> float:
	if not territory_control:
		return 60.0  # Default neutral value
	
	var player_territories = []
	for pos in territory_control.territories.keys():
		var territory = territory_control.territories[pos]
		if territory.get_dominant_loyalty() == "native":
			player_territories.append(territory)
	
	if player_territories.is_empty():
		return 60.0
	
	var total_happiness = 0.0
	for territory in player_territories:
		total_happiness += territory.happiness
	
	return total_happiness / player_territories.size()

func apply_happiness_effects():
	if not resource_manager:
		return
	
	var stability = get_stability_level()
	
	match stability:
		"high":
			# High happiness boosts morale
			resource_manager.add_resource("morale", 2.0)
		"medium":
			# Medium happiness maintains morale
			pass
		"low":
			# Low happiness drains morale
			resource_manager.add_resource("morale", -3.0)
		"critical":
			# Critical happiness causes severe morale loss
			resource_manager.add_resource("morale", -5.0)
			critical_unhappiness_detected.emit()

func get_stability_level() -> String:
	if population_happiness >= HIGH_STABILITY_THRESHOLD:
		return "high"
	elif population_happiness >= MEDIUM_STABILITY_THRESHOLD:
		return "medium"
	elif population_happiness >= LOW_STABILITY_THRESHOLD:
		return "low"
	else:
		return "critical"

func apply_happiness_modifier(source: String, amount: float):
	print("Applying happiness modifier from %s: %+.1f" % [source, amount])
	set_population_happiness(population_happiness + amount)

func process_turn():
	# Update happiness based on current resources and conditions
	update_population_happiness()
	
	# Apply happiness effects on morale
	apply_happiness_effects()
	
	# Natural stability drift toward equilibrium
	var stability = get_stability_level()
	if stability == "high":
		# High happiness slowly decays toward equilibrium
		set_population_happiness(population_happiness - BASE_DECAY_RATE * 0.5)
	elif stability == "critical":
		# Critical happiness has chance to recover slightly
		if randf() < 0.3:
			set_population_happiness(population_happiness + BASE_DECAY_RATE)

func apply_suppression_impact(game_state: Dictionary):
	var suppression_level = game_state.get("suppression_level", 0)
	
	if suppression_level > 0:
		var impact = suppression_level * 0.3 * SUPPRESSION_IMPACT_MULTIPLIER
		set_population_happiness(population_happiness - impact)
		print("Suppression impact on happiness: -%.1f" % impact)

func apply_cultural_activity_bonus(activity: Dictionary):
	var strength = activity.get("strength", 5)
	var bonus = strength * CULTURAL_ACTIVITY_MULTIPLIER
	set_population_happiness(population_happiness + bonus)
	print("Cultural activity bonus to happiness: +%.1f" % bonus)

func get_happiness_summary() -> Dictionary:
	var factors = calculate_happiness_factors()
	var stability = get_stability_level()
	
	return {
		"overall_happiness": population_happiness,
		"stability_level": stability,
		"factors": factors,
		"description": _get_stability_description(stability)
	}

func _get_stability_description(level: String) -> String:
	match level:
		"high":
			return "Population is content and optimistic about the future."
		"medium":
			return "Population maintains stable morale with some concerns."
		"low":
			return "Population is unhappy and uncertain about the future."
		"critical":
			return "Population is deeply demoralized and on the brink of despair."
		_:
			return "Unknown stability level"

func _check_stability_level_change(old_happiness: float, new_happiness: float):
	var old_level = _happiness_to_level(old_happiness)
	var new_level = _happiness_to_level(new_happiness)
	
	if old_level != new_level:
		stability_level_changed.emit(new_level)
		print("Stability level changed: %s -> %s" % [old_level, new_level])
		
		if new_level == "critical":
			critical_unhappiness_detected.emit()
		elif new_level == "high" and old_level != "high":
			high_morale_achieved.emit()

func _happiness_to_level(happiness: float) -> String:
	if happiness >= HIGH_STABILITY_THRESHOLD:
		return "high"
	elif happiness >= MEDIUM_STABILITY_THRESHOLD:
		return "medium"
	elif happiness >= LOW_STABILITY_THRESHOLD:
		return "low"
	else:
		return "critical"

func get_save_data() -> Dictionary:
	return {
		"population_happiness": population_happiness
	}

func load_save_data(data: Dictionary):
	if data.has("population_happiness"):
		set_population_happiness(data.population_happiness)
