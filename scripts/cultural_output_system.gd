extends Node

signal cultural_work_created(work: Dictionary)
signal influence_threshold_reached(threshold: String)
signal quality_improved(work_id: String, new_quality: float)

var resource_manager
var culture_system
var education_impact
var great_people_system

# Cultural work types
enum WorkType {
	LITERATURE,
	ART,
	MUSIC,
	PHILOSOPHY,
	HISTORY,
	POETRY,
	CRAFT,
	ARCHITECTURE
}

# Quality tiers
const QUALITY_MASTERWORK = 90.0
const QUALITY_EXCELLENT = 75.0
const QUALITY_GOOD = 60.0
const QUALITY_AVERAGE = 40.0

# Influence ranges
const INFLUENCE_LEGENDARY = 80.0
const INFLUENCE_RENOWNED = 60.0
const INFLUENCE_NOTABLE = 40.0
const INFLUENCE_LOCAL = 20.0

var cultural_works: Array[Dictionary] = []
var total_cultural_influence: float = 0.0
var quality_multiplier: float = 1.0

# Output generation rates per turn
var base_output_rate: float = 2.0
var current_output_rate: float = 2.0

func _ready():
	print("Cultural Output System initialized")

func initialize(rm, cs, ei, gps):
	resource_manager = rm
	culture_system = cs
	education_impact = ei
	great_people_system = gps

func generate_cultural_output(turn: int) -> Array[Dictionary]:
	if not resource_manager:
		return []
	
	var outputs: Array[Dictionary] = []
	
	# Calculate how many works can be produced this turn
	var output_count = calculate_output_count()
	
	for i in range(output_count):
		var work = create_cultural_work(turn)
		if work:
			outputs.append(work)
			cultural_works.append(work)
	
	return outputs

func calculate_output_count() -> int:
	# Base output affected by education and morale
	var education_mult = education_impact.calculate_cultural_output_multiplier() if education_impact else 1.0
	var morale_mult = calculate_morale_multiplier()
	var great_people_mult = calculate_great_people_multiplier()
	
	current_output_rate = base_output_rate * education_mult * morale_mult * great_people_mult
	
	# Random variation ±30%
	var variation = randf_range(0.7, 1.3)
	var count = int(current_output_rate * variation)
	
	return max(0, count)

func calculate_morale_multiplier() -> float:
	if not resource_manager:
		return 1.0
	
	var morale_pct = resource_manager.get_resource_percentage("morale")
	
	# Low morale reduces cultural output
	# 0% = 0.3x, 50% = 1.0x, 100% = 1.5x
	return 0.3 + (morale_pct * 1.2)

func calculate_great_people_multiplier() -> float:
	if not great_people_system:
		return 1.0
	
	# Each great person adds 15% to cultural output
	var count = great_people_system.get_active_people().size()
	return 1.0 + (count * 0.15)

func create_cultural_work(turn: int) -> Dictionary:
	# Determine work type based on available resources and cultural traits
	var work_type = select_work_type()
	var quality = calculate_quality()
	var influence = calculate_influence(quality)
	
	var work = {
		"id": generate_work_id(),
		"type": work_type,
		"type_name": WorkType.keys()[work_type],
		"quality": quality,
		"influence": influence,
		"created_turn": turn,
		"creator": select_creator(),
		"title": generate_title(work_type),
		"description": generate_description(work_type, quality)
	}
	
	# Update total influence
	total_cultural_influence += influence
	
	cultural_work_created.emit(work)
	_check_influence_thresholds(total_cultural_influence)
	
	return work

func select_work_type() -> WorkType:
	# Weight based on cultural traits and great people
	var weights = {
		WorkType.LITERATURE: 1.0,
		WorkType.ART: 1.0,
		WorkType.MUSIC: 1.0,
		WorkType.PHILOSOPHY: 0.8,
		WorkType.HISTORY: 0.8,
		WorkType.POETRY: 1.2,
		WorkType.CRAFT: 1.0,
		WorkType.ARCHITECTURE: 0.6
	}
	
	# Adjust weights based on culture traits
	if culture_system:
		var traits = culture_system.get_acquired_traits()
		if "oral_tradition" in traits:
			weights[WorkType.POETRY] += 0.5
			weights[WorkType.MUSIC] += 0.3
		if "artisan_tradition" in traits:
			weights[WorkType.CRAFT] += 0.5
			weights[WorkType.ART] += 0.3
		if "scholarly_tradition" in traits:
			weights[WorkType.PHILOSOPHY] += 0.5
			weights[WorkType.HISTORY] += 0.4
	
	# Weighted random selection
	var total_weight = 0.0
	for w in weights.values():
		total_weight += w
	
	var roll = randf() * total_weight
	var cumulative = 0.0
	
	for type in weights.keys():
		cumulative += weights[type]
		if roll <= cumulative:
			return type
	
	return WorkType.LITERATURE

