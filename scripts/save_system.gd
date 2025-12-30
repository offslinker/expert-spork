extends Node

const SAVE_DIR = "user://saves/"
const SAVE_EXTENSION = ".save"
const AUTOSAVE_NAME = "autosave"
const MAX_SAVE_SLOTS = 10

signal save_completed(success: bool, save_name: String)
signal load_completed(success: bool, save_name: String)
signal save_list_updated(saves: Array)

func _ready():
	_ensure_save_directory()

func _ensure_save_directory():
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("saves"):
		dir.make_dir("saves")

func save_game(save_name: String, game_state: Dictionary) -> bool:
	var save_path = _get_save_path(save_name)
	
	# Add metadata
	game_state["metadata"] = {
		"save_name": save_name,
		"timestamp": Time.get_datetime_dict_from_system(),
		"version": ProjectSettings.get_setting("application/config/version", "1.0.0"),
		"unix_time": Time.get_unix_time_from_system()
	}
	
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open save file: " + save_path)
		save_completed.emit(false, save_name)
		return false
	
	var json_string = JSON.stringify(game_state, "\t")
	file.store_string(json_string)
	file.close()
	
	print("Game saved successfully to: ", save_path)
	save_completed.emit(true, save_name)
	return true

func load_game(save_name: String) -> Dictionary:
	var save_path = _get_save_path(save_name)
	
	if not FileAccess.file_exists(save_path):
		print("Save file does not exist: " + save_path)
		load_completed.emit(false, save_name)
		return {}
	
	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		push_error("Failed to open save file: " + save_path)
		load_completed.emit(false, save_name)
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		push_error("Failed to parse save file: " + save_path)
		load_completed.emit(false, save_name)
		return {}
	
	var game_state = json.data
	print("Game loaded successfully from: ", save_path)
	load_completed.emit(true, save_name)
	return game_state

func delete_save(save_name: String) -> bool:
	var save_path = _get_save_path(save_name)
	
	if not FileAccess.file_exists(save_path):
		print("Save file does not exist: " + save_path)
		return false
	
	var dir = DirAccess.open(SAVE_DIR)
	var err = dir.remove(save_name + SAVE_EXTENSION)
	
	if err == OK:
		print("Save deleted: ", save_name)
		return true
	else:
		push_error("Failed to delete save: " + save_name)
		return false

func get_save_list() -> Array:
	var saves = []
	var dir = DirAccess.open(SAVE_DIR)
	
	if not dir:
		return saves
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(SAVE_EXTENSION):
			var save_name = file_name.replace(SAVE_EXTENSION, "")
			var save_info = get_save_info(save_name)
			if save_info:
				saves.append(save_info)
		file_name = dir.get_next()
	
	dir.list_dir_end()
	
	# Sort by timestamp (newest first)
	saves.sort_custom(func(a, b): return a.unix_time > b.unix_time)
	
	save_list_updated.emit(saves)
	return saves

func get_save_info(save_name: String) -> Dictionary:
	var save_path = _get_save_path(save_name)
	
	if not FileAccess.file_exists(save_path):
		return {}
	
	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		return {}
	
	var game_state = json.data
	
	if not game_state.has("metadata"):
		return {"save_name": save_name, "timestamp": {}, "version": "unknown", "unix_time": 0}
	
	return game_state.metadata

func autosave(game_state: Dictionary) -> bool:
	return save_game(AUTOSAVE_NAME, game_state)

func has_autosave() -> bool:
	return FileAccess.file_exists(_get_save_path(AUTOSAVE_NAME))

func load_autosave() -> Dictionary:
	return load_game(AUTOSAVE_NAME)

func _get_save_path(save_name: String) -> String:
	return SAVE_DIR + save_name + SAVE_EXTENSION

func get_formatted_timestamp(timestamp: Dictionary) -> String:
	if timestamp.is_empty():
		return "Unknown"
	
	return "%04d-%02d-%02d %02d:%02d" % [
		timestamp.get("year", 0),
		timestamp.get("month", 0),
		timestamp.get("day", 0),
		timestamp.get("hour", 0),
		timestamp.get("minute", 0)
	]
