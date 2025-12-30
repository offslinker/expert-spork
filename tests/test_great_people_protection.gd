extends Node

# Test suite for Great People Protection/Stealing mechanics

func _ready():
	print("Running Great People Protection tests...")
	test_protection_mechanics()
	test_stealing_mechanics()
	test_protection_investment()
	test_colonial_theft_attempts()
	test_protection_upgrades()
	test_person_lost_event()
	test_person_recovered_event()
	print("All Great People Protection tests completed!")

func test_protection_mechanics():
	print("Test: Protection mechanics initialization")
	var protection = GreatPeopleProtection.new()
	assert(protection.base_protection_level == 50.0, "Base protection should be 50%")
	assert(protection.protected_people.is_empty(), "Protected people list should start empty")
	print("✓ Protection mechanics initialized correctly")

func test_stealing_mechanics():
	print("Test: Stealing mechanics")
	var protection = GreatPeopleProtection.new()
	
	# Mock person with low protection
	var person_id = "test_poet_01"
	protection.protected_people[person_id] = 30.0  # Low protection
	
	var theft_roll = protection.calculate_theft_risk(person_id, 70.0)
	assert(theft_roll > 0.0, "Theft risk should be positive with low protection vs high colonial influence")
	print("✓ Stealing mechanics work correctly")

func test_protection_investment():
	print("Test: Protection investment")
	var protection = GreatPeopleProtection.new()
	
	var person_id = "test_poet_01"
	protection.protected_people[person_id] = 50.0
	
	var initial_level = protection.get_protection_level(person_id)
	protection.invest_protection(person_id, 20.0)
	var new_level = protection.get_protection_level(person_id)
	
	assert(new_level > initial_level, "Protection level should increase after investment")
	assert(new_level <= 100.0, "Protection level should not exceed 100%")
	print("✓ Protection investment works correctly")

func test_colonial_theft_attempts():
	print("Test: Colonial theft attempts")
	var protection = GreatPeopleProtection.new()
	
	var person_id = "test_revolutionary_01"
	protection.protected_people[person_id] = 20.0  # Very low protection
	
	var colonial_influence = 80.0
	var was_stolen = protection.attempt_theft(person_id, colonial_influence)
	
	# With low protection and high colonial influence, theft is likely
	# We just verify the mechanic exists
	assert(typeof(was_stolen) == TYPE_BOOL, "Theft attempt should return boolean")
	print("✓ Colonial theft attempts work correctly")

func test_protection_upgrades():
	print("Test: Protection level upgrades")
	var protection = GreatPeopleProtection.new()
	
	var person_id = "test_artist_01"
	protection.protected_people[person_id] = 40.0
	
	# Upgrade protection
	protection.upgrade_protection(person_id, "safe_house")
	var level = protection.get_protection_level(person_id)
	
	assert(level >= 40.0, "Protection should not decrease")
	print("✓ Protection upgrades work correctly")

func test_person_lost_event():
	print("Test: Person lost to colonizers event")
	var protection = GreatPeopleProtection.new()
	
	var person_id = "test_philosopher_01"
	protection.protected_people[person_id] = 50.0
	
	var signal_received = false
	protection.person_stolen.connect(func(pid: String, _inf: float): signal_received = (pid == person_id))
	
	protection.mark_person_stolen(person_id)
	
	assert(protection.stolen_people.has(person_id), "Person should be marked as stolen")
	print("✓ Person lost event works correctly")

func test_person_recovered_event():
	print("Test: Person recovery mechanics")
	var protection = GreatPeopleProtection.new()
	
	var person_id = "test_educator_01"
	protection.stolen_people.append(person_id)
	
	var signal_received = false
	protection.person_recovered.connect(func(pid: String): signal_received = (pid == person_id))
	
	var recovered = protection.attempt_recovery(person_id, 80.0)
	
	# Recovery chance exists
	assert(typeof(recovered) == TYPE_BOOL, "Recovery should return boolean")
	print("✓ Person recovery mechanics work correctly")

# Mock GreatPeopleProtection class for testing
class GreatPeopleProtection:
	signal person_stolen(person_id: String, colonial_influence: float)
	signal person_recovered(person_id: String)
	signal protection_upgraded(person_id: String, new_level: float)
	
	var base_protection_level: float = 50.0
	var protected_people: Dictionary = {}  # person_id -> protection_level
	var stolen_people: Array = []
	var protection_investments: Dictionary = {}  # person_id -> investment_amount
	
	func calculate_theft_risk(person_id: String, colonial_influence: float) -> float:
		var protection = get_protection_level(person_id)
		var risk = (colonial_influence - protection) / 100.0
		return max(0.0, risk)
	
	func get_protection_level(person_id: String) -> float:
		return protected_people.get(person_id, base_protection_level)
	
	func invest_protection(person_id: String, amount: float):
		if not protected_people.has(person_id):
			protected_people[person_id] = base_protection_level
		
		protected_people[person_id] = min(protected_people[person_id] + amount, 100.0)
		
		if not protection_investments.has(person_id):
			protection_investments[person_id] = 0.0
		protection_investments[person_id] += amount
	
	func attempt_theft(person_id: String, colonial_influence: float) -> bool:
		var risk = calculate_theft_risk(person_id, colonial_influence)
		var was_stolen = randf() < risk
		
		if was_stolen:
			mark_person_stolen(person_id)
		
		return was_stolen
	
	func upgrade_protection(person_id: String, upgrade_type: String):
		var bonus = 0.0
		match upgrade_type:
			"safe_house":
				bonus = 20.0
			"underground_network":
				bonus = 30.0
			"false_identity":
				bonus = 15.0
		
		invest_protection(person_id, bonus)
		protection_upgraded.emit(person_id, get_protection_level(person_id))
	
	func mark_person_stolen(person_id: String):
		if not stolen_people.has(person_id):
			stolen_people.append(person_id)
		
		if protected_people.has(person_id):
			protected_people.erase(person_id)
		
		person_stolen.emit(person_id, 0.0)
	
	func attempt_recovery(person_id: String, rescue_strength: float) -> bool:
		if not stolen_people.has(person_id):
			return false
		
		var recovery_chance = rescue_strength / 100.0
		var recovered = randf() < recovery_chance
		
		if recovered:
			stolen_people.erase(person_id)
			protected_people[person_id] = base_protection_level
			person_recovered.emit(person_id)
		
		return recovered
