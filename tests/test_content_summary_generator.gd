extends GutTest

var modding_system
var mod_loader
var data_loader
var summary_generator

func before_each():
	modding_system = load("res://scripts/modding_system.gd").new()
	add_child(modding_system)
	
	mod_loader = load("res://scripts/mod_loader.gd").new()
	add_child(mod_loader)
	
	data_loader = load("res://scripts/data_loader.gd").new()
	add_child(data_loader)
	
	summary_generator = load("res://scripts/content_summary_generator.gd").new()
	add_child(summary_generator)
	
	# Setup systems
	mod_loader.setup(modding_system, data_loader)
	data_loader.set_modding_system(modding_system)
	summary_generator.setup(modding_system, data_loader)

func after_each():
	if modding_system:
		modding_system.clear_registry()
		modding_system.queue_free()
	if mod_loader:
		mod_loader.queue_free()
	if data_loader:
		data_loader.queue_free()
	if summary_generator:
		summary_generator.queue_free()

func test_summary_generator_initialization():
	assert_not_null(summary_generator, "Summary generator should be created")
	assert_not_null(modding_system, "Modding system should be available")
	assert_not_null(data_loader, "Data loader should be available")

func test_generate_full_summary():
	# Register some test content
	_register_test_content()
	
	var summary = summary_generator.generate_full_summary()
	
	assert_not_null(summary, "Summary should be generated")
	assert_has(summary, "timestamp", "Summary should have timestamp")
	assert_has(summary, "total_counts", "Summary should have total counts")
	assert_has(summary, "content_by_type", "Summary should have content by type")

func test_generate_text_summary():
	_register_test_content()
	
	var text_summary = summary_generator.generate_text_summary()
	
	assert_not_null(text_summary, "Text summary should be generated")
	assert_gt(text_summary.length(), 0, "Text summary should not be empty")
	assert_true(text_summary.contains("CONTENT SUMMARY"), "Should contain header")
	assert_true(text_summary.contains("OVERALL STATISTICS"), "Should contain stats section")

func test_generate_markdown_summary():
	_register_test_content()
	
	var md_summary = summary_generator.generate_markdown_summary()
	
	assert_not_null(md_summary, "Markdown summary should be generated")
	assert_gt(md_summary.length(), 0, "Markdown summary should not be empty")
	assert_true(md_summary.contains("# Rebel Rebel"), "Should contain markdown header")
	assert_true(md_summary.contains("## Overall Statistics"), "Should contain sections")

func test_save_summary_text_format():
	_register_test_content()
	
	var temp_path = "user://test_summary.txt"
	var result = summary_generator.save_summary_to_file(temp_path, "text")
	
	assert_true(result, "Should save successfully")
	assert_true(FileAccess.file_exists(temp_path), "File should exist")
	
	# Clean up
	DirAccess.remove_absolute(temp_path)

func test_save_summary_markdown_format():
	_register_test_content()
	
	var temp_path = "user://test_summary.md"
	var result = summary_generator.save_summary_to_file(temp_path, "markdown")
	
	assert_true(result, "Should save successfully")
	assert_true(FileAccess.file_exists(temp_path), "File should exist")
	
	# Clean up
	DirAccess.remove_absolute(temp_path)

func test_save_summary_json_format():
	_register_test_content()
	
	var temp_path = "user://test_summary.json"
	var result = summary_generator.save_summary_to_file(temp_path, "json")
	
	assert_true(result, "Should save successfully")
	assert_true(FileAccess.file_exists(temp_path), "File should exist")
	
	# Verify it's valid JSON
	var file = FileAccess.open(temp_path, FileAccess.READ)
	if file:
		var content = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var error = json.parse(content)
		assert_eq(error, OK, "Should be valid JSON")
	
	# Clean up
	DirAccess.remove_absolute(temp_path)

func test_generate_mod_summary():
	# Create a test mod
	_register_test_content_with_mod_source("test_mod")
	
	var mod_summary = summary_generator.generate_mod_summary("test_mod")
	
	assert_not_null(mod_summary, "Mod summary should be generated")
	assert_has(mod_summary, "mod_id", "Should have mod_id")
	assert_has(mod_summary, "content_items", "Should have content items")
	assert_has(mod_summary, "total_items", "Should have total items count")
	assert_eq(mod_summary.mod_id, "test_mod", "Should match mod ID")

func test_summary_with_mods():
	# Register core content
	_register_test_content()
	
	# Register mod content
	_register_test_content_with_mod_source("example_mod")
	
	var summary = summary_generator.generate_full_summary()
	
	assert_has(summary, "mod_content", "Should have mod content section")
	assert_has(summary.mod_content, "example_mod", "Should list example_mod")
	assert_gt(summary.mod_content.example_mod.size(), 0, "Mod should have content")

func test_summary_content_categorization():
	# Register mixed content
	_register_test_content()  # Core
	_register_test_content_with_mod_source("mod1")
	_register_test_content_with_mod_source("mod2")
	
	var summary = summary_generator.generate_full_summary()
	
	# Check core content
	assert_has(summary, "core_content", "Should have core content")
	
	# Check mod content is separate
	assert_has(summary, "mod_content", "Should have mod content")
	assert_gte(summary.mod_content.size(), 2, "Should have at least 2 mods")

func test_summary_includes_dataloader_stats():
	data_loader.load_all_data()
	
	var summary = summary_generator.generate_full_summary()
	
	assert_has(summary, "data_loader_stats", "Should include DataLoader stats")
	if summary.has("data_loader_stats"):
		assert_has(summary.data_loader_stats, "cultural_traits", "Should have cultural_traits count")
		assert_has(summary.data_loader_stats, "events", "Should have events count")

func test_content_breakdown_by_type():
	_register_test_content()
	
	var summary = summary_generator.generate_full_summary()
	
	assert_has(summary, "content_by_type", "Should have content by type")
	
	# Check that TRAIT content is present
	if summary.content_by_type.has("TRAIT"):
		assert_has(summary.content_by_type.TRAIT, "count", "Should have count")
		assert_has(summary.content_by_type.TRAIT, "items", "Should have items array")

func _register_test_content():
	# Register test trait
	var test_trait = {
		"uuid": modding_system.generate_uuid(),
		"id": "test_trait",
		"name": "Test Trait",
		"description": "A test trait",
		"bonus_type": "morale",
		"bonus_value": 0.1
	}
	modding_system.register_content(test_trait, modding_system.ContentType.TRAIT)
	
	# Register test event
	var test_event = {
		"uuid": modding_system.generate_uuid(),
		"id": "test_event",
		"title": "Test Event",
		"description": "A test event",
		"stage": 0,
		"choices": [
			{"text": "Option 1", "effects": {"morale": 5}}
		]
	}
	modding_system.register_content(test_event, modding_system.ContentType.EVENT)

func _register_test_content_with_mod_source(mod_source: String):
	var test_trait = {
		"uuid": modding_system.generate_uuid(),
		"id": "mod_trait_%s" % mod_source,
		"name": "Mod Trait from %s" % mod_source,
		"description": "A trait from a mod",
		"bonus_type": "education",
		"bonus_value": 0.15,
		"mod_source": mod_source
	}
	modding_system.register_content(test_trait, modding_system.ContentType.TRAIT)
	
	var test_event = {
		"uuid": modding_system.generate_uuid(),
		"id": "mod_event_%s" % mod_source,
		"title": "Mod Event from %s" % mod_source,
		"description": "An event from a mod",
		"stage": 1,
		"choices": [],
		"mod_source": mod_source
	}
	modding_system.register_content(test_event, modding_system.ContentType.EVENT)