func calculate_quality() -> float:
	# Base quality depends on education
	var base_quality = 40.0
	
	if education_impact:
		var edu_pct = resource_manager.get_resource_percentage("education") if resource_manager else 0.5
		base_quality += edu_pct * 40.0  # Up to +40 from education
	
	# Great people boost quality
	if great_people_system:
		var gp_count = great_people_system.get_active_people().size()
		base_quality += gp_count * 5.0  # +5 per great person
	
	# Random variation ±15
	var variation = randf_range(-15.0, 15.0)
	
	return clamp(base_quality + variation, 0.0, 100.0)

func calculate_influence(quality: float) -> float:
	# Influence is based on quality but not 1:1
	# Quality 40 = Influence 20, Quality 100 = Influence 90
	var base_influence = (quality - 40.0) * 1.167 + 20.0
	
	# Cultural traits boost influence
	var trait_bonus = 0.0
	if culture_system:
		var traits = culture_system.get_acquired_traits()
		trait_bonus = traits.size() * 2.0  # +2 influence per trait
	
	var influence = base_influence + trait_bonus
	
	return clamp(influence, 0.0, 100.0)

func generate_work_id() -> String:
	return "work_%d_%d" % [Time.get_ticks_msec(), randi()]

func select_creator() -> String:
	# Check if a great person created this
	if great_people_system and randf() < 0.3:  # 30% chance
		var great_people_ids = great_people_system.get_active_people()
		if great_people_ids.size() > 0:
			var person_id = great_people_ids[randi() % great_people_ids.size()]
			var person = great_people_system.get_person(person_id)
			return person.name if person else "Unknown Great Person"
	
	# Otherwise anonymous or collective
	var creators = [
		"Anonymous Artisan",
		"Village Collective",
		"Unknown Poet",
		"Community Workshop",
		"Traditional Master",
		"Local Scholar"
	]
	
	return creators[randi() % creators.size()]

func generate_title(type: WorkType) -> String:
	var titles = {
		WorkType.LITERATURE: [
			"Tales of Ancestors",
			"Chronicles of Our Land",
			"Stories of Resilience",
			"The People's Voice",
			"Memories Preserved"
		],
		WorkType.ART: [
			"Portraits of Heritage",
			"Landscapes of Home",
			"Cultural Tapestry",
			"Ancestral Visions",
			"Identity Canvas"
		],
		WorkType.MUSIC: [
			"Songs of the Land",
			"Traditional Melodies",
			"Anthem of the People",
			"Echoes of History",
			"Cultural Symphony"
		],
		WorkType.PHILOSOPHY: [
			"On Cultural Identity",
			"The Meaning of Resistance",
			"Reflections on Freedom",
			"Wisdom of Ancestors",
			"Thoughts on Dignity"
		],
		WorkType.HISTORY: [
			"A People's History",
			"Chronicles of Change",
			"Records of Endurance",
			"Historical Memory",
			"Documented Legacy"
		],
		WorkType.POETRY: [
			"Verses of the Homeland",
			"Poems of Resistance",
			"Cultural Sonnets",
			"Songs of Identity",
			"Poetic Heritage"
		],
		WorkType.CRAFT: [
			"Traditional Artifacts",
			"Handcrafted Legacy",
			"Artisan Masterwork",
			"Cultural Objects",
			"Heritage Crafts"
		],
		WorkType.ARCHITECTURE: [
			"Memorial Structure",
			"Cultural Center",
			"Heritage Building",
			"Community Monument",
			"Architectural Legacy"
		]
	}
	
	var options = titles.get(type, ["Cultural Work"])
	return options[randi() % options.size()]

func generate_description(type: WorkType, quality: float) -> String:
	var quality_desc = get_quality_descriptor(quality)
	var type_name = WorkType.keys()[type].to_lower()
	
	var templates = [
		"A %s example of %s that captures the essence of our culture.",
		"This %s %s reflects deep cultural understanding and craftsmanship.",
		"A %s piece of %s demonstrating our cultural vitality.",
		"This %s work of %s preserves important cultural knowledge."
	]
	
	var template = templates[randi() % templates.size()]
	return template % [quality_desc, type_name]

func get_quality_descriptor(quality: float) -> String:
	if quality >= QUALITY_MASTERWORK:
		return "masterwork"
	elif quality >= QUALITY_EXCELLENT:
		return "excellent"
	elif quality >= QUALITY_GOOD:
		return "good"
	elif quality >= QUALITY_AVERAGE:
		return "average"
	else:
		return "modest"

func get_influence_tier(influence: float) -> String:
	if influence >= INFLUENCE_LEGENDARY:
		return "legendary"
	elif influence >= INFLUENCE_RENOWNED:
		return "renowned"
	elif influence >= INFLUENCE_NOTABLE:
		return "notable"
	elif influence >= INFLUENCE_LOCAL:
		return "local"
	else:
		return "emerging"

