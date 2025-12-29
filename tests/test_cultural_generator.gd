extends Node

# Test script for Procedural Cultural Asset Generation
# Validates the generation of unique cultural elements for replayability

var cultural_generator = null

func _ready():
	print("=== Testing Procedural Cultural Asset Generation ===")
	
	# Load the cultural generator
	var CulturalGenerator = load("res://scripts/cultural_generator.gd")
	cultural_generator = CulturalGenerator.new()
	add_child(cultural_generator)
	
	test_trait_generation()
	test_practice_generation()
	test_artifact_generation()
	test_ceremony_generation()
	test_uniqueness()
	test_cultural_coherence()
	test_seed_reproduction()
	
	print("=== All Cultural Generation Tests Passed ===")
	get_tree().quit()

func test_trait_generation():
	print("\n[TEST] Cultural Trait Generation")
	
	# Generate cultural traits
	var traits = cultural_generator.generate_cultural_traits(5)
	
	assert(traits.size() == 5, "Should generate requested number of traits")
	
	for t in traits:
		assert(t.has("name"), "Trait should have name")
		assert(t.has("description"), "Trait should have description")
		assert(t.has("category"), "Trait should have category")
		assert(t.has("bonuses"), "Trait should have bonuses")
		assert(t.name != "", "Trait name should not be empty")
	
	print("✓ Cultural trait generation works")

func test_practice_generation():
	print("\n[TEST] Spiritual Practice Generation")
	
	var practices = cultural_generator.generate_spiritual_practices(4)
	
	assert(practices.size() == 4, "Should generate requested practices")
	
	for practice in practices:
		assert(practice.has("name"), "Practice should have name")
		assert(practice.has("description"), "Practice should have description")
		assert(practice.has("frequency"), "Practice should have frequency")
		assert(practice.has("participants"), "Practice should specify participants")
		assert(practice.has("effects"), "Practice should have effects")
	
	print("✓ Spiritual practice generation works")

func test_artifact_generation():
	print("\n[TEST] Cultural Artifact Generation")
	
	var artifacts = cultural_generator.generate_cultural_artifacts(6)
	
	assert(artifacts.size() == 6, "Should generate requested artifacts")
	
	for art in artifacts:
		assert(art.has("name"), "Artifact should have name")
		assert(art.has("type"), "Artifact should have type")
		assert(art.has("description"), "Artifact should have description")
		assert(art.has("cultural_value"), "Artifact should have cultural value")
		assert(art.has("preservation_difficulty"), "Artifact should have preservation difficulty")
	
	print("✓ Cultural artifact generation works")

func test_ceremony_generation():
	print("\n[TEST] Ceremony Generation")
	
	var ceremonies = cultural_generator.generate_ceremonies(3)
	
	assert(ceremonies.size() == 3, "Should generate requested ceremonies")
	
	for ceremony in ceremonies:
		assert(ceremony.has("name"), "Ceremony should have name")
		assert(ceremony.has("purpose"), "Ceremony should have purpose")
		assert(ceremony.has("description"), "Ceremony should have description")
		assert(ceremony.has("requirements"), "Ceremony should have requirements")
		assert(ceremony.has("morale_impact"), "Ceremony should have morale impact")
	
	print("✓ Ceremony generation works")

func test_uniqueness():
	print("\n[TEST] Uniqueness Across Generations")
	
	# Generate multiple sets and check for differences
	var traits1 = cultural_generator.generate_cultural_traits(5)
	var traits2 = cultural_generator.generate_cultural_traits(5)
	
	var same_names = 0
	for i in range(traits1.size()):
		if traits1[i].name == traits2[i].name:
			same_names += 1
	
	# Should have some variation (not all identical)
	assert(same_names < traits1.size(), "Generated sets should have differences")
	
	print("  Unique names: ", traits1.size() - same_names, "/", traits1.size())
	print("✓ Generation produces variety")

func test_cultural_coherence():
	print("\n[TEST] Cultural Coherence")
	
	# Generate a complete culture package
	var culture = cultural_generator.generate_complete_culture()
	
	assert(culture.has("name"), "Culture should have name")
	assert(culture.has("traits"), "Culture should have traits")
	assert(culture.has("practices"), "Culture should have practices")
	assert(culture.has("artifacts"), "Culture should have artifacts")
	assert(culture.has("ceremonies"), "Culture should have ceremonies")
	assert(culture.has("values"), "Culture should have core values")
	
	# Elements should be thematically coherent
	assert(culture.traits.size() > 0, "Should have traits")
	assert(culture.practices.size() > 0, "Should have practices")
	assert(culture.values.size() > 0, "Should have values")
	
	print("  Culture name: ", culture.name)
	print("  Core values: ", culture.values)
	print("✓ Cultural coherence maintained")

func test_seed_reproduction():
	print("\n[TEST] Seed-Based Reproduction")
	
	# Set a seed and generate
	var seed1 = 12345
	cultural_generator.set_generation_seed(seed1)
	var culture1 = cultural_generator.generate_complete_culture()
	
	# Reset with same seed
	cultural_generator.set_generation_seed(seed1)
	var culture2 = cultural_generator.generate_complete_culture()
	
	# Should produce identical results
	assert(culture1.name == culture2.name, "Same seed should produce same culture name")
	assert(culture1.traits.size() == culture2.traits.size(), "Same seed should produce same number of traits")
	
	# Different seed should produce different results
	cultural_generator.set_generation_seed(54321)
	var culture3 = cultural_generator.generate_complete_culture()
	
	assert(culture3.name != culture1.name, "Different seed should produce different culture")
	
	print("✓ Seed-based reproduction works")
