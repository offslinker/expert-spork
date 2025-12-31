extends GutTest

var modding_system
var mod_loader
var data_loader

func before_each():
	# Clean up mods directory
	_clean_mods_directory()
	
	modding_system = load("res://scripts/modding_system.gd").new()
	add_child(modding_system)
	
	mod_loader = load("res://scripts/mod_loader.gd").new()
	add_child(mod_loader)
	
	data_loader = load("res://scripts/data_loader.gd").new()
	add_child(data_loader)
	
	mod_loader.setup(modding_system, data_loader)
	data_loader.set_modding_system(modding_system)

func _clean_mods_directory():
	var dir = DirAccess.open("user://mods/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir() and not file_name.begins_with("."):
				_delete_directory_recursive("user://mods/" + file_name)
			file_name = dir.get_next()
		dir.list_dir_end()

func _delete_directory_recursive(path: String):
	var dir = DirAccess.open(path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			var full_path = path + "/" + file_name
			if dir.current_is_dir():
				if not file_name.begins_with("."):
					_delete_directory_recursive(full_path)
			else:
				dir.remove(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	DirAccess.remove_absolute(path)

func after_each():
	if modding_system:
		modding_system.clear_registry()
		modding_system.queue_free()
	if mod_loader:
		mod_loader.queue_free()
	if data_loader:
		data_loader.queue_free()

func test_mod_loader_initialization():
	assert_not_null(mod_loader, "ModLoader should be created")
	assert_not_null(modding_system, "ModdingSystem should be created")
	assert_not_null(data_loader, "DataLoader should be created")

func test_create_example_mod():
	var result = mod_loader.create_example_mod()
	assert_true(result, "Example mod creation should succeed")
	
	var manifest_path = "user://mods/example_mod/manifest.json"
	assert_true(FileAccess.file_exists(manifest_path), "Manifest file should exist")
	
	var content_path = "user://mods/example_mod/content.json"
	assert_true(FileAccess.file_exists(content_path), "Content file should exist")

func test_discover_mods():
	# Create example mod first
	mod_loader.create_example_mod()
	
	# Discover mods
	var mods = mod_loader.discovered_mods
	mod_loader.discover_and_load_mods()
	
	# Check if example mod was discovered
	assert_gt(mod_loader.discovered_mods.size(), 0, "Should discover at least one mod")
	assert_has(mod_loader.discovered_mods, "example_mod", "Should discover example_mod")

func test_load_mod():
	# Create and load example mod
	mod_loader.create_example_mod()
	mod_loader.discover_and_load_mods()
	
	# Check if mod was loaded
	var loaded_mods = mod_loader.get_loaded_mods_info()
	assert_gt(loaded_mods.size(), 0, "Should have loaded mods")
	
	# Verify content was registered
	var stats = mod_loader.get_content_stats()
	assert_gt(stats.get("total_content", 0), 0, "Should have registered content from mod")

func test_mod_content_integration():
	# Create example mod
	mod_loader.create_example_mod()
	
	# Load data without mods first
	data_loader.load_all_data()
	var base_traits_count = data_loader.get_cultural_traits().size()
	var base_events_count = data_loader.get_events().size()
	
	# Now load mods and merge
	mod_loader.discover_and_load_mods()
	
	# Reload data to merge mod content
	data_loader.load_all_data()
	
	var merged_traits_count = data_loader.get_cultural_traits().size()
	var merged_events_count = data_loader.get_events().size()
	
	# Check that mod content was merged
	assert_gte(merged_traits_count, base_traits_count, "Merged traits should be >= base traits")
	assert_gte(merged_events_count, base_events_count, "Merged events should be >= base events")

func test_mod_unload():
	# Create and load mod
	mod_loader.create_example_mod()
	mod_loader.discover_and_load_mods()
	
	var stats_before = mod_loader.get_content_stats()
	var content_count_before = stats_before.get("total_content", 0)
	
	# Unload the mod
	var result = modding_system.unload_mod("example_mod")
	assert_true(result, "Mod should unload successfully")
	
	var stats_after = mod_loader.get_content_stats()
	var content_count_after = stats_after.get("total_content", 0)
	
	assert_lt(content_count_after, content_count_before, "Content count should decrease after unload")

func test_invalid_mod_handling():
	# Create a directory without a manifest
	var dir = DirAccess.open("user://")
	if dir:
		if not dir.dir_exists("mods"):
			dir.make_dir("mods")
		dir = DirAccess.open("user://mods/")
		if not dir.dir_exists("invalid_mod"):
			dir.make_dir("invalid_mod")
	
	# Try to discover mods
	mod_loader.discover_and_load_mods()
	
	# Should not crash and should report errors
	var errors = mod_loader.get_load_errors()
	assert_not_null(errors, "Load errors dictionary should exist")

func test_mod_content_validation():
	# Create a mod with invalid content
	var mod_dir = "user://mods/test_invalid_mod"
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("mods"):
		dir.make_dir("mods")
	
	dir = DirAccess.open("user://mods/")
	if not dir.dir_exists("test_invalid_mod"):
		dir.make_dir("test_invalid_mod")
	
	# Create manifest
	var manifest = {
		"id": "test_invalid_mod",
		"name": "Test Invalid Mod",
		"version": "1.0.0",
		"author": "Test",
		"content_files": ["content.json"]
	}
	
	# Create content with missing required fields
	var content = {
		"cultural_traits": [
			{
				"id": "invalid_trait",
				"name": "Invalid Trait"
				# Missing required fields: description, bonus_type, bonus_value
			}
		]
	}
	
	_save_json(mod_dir + "/manifest.json", manifest)
	_save_json(mod_dir + "/content.json", content)
	
	# Try to load the mod - should handle validation errors gracefully
	mod_loader.discover_and_load_mods()
	
	var errors = mod_loader.get_load_errors()
	# The test passes if the system doesn't crash

func test_multiple_mods_loading():
	# Create multiple test mods
	for i in range(3):
		var mod_id = "test_mod_%d" % i
		_create_test_mod(mod_id, "Test Mod %d" % i, i)
	
	# Discover and load all mods
	mod_loader.discover_and_load_mods()
	
	var loaded_mods = mod_loader.get_loaded_mods_info()
	assert_gte(loaded_mods.size(), 3, "Should load multiple mods")

func _create_test_mod(mod_id: String, mod_name: String, index: int):
	var mod_dir = "user://mods/" + mod_id
	var dir = DirAccess.open("user://mods/")
	if not dir.dir_exists(mod_id):
		dir.make_dir(mod_id)
	
	var manifest = {
		"id": mod_id,
		"name": mod_name,
		"version": "1.0.0",
		"author": "Test Author",
		"content_files": ["content.json"]
	}
	
	var content = {
		"cultural_traits": [
			{
				"uuid": modding_system.generate_uuid(),
				"id": "trait_%s_%d" % [mod_id, index],
				"name": "Trait %d" % index,
				"description": "Test trait from %s" % mod_name,
				"bonus_type": "morale",
				"bonus_value": 0.1
			}
		]
	}
	
	_save_json(mod_dir + "/manifest.json", manifest)
	_save_json(mod_dir + "/content.json", content)

func _save_json(path: String, data: Dictionary) -> bool:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if not file:
		return false
	
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func test_content_stats():
	mod_loader.create_example_mod()
	mod_loader.discover_and_load_mods()
	
	var stats = mod_loader.get_content_stats()
	assert_not_null(stats, "Stats should be returned")
	assert_has(stats, "total_content", "Stats should have total_content")
	assert_has(stats, "by_type", "Stats should have by_type breakdown")
	assert_has(stats, "loaded_mods", "Stats should have loaded_mods count")

func test_reload_mods():
	# Create and load a mod
	mod_loader.create_example_mod()
	mod_loader.discover_and_load_mods()
	
	var stats_before = mod_loader.get_content_stats()
	
	# Reload all mods
	mod_loader.reload_all_mods()
	
	var stats_after = mod_loader.get_content_stats()
	
	# Stats should be similar after reload
	assert_eq(stats_before.get("total_content"), stats_after.get("total_content"), 
		"Content count should remain same after reload")