func _check_influence_thresholds(influence: float):
	# Emit signals when reaching major milestones
	if influence >= INFLUENCE_LEGENDARY and influence - INFLUENCE_LEGENDARY < 10:
		influence_threshold_reached.emit("legendary")
	elif influence >= INFLUENCE_RENOWNED and influence - INFLUENCE_RENOWNED < 10:
		influence_threshold_reached.emit("renowned")
	elif influence >= INFLUENCE_NOTABLE and influence - INFLUENCE_NOTABLE < 10:
		influence_threshold_reached.emit("notable")

func get_works_by_quality_tier() -> Dictionary:
	var tiers = {
		"masterwork": [],
		"excellent": [],
		"good": [],
		"average": [],
		"modest": []
	}
	
	for work in cultural_works:
		var tier = get_quality_descriptor(work.quality)
		tiers[tier].append(work)
	
	return tiers

func get_works_by_type(type: WorkType) -> Array[Dictionary]:
	var filtered: Array[Dictionary] = []
	
	for work in cultural_works:
		if work.type == type:
			filtered.append(work)
	
	return filtered

func get_average_quality() -> float:
	if cultural_works.is_empty():
		return 0.0
	
	var total = 0.0
	for work in cultural_works:
		total += work.quality
	
	return total / cultural_works.size()

func get_average_influence() -> float:
	if cultural_works.is_empty():
		return 0.0
	
	var total = 0.0
	for work in cultural_works:
		total += work.influence
	
	return total / cultural_works.size()

func get_cultural_vitality() -> float:
	# Measure of overall cultural health based on output
	var vitality = 0.0
	
	# Factor 1: Total works count (up to 30 points)
	vitality += min(30.0, cultural_works.size() * 0.5)
	
	# Factor 2: Average quality (up to 40 points)
	vitality += get_average_quality() * 0.4
	
	# Factor 3: Total influence (up to 30 points)
	vitality += min(30.0, total_cultural_influence * 0.15)
	
	return clamp(vitality, 0.0, 100.0)

func improve_work_quality(work_id: String, improvement: float):
	for work in cultural_works:
		if work.id == work_id:
			var old_quality = work.quality
			work.quality = min(100.0, work.quality + improvement)
			
			# Recalculate influence based on new quality
			var old_influence = work.influence
			work.influence = calculate_influence(work.quality)
			
			# Update total influence
			total_cultural_influence = total_cultural_influence - old_influence + work.influence
			
			quality_improved.emit(work_id, work.quality)
			return

func process_turn(turn: int):
	# Generate new cultural output
	var new_works = generate_cultural_output(turn)
	
	# Some existing works might gain influence over time
	_process_aging_works(turn)

func _process_aging_works(turn: int):
	# Works gain influence slowly over time if high quality
	for work in cultural_works:
		var age = turn - work.created_turn
		
		# Masterworks gain influence over time
		if work.quality >= QUALITY_MASTERWORK and age > 5:
			var influence_gain = 0.5 * (age / 10.0)  # Slow gain
			work.influence = min(100.0, work.influence + influence_gain)
			total_cultural_influence += influence_gain

func get_statistics() -> Dictionary:
	return {
		"total_works": cultural_works.size(),
		"total_influence": total_cultural_influence,
		"average_quality": get_average_quality(),
		"average_influence": get_average_influence(),
		"cultural_vitality": get_cultural_vitality(),
		"current_output_rate": current_output_rate,
		"quality_distribution": get_works_by_quality_tier(),
		"masterworks_count": get_works_by_quality_tier()["masterwork"].size(),
		"legendary_influence": total_cultural_influence >= INFLUENCE_LEGENDARY
	}

func get_summary_text() -> String:
	var stats = get_statistics()
	
	var text = "Cultural Output Summary\n"
	text += "======================\n"
	text += "Total Works: %d\n" % stats.total_works
	text += "Cultural Vitality: %.1f%%\n" % stats.cultural_vitality
	text += "Average Quality: %.1f\n" % stats.average_quality
	text += "Total Influence: %.1f\n" % stats.total_influence
	text += "Masterworks: %d\n" % stats.masterworks_count
	
	return text

func get_save_data() -> Dictionary:
	return {
		"cultural_works": cultural_works,
		"total_cultural_influence": total_cultural_influence,
		"quality_multiplier": quality_multiplier,
		"base_output_rate": base_output_rate,
		"current_output_rate": current_output_rate
	}

func load_save_data(data: Dictionary):
	if data.has("cultural_works"):
		cultural_works.clear()
		for work_data in data.cultural_works:
			cultural_works.append(work_data)
	
	if data.has("total_cultural_influence"):
		total_cultural_influence = data.total_cultural_influence
	if data.has("quality_multiplier"):
		quality_multiplier = data.quality_multiplier
	if data.has("base_output_rate"):
		base_output_rate = data.base_output_rate
	if data.has("current_output_rate"):
		current_output_rate = data.current_output_rate
