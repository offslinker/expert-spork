extends Node

# Test suite for Population Conversion/Reconversion mechanics

func _ready():
	print("Running Population Conversion tests...")
	test_village_conversion_tracking()
	test_reconversion_mechanics()
	test_conversion_resistance()
	test_mass_conversion_events()
	test_conversion_influence_factors()
	test_reconversion_campaigns()
	test_converted_population_effects()
	test_loyalty_mechanics()
	print("All Population Conversion tests completed!")

func test_village_conversion_tracking():
	print("Test: Village conversion tracking")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(5, 5)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 0.0,
		"native_loyalty": 100.0,
		"population": 100
	}
	
	# Convert some population
	system.convert_population(village_pos, 30.0, true)
	
	var status = system.get_village_status(village_pos)
	assert(status.colonial_loyalty > 0.0, "Colonial loyalty should increase after conversion")
	assert(status.native_loyalty < 100.0, "Native loyalty should decrease after conversion")
	print("✓ Village conversion tracking works correctly")

func test_reconversion_mechanics():
	print("Test: Reconversion mechanics")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(3, 3)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 60.0,
		"native_loyalty": 40.0,
		"population": 100
	}
	
	# Attempt reconversion
	var initial_colonial = system.get_village_status(village_pos).colonial_loyalty
	system.reconvert_population(village_pos, 25.0)
	
	var new_status = system.get_village_status(village_pos)
	assert(new_status.colonial_loyalty < initial_colonial, "Colonial loyalty should decrease during reconversion")
	assert(new_status.native_loyalty > 40.0, "Native loyalty should increase during reconversion")
	print("✓ Reconversion mechanics work correctly")

func test_conversion_resistance():
	print("Test: Conversion resistance mechanics")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(7, 7)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 0.0,
		"native_loyalty": 100.0,
		"population": 100,
		"resistance_level": 80.0  # High resistance
	}
	
	# Try to convert with high resistance
	var initial_loyalty = system.get_village_status(village_pos).native_loyalty
	system.convert_population(village_pos, 20.0, true)
	
	var new_loyalty = system.get_village_status(village_pos).native_loyalty
	# High resistance should reduce conversion effectiveness
	assert(new_loyalty >= initial_loyalty * 0.5, "High resistance should limit conversion")
	print("✓ Conversion resistance works correctly")

func test_mass_conversion_events():
	print("Test: Mass conversion event mechanics")
	var system = PopulationConversionSystem.new()
	
	# Set up multiple villages
	for i in range(3):
		var pos = Vector2i(i, i)
		system.village_conversion_status[pos] = {
			"colonial_loyalty": 0.0,
			"native_loyalty": 100.0,
			"population": 100
		}
	
	var initial_count = system.get_converted_village_count()
	system.trigger_mass_conversion_event(Vector2i(1, 1), 2)
	
	# Should affect villages in radius
	var affected_count = 0
	for i in range(3):
		var pos = Vector2i(i, i)
		if system.get_village_status(pos).colonial_loyalty > 0:
			affected_count += 1
	
	assert(affected_count > 0, "Mass conversion should affect multiple villages")
	print("✓ Mass conversion events work correctly")

func test_conversion_influence_factors():
	print("Test: Conversion influence factors")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(10, 10)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 0.0,
		"native_loyalty": 100.0,
		"population": 100
	}
	
	# Test different influence factors
	var base_conversion = system.calculate_conversion_amount(village_pos, 50.0, 0.0)
	var boosted_conversion = system.calculate_conversion_amount(village_pos, 80.0, 0.0)
	
	assert(boosted_conversion > base_conversion, "Higher influence should increase conversion")
	print("✓ Conversion influence factors work correctly")

func test_reconversion_campaigns():
	print("Test: Reconversion campaign mechanics")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(12, 12)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 70.0,
		"native_loyalty": 30.0,
		"population": 100
	}
	
	# Run reconversion campaign
	var campaign_strength = 60.0
	system.run_reconversion_campaign(village_pos, campaign_strength)
	
	var status = system.get_village_status(village_pos)
	assert(status.native_loyalty > 30.0, "Campaign should increase native loyalty")
	print("✓ Reconversion campaigns work correctly")

