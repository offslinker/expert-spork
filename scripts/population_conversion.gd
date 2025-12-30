extends Node

signal village_converted(pos: Vector2i, loyalty: float)
signal village_reconverted(pos: Vector2i, loyalty: float)
signal village_fully_converted(pos: Vector2i)
signal village_fully_reclaimed(pos: Vector2i)
signal mass_conversion_triggered(center: Vector2i, radius: int)
signal loyalty_shift(pos: Vector2i, colonial: float, native: float)

# Track conversion status for each village
var village_conversion_status: Dictionary = {}  # Vector2i -> conversion_data

# Conversion parameters
const BASE_CONVERSION_RATE = 2.0  # Base % per turn
const BASE_RECONVERSION_RATE = 3.0  # Reconversion is slightly easier (home advantage)
const RESISTANCE_EFFECTIVENESS = 0.8  # How much resistance reduces conversion
const FULLY_CONVERTED_THRESHOLD = 85.0  # % loyalty needed to be "fully converted"

var game_manager
var map_ref
var colonial_centers
var cultural_identity
var resource_manager
var stage_manager

func _ready():
	print("Population Conversion System initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	map_ref = get_node_or_null("../Map")
	colonial_centers = get_node_or_null("../ColonialCenters")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if map_ref:
		# Initialize all villages
		_initialize_villages()

func _initialize_villages():
	if not map_ref:
		return
	
	# Find all village tiles and initialize their conversion status
	for x in range(map_ref.map_width):
		for y in range(map_ref.map_height):
			var pos = Vector2i(x, y)
			var tile = map_ref.get_tile(pos)
			
			if tile and tile.type == map_ref.TileType.VILLAGE:
				village_conversion_status[pos] = {
					"colonial_loyalty": 0.0,
					"native_loyalty": 100.0,
					"population": randi_range(50, 150),
					"resistance_level": 50.0,  # Base resistance
					"conversion_history": []  # Track conversion events
				}
	
	print("Initialized %d villages for conversion tracking" % village_conversion_status.size())

func _on_turn_ended():
	if not stage_manager or stage_manager.get_current_stage() < 1:
		return  # Only active in colonial and liberation stages
	
	_process_conversions()
	_apply_conversion_effects()

func _process_conversions():
	if not colonial_centers or not map_ref:
		return
	
	# Process conversion for each village based on nearby colonial centers
	for village_pos in village_conversion_status:
		var colonial_influence = _calculate_colonial_influence(village_pos)
		var player_influence = _calculate_player_influence(village_pos)
		
		# Net conversion based on influence difference
		if colonial_influence > player_influence:
			var conversion_amount = calculate_conversion_amount(village_pos, colonial_influence, player_influence)
			if conversion_amount > 0:
				convert_population(village_pos, conversion_amount, true)
		elif player_influence > colonial_influence:
			var reconversion_amount = calculate_conversion_amount(village_pos, player_influence, colonial_influence)
			if reconversion_amount > 0:
				reconvert_population(village_pos, reconversion_amount)

func _calculate_colonial_influence(village_pos: Vector2i) -> float:
	if not colonial_centers:
		return 0.0
	
	var total_influence = 0.0
	var centers = colonial_centers.get_all_centers()
	
	for center in centers:
		var distance = village_pos.distance_to(center.position)
		if distance <= center.influence_radius:
			# Influence decreases with distance
			var influence_factor = 1.0 - (distance / float(center.influence_radius))
			total_influence += center.strength * influence_factor
	
	return total_influence

func _calculate_player_influence(village_pos: Vector2i) -> float:
	if not map_ref:
		return 0.0
	
	var influence = map_ref.get_cultural_influence(village_pos)
	var player_influence = influence.player
	
	# Boost from cultural identity strength
	if cultural_identity:
		player_influence *= (1.0 + cultural_identity.identity_strength * 0.5)
	
	return player_influence

func calculate_conversion_amount(pos: Vector2i, dominant_influence: float, counter_influence: float) -> float:
	var status = get_village_status(pos)
	var net_influence = dominant_influence - counter_influence
	
	# Apply resistance factor
	var resistance_factor = 1.0 - (status.resistance_level / 100.0) * RESISTANCE_EFFECTIVENESS
	
	# Base conversion rate modified by net influence
	var conversion_rate = BASE_CONVERSION_RATE * (net_influence / 100.0) * resistance_factor
	
	return max(0.0, conversion_rate)

func convert_population(pos: Vector2i, amount: float, is_colonial: bool):
	if not village_conversion_status.has(pos):
		return
	
	var status = village_conversion_status[pos]
	var previous_colonial = status.colonial_loyalty
	
	if is_colonial:
		status.colonial_loyalty = min(status.colonial_loyalty + amount, 100.0)
		status.native_loyalty = max(status.native_loyalty - amount, 0.0)
	else:
		status.native_loyalty = min(status.native_loyalty + amount, 100.0)
		status.colonial_loyalty = max(status.colonial_loyalty - amount, 0.0)
	
	# Track conversion event
	status.conversion_history.append({
		"turn": game_manager.current_turn if game_manager else 0,
		"amount": amount,
		"type": "colonial" if is_colonial else "native"
	})
	
	# Emit signals
	loyalty_shift.emit(pos, status.colonial_loyalty, status.native_loyalty)
	
	if is_colonial:
		village_converted.emit(pos, status.colonial_loyalty)
		
		# Check for full conversion
		if previous_colonial < FULLY_CONVERTED_THRESHOLD and status.colonial_loyalty >= FULLY_CONVERTED_THRESHOLD:
			village_fully_converted.emit(pos)
			print("Village fully converted to colonial control at ", pos)

func reconvert_population(pos: Vector2i, strength: float):
	if not village_conversion_status.has(pos):
		return
	
	var status = village_conversion_status[pos]
	var previous_native = status.native_loyalty
	
	# Reconversion uses slightly higher rate (home advantage)
	var effective_strength = strength * (BASE_RECONVERSION_RATE / BASE_CONVERSION_RATE)
	
	convert_population(pos, effective_strength, false)
	village_reconverted.emit(pos, status.native_loyalty)
	
	# Check for full reclamation
	if previous_native < FULLY_CONVERTED_THRESHOLD and status.native_loyalty >= FULLY_CONVERTED_THRESHOLD:
		village_fully_reclaimed.emit(pos)
		print("Village fully reclaimed at ", pos)

func trigger_mass_conversion_event(center: Vector2i, radius: int, is_colonial: bool = true):
	var affected_count = 0
	
	for pos in village_conversion_status:
		if center.distance_to(pos) <= radius:
			var conversion_amount = 15.0 if is_colonial else 20.0
			convert_population(pos, conversion_amount, is_colonial)
			affected_count += 1
	
	mass_conversion_triggered.emit(center, radius)
	print("Mass %s event affected %d villages" % ["conversion" if is_colonial else "reconversion", affected_count])

func run_reconversion_campaign(pos: Vector2i, strength: float, cost: Dictionary = {}):
	# Check if player can afford campaign
	if resource_manager:
		for resource in cost:
			if resource_manager.get_resource(resource) < cost[resource]:
				print("Not enough resources for reconversion campaign")
				return false
		
		# Deduct costs
		for resource in cost:
			resource_manager.modify_resource(resource, -cost[resource])
	
	# Run the campaign
	reconvert_population(pos, strength)
	
	# Boost resistance in area
	increase_village_resistance(pos, 10.0)
	
	return true

func increase_village_resistance(pos: Vector2i, amount: float):
	if not village_conversion_status.has(pos):
		return
	
	var status = village_conversion_status[pos]
	status.resistance_level = min(status.resistance_level + amount, 100.0)
	print("Village resistance increased at %s: %.1f" % [pos, status.resistance_level])

func decrease_village_resistance(pos: Vector2i, amount: float):
	if not village_conversion_status.has(pos):
		return
	
	var status = village_conversion_status[pos]
	status.resistance_level = max(status.resistance_level - amount, 0.0)

func _apply_conversion_effects():
	var effects = calculate_conversion_effects()
	
	if resource_manager:
		# Apply morale penalty from conversion
		if effects.morale_penalty > 0:
			resource_manager.modify_resource("morale", -effects.morale_penalty)
		
		# Apply resource loss from converted villages not contributing
		if effects.resource_loss > 0:
			resource_manager.modify_resource("food", -effects.resource_loss * 0.5)

func calculate_conversion_effects() -> Dictionary:
	var total_colonial_pop = 0
	var total_native_pop = 0
	var total_pop = 0
	
	for status in village_conversion_status.values():
		var pop = status.population
		total_colonial_pop += pop * (status.colonial_loyalty / 100.0)
		total_native_pop += pop * (status.native_loyalty / 100.0)
		total_pop += pop
	
	var conversion_rate = total_colonial_pop / max(1.0, total_pop)
	
	return {
		"conversion_rate": conversion_rate,
		"morale_penalty": conversion_rate * 2.0,  # 2 morale per 1% conversion
		"resource_loss": conversion_rate * 1.5,   # 1.5 resources per 1% conversion
		"resistance_bonus": max(0.0, (1.0 - conversion_rate) * 5.0),
		"total_converted_population": total_colonial_pop,
		"total_native_population": total_native_pop
	}

func get_village_status(pos: Vector2i) -> Dictionary:
	return village_conversion_status.get(pos, {
		"colonial_loyalty": 0.0,
		"native_loyalty": 100.0,
		"population": 0,
		"resistance_level": 0.0,
		"conversion_history": []
	})

func is_village_contested(pos: Vector2i) -> bool:
	var status = get_village_status(pos)
	var diff = abs(status.colonial_loyalty - status.native_loyalty)
	return diff < 20.0  # Within 20% is contested

func is_village_colonial(pos: Vector2i) -> bool:
	var status = get_village_status(pos)
	return status.colonial_loyalty > status.native_loyalty

func is_village_native(pos: Vector2i) -> bool:
	var status = get_village_status(pos)
	return status.native_loyalty > status.colonial_loyalty

func get_converted_village_count() -> int:
	var count = 0
	for status in village_conversion_status.values():
		if status.colonial_loyalty > status.native_loyalty:
			count += 1
	return count

func get_native_village_count() -> int:
	var count = 0
	for status in village_conversion_status.values():
		if status.native_loyalty > status.colonial_loyalty:
			count += 1
	return count

func get_contested_village_count() -> int:
	var count = 0
	for pos in village_conversion_status:
		if is_village_contested(pos):
			count += 1
	return count

func get_total_villages() -> int:
	return village_conversion_status.size()

func get_unconverted_percentage() -> float:
	var total = get_total_villages()
	if total == 0:
		return 100.0
	var native = get_native_village_count()
	return (native / float(total)) * 100.0

func get_conversion_statistics() -> Dictionary:
	var effects = calculate_conversion_effects()
	
	return {
		"total_villages": get_total_villages(),
		"colonial_villages": get_converted_village_count(),
		"native_villages": get_native_village_count(),
		"contested_villages": get_contested_village_count(),
		"conversion_rate": effects.conversion_rate * 100.0,
		"total_converted_population": effects.total_converted_population,
		"total_native_population": effects.total_native_population
	}

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("village_conversion_status"):
		village_conversion_status = state.village_conversion_status.duplicate(true)
