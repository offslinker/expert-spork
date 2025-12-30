extends Node

## Territory Control System
## Manages population loyalty, cultural alignment, and territory visualization

signal territory_loyalty_changed(pos: Vector2i, loyalty_data: Dictionary)
signal territory_alignment_shifted(pos: Vector2i, alignment: String)
signal territory_lost(pos: Vector2i)
signal territory_reclaimed(pos: Vector2i)
signal loyalty_crisis(pos: Vector2i, loyalty: float)

enum CulturalAlignment {
	NATIVE,       # Fully aligned with native culture
	MIXED,        # Mixed allegiance
	COLONIAL,     # Fully aligned with colonial power
	CONTESTED     # Active resistance/conflict
}

class TerritoryData:
	var position: Vector2i
	var population: int = 100
	var native_loyalty: float = 100.0  # 0-100
	var colonial_loyalty: float = 0.0   # 0-100
	var cultural_alignment: CulturalAlignment = CulturalAlignment.NATIVE
	var happiness: float = 75.0  # 0-100
	var resistance_activity: float = 0.0  # 0-100
	var colonial_presence: float = 0.0  # 0-100
	var native_practices_strength: float = 100.0  # 0-100
	var economic_prosperity: float = 50.0  # 0-100
	var history: Array[Dictionary] = []  # Track changes over time
	
	func _init(pos: Vector2i, pop: int = 100):
		position = pos
		population = pop
	
	func get_dominant_loyalty() -> String:
		if native_loyalty > colonial_loyalty:
			return "native"
		elif colonial_loyalty > native_loyalty:
			return "colonial"
		else:
			return "contested"
	
	func get_loyalty_ratio() -> float:
		var total = native_loyalty + colonial_loyalty
		if total == 0:
			return 0.5
		return native_loyalty / total

var territories: Dictionary = {}  # Vector2i -> TerritoryData
var loyalty_thresholds = {
	"strong_native": 80.0,
	"loyal_native": 60.0,
	"contested": 50.0,
	"loyal_colonial": 40.0,
	"strong_colonial": 20.0
}

var map_ref
var population_conversion
var cultural_identity
var resource_manager
var stage_manager
var game_manager

