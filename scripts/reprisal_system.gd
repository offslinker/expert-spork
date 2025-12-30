extends Node

signal reprisal_triggered(severity: int, type: String)
signal collective_punishment_applied(location: Vector2i, impact: Dictionary)
signal martial_law_declared(duration: int)
signal curfew_imposed(restrictions: Dictionary)
signal village_destroyed(location: Vector2i)
signal mass_arrest_executed(arrested_count: int)
signal hostages_taken(count: int, location: Vector2i)
signal repression_intensified(new_level: float)

enum ReprisalType {
	COLLECTIVE_PUNISHMENT,
	MASS_ARREST,
	VILLAGE_DESTRUCTION,
	RESOURCE_CONFISCATION,
	MARTIAL_LAW,
	CURFEW,
	HOSTAGE_TAKING,
	CULTURAL_SUPPRESSION,
	FORCED_RELOCATION,
	PUBLIC_EXECUTION
}

enum TriggerEvent {
	GUERRILLA_ATTACK,
	SUPPLY_DISRUPTION,
	ASSASSINATION,
	UPRISING,
	CULTURAL_RESISTANCE,
	PROPAGANDA,
	HARBORING_REBELS,
	INFRASTRUCTURE_SABOTAGE
}

class ReprisalAction:
	var reprisal_type: ReprisalType
	var severity: int = 1  # 1-10
	var target_location: Vector2i
	var trigger_event: TriggerEvent
	var execution_turn: int = 0
	var duration: int = 1  # How many turns it lasts
	var is_active: bool = false
	var collateral_damage: Dictionary = {}
	
	func _init(p_type: ReprisalType, p_severity: int, p_location: Vector2i):
		reprisal_type = p_type
		severity = clamp(p_severity, 1, 10)
		target_location = p_location
		_calculate_duration()
	
	func _calculate_duration():
		match reprisal_type:
			ReprisalType.MARTIAL_LAW:
				duration = severity * 2
			ReprisalType.CURFEW:
				duration = severity
			ReprisalType.CULTURAL_SUPPRESSION:
				duration = severity * 3
			ReprisalType.FORCED_RELOCATION:
				duration = 5
			_:
				duration = 1  # Instant effects
	
	func get_impact() -> Dictionary:
		var impact = {
			"morale_loss": 0,
			"population_loss": 0,
			"resistance_loss": 0,
			"cultural_damage": 0,
			"resource_loss": 0
		}
		
		match reprisal_type:
			ReprisalType.COLLECTIVE_PUNISHMENT:
				impact.morale_loss = severity * 5
				impact.population_loss = severity * 2
			
			ReprisalType.MASS_ARREST:
				impact.resistance_loss = severity * 3
				impact.morale_loss = severity * 4
			
			ReprisalType.VILLAGE_DESTRUCTION:
				impact.population_loss = severity * 10
				impact.morale_loss = severity * 8
				impact.resource_loss = severity * 15
			
			ReprisalType.RESOURCE_CONFISCATION:
				impact.resource_loss = severity * 10
				impact.morale_loss = severity * 3
			
			ReprisalType.MARTIAL_LAW:
				impact.morale_loss = severity * 6
				impact.resistance_loss = severity * 5
			
			ReprisalType.CURFEW:
				impact.morale_loss = severity * 2
				impact.resource_loss = severity * 3
			
			ReprisalType.HOSTAGE_TAKING:
				impact.morale_loss = severity * 7
				impact.resistance_loss = severity * 2
			
			ReprisalType.CULTURAL_SUPPRESSION:
				impact.cultural_damage = severity * 5
				impact.morale_loss = severity * 4
			
			ReprisalType.FORCED_RELOCATION:
				impact.population_loss = severity * 5
				impact.morale_loss = severity * 9
				impact.cultural_damage = severity * 3
			
			ReprisalType.PUBLIC_EXECUTION:
				impact.morale_loss = severity * 10
				impact.resistance_loss = severity * 4
		
		return impact

var active_reprisals: Array = []  # Array of ReprisalAction
var repression_level: float = 0.3  # Overall colonial control (0.0 to 1.0)
var colonial_anger: int = 0  # Accumulated grievances from resistance
var reprisal_threshold: int = 50  # Anger needed to trigger reprisal
var martial_law_active: bool = false
var martial_law_turns_remaining: int = 0
var curfew_active: bool = false
var curfew_restrictions: Dictionary = {}

var resource_manager
var cultural_identity
var suppression_system
var map_node

func _ready():
	print("Colonial Reprisal System initialized")
	await get_tree().process_frame
	
	resource_manager = get_node_or_null("../ResourceManager")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	suppression_system = get_node_or_null("../SuppressionSystem")
	map_node = get_node_or_null("../Map")

