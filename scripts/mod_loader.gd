extends Node

# Mod Loader System - Seamless Custom Content Integration
# Automatically discovers, validates, and loads mods on game startup

signal all_mods_loaded(mod_count: int)
signal mod_load_error(mod_id: String, error_message: String)

var modding_system
var data_loader

const MOD_BASE_PATH = "user://mods/"
const AUTO_LOAD_ENABLED = true

var discovered_mods: Array = []
var load_errors: Dictionary = {}

func _ready():
	print("Mod Loader System initialized")

func setup(modding_sys, data_load):
	modding_system = modding_sys
	data_loader = data_load
	print("Mod Loader configured with ModdingSystem and DataLoader")

func discover_and_load_mods():
	if not modding_system:
		push_error("ModdingSystem not set up")
		return
	
	print("Discovering mods in: ", MOD_BASE_PATH)
	discovered_mods = _discover_mods()
	
	if discovered_mods.is_empty():
		print("No mods found")
		all_mods_loaded.emit(0)
		return
	
	print("Found %d potential mods" % discovered_mods.size())
	
	var loaded_count = 0
	for mod_dir in discovered_mods:
		if _load_mod(mod_dir):
			loaded_count += 1
	
	print("Successfully loaded %d/%d mods" % [loaded_count, discovered_mods.size()])
	all_mods_loaded.emit(loaded_count)
	
	if load_errors.size() > 0:
		print("Mod loading errors:")
		for mod_id in load_errors.keys():
			print("  - %s: %s" % [mod_id, load_errors[mod_id]])

func _discover_mods() -> Array:
	var mods = []
	var dir = DirAccess.open(MOD_BASE_PATH)
	
	if not dir:
		print("Mods directory does not exist, creating it...")
		var user_dir = DirAccess.open("user://")
		if user_dir:
			user_dir.make_dir("mods")
		return mods
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if dir.current_is_dir() and not file_name.begins_with("."):
			# Check if directory contains manifest.json
			if _has_valid_manifest(file_name):
				mods.append(file_name)
		file_name = dir.get_next()
	
	dir.list_dir_end()
	return mods

func _has_valid_manifest(mod_dir: String) -> bool:
	var manifest_path = MOD_BASE_PATH + mod_dir + "/manifest.json"
	return FileAccess.file_exists(manifest_path)

func _load_mod(mod_dir: String) -> bool:
	if modding_system.load_mod(mod_dir):
		return true
	else:
		var error_msg = "Failed to load mod: " + mod_dir
		load_errors[mod_dir] = error_msg
		mod_load_error.emit(mod_dir, error_msg)
		return false

func get_loaded_mods_info() -> Array:
	if not modding_system:
		return []
	return modding_system.get_loaded_mods()

func get_content_stats() -> Dictionary:
	if not modding_system:
		return {}
	return modding_system.get_registry_stats()

func reload_all_mods():
	if not modding_system:
		return
	
	print("Reloading all mods...")
	
	# Unload all mods
	var loaded_mods = modding_system.get_loaded_mods()
	for mod_info in loaded_mods:
		modding_system.unload_mod(mod_info.get("id", ""))
	
	# Clear and rediscover
	discovered_mods.clear()
	load_errors.clear()
	
	# Reload
	discover_and_load_mods()

func create_example_mod():
	var example_mod_dir = MOD_BASE_PATH + "example_mod"
	var dir = DirAccess.open("user://")
	
	if not dir.dir_exists("mods"):
		dir.make_dir("mods")
	
	dir = DirAccess.open(MOD_BASE_PATH)
	if not dir.dir_exists("example_mod"):
		dir.make_dir("example_mod")
	
	# Create manifest
	var manifest = {
		"id": "example_mod",
		"name": "Example Mod",
		"version": "1.0.0",
		"author": "Mod Creator",
		"description": "An example mod demonstrating custom content",
		"content_files": ["content.json"]
	}
	
	# Create example content
	var content = {
		"cultural_traits": [
			{
				"uuid": modding_system.generate_uuid(),
				"id": "example_trait",
				"name": "Example Trait",
				"description": "A custom cultural trait added by mod",
				"bonus_type": "culture",
				"bonus_value": 15,
				"stage_available": 1
			}
		],
		"events": [
			{
				"uuid": modding_system.generate_uuid(),
				"id": "example_event",
				"title": "Example Event",
				"description": "A custom event from the example mod",
				"stage": 1,
				"choices": [
					{
						"text": "Option 1",
						"effects": {
							"morale": 5
						}
					},
					{
						"text": "Option 2",
						"effects": {
							"food": 10
						}
					}
				],
				"one_time": true
			}
		]
	}
	
	# Save files
	_save_json(example_mod_dir + "/manifest.json", manifest)
	_save_json(example_mod_dir + "/content.json", content)
	
	print("Created example mod at: ", example_mod_dir)
	return true

func _save_json(path: String, data: Dictionary) -> bool:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Failed to create file: " + path)
		return false
	
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func get_load_errors() -> Dictionary:
	return load_errors.duplicate()
