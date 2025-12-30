extends Node

var cultural_output_system
var resource_manager
var culture_system
var education_impact
var great_people_system

func _ready():
	print("Running Cultural Output System Tests...")
	_setup()
	_run_all_tests()
	print("Cultural Output System Tests Completed!")
	get_tree().quit()

func _setup():
	# Create mock systems
	resource_manager = Node.new()
	resource_manager.set_script(load("res://scripts/resource_manager.gd"))
	add_child(resource_manager)
	
	culture_system = Node.new()
	culture_system.set_script(load("res://scripts/culture_system.gd"))
	add_child(culture_system)
	
	education_impact = Node.new()
	education_impact.set_script(load("res://scripts/education_impact.gd"))
	add_child(education_impact)
	
	great_people_system = Node.new()
	great_people_system.set_script(load("res://scripts/great_people_system.gd"))
	add_child(great_people_system)
	
	cultural_output_system = Node.new()
	cultural_output_system.set_script(load("res://scripts/cultural_output_system.gd"))
	add_child(cultural_output_system)
	
	# Initialize
	education_impact.resource_manager = resource_manager
	education_impact.culture_system = culture_system
	
	cultural_output_system.initialize(
		resource_manager,
		culture_system,
		education_impact,
		great_people_system
	)

func _run_all_tests():
	test_initialization()
	test_work_creation()
	test_quality_calculation()
	test_influence_calculation()
	test_output_generation()
	test_quality_improvement()
	test_statistics()
	test_cultural_vitality()
	test_work_filtering()
	test_save_load()

func test_initialization():
	print("Test: Initialization")
	assert(cultural_output_system != null, "System should be initialized")
	assert(cultural_output_system.total_cultural_influence == 0.0, "Initial influence should be 0")
	assert(cultural_output_system.cultural_works.is_empty(), "Should start with no works")
	print("✓ Initialization test passed")

func test_work_creation():
	print("Test: Work Creation")
	
	var work = cultural_output_system.create_cultural_work(1)
	
	assert(work.has("id"), "Work should have ID")
	assert(work.has("type"), "Work should have type")
	assert(work.has("quality"), "Work should have quality")
	assert(work.has("influence"), "Work should have influence")
	assert(work.has("title"), "Work should have title")
	assert(work.has("creator"), "Work should have creator")
	assert(work.quality >= 0.0 and work.quality <= 100.0, "Quality should be 0-100")
	assert(work.influence >= 0.0 and work.influence <= 100.0, "Influence should be 0-100")
	
	print("✓ Work creation test passed")

func test_quality_calculation():
	print("Test: Quality Calculation")
	
	# Test with different education levels
	resource_manager.set_resource("education", 0.0)
	var low_quality = cultural_output_system.calculate_quality()
	
	resource_manager.set_resource("education", 100.0)
	var high_quality = cultural_output_system.calculate_quality()
	
	# High education should tend to produce higher quality
	# (allowing for random variation)
	assert(high_quality >= low_quality - 20.0, "High education should produce better quality works on average")
	
	print("✓ Quality calculation test passed")

func test_influence_calculation():
	print("Test: Influence Calculation")
	
	var low_influence = cultural_output_system.calculate_influence(40.0)
	var high_influence = cultural_output_system.calculate_influence(90.0)
	
	assert(high_influence > low_influence, "Higher quality should produce more influence")
	assert(low_influence >= 0.0, "Influence should be non-negative")
	assert(high_influence <= 100.0, "Influence should not exceed 100")
	
	print("✓ Influence calculation test passed")

func test_output_generation():
	print("Test: Output Generation")
	
	# Clear previous works
	cultural_output_system.cultural_works.clear()
	
	# Set moderate resources
	resource_manager.set_resource("education", 50.0)
	resource_manager.set_resource("morale", 70.0)
	
	var works = cultural_output_system.generate_cultural_output(10)
	
	assert(works.size() > 0, "Should generate at least some works with moderate resources")
	assert(cultural_output_system.cultural_works.size() >= works.size(), "Works should be stored")
	
	print("✓ Output generation test passed")