func register_resistance_action(event: TriggerEvent, location: Vector2i, intensity: int):
	"""Called when player performs resistance action"""
	var anger_increase = calculate_anger_increase(event, intensity)
	colonial_anger += anger_increase
	
	print("Colonial anger increased by %d (total: %d)" % [anger_increase, colonial_anger])
	
	# Check if threshold reached
	if colonial_anger >= reprisal_threshold:
		trigger_reprisal(event, location, intensity)
		colonial_anger = 0  # Reset after reprisal

func calculate_anger_increase(event: TriggerEvent, intensity: int) -> int:
	var base_anger = intensity * 5
	
	match event:
		TriggerEvent.GUERRILLA_ATTACK:
			base_anger *= 1.2
		TriggerEvent.SUPPLY_DISRUPTION:
			base_anger *= 1.0
		TriggerEvent.ASSASSINATION:
			base_anger *= 2.0  # Very severe
		TriggerEvent.UPRISING:
			base_anger *= 1.8
		TriggerEvent.CULTURAL_RESISTANCE:
			base_anger *= 0.8
		TriggerEvent.PROPAGANDA:
			base_anger *= 0.6
		TriggerEvent.HARBORING_REBELS:
			base_anger *= 1.1
		TriggerEvent.INFRASTRUCTURE_SABOTAGE:
			base_anger *= 1.5
	
	# Repression level affects anger buildup
	base_anger *= (1.0 + repression_level)
	
	return int(base_anger)

func trigger_reprisal(trigger: TriggerEvent, location: Vector2i, intensity: int):
	"""Trigger a reprisal action"""
	var reprisal_type = select_reprisal_type(trigger, intensity)
	var severity = calculate_reprisal_severity(trigger, intensity)
	
	var action = ReprisalAction.new(reprisal_type, severity, location)
	action.trigger_event = trigger
	action.execution_turn = 0
	action.is_active = true
	
	execute_reprisal(action)
	active_reprisals.append(action)
	
	# Increase repression level
	repression_level = min(1.0, repression_level + (severity * 0.02))
	
	reprisal_triggered.emit(severity, ReprisalType.keys()[reprisal_type])
	print("Reprisal triggered: %s (severity: %d)" % [ReprisalType.keys()[reprisal_type], severity])

func select_reprisal_type(trigger: TriggerEvent, intensity: int) -> ReprisalType:
	"""Select appropriate reprisal type based on trigger"""
	match trigger:
		TriggerEvent.GUERRILLA_ATTACK:
			if intensity > 7:
				return ReprisalType.VILLAGE_DESTRUCTION
			else:
				return ReprisalType.COLLECTIVE_PUNISHMENT
		
		TriggerEvent.SUPPLY_DISRUPTION:
			return ReprisalType.RESOURCE_CONFISCATION
		
		TriggerEvent.ASSASSINATION:
			return ReprisalType.PUBLIC_EXECUTION
		
		TriggerEvent.UPRISING:
			return ReprisalType.MARTIAL_LAW
		
		TriggerEvent.CULTURAL_RESISTANCE:
			return ReprisalType.CULTURAL_SUPPRESSION
		
		TriggerEvent.PROPAGANDA:
			return ReprisalType.MASS_ARREST
		
		TriggerEvent.HARBORING_REBELS:
			return ReprisalType.HOSTAGE_TAKING
		
		TriggerEvent.INFRASTRUCTURE_SABOTAGE:
			if intensity > 5:
				return ReprisalType.FORCED_RELOCATION
			else:
				return ReprisalType.CURFEW
	
	return ReprisalType.COLLECTIVE_PUNISHMENT

func calculate_reprisal_severity(trigger: TriggerEvent, intensity: int) -> int:
	var base_severity = intensity
	
	# Repression level increases severity
	base_severity = int(base_severity * (1.0 + repression_level * 0.5))
	
	# Random variation
	base_severity += randi_range(-2, 2)
	
	return clamp(base_severity, 1, 10)

func execute_reprisal(action: ReprisalAction):
	"""Execute the reprisal action immediately"""
	var impact = action.get_impact()
	
	match action.reprisal_type:
		ReprisalType.COLLECTIVE_PUNISHMENT:
			apply_collective_punishment(action.target_location, impact)
		
		ReprisalType.MASS_ARREST:
			execute_mass_arrest(action.target_location, impact)
		
		ReprisalType.VILLAGE_DESTRUCTION:
			destroy_village(action.target_location, impact)
		
		ReprisalType.RESOURCE_CONFISCATION:
			confiscate_resources(impact)
		
		ReprisalType.MARTIAL_LAW:
			declare_martial_law(action.duration)
		
		ReprisalType.CURFEW:
			impose_curfew(action.duration, impact)
		
		ReprisalType.HOSTAGE_TAKING:
			take_hostages(action.target_location, action.severity)
		
		ReprisalType.CULTURAL_SUPPRESSION:
			suppress_culture(impact)
		
		ReprisalType.FORCED_RELOCATION:
			force_relocation(action.target_location, impact)
		
		ReprisalType.PUBLIC_EXECUTION:
			public_execution(action.target_location, impact)

