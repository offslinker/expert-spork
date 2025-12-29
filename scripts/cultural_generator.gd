extends Node

# Procedural Cultural Asset Generator
# Generates unique cultural elements for high replayability
# Creates coherent cultures with traits, practices, artifacts, and ceremonies

signal culture_generated(culture)

# Building blocks for procedural generation
const CULTURE_NAME_PARTS = {
	"prefixes": ["An", "Ara", "Kal", "Mer", "Nor", "Sar", "Tal", "Var", "Zar"],
	"middles": ["ath", "eth", "ith", "oth", "ak", "ek", "ar", "or"],
	"suffixes": ["ia", "an", "on", "ar", "ir", "un", "en"]
}

const TRAIT_CATEGORIES = ["social", "spiritual", "practical", "artistic", "martial"]

const TRAIT_TEMPLATES = {
	"social": {
		"names": ["Communal Bonds", "Elder Wisdom", "Kinship Ties", "Collective Memory", "Ancestral Respect"],
		"bonuses": ["morale", "resistance", "cultural_preservation"],
		"descriptions": [
			"Strong community ties bind people together",
			"Elders pass wisdom through generations",
			"Extended families form the social foundation"
		]
	},
	"spiritual": {
		"names": ["Sacred Groves", "Ritual Devotion", "Spirit Connection", "Divine Harmony", "Mystic Traditions"],
		"bonuses": ["morale", "cultural_preservation", "unity"],
		"descriptions": [
			"Deep connection to spiritual forces guides daily life",
			"Sacred rituals maintain cosmic balance",
			"Ancestors watch over and guide the living"
		]
	},
	"practical": {
		"names": ["Artisan Excellence", "Agricultural Mastery", "Resource Wisdom", "Craft Tradition", "Trade Networks"],
		"bonuses": ["food_production", "economic_strength", "development_speed"],
		"descriptions": [
			"Practical skills passed through apprenticeship",
			"Efficient use of natural resources",
			"Strong tradition of craftsmanship"
		]
	},
	"artistic": {
		"names": ["Storytelling Heritage", "Musical Legacy", "Decorative Arts", "Oral Traditions", "Dance Rituals"],
		"bonuses": ["cultural_preservation", "education", "morale"],
		"descriptions": [
			"Rich artistic traditions express cultural identity",
			"Stories preserve history and values",
			"Creative expression strengthens community bonds"
		]
	},
	"martial": {
		"names": ["Warrior Code", "Defensive Unity", "Strategic Wisdom", "Protector Tradition", "Tactical Heritage"],
		"bonuses": ["resistance_strength", "defense", "unity"],
		"descriptions": [
			"Strong tradition of defending the homeland",
			"Warriors follow ancient codes of conduct",
			"Strategic thinking valued in leaders"
		]
	}
}

const PRACTICE_TYPES = ["daily", "seasonal", "life_event", "crisis", "celebration"]

const ARTIFACT_TYPES = ["ceremonial", "practical", "artistic", "historical", "spiritual"]

const CORE_VALUES = [
	"Harmony with Nature",
	"Ancestral Reverence",
	"Community Unity",
	"Wisdom Through Age",
	"Spiritual Balance",
	"Artistic Expression",
	"Collective Responsibility",
	"Respect for Tradition",
	"Innovation Within Bounds",
	"Sacred Land Connection"
]

var rng = RandomNumberGenerator.new()
var current_seed = 0

func _ready():
	rng.randomize()

# Set generation seed for reproducible results
func set_generation_seed(seed: int):
	current_seed = seed
	rng.seed = seed

# Generate cultural traits
func generate_cultural_traits(count: int) -> Array:
	var traits = []
	var used_categories = []
	
	for i in range(count):
		var category = TRAIT_CATEGORIES[rng.randi_range(0, TRAIT_CATEGORIES.size() - 1)]
		var template = TRAIT_TEMPLATES[category]
		
		var new_trait = {
			"id": _generate_id("trait"),
			"name": template.names[rng.randi_range(0, template.names.size() - 1)],
			"category": category,
			"description": template.descriptions[rng.randi_range(0, template.descriptions.size() - 1)],
			"bonuses": {}
		}
		
		# Generate bonuses
		var bonus_count = rng.randi_range(1, 2)
		for b in range(bonus_count):
			var bonus_type = template.bonuses[rng.randi_range(0, template.bonuses.size() - 1)]
			new_trait.bonuses[bonus_type] = rng.randi_range(5, 15)
		
		traits.append(new_trait)
	
	return traits

