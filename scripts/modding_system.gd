extends Node

# Modding Support Infrastructure
# Provides UUID-based content system for easy modding and content extension

signal mod_loaded(mod_id: String, content_count: int)
signal mod_unloaded(mod_id: String)
signal content_registered(uuid: String, content_type: String)

# Central registry of all content by UUID
var content_registry: Dictionary = {}

# Loaded mods
var loaded_mods: Dictionary = {}

# Content type validators
var content_validators: Dictionary = {}

# Mod loading paths
const MOD_BASE_PATH = "user://mods/"
const CORE_CONTENT_PATH = "res://data/"

# Content types
enum ContentType {
	TRAIT,
	SPIRITUAL_PRACTICE,
	TECHNOLOGY,
	EVENT,
	GREAT_PERSON,
	BUILDING,
	UNIT,
	MISSION,
	NARRATIVE
}

func _ready():
	print("Modding Support System initialized")
	_setup_validators()
	_ensure_mod_directory()

func _setup_validators():
	# Define required fields for each content type
	content_validators[ContentType.TRAIT] = {
		"required": ["uuid", "id", "name", "description", "bonus_type", "bonus_value"],
		"optional": ["stage_available", "prerequisites", "mod_source"]
	}
	
	content_validators[ContentType.SPIRITUAL_PRACTICE] = {
		"required": ["uuid", "id", "name", "description", "effects"],
		"optional": ["stage_available", "prerequisites", "mod_source"]
	}
	
	content_validators[ContentType.TECHNOLOGY] = {
		"required": ["uuid", "id", "name", "description", "cost"],
		"optional": ["prerequisites", "effects", "stage_available", "mod_source"]
	}
	
	content_validators[ContentType.EVENT] = {
		"required": ["uuid", "id", "title", "description", "stage", "choices"],
		"optional": ["conditions", "one_time", "mod_source"]
	}
	
	content_validators[ContentType.GREAT_PERSON] = {
		"required": ["uuid", "id", "name", "description", "category", "impact"],
		"optional": ["emergence_conditions", "stage_available", "mod_source"]
	}
	
	content_validators[ContentType.BUILDING] = {
		"required": ["uuid", "id", "name", "description", "cost", "effects"],
		"optional": ["prerequisites", "stage_available", "mod_source"]
	}
	
	content_validators[ContentType.UNIT] = {
		"required": ["uuid", "id", "name", "description", "strength", "supply_cost"],
		"optional": ["special_abilities", "prerequisites", "mod_source"]
	}

func _ensure_mod_directory():
	var dir = DirAccess.open("user://")
	if dir and not dir.dir_exists("mods"):
		dir.make_dir("mods")
		print("Created mods directory at: user://mods/")

func register_content(content: Dictionary, content_type: ContentType) -> bool:
	# Ensure content has UUID
	if not content.has("uuid"):
		content["uuid"] = generate_uuid()
		print("Generated UUID for content: ", content.get("id", "unknown"))
	
	var uuid = content["uuid"]
	
	# Validate content
	if not validate_content(content, content_type):
		push_error("Content validation failed for UUID: " + uuid)
		return false
	
	# Check for conflicts
	if content_registry.has(uuid):
		push_warning("UUID conflict detected - replacing content: " + uuid)
	
	# Register content
	content_registry[uuid] = {
		"type": content_type,
		"data": content
	}
	
	content_registered.emit(uuid, ContentType.keys()[content_type])
	return true

func validate_content(content: Dictionary, content_type: ContentType) -> bool:
	if not content_validators.has(content_type):
		push_error("Unknown content type: " + str(content_type))
		return false
	
	var validator = content_validators[content_type]
	
	# Check required fields
	for field in validator.required:
		if not content.has(field):
			push_error("Missing required field '%s' for content type %s" % [field, ContentType.keys()[content_type]])
			return false
	
	return true

func load_mod(mod_path: String) -> bool:
	var full_path = MOD_BASE_PATH + mod_path
	
	# Check if mod directory exists
	var dir = DirAccess.open(full_path)
	if not dir:
		push_error("Mod directory not found: " + full_path)
		return false
	
	# Load mod manifest
	var manifest_path = full_path + "/manifest.json"
	var manifest = _load_json_file(manifest_path)
	
	if not manifest:
		push_error("Failed to load mod manifest: " + manifest_path)
		return false
	
	var mod_id = manifest.get("id", mod_path)
	
	# Load content files specified in manifest
	var content_count = 0
	if manifest.has("content_files"):
		for content_file in manifest.content_files:
			var content_path = full_path + "/" + content_file
			if _load_content_file(content_path, mod_id):
				content_count += 1
	
	# Store mod info
	loaded_mods[mod_id] = {
		"path": full_path,
		"manifest": manifest,
		"content_count": content_count
	}
	
	mod_loaded.emit(mod_id, content_count)
	print("Loaded mod '%s' with %d content files" % [mod_id, content_count])
	return true