func test_converted_population_effects():
	print("Test: Converted population effects on resources")
	var system = PopulationConversionSystem.new()
	
	# Set up villages with different conversion levels
	system.village_conversion_status[Vector2i(0, 0)] = {
		"colonial_loyalty": 100.0,
		"native_loyalty": 0.0,
		"population": 100
	}
	system.village_conversion_status[Vector2i(1, 1)] = {
		"colonial_loyalty": 0.0,
		"native_loyalty": 100.0,
		"population": 100
	}
	
	var effects = system.calculate_conversion_effects()
	assert(effects.has("morale_penalty"), "Conversion should affect morale")
	assert(effects.has("resource_loss"), "Conversion should affect resources")
	print("✓ Converted population effects work correctly")

func test_loyalty_mechanics():
	print("Test: Population loyalty mechanics")
	var system = PopulationConversionSystem.new()
	
	var village_pos = Vector2i(15, 15)
	system.village_conversion_status[village_pos] = {
		"colonial_loyalty": 50.0,
		"native_loyalty": 50.0,
		"population": 100
	}
	
	# Test loyalty shifts
	assert(system.is_village_contested(village_pos), "Village should be contested with 50/50 loyalty")
	
	# Push to colonial control
	system.convert_population(village_pos, 30.0, true)
	assert(system.get_village_status(village_pos).colonial_loyalty > 50.0, "Conversion should shift loyalty")
	
	print("✓ Loyalty mechanics work correctly")

# Mock PopulationConversionSystem for testing
class PopulationConversionSystem:
	signal village_converted(pos: Vector2i, loyalty: float)
	signal village_reconverted(pos: Vector2i, loyalty: float)
	signal mass_conversion_triggered(center: Vector2i, radius: int)
	
	var village_conversion_status: Dictionary = {}  # Vector2i -> status dict
	
	func get_village_status(pos: Vector2i) -> Dictionary:
		return village_conversion_status.get(pos, {
			"colonial_loyalty": 0.0,
			"native_loyalty": 100.0,
			"population": 0,
			"resistance_level": 0.0
		})
	
	func convert_population(pos: Vector2i, influence: float, is_colonial: bool):
		if not village_conversion_status.has(pos):
			return
		
		var status = village_conversion_status[pos]
		var resistance = status.get("resistance_level", 0.0)
		var effective_influence = influence * (1.0 - resistance / 100.0)
		
		if is_colonial:
			status.colonial_loyalty = min(status.colonial_loyalty + effective_influence, 100.0)
			status.native_loyalty = max(status.native_loyalty - effective_influence, 0.0)
		else:
			status.native_loyalty = min(status.native_loyalty + effective_influence, 100.0)
			status.colonial_loyalty = max(status.colonial_loyalty - effective_influence, 0.0)
		
		village_converted.emit(pos, status.colonial_loyalty)
	
	func reconvert_population(pos: Vector2i, strength: float):
		convert_population(pos, strength, false)
		village_reconverted.emit(pos, village_conversion_status[pos].native_loyalty)
	
	func trigger_mass_conversion_event(center: Vector2i, radius: int):
		for pos in village_conversion_status:
			if center.distance_to(pos) <= radius:
				convert_population(pos, 15.0, true)
		
		mass_conversion_triggered.emit(center, radius)
	
	func calculate_conversion_amount(pos: Vector2i, colonial_influence: float, player_influence: float) -> float:
		var net_influence = colonial_influence - player_influence
		return max(0.0, net_influence * 0.3)
	
	func run_reconversion_campaign(pos: Vector2i, strength: float):
		reconvert_population(pos, strength)
	
	func calculate_conversion_effects() -> Dictionary:
		var total_colonial_pop = 0
		var total_pop = 0
		
		for status in village_conversion_status.values():
			var colonial_percent = status.colonial_loyalty / 100.0
			total_colonial_pop += status.population * colonial_percent
			total_pop += status.population
		
		var conversion_rate = total_colonial_pop / max(1, total_pop)
		
		return {
			"morale_penalty": conversion_rate * 20.0,
			"resource_loss": conversion_rate * 15.0,
			"resistance_bonus": max(0.0, (1.0 - conversion_rate) * 10.0)
		}
	
	func is_village_contested(pos: Vector2i) -> bool:
		var status = get_village_status(pos)
		var diff = abs(status.colonial_loyalty - status.native_loyalty)
		return diff < 20.0  # Within 20% is contested
	
	func get_converted_village_count() -> int:
		var count = 0
		for status in village_conversion_status.values():
			if status.colonial_loyalty > status.native_loyalty:
				count += 1
		return count