func _ready():
	print("Territory Control System initialized")
	await get_tree().process_frame
	
	map_ref = get_node_or_null("../Map")
	population_conversion = get_node_or_null("../PopulationConversion")
	cultural_identity = get_node_or_null("../CulturalIdentity")
	resource_manager = get_node_or_null("../ResourceManager")
	stage_manager = get_node_or_null("../StageManager")
	game_manager = get_node_or_null("../GameManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)
	
	if population_conversion:
		population_conversion.village_converted.connect(_on_village_converted)
		population_conversion.village_reconverted.connect(_on_village_reconverted)
	
	# Initialize territories
	_initialize_territories()

func _initialize_territories():
	if not map_ref:
		return
	
	for x in range(map_ref.map_width):
		for y in range(map_ref.map_height):
			var pos = Vector2i(x, y)
			var tile = map_ref.get_tile(pos)
			
			if tile and tile.type == map_ref.TileType.VILLAGE:
				var pop = randi_range(80, 150)
				var territory = TerritoryData.new(pos, pop)
				
				# Set initial values based on owner
				if tile.owner_id == 0:  # Player owned
					territory.native_loyalty = 100.0
					territory.colonial_loyalty = 0.0
					territory.cultural_alignment = CulturalAlignment.NATIVE
				
				territories[pos] = territory
	
	print("Initialized %d territories for control tracking" % territories.size())

func get_territory(pos: Vector2i) -> TerritoryData:
	return territories.get(pos)

func get_all_territories() -> Array[TerritoryData]:
	var result: Array[TerritoryData] = []
	for territory in territories.values():
		result.append(territory)
	return result

func get_territories_by_alignment(alignment: CulturalAlignment) -> Array[TerritoryData]:
	var result: Array[TerritoryData] = []
	for territory in territories.values():
		if territory.cultural_alignment == alignment:
			result.append(territory)
	return result

func update_loyalty(pos: Vector2i, native_change: float, colonial_change: float):
	var territory = territories.get(pos)
	if not territory:
		return
	
	var old_native = territory.native_loyalty
	var old_colonial = territory.colonial_loyalty
	
	# Update loyalties (clamped 0-100)
	territory.native_loyalty = clampf(territory.native_loyalty + native_change, 0.0, 100.0)
	territory.colonial_loyalty = clampf(territory.colonial_loyalty + colonial_change, 0.0, 100.0)
	
	# Update alignment based on loyalty
	_update_alignment(territory)
	
	# Record history
	territory.history.append({
		"turn": game_manager.current_turn if game_manager else 0,
		"native_loyalty": territory.native_loyalty,
		"colonial_loyalty": territory.colonial_loyalty,
		"alignment": territory.cultural_alignment
	})
	
	# Emit signals
	territory_loyalty_changed.emit(pos, {
		"native_loyalty": territory.native_loyalty,
		"colonial_loyalty": territory.colonial_loyalty,
		"native_change": territory.native_loyalty - old_native,
		"colonial_change": territory.colonial_loyalty - old_colonial
	})
	
	# Check for loyalty crisis
	if territory.native_loyalty < 30.0:
		loyalty_crisis.emit(pos, territory.native_loyalty)

func _update_alignment(territory: TerritoryData):
	var old_alignment = territory.cultural_alignment
	var loyalty_ratio = territory.get_loyalty_ratio()
	
	if loyalty_ratio >= 0.8:
		territory.cultural_alignment = CulturalAlignment.NATIVE
	elif loyalty_ratio >= 0.6:
		if territory.resistance_activity > 30.0:
			territory.cultural_alignment = CulturalAlignment.CONTESTED
		else:
			territory.cultural_alignment = CulturalAlignment.MIXED
	elif loyalty_ratio >= 0.4:
		territory.cultural_alignment = CulturalAlignment.CONTESTED
	elif loyalty_ratio >= 0.2:
		territory.cultural_alignment = CulturalAlignment.MIXED
	else:
		territory.cultural_alignment = CulturalAlignment.COLONIAL
	
	if old_alignment != territory.cultural_alignment:
		territory_alignment_shifted.emit(territory.position, _alignment_to_string(territory.cultural_alignment))
		
		# Check for territory loss/reclaim
		if old_alignment == CulturalAlignment.NATIVE and territory.cultural_alignment == CulturalAlignment.COLONIAL:
			territory_lost.emit(territory.position)
		elif old_alignment == CulturalAlignment.COLONIAL and territory.cultural_alignment == CulturalAlignment.NATIVE:
			territory_reclaimed.emit(territory.position)

func _alignment_to_string(alignment: CulturalAlignment) -> String:
	match alignment:
		CulturalAlignment.NATIVE:
			return "native"
		CulturalAlignment.MIXED:
			return "mixed"
		CulturalAlignment.COLONIAL:
			return "colonial"
		CulturalAlignment.CONTESTED:
			return "contested"
	return "unknown"

func update_resistance_activity(pos: Vector2i, activity_level: float):
	var territory = territories.get(pos)
	if territory:
		territory.resistance_activity = clampf(activity_level, 0.0, 100.0)
		_update_alignment(territory)

func update_colonial_presence(pos: Vector2i, presence_level: float):
	var territory = territories.get(pos)
	if territory:
		territory.colonial_presence = clampf(presence_level, 0.0, 100.0)

func update_happiness(pos: Vector2i, happiness_change: float):
	var territory = territories.get(pos)
	if territory:
		territory.happiness = clampf(territory.happiness + happiness_change, 0.0, 100.0)

func _on_turn_ended():
	_process_natural_loyalty_drift()
	_calculate_territory_effects()

func _process_natural_loyalty_drift():
	# Natural loyalty changes based on various factors
	for territory in territories.values():
		var drift = 0.0
		
		# Happiness affects loyalty
		if territory.happiness > 70.0:
			drift += 0.5  # Happy people are more loyal
		elif territory.happiness < 30.0:
			drift -= 0.5  # Unhappy people lose loyalty
		
		# Colonial presence erodes native loyalty
		if territory.colonial_presence > 50.0:
			var erosion = territory.colonial_presence * 0.01
			drift -= erosion
		
		# Resistance activity strengthens native loyalty
		if territory.resistance_activity > 30.0:
			var boost = territory.resistance_activity * 0.005
			drift += boost
		
		# Apply drift
		if drift != 0.0:
			update_loyalty(territory.position, drift, -drift * 0.5)

func _calculate_territory_effects():
	# Calculate aggregate effects on resources
	if not resource_manager:
		return
	
	var total_food_bonus = 0
	var total_morale_bonus = 0
	var total_education_bonus = 0
	
	for territory in territories.values():
		# Strong native loyalty provides bonuses
		if territory.cultural_alignment == CulturalAlignment.NATIVE:
			total_food_bonus += int(territory.population * 0.1)
			total_morale_bonus += 1
		elif territory.cultural_alignment == CulturalAlignment.CONTESTED:
			# Contested territories cost morale
			total_morale_bonus -= 2
		elif territory.cultural_alignment == CulturalAlignment.COLONIAL:
			# Lost territories hurt resources
			total_food_bonus -= int(territory.population * 0.05)
			total_morale_bonus -= 3

func _on_village_converted(pos: Vector2i, loyalty: float):
	# Update territory loyalty when population conversion happens
	update_loyalty(pos, -5.0, 5.0)

func _on_village_reconverted(pos: Vector2i, loyalty: float):
	# Update territory loyalty when population is reconverted
	update_loyalty(pos, 5.0, -5.0)

func get_loyalty_summary() -> Dictionary:
	var native_count = 0
	var mixed_count = 0
	var contested_count = 0
	var colonial_count = 0
	var total_population = 0
	
	for territory in territories.values():
		total_population += territory.population
		match territory.cultural_alignment:
			CulturalAlignment.NATIVE:
				native_count += 1
			CulturalAlignment.MIXED:
				mixed_count += 1
			CulturalAlignment.CONTESTED:
				contested_count += 1
			CulturalAlignment.COLONIAL:
				colonial_count += 1
	
	return {
		"total_territories": territories.size(),
		"native_territories": native_count,
		"mixed_territories": mixed_count,
		"contested_territories": contested_count,
		"colonial_territories": colonial_count,
		"total_population": total_population
	}

func get_territory_color(territory: TerritoryData) -> Color:
	# Return color based on alignment for visualization
	match territory.cultural_alignment:
		CulturalAlignment.NATIVE:
			return Color(0.2, 0.8, 0.3)  # Green
		CulturalAlignment.MIXED:
			return Color(0.8, 0.8, 0.2)  # Yellow
		CulturalAlignment.CONTESTED:
			return Color(0.9, 0.5, 0.1)  # Orange
		CulturalAlignment.COLONIAL:
			return Color(0.8, 0.2, 0.2)  # Red
	return Color.WHITE