func apply_collective_punishment(location: Vector2i, impact: Dictionary):
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
		resource_manager.add_resource("food", -impact.resource_loss)
	
	collective_punishment_applied.emit(location, impact)
	print("Collective punishment applied at %v" % location)

func execute_mass_arrest(location: Vector2i, impact: Dictionary):
	var arrested = impact.resistance_loss * 2
	
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
	
	mass_arrest_executed.emit(arrested)
	print("Mass arrest: %d people arrested" % arrested)

func destroy_village(location: Vector2i, impact: Dictionary):
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
		resource_manager.add_resource("food", -impact.resource_loss)
	
	village_destroyed.emit(location)
	print("Village destroyed at %v" % location)

func confiscate_resources(impact: Dictionary):
	if resource_manager:
		resource_manager.add_resource("food", -impact.resource_loss)
		resource_manager.add_resource("morale", -impact.morale_loss)
	
	print("Resources confiscated: %d" % impact.resource_loss)

func declare_martial_law(duration: int):
	martial_law_active = true
	martial_law_turns_remaining = duration
	
	if resource_manager:
		resource_manager.add_resource("morale", -20)
	
	martial_law_declared.emit(duration)
	print("Martial law declared for %d turns" % duration)

func impose_curfew(duration: int, impact: Dictionary):
	curfew_active = true
	curfew_restrictions = {
		"movement_penalty": 0.5,
		"resource_penalty": 0.3,
		"resistance_penalty": 0.4
	}
	
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
	
	curfew_imposed.emit(curfew_restrictions)
	print("Curfew imposed for %d turns" % duration)

func take_hostages(location: Vector2i, severity: int):
	var hostage_count = severity * 5
	
	if resource_manager:
		resource_manager.add_resource("morale", -severity * 7)
	
	hostages_taken.emit(hostage_count, location)
	print("%d hostages taken at %v" % [hostage_count, location])

func suppress_culture(impact: Dictionary):
	if cultural_identity:
		# Reduce cultural identity strength
		cultural_identity.identity_strength = max(0.0, 
			cultural_identity.identity_strength - (impact.cultural_damage * 0.01))
	
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
	
	print("Cultural suppression intensified: %d damage" % impact.cultural_damage)

func force_relocation(location: Vector2i, impact: Dictionary):
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
		resource_manager.add_resource("food", -impact.resource_loss)
	
	print("Forced relocation at %v: %d people displaced" % [location, impact.population_loss])

func public_execution(location: Vector2i, impact: Dictionary):
	if resource_manager:
		resource_manager.add_resource("morale", -impact.morale_loss)
	
	print("Public execution at %v" % location)

func get_movement_penalty() -> float:
	var penalty = 0.0
	
	if martial_law_active:
		penalty += 0.5
	
	if curfew_active:
		penalty += curfew_restrictions.get("movement_penalty", 0.0)
	
	return penalty

func get_resource_penalty() -> float:
	var penalty = 0.0
	
	if curfew_active:
		penalty += curfew_restrictions.get("resource_penalty", 0.0)
	
	for action in active_reprisals:
		if action.reprisal_type == ReprisalType.RESOURCE_CONFISCATION:
			penalty += 0.2
	
	return min(0.9, penalty)

func get_resistance_penalty() -> float:
	var penalty = 0.0
	
	if martial_law_active:
		penalty += 0.6
	
	if curfew_active:
		penalty += curfew_restrictions.get("resistance_penalty", 0.0)
	
	return min(0.8, penalty)

func process_turn():
	# Decrease martial law timer
	if martial_law_active:
		martial_law_turns_remaining -= 1
		if martial_law_turns_remaining <= 0:
			martial_law_active = false
			print("Martial law ended")
	
	# Process active reprisals
	var completed = []
	for action in active_reprisals:
		action.execution_turn += 1
		if action.execution_turn >= action.duration:
			completed.append(action)
	
	# Remove completed reprisals
	for action in completed:
		active_reprisals.erase(action)
		print("Reprisal ended: %s" % ReprisalType.keys()[action.reprisal_type])
	
	# Gradually reduce colonial anger if no recent activity
	colonial_anger = max(0, colonial_anger - 2)
	
	# Gradually reduce repression if no recent reprisals
	if active_reprisals.is_empty():
		repression_level = max(0.0, repression_level - 0.01)
		repression_intensified.emit(repression_level)

func get_status() -> Dictionary:
	return {
		"repression_level": repression_level,
		"colonial_anger": colonial_anger,
		"active_reprisals": active_reprisals.size(),
		"martial_law_active": martial_law_active,
		"martial_law_remaining": martial_law_turns_remaining,
		"curfew_active": curfew_active,
		"movement_penalty": get_movement_penalty(),
		"resource_penalty": get_resource_penalty(),
		"resistance_penalty": get_resistance_penalty()
	}
