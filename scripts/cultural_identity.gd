extends Node

signal identity_changed(new_strength: float)
signal identity_eroded(amount: float)
signal identity_restored(amount: float)
signal secret_practice_discovered(practice_id: String)
signal underground_education_expanded()

var identity_strength: float = 1.0  # 1.0 = 100% preserved, 0.0 = completely lost
var secret_practices: Array = []  # Practices kept alive in secret
var underground_educators: int = 0
var cultural_gatherings: int = 0  # Secret gatherings per turn
var preservation_efforts: Dictionary = {}  # trait_id -> effort_level

var erosion_rate: float = 0.02  # Per turn under occupation
var min_identity: float = 0.1  # Cannot drop below this
var discovery_risk: float = 0.15  # Base chance of secret practice being discovered

var culture_system
var suppression_system
var resource_manager
var game_manager

func _ready():
	print("Cultural Identity system initialized")
	await get_tree().process_frame
	
	culture_system = get_node_or_null("../CultureSystem")
	suppression_system = get_node_or_null("../SuppressionSystem")
	resource_manager = get_node_or_null("../ResourceManager")
	game_manager = get_node_or_null("../GameManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if suppression_system:
		suppression_system.practice_banned.connect(_on_practice_banned)
		suppression_system.trait_suppressed.connect(_on_trait_suppressed)

func _on_turn_ended():
	if not suppression_system or not suppression_system.is_active:
		return
	
	process_identity_maintenance()

func process_identity_maintenance():
	# Calculate erosion based on suppression
	var base_erosion = erosion_rate
	if suppression_system:
		base_erosion *= (1.0 + suppression_system.suppression_level)
	
	# Apply preservation efforts to reduce erosion
	var preservation_bonus = calculate_preservation_bonus()
	var actual_erosion = max(0.0, base_erosion - preservation_bonus)
	
	# Erode identity
	if actual_erosion > 0:
		erode_identity(actual_erosion)
	
	# Process secret practices (risk of discovery)
	check_secret_practices_discovery()
	
	# Underground education provides identity restoration
	if underground_educators > 0:
		var restoration = underground_educators * 0.01
		restore_identity(restoration)

func erode_identity(amount: float):
	var old_strength = identity_strength
	identity_strength = max(min_identity, identity_strength - amount)
	
	if identity_strength < old_strength:
		identity_eroded.emit(amount)
		identity_changed.emit(identity_strength)
		print("Cultural identity eroded by %.3f to %.2f%%" % [amount, identity_strength * 100])
		
		# Apply morale penalty when identity erodes
		if resource_manager:
			var morale_penalty = amount * 10.0
			resource_manager.add_resource("morale", -morale_penalty)

func restore_identity(amount: float):
	var old_strength = identity_strength
	identity_strength = min(1.0, identity_strength + amount)
	
	if identity_strength > old_strength:
		identity_restored.emit(amount)
		identity_changed.emit(identity_strength)
		print("Cultural identity restored by %.3f to %.2f%%" % [amount, identity_strength * 100])
		
		# Apply morale bonus when identity restores
		if resource_manager:
			var morale_bonus = amount * 8.0
			resource_manager.add_resource("morale", morale_bonus)

func _on_practice_banned(practice_id: String):
	# When a practice is banned, people may continue it in secret
	if practice_id not in secret_practices:
		# 70% chance to go underground
		if randf() < 0.7:
			adopt_secret_practice(practice_id)
		else:
			# Otherwise it causes significant identity erosion
			erode_identity(0.08)

func _on_trait_suppressed(trait_id: String):
	# Trait suppression causes identity erosion
	erode_identity(0.05)
	
	# But people may start preservation efforts
	if trait_id not in preservation_efforts:
		# 60% chance to preserve
		if randf() < 0.6:
			start_preservation_effort(trait_id)

func adopt_secret_practice(practice_id: String):
	if practice_id in secret_practices:
		return
	
	secret_practices.append(practice_id)
	print("Practice continues in secret: ", practice_id)
	
	# Secret practices help maintain identity
	restore_identity(0.03)

func start_preservation_effort(trait_id: String):
	preservation_efforts[trait_id] = 0.5  # Start at 50% effort
	print("Preservation effort started for: ", trait_id)

func expand_preservation_effort(trait_id: String, amount: float = 0.1):
	if not preservation_efforts.has(trait_id):
		start_preservation_effort(trait_id)
	
	preservation_efforts[trait_id] = min(1.0, preservation_efforts[trait_id] + amount)
	print("Preservation effort increased for %s to %.1f%%" % [trait_id, preservation_efforts[trait_id] * 100])

func calculate_preservation_bonus() -> float:
	var total_bonus = 0.0
	
	# Each preservation effort reduces erosion
	for trait_id in preservation_efforts:
		total_bonus += preservation_efforts[trait_id] * 0.005
	
	# Secret practices provide bonus
	total_bonus += secret_practices.size() * 0.003
	
	# Underground educators provide bonus
	total_bonus += underground_educators * 0.002
	
	return total_bonus

func check_secret_practices_discovery():
	var practices_to_remove = []
	
	for practice_id in secret_practices:
		var risk = discovery_risk
		if suppression_system:
			risk *= (1.0 + suppression_system.suppression_level * 0.5)
		
		if randf() < risk:
			practices_to_remove.append(practice_id)
			secret_practice_discovered.emit(practice_id)
			print("Secret practice discovered: ", practice_id)
			
			# Discovery increases suppression
			if suppression_system:
				suppression_system.increase_suppression(0.1)
			
			# And causes identity erosion
			erode_identity(0.06)
	
	for practice_id in practices_to_remove:
		secret_practices.erase(practice_id)

func establish_underground_school():
	underground_educators += 1
	underground_education_expanded.emit()
	print("Underground school established. Total educators: ", underground_educators)
	
	# Requires education resources
	if resource_manager:
		var cost = underground_educators * 5
		resource_manager.add_resource("education", -cost)
	
	# Immediate small identity boost
	restore_identity(0.02)

func organize_cultural_gathering():
	cultural_gatherings += 1
	print("Cultural gathering organized")
	
	# Gatherings restore identity but risk discovery
	restore_identity(0.04)
	
	# 20% risk of detection
	if randf() < 0.2 and suppression_system:
		print("Cultural gathering discovered!")
		suppression_system.increase_suppression(0.15)
		erode_identity(0.03)

func get_identity_strength() -> float:
	return identity_strength

func get_identity_percentage() -> int:
	return int(identity_strength * 100)

func get_secret_practices_count() -> int:
	return secret_practices.size()

func get_underground_educators_count() -> int:
	return underground_educators

func get_preservation_efforts() -> Dictionary:
	return preservation_efforts.duplicate()

func is_critically_low() -> bool:
	return identity_strength < 0.3

func is_threatened() -> bool:
	return identity_strength < 0.5

func is_strong() -> bool:
	return identity_strength > 0.8

func get_language_preservation() -> float:
	# Language preservation is tied to identity strength
	# Could be expanded to be a separate variable in the future
	return identity_strength

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("identity_strength"):
		identity_strength = state.identity_strength