# Generate spiritual practices
func generate_spiritual_practices(count: int) -> Array:
	var practices = []
	
	const PRACTICE_NAMES = [
		"Harvest Blessing", "Ancestor Calling", "Spirit Dance", "Sacred Fire",
		"Moon Ceremony", "Elder Council", "Youth Initiation", "Seasonal Gathering"
	]
	
	const FREQUENCIES = ["daily", "weekly", "monthly", "seasonal", "annual"]
	const PARTICIPANT_TYPES = ["all", "elders", "youth", "families", "warriors", "spiritual leaders"]
	
	for i in range(count):
		var practice = {
			"id": _generate_id("practice"),
			"name": PRACTICE_NAMES[rng.randi_range(0, PRACTICE_NAMES.size() - 1)],
			"frequency": FREQUENCIES[rng.randi_range(0, FREQUENCIES.size() - 1)],
			"participants": PARTICIPANT_TYPES[rng.randi_range(0, PARTICIPANT_TYPES.size() - 1)],
			"description": _generate_practice_description(),
			"effects": {
				"morale": rng.randi_range(3, 10),
				"unity": rng.randi_range(2, 8),
				"cultural_preservation": rng.randi_range(5, 12)
			}
		}
		
		practices.append(practice)
	
	return practices

# Generate cultural artifacts
func generate_cultural_artifacts(count: int) -> Array:
	var artifacts = []
	
	const ARTIFACT_NAMES = {
		"ceremonial": ["Sacred Mask", "Ritual Drum", "Blessing Staff", "Holy Vessel"],
		"practical": ["Ancient Tool", "Heirloom Weapon", "Traditional Loom", "Farming Implement"],
		"artistic": ["Ancestral Tapestry", "Carved Totem", "Painted Scroll", "Musical Instrument"],
		"historical": ["Chronicle Stone", "Treaty Document", "Genealogy Record", "Battle Standard"],
		"spiritual": ["Prayer Beads", "Incense Burner", "Offering Bowl", "Meditation Stone"]
	}
	
	for i in range(count):
		var artifact_type = ARTIFACT_TYPES[rng.randi_range(0, ARTIFACT_TYPES.size() - 1)]
		var names = ARTIFACT_NAMES[artifact_type]
		
		var artifact = {
			"id": _generate_id("artifact"),
			"type": artifact_type,
			"name": names[rng.randi_range(0, names.size() - 1)],
			"description": _generate_artifact_description(artifact_type),
			"cultural_value": rng.randi_range(50, 100),
			"preservation_difficulty": rng.randi_range(30, 90),
			"age": rng.randi_range(50, 500)
		}
		
		artifacts.append(artifact)
	
	return artifacts

# Generate ceremonies
func generate_ceremonies(count: int) -> Array:
	var ceremonies = []
	
	const PURPOSES = [
		"celebrate harvest",
		"honor ancestors",
		"mark coming of age",
		"unite community",
		"seek spiritual guidance",
		"remember history"
	]
	
	for i in range(count):
		var ceremony = {
			"id": _generate_id("ceremony"),
			"name": _generate_ceremony_name(),
			"purpose": PURPOSES[rng.randi_range(0, PURPOSES.size() - 1)],
			"description": _generate_ceremony_description(),
			"requirements": {
				"participants": rng.randi_range(10, 100),
				"preparation_time": rng.randi_range(1, 7)
			},
			"morale_impact": rng.randi_range(10, 25),
			"cultural_significance": rng.randi_range(60, 100)
		}
		
		ceremonies.append(ceremony)
	
	return ceremonies