func _load_content_file(file_path: String, mod_id: String) -> bool:
	var content_data = _load_json_file(file_path)
	
	if not content_data:
		return false
	
	var registered_count = 0
	
	# Process each content type in the file
	for content_type_name in content_data.keys():
		var content_type = _get_content_type_from_name(content_type_name)
		if content_type == -1:
			continue
		
		var content_array = content_data[content_type_name]
		if typeof(content_array) != TYPE_ARRAY:
			continue
		
		for content_item in content_array:
			content_item["mod_source"] = mod_id
			if register_content(content_item, content_type):
				registered_count += 1
	
	print("Registered %d content items from %s" % [registered_count, file_path])
	return registered_count > 0

func _load_json_file(path: String) -> Dictionary:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return {}
	
	var content = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(content)
	
	if error != OK:
		push_error("JSON parse error in %s: %s" % [path, json.get_error_message()])
		return {}
	
	return json.data

func _get_content_type_from_name(name: String) -> int:
	match name:
		"cultural_traits", "traits":
			return ContentType.TRAIT
		"spiritual_practices", "practices":
			return ContentType.SPIRITUAL_PRACTICE
		"technologies", "techs":
			return ContentType.TECHNOLOGY
		"events":
			return ContentType.EVENT
		"great_people":
			return ContentType.GREAT_PERSON
		"buildings":
			return ContentType.BUILDING
		"units":
			return ContentType.UNIT
		_:
			push_warning("Unknown content type name: " + name)
			return -1

func unload_mod(mod_id: String) -> bool:
	if not loaded_mods.has(mod_id):
		push_error("Mod not loaded: " + mod_id)
		return false
	
	# Remove all content from this mod
	var uuids_to_remove = []
	for uuid in content_registry.keys():
		var entry = content_registry[uuid]
		if entry.data.get("mod_source") == mod_id:
			uuids_to_remove.append(uuid)
	
	for uuid in uuids_to_remove:
		content_registry.erase(uuid)
	
	loaded_mods.erase(mod_id)
	mod_unloaded.emit(mod_id)
	print("Unloaded mod: ", mod_id, " (removed ", uuids_to_remove.size(), " content items)")
	return true

func get_content_by_uuid(uuid: String) -> Dictionary:
	if content_registry.has(uuid):
		return content_registry[uuid].data.duplicate()
	return {}

func get_all_content_of_type(content_type: ContentType) -> Array:
	var result = []
	for uuid in content_registry.keys():
		var entry = content_registry[uuid]
		if entry.type == content_type:
			result.append(entry.data.duplicate())
	return result

func generate_uuid() -> String:
	# Generate a simple UUID v4 (random)
	var uuid = ""
	for i in range(32):
		if i == 8 or i == 12 or i == 16 or i == 20:
			uuid += "-"
		uuid += "0123456789abcdef"[randi() % 16]
	return uuid

func export_content_to_mod(content_items: Array, mod_id: String, mod_name: String) -> bool:
	var mod_path = MOD_BASE_PATH + mod_id
	
	# Create mod directory
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("mods"):
		dir.make_dir("mods")
	
	dir = DirAccess.open(MOD_BASE_PATH)
	if not dir.dir_exists(mod_id):
		dir.make_dir(mod_id)
	
	# Create manifest
	var manifest = {
		"id": mod_id,
		"name": mod_name,
		"version": "1.0.0",
		"author": "Unknown",
		"content_files": ["content.json"]
	}
	
	# Group content by type
	var content_by_type = {}
	for item in content_items:
		if not item.has("uuid"):
			item["uuid"] = generate_uuid()
		
		var type_name = _get_type_name_for_export(item)
		if not content_by_type.has(type_name):
			content_by_type[type_name] = []
		content_by_type[type_name].append(item)
	
	# Save files
	var manifest_path = mod_path + "/manifest.json"
	var content_path = mod_path + "/content.json"
	
	if not _save_json_file(manifest_path, manifest):
		return false
	
	if not _save_json_file(content_path, content_by_type):
		return false
	
	print("Exported mod '%s' to %s" % [mod_name, mod_path])
	return true

func _get_type_name_for_export(content: Dictionary) -> String:
	# Try to determine content type from structure
	if content.has("bonus_type"):
		return "cultural_traits"
	elif content.has("effects") and content.has("id"):
		return "spiritual_practices"
	elif content.has("choices"):
		return "events"
	elif content.has("category") and content.has("impact"):
		return "great_people"
	elif content.has("cost") and content.has("prerequisites"):
		return "technologies"
	else:
		return "custom"

func _save_json_file(path: String, data: Dictionary) -> bool:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open file for writing: " + path)
		return false
	
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func get_loaded_mods() -> Array:
	var result = []
	for mod_id in loaded_mods.keys():
		result.append(loaded_mods[mod_id].manifest)
	return result

func get_registry_stats() -> Dictionary:
	var stats = {
		"total_content": content_registry.size(),
		"by_type": {},
		"loaded_mods": loaded_mods.size()
	}
	
	for type_id in ContentType.values():
		var type_name = ContentType.keys()[type_id]
		stats.by_type[type_name] = get_all_content_of_type(type_id).size()
	
	return stats

func clear_registry():
	content_registry.clear()
	loaded_mods.clear()
	print("Content registry cleared")
