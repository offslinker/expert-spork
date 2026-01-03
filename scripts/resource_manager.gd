extends Node

signal resource_changed(resource_type: String, old_value: float, new_value: float)
signal resource_depleted(resource_type: String)
signal modifier_added(resource_type: String, modifier_id: String, value: float)

class ResourceModifier:
	var id: String
	var value: float
	var is_percentage: bool
	var source: String
	
	func _init(p_id: String, p_value: float, p_is_percentage: bool = false, p_source: String = ""):
		id = p_id
		value = p_value
		is_percentage = p_is_percentage
		source = p_source

var resources: Dictionary = {
	"food": 150.0,
	"morale": 70.0,
	"education": 30.0,
	"resistance": 30.0
}

var resource_modifiers: Dictionary = {
	"food": [],
	"morale": [],
	"education": [],
	"resistance": []
}

var resource_limits: Dictionary = {
	"food": {"min": 0.0, "max": 1000.0},
	"morale": {"min": 0.0, "max": 100.0},
	"education": {"min": 0.0, "max": 100.0},
	"resistance": {"min": 0.0, "max": 100.0}
}

func _ready():
	print("Resource Manager initialized")

func add_resource(resource_type: String, amount: float):
	if not resources.has(resource_type):
		print("Unknown resource type: ", resource_type)
		return
	
	var old_value = resources[resource_type]
	var new_value = old_value + amount
	
	# Apply limits
	var limits = resource_limits[resource_type]
	new_value = clamp(new_value, limits.min, limits.max)
	
	resources[resource_type] = new_value
	resource_changed.emit(resource_type, old_value, new_value)
	
	if new_value <= limits.min and old_value > limits.min:
		resource_depleted.emit(resource_type)

func set_resource(resource_type: String, value: float):
	if not resources.has(resource_type):
		print("Unknown resource type: ", resource_type)
		return
	
	var old_value = resources[resource_type]
	var limits = resource_limits[resource_type]
	var new_value = clamp(value, limits.min, limits.max)
	
	resources[resource_type] = new_value
	resource_changed.emit(resource_type, old_value, new_value)
	
	if new_value <= limits.min and old_value > limits.min:
		resource_depleted.emit(resource_type)

func get_resource(resource_type: String) -> float:
	return resources.get(resource_type, 0.0)

func add_modifier(resource_type: String, modifier: ResourceModifier):
	if not resource_modifiers.has(resource_type):
		print("Unknown resource type: ", resource_type)
		return
	
	resource_modifiers[resource_type].append(modifier)
	modifier_added.emit(resource_type, modifier.id, modifier.value)
	print("Added modifier to %s: %s (%+.2f)" % [resource_type, modifier.id, modifier.value])

func remove_modifier(resource_type: String, modifier_id: String):
	if not resource_modifiers.has(resource_type):
		return
	
	for i in range(resource_modifiers[resource_type].size()):
		if resource_modifiers[resource_type][i].id == modifier_id:
			resource_modifiers[resource_type].remove_at(i)
			print("Removed modifier from %s: %s" % [resource_type, modifier_id])
			return

func get_total_modifier(resource_type: String) -> float:
	if not resource_modifiers.has(resource_type):
		return 0.0
	
	var flat_bonus = 0.0
	var percentage_bonus = 0.0
	
	for modifier in resource_modifiers[resource_type]:
		if modifier.is_percentage:
			percentage_bonus += modifier.value
		else:
			flat_bonus += modifier.value
	
	return flat_bonus + (percentage_bonus * resources[resource_type])

func process_turn():
	# Apply modifiers and passive changes
	for resource_type in resources.keys():
		var modifier = get_total_modifier(resource_type)
		if modifier != 0.0:
			add_resource(resource_type, modifier)
	
	# Natural food consumption
	add_resource("food", -5.0)
	
	# Morale decay if food is low
	if resources["food"] < 20.0:
		add_resource("morale", -2.0)
	
	# Resistance decay over time (if not in oppression)
	if resources["resistance"] > 0:
		add_resource("resistance", -0.5)

func get_all_resources() -> Dictionary:
	return resources.duplicate()

func get_resource_percentage(resource_type: String) -> float:
	if not resources.has(resource_type):
		return 0.0
	
	var value = resources[resource_type]
	var limits = resource_limits[resource_type]
	var range_size = limits.max - limits.min
	
	if range_size == 0:
		return 0.0
	
	return (value - limits.min) / range_size

func is_resource_critical(resource_type: String, threshold: float = 0.2) -> bool:
	return get_resource_percentage(resource_type) < threshold

func apply_effects(effects: Dictionary):
	for resource_type in effects:
		if resources.has(resource_type):
			add_resource(resource_type, effects[resource_type])