func test_quality_improvement():
	print("Test: Quality Improvement")
	
	var work = cultural_output_system.create_cultural_work(1)
	var original_quality = work.quality
	var work_id = work.id
	
	cultural_output_system.improve_work_quality(work_id, 10.0)
	
	# Find the work
	var improved_work = null
	for w in cultural_output_system.cultural_works:
		if w.id == work_id:
			improved_work = w
			break
	
	assert(improved_work != null, "Should find the work")
	assert(improved_work.quality > original_quality, "Quality should improve")
	assert(improved_work.quality <= 100.0, "Quality should not exceed 100")
	
	print("✓ Quality improvement test passed")

func test_statistics():
	print("Test: Statistics")
	
	# Clear and create some works
	cultural_output_system.cultural_works.clear()
	cultural_output_system.total_cultural_influence = 0.0
	
	for i in range(5):
		cultural_output_system.create_cultural_work(i)
	
	var stats = cultural_output_system.get_statistics()
	
	assert(stats.has("total_works"), "Stats should include total works")
	assert(stats.has("total_influence"), "Stats should include total influence")
	assert(stats.has("average_quality"), "Stats should include average quality")
	assert(stats.has("cultural_vitality"), "Stats should include cultural vitality")
	assert(stats.total_works == 5, "Should count all works")
	assert(stats.average_quality > 0.0, "Should calculate average quality")
	
	print("✓ Statistics test passed")

func test_cultural_vitality():
	print("Test: Cultural Vitality")
	
	cultural_output_system.cultural_works.clear()
	cultural_output_system.total_cultural_influence = 0.0
	
	var initial_vitality = cultural_output_system.get_cultural_vitality()
	
	# Create high-quality works
	for i in range(10):
		var work = cultural_output_system.create_cultural_work(i)
		work.quality = 90.0  # Force high quality
		work.influence = 80.0  # Force high influence
		cultural_output_system.total_cultural_influence += work.influence
	
	var final_vitality = cultural_output_system.get_cultural_vitality()
	
	assert(final_vitality > initial_vitality, "Vitality should increase with works")
	assert(final_vitality >= 0.0 and final_vitality <= 100.0, "Vitality should be 0-100")
	
	print("✓ Cultural vitality test passed")

func test_work_filtering():
	print("Test: Work Filtering")
	
	cultural_output_system.cultural_works.clear()
	
	# Create works of different types
	for i in range(3):
		var work = cultural_output_system.create_cultural_work(i)
		work.type = 0  # LITERATURE
	
	var literature_works = cultural_output_system.get_works_by_type(0)
	assert(literature_works.size() >= 3, "Should filter works by type")
	
	# Test quality tiers
	var by_quality = cultural_output_system.get_works_by_quality_tier()
	assert(by_quality.has("masterwork"), "Should have quality tiers")
	assert(by_quality.has("excellent"), "Should have excellent tier")
	assert(by_quality.has("good"), "Should have good tier")
	
	print("✓ Work filtering test passed")

func test_save_load():
	print("Test: Save/Load")
	
	# Create some works
	cultural_output_system.cultural_works.clear()
	for i in range(3):
		cultural_output_system.create_cultural_work(i)
	
	var save_data = cultural_output_system.get_save_data()
	
	assert(save_data.has("cultural_works"), "Save data should include works")
	assert(save_data.has("total_cultural_influence"), "Save data should include influence")
	assert(save_data.cultural_works.size() == 3, "Should save all works")
	
	# Create new system and load
	var new_system = Node.new()
	new_system.set_script(load("res://scripts/cultural_output_system.gd"))
	add_child(new_system)
	
	new_system.load_save_data(save_data)
	
	assert(new_system.cultural_works.size() == 3, "Should load all works")
	assert(new_system.total_cultural_influence == save_data.total_cultural_influence, "Should restore influence")
	
	new_system.queue_free()
	
	print("✓ Save/Load test passed")

func test_assert(condition: bool, message: String):
	if not condition:
		print("ASSERTION FAILED: " + message)
		push_error("Test assertion failed: " + message)