# Generate a complete, coherent culture
func generate_complete_culture() -> Dictionary:
	var culture = {
		"id": _generate_id("culture"),
		"name": _generate_culture_name(),
		"traits": generate_cultural_traits(rng.randi_range(4, 6)),
		"practices": generate_spiritual_practices(rng.randi_range(3, 5)),
		"artifacts": generate_cultural_artifacts(rng.randi_range(5, 8)),
		"ceremonies": generate_ceremonies(rng.randi_range(2, 4)),
		"values": _select_core_values(3),
		"description": ""
	}
	
	# Generate coherent description based on values
	culture.description = _generate_culture_description(culture)
	
	emit_signal("culture_generated", culture)
	
	return culture

# Generate cultural variations for replayability
func generate_culture_variant(base_culture: Dictionary) -> Dictionary:
	var variant = base_culture.duplicate(true)
	
	# Modify some traits
	var trait_to_replace = rng.randi_range(0, variant.traits.size() - 1)
	variant.traits[trait_to_replace] = generate_cultural_traits(1)[0]
	
	# Add or remove a practice
	if rng.randf() > 0.5:
		variant.practices.append(generate_spiritual_practices(1)[0])
	else:
		if variant.practices.size() > 2:
			variant.practices.remove_at(rng.randi_range(0, variant.practices.size() - 1))
	
	# Update description
	variant.description = _generate_culture_description(variant)
	
	return variant

# Private helper functions
func _generate_culture_name() -> String:
	var prefix = CULTURE_NAME_PARTS.prefixes[rng.randi_range(0, CULTURE_NAME_PARTS.prefixes.size() - 1)]
	var middle = CULTURE_NAME_PARTS.middles[rng.randi_range(0, CULTURE_NAME_PARTS.middles.size() - 1)]
	var suffix = CULTURE_NAME_PARTS.suffixes[rng.randi_range(0, CULTURE_NAME_PARTS.suffixes.size() - 1)]
	
	return prefix + middle + suffix

func _generate_ceremony_name() -> String:
	const PREFIXES = ["Festival of", "Ceremony of", "Rite of", "Gathering of"]
	const SUBJECTS = ["Ancestors", "Spirits", "Unity", "Renewal", "Harvest", "Stars"]
	
	return PREFIXES[rng.randi_range(0, PREFIXES.size() - 1)] + " " + SUBJECTS[rng.randi_range(0, SUBJECTS.size() - 1)]

func _generate_practice_description() -> String:
	const DESCRIPTIONS = [
		"A sacred practice connecting community members to their spiritual heritage",
		"Traditional gathering that reinforces cultural bonds and shared identity",
		"Ritual observance passed down through countless generations",
		"Ceremonial practice that maintains balance and harmony"
	]
	
	return DESCRIPTIONS[rng.randi_range(0, DESCRIPTIONS.size() - 1)]

func _generate_artifact_description(type: String) -> String:
	const DESCRIPTIONS = {
		"ceremonial": "Used in sacred rituals to connect with the spiritual realm",
		"practical": "Essential tool that represents generations of practical wisdom",
		"artistic": "Beautiful creation that expresses cultural values and aesthetics",
		"historical": "Precious record preserving the memory of significant events",
		"spiritual": "Sacred object imbued with spiritual significance and power"
	}
	
	return DESCRIPTIONS.get(type, "Ancient artifact of great cultural importance")

func _generate_ceremony_description() -> String:
	const DESCRIPTIONS = [
		"Elaborate ceremony bringing together the entire community",
		"Sacred rite performed to maintain spiritual and social harmony",
		"Traditional gathering reinforcing cultural identity and values",
		"Important observance marking significant moments in community life"
	]
	
	return DESCRIPTIONS[rng.randi_range(0, DESCRIPTIONS.size() - 1)]

func _generate_culture_description(culture: Dictionary) -> String:
	var values_str = ", ".join(culture.values)
	return "A culture valuing " + values_str.to_lower() + ", with rich traditions passed through generations."

func _select_core_values(count: int) -> Array:
	var selected = []
	var available = CORE_VALUES.duplicate()
	
	for i in range(min(count, available.size())):
		var index = rng.randi_range(0, available.size() - 1)
		selected.append(available[index])
		available.remove_at(index)
	
	return selected

func _generate_id(prefix: String) -> String:
	return prefix + "_" + str(rng.randi())
