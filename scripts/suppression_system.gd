extends Node

signal suppression_increased(amount: float)
signal suppression_decreased(amount: float)
signal trait_suppressed(trait_id: String)
signal practice_banned(practice_id: String)
signal resistance_triggered(reason: String)

var suppression_level: float = 0.0  # 0.0 to 1.0
var banned_practices: Array = []
var suppressed_traits: Array = []
var resistance_threshold: float = 0.6
var is_active: bool = false

func _ready():
	print("Cultural Suppression System initialized")

func activate():
	is_active = true
	print("Cultural suppression activated")

func deactivate():
	is_active = false
	print("Cultural suppression deactivated")

func increase_suppression(amount: float):
	if not is_active:
		return
	
	var old_level = suppression_level
	suppression_level = clamp(suppression_level + amount, 0.0, 1.0)
	
	if suppression_level > old_level:
		suppression_increased.emit(amount)
		print("Suppression increased to %.2f" % suppression_level)
		_check_resistance_trigger()

func decrease_suppression(amount: float):
	var old_level = suppression_level
	suppression_level = clamp(suppression_level - amount, 0.0, 1.0)
	
	if suppression_level < old_level:
		suppression_decreased.emit(amount)
		print("Suppression decreased to %.2f" % suppression_level)

func ban_practice(practice_id: String):
	if not is_active:
		return
	
	if practice_id in banned_practices:
		return
	
	banned_practices.append(practice_id)
	practice_banned.emit(practice_id)
	increase_suppression(0.1)
	print("Practice banned: ", practice_id)

func suppress_trait(trait_id: String):
	if not is_active:
		return
	
	if trait_id in suppressed_traits:
		return
	
	suppressed_traits.append(trait_id)
	trait_suppressed.emit(trait_id)
	increase_suppression(0.15)
	print("Trait suppressed: ", trait_id)

func _check_resistance_trigger():
	if suppression_level >= resistance_threshold:
		resistance_triggered.emit("high_suppression")
		print("Resistance triggered due to high suppression!")

func process_turn(culture_system, resource_manager):
	if not is_active:
		return
	
	# Apply suppression effects to resources
	var morale_penalty = suppression_level * -5.0
	var education_penalty = suppression_level * -3.0
	var resistance_gain = suppression_level * 2.0
	
	resource_manager.add_resource("morale", morale_penalty)
	resource_manager.add_resource("education", education_penalty)
	resource_manager.add_resource("resistance", resistance_gain)
	
	# Check if cultural practices/traits are being used despite ban
	if culture_system:
		_enforce_bans(culture_system, resource_manager)
	
	# Gradual suppression decay if player maintains culture
	if randf() < 0.1:
		decrease_suppression(0.02)

func _enforce_bans(culture_system, resource_manager):
	# Check acquired traits
	for trait_id in culture_system.acquired_traits:
		if trait_id in suppressed_traits:
			# Penalty for maintaining suppressed trait
			if randf() < suppression_level * 0.3:
				resource_manager.add_resource("morale", -5)
				increase_suppression(0.05)

func get_suppression_level() -> float:
	return suppression_level

func is_practice_banned(practice_id: String) -> bool:
	return practice_id in banned_practices

func is_trait_suppressed(trait_id: String) -> bool:
	return trait_id in suppressed_traits

func get_cultural_penalty_multiplier() -> float:
	# Returns a multiplier for cultural bonuses (lower with more suppression)
	return 1.0 - (suppression_level * 0.7)

func get_banned_practices() -> Array:
	return banned_practices.duplicate()

func get_suppressed_traits() -> Array:
	return suppressed_traits.duplicate()

func remove_ban(practice_id: String):
	banned_practices.erase(practice_id)
	decrease_suppression(0.1)
	print("Ban removed: ", practice_id)

func remove_suppression(trait_id: String):
	suppressed_traits.erase(trait_id)
	decrease_suppression(0.15)
	print("Suppression removed: ", trait_id)

func apply_liberation_effects():
	# Called when moving to Liberation stage
	var resistance_bonus = suppression_level * 50.0  # Convert suppression to resistance
	decrease_suppression(suppression_level * 0.5)  # Reduce suppression by half
	print("Liberation: gained %.2f resistance from previous suppression" % resistance_bonus)
	return resistance_bonus

# Save/Load support
func restore_state(state: Dictionary):
	if state.has("suppression_level"):
		suppression_level = state.suppression_level
	if state.has("suppressed_traits"):
		suppressed_traits = state.suppressed_traits.duplicate()
