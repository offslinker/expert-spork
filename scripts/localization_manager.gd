extends Node

signal language_changed(language_code: String)

const DEFAULT_LANGUAGE = "en"
const LOCALIZATION_PATH = "res://data/localization/"

var current_language: String = DEFAULT_LANGUAGE
var translations: Dictionary = {}
var available_languages: Array[String] = []

func _ready():
	load_available_languages()
	load_language(DEFAULT_LANGUAGE)

func load_available_languages():
	available_languages.clear()
	var dir = DirAccess.open(LOCALIZATION_PATH)
	
	if not dir:
		push_error("Failed to open localization directory: %s" % LOCALIZATION_PATH)
		available_languages.append(DEFAULT_LANGUAGE)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var lang_code = file_name.replace(".json", "")
			available_languages.append(lang_code)
		file_name = dir.get_next()
	
	dir.list_dir_end()
	
	if available_languages.is_empty():
		available_languages.append(DEFAULT_LANGUAGE)

func load_language(language_code: String) -> bool:
	var file_path = LOCALIZATION_PATH + language_code + ".json"
	
	if not FileAccess.file_exists(file_path):
		push_warning("Language file not found: %s" % file_path)
		return false
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open language file: %s" % file_path)
		return false
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	
	if parse_result != OK:
		push_error("Failed to parse language file: %s" % file_path)
		return false
	
	translations = json.get_data()
	current_language = language_code
	language_changed.emit(language_code)
	
	print("Loaded language: %s" % language_code)
	return true

func get_text(key: String, default: String = "") -> String:
	if translations.has(key):
		return translations[key]
	
	if default != "":
		return default
	
	push_warning("Translation key not found: %s" % key)
	return key

func translate(key: String, default: String = "") -> String:
	return get_text(key, default)

func get_current_language() -> String:
	return current_language

func get_available_languages() -> Array[String]:
	return available_languages.duplicate()

func set_language(language_code: String) -> bool:
	if language_code == current_language:
		return true
	
	if not language_code in available_languages:
		push_warning("Language not available: %s" % language_code)
		return false
	
	return load_language(language_code)
