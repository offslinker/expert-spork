extends Node

signal person_stolen(person_id: String, colonial_influence: float)
signal person_recovered(person_id: String)
signal protection_upgraded(person_id: String, new_level: float)
signal theft_attempt_failed(person_id: String, risk: float)
signal recovery_attempt_failed(person_id: String)

var base_protection_level: float = 50.0  # Default protection for all great people
var protected_people: Dictionary = {}  # person_id -> protection_level
var stolen_people: Array = []  # List of person_ids stolen by colonizers
var protection_investments: Dictionary = {}  # person_id -> total_investment
var protection_methods: Dictionary = {}  # person_id -> Array of method names

# Protection upgrade types and their bonuses
const PROTECTION_UPGRADES = {
	"safe_house": {"bonus": 20.0, "cost": 50},
	"underground_network": {"bonus": 30.0, "cost": 100},
	"false_identity": {"bonus": 15.0, "cost": 30},
	"exile_preparation": {"bonus": 25.0, "cost": 80},
	"loyal_guards": {"bonus": 35.0, "cost": 120}
}

var game_manager
var great_people_system
var colonial_centers
var resource_manager
var stage_manager

func _ready():
	print("Great People Protection system initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	colonial_centers = get_node_or_null("../ColonialCenters")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if great_people_system:
		great_people_system.great_person_emerged.connect(_on_person_emerged)

func _on_turn_ended():
	if not stage_manager or stage_manager.get_current_stage() < 1:
		return  # Only active in colonial and liberation stages
	
	_process_theft_attempts()

func _on_person_emerged(person_id: String):
	# Initialize protection for newly emerged person
	if not protected_people.has(person_id):
		protected_people[person_id] = base_protection_level
		protection_methods[person_id] = []
		print("Protection initialized for: ", person_id)

func _process_theft_attempts():
	if not great_people_system or not colonial_centers:
		return
	
	# Colonial powers attempt to steal/co-opt great people
	var emerged = great_people_system.get_emerged_people()
	
	for person_id in emerged:
		if person_id in stolen_people:
			continue  # Already stolen
		
		# Calculate colonial influence affecting this person
		var colonial_influence = _calculate_colonial_influence_on_person(person_id)
		
		if colonial_influence > 30.0:  # Minimum threshold for theft attempt
			attempt_theft(person_id, colonial_influence)

func _calculate_colonial_influence_on_person(person_id: String) -> float:
	if not colonial_centers:
		return 0.0
	
	# Average colonial influence across all centers
	var centers = colonial_centers.get_all_centers()
	if centers.is_empty():
		return 0.0
	
	var total_influence = 0.0
	for center in centers:
		total_influence += center.strength
	
	return total_influence / centers.size()

func calculate_theft_risk(person_id: String, colonial_influence: float) -> float:
	var protection = get_protection_level(person_id)
	var risk = (colonial_influence - protection) / 100.0
	return clamp(risk, 0.0, 0.95)  # Max 95% theft chance

func get_protection_level(person_id: String) -> float:
	return protected_people.get(person_id, base_protection_level)

func invest_protection(person_id: String, amount: float) -> bool:
	if person_id in stolen_people:
		print("Cannot invest in stolen person: ", person_id)
		return false
	
	if not protected_people.has(person_id):
		protected_people[person_id] = base_protection_level
	
	protected_people[person_id] = min(protected_people[person_id] + amount, 100.0)
	
	if not protection_investments.has(person_id):
		protection_investments[person_id] = 0.0
	protection_investments[person_id] += amount
	
	print("Protection investment: +%.1f for %s (now: %.1f)" % [amount, person_id, protected_people[person_id]])
	return true

func attempt_theft(person_id: String, colonial_influence: float) -> bool:
	if person_id in stolen_people:
		return false
	
	var risk = calculate_theft_risk(person_id, colonial_influence)
	var theft_roll = randf()
	
	if theft_roll < risk:
		mark_person_stolen(person_id, colonial_influence)
		print("Great person STOLEN: %s (risk: %.1f%%, roll: %.2f)" % [person_id, risk * 100, theft_roll])
		return true
	else:
		theft_attempt_failed.emit(person_id, risk)
		print("Theft attempt failed for %s (risk: %.1f%%, roll: %.2f)" % [person_id, risk * 100, theft_roll])
		return false

func upgrade_protection(person_id: String, upgrade_type: String) -> bool:
	if not PROTECTION_UPGRADES.has(upgrade_type):
		print("Unknown protection upgrade: ", upgrade_type)
		return false
	
	if person_id in stolen_people:
		print("Cannot upgrade protection for stolen person: ", person_id)
		return false
	
	var upgrade = PROTECTION_UPGRADES[upgrade_type]
	
	# Check if player can afford it
	if resource_manager and resource_manager.get_resource("education") < upgrade.cost:
		print("Not enough resources for protection upgrade")
		return false
	
	# Deduct cost
	if resource_manager:
		resource_manager.modify_resource("education", -upgrade.cost)
	
	# Apply upgrade
	invest_protection(person_id, upgrade.bonus)
	
	if not protection_methods.has(person_id):
		protection_methods[person_id] = []
	protection_methods[person_id].append(upgrade_type)
	
	protection_upgraded.emit(person_id, get_protection_level(person_id))
	print("Protection upgraded: %s for %s (+%.1f)" % [upgrade_type, person_id, upgrade.bonus])
	return true

func mark_person_stolen(person_id: String, colonial_influence: float):
	if not stolen_people.has(person_id):
		stolen_people.append(person_id)
	
	# Remove from protected list but keep investment record
	if protected_people.has(person_id):
		protected_people.erase(person_id)
	
	# Deactivate in great people system
	if great_people_system:
		var person = great_people_system.get_person(person_id)
		if person:
			person.is_active = false
			# Remove from active list
			if person_id in great_people_system.active_people:
				great_people_system.active_people.erase(person_id)
	
	person_stolen.emit(person_id, colonial_influence)
	print("Great person lost to colonizers: ", person_id)

func attempt_recovery(person_id: String, rescue_strength: float) -> bool:
	if not person_id in stolen_people:
		print("Person is not stolen: ", person_id)
		return false
	
	var recovery_chance = clamp(rescue_strength / 100.0, 0.05, 0.8)  # 5-80% chance
	var recovery_roll = randf()
	
	if recovery_roll < recovery_chance:
		recover_person(person_id)
		print("Great person RECOVERED: %s (chance: %.1f%%, roll: %.2f)" % [person_id, recovery_chance * 100, recovery_roll])
		return true
	else:
		recovery_attempt_failed.emit(person_id)
		print("Recovery attempt failed for %s (chance: %.1f%%, roll: %.2f)" % [person_id, recovery_chance * 100, recovery_roll])
		return false

func recover_person(person_id: String):
	stolen_people.erase(person_id)
	
	# Restore with reduced protection (trauma from captivity)
	protected_people[person_id] = base_protection_level * 0.7
	
	# Reactivate in great people system
	if great_people_system:
		great_people_system.activate_person(person_id)
	
	person_recovered.emit(person_id)
	print("Great person recovered from colonizers: ", person_id)

func get_stolen_people() -> Array:
	return stolen_people.duplicate()

func is_person_stolen(person_id: String) -> bool:
	return person_id in stolen_people

func get_protection_cost(upgrade_type: String) -> int:
	if PROTECTION_UPGRADES.has(upgrade_type):
		return PROTECTION_UPGRADES[upgrade_type].cost
	return 0

func get_available_upgrades(person_id: String) -> Array:
	var available = []
	var current_methods = protection_methods.get(person_id, [])
	
	for upgrade_type in PROTECTION_UPGRADES:
		if upgrade_type not in current_methods:
			available.append(upgrade_type)
	
	return available

func get_total_investment(person_id: String) -> float:
	return protection_investments.get(person_id, 0.0)

func get_theft_statistics() -> Dictionary:
	return {
		"total_stolen": stolen_people.size(),
		"total_protected": protected_people.size(),
		"avg_protection": _calculate_average_protection(),
		"stolen_ids": stolen_people.duplicate()
	}

func _calculate_average_protection() -> float:
	if protected_people.is_empty():
		return base_protection_level
	
	var total = 0.0
	for level in protected_people.values():
		total += level
	
	return total / protected_people.size()
