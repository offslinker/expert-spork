extends RefCounted

## Localization Parser
## Parses and validates localization files according to specification

const REQUIRED_KEYS = [
	"menu_main_start",
	"menu_main_load",
	"menu_main_settings",
	"menu_main_quit",
	"menu_pause_resume",
	"menu_pause_save",
	"menu_pause_load",
	"menu_pause_settings",
	"menu_pause_main_menu",
	"hud_turn",
	"hud_food",
	"hud_morale",
	"hud_education",
	"stage_genesis",
	"stage_colonial",
	"stage_liberation",
	"settings_title",
	"settings_language",
	"settings_apply",
	"settings_cancel"
]

class LocalizationData:
	var language_code: String = ""
	var language_name: String = ""
	var text_direction: String = "ltr"
	var version: String = "1.0"
	var translations: Dictionary = {}
	var metadata: Dictionary = {}

func parse_file(file_path: String) -> LocalizationData:
	var result = LocalizationData.new()
	
	if not FileAccess.file_exists(file_path):
		push_error("Localization file not found: %s" % file_path)
		return null
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open localization file: %s" % file_path)
		return null
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	
	if parse_result != OK:
		push_error("Failed to parse JSON in file: %s (Error: %s)" % [file_path, json.get_error_message()])
		return null
	
	var data = json.get_data()
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Localization file must contain a JSON object: %s" % file_path)
		return null
	
	# Extract metadata
	if data.has("_metadata"):
		result.metadata = data["_metadata"]
		if result.metadata.has("language_code"):
			result.language_code = result.metadata["language_code"]
		if result.metadata.has("language_name"):
			result.language_name = result.metadata["language_name"]
		if result.metadata.has("text_direction"):
			result.text_direction = result.metadata["text_direction"]
		if result.metadata.has("version"):
			result.version = result.metadata["version"]
	
	# Extract translations (excluding metadata)
	for key in data:
		if key != "_metadata":
			result.translations[key] = data[key]
	
	# Infer language code from filename if not in metadata
	if result.language_code == "":
		result.language_code = file_path.get_file().get_basename()
	
	return result

func validate_localization(loc_data: LocalizationData, reference_data: LocalizationData = null) -> Dictionary:
	var errors: Array[String] = []
	var warnings: Array[String] = []
	
	# Check for required keys
	for required_key in REQUIRED_KEYS:
		if not loc_data.translations.has(required_key):
			errors.append("Missing required key: %s" % required_key)
	
	# Check for empty values
	for key in loc_data.translations:
		if loc_data.translations[key] == "":
			warnings.append("Empty value for key: %s" % key)
	
	# If reference data provided, check for missing/extra keys
	if reference_data:
		# Check for missing keys
		for ref_key in reference_data.translations:
			if not loc_data.translations.has(ref_key):
				warnings.append("Missing key (present in reference): %s" % ref_key)
		
		# Check for extra keys
		for loc_key in loc_data.translations:
			if not reference_data.translations.has(loc_key):
				warnings.append("Extra key (not in reference): %s" % loc_key)
		
		# Check placeholder consistency
		for key in reference_data.translations:
			if loc_data.translations.has(key):
				var ref_placeholders = extract_placeholders(reference_data.translations[key])
				var loc_placeholders = extract_placeholders(loc_data.translations[key])
				
				if not arrays_equal(ref_placeholders, loc_placeholders):
					warnings.append("Placeholder mismatch in key '%s': Expected %s, got %s" % 
						[key, ref_placeholders, loc_placeholders])
	
	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"warnings": warnings
	}

func extract_placeholders(text: String) -> Array[String]:
	var placeholders: Array[String] = []
	var regex = RegEx.new()
	regex.compile("\\{([^}]+)\\}")
	
	var matches = regex.search_all(text)
	for match_obj in matches:
		if match_obj.get_string_count() > 1:
			placeholders.append(match_obj.get_string(1))
	
	return placeholders

func arrays_equal(arr1: Array, arr2: Array) -> bool:
	if arr1.size() != arr2.size():
		return false
	
	var sorted1 = arr1.duplicate()
	var sorted2 = arr2.duplicate()
	sorted1.sort()
	sorted2.sort()
	
	for i in range(sorted1.size()):
		if sorted1[i] != sorted2[i]:
			return false
	
	return true

func format_text(text: String, params: Dictionary) -> String:
	var result = text
	for key in params:
		var placeholder = "{%s}" % key
		result = result.replace(placeholder, str(params[key]))
	return result

func get_plural_form(base_key: String, count: int, translations: Dictionary) -> String:
	# Simple English-style pluralization
	# Can be extended for other languages with more complex rules
	var key_suffix = "_other" if count != 1 else "_one"
	var full_key = base_key + key_suffix
	
	if translations.has(full_key):
		return translations[full_key]
	
	# Fallback to base key
	if translations.has(base_key):
		return translations[base_key]
	
	return base_key

func validate_all_languages(localization_dir: String, reference_language: String = "en") -> Dictionary:
	var results: Dictionary = {}
	var reference_data: LocalizationData = null
	
	# Load reference language first
	var ref_path = localization_dir.path_join(reference_language + ".json")
	if FileAccess.file_exists(ref_path):
		reference_data = parse_file(ref_path)
		if reference_data:
			results[reference_language] = validate_localization(reference_data)
	
	# Validate all other language files
	var dir = DirAccess.open(localization_dir)
	if not dir:
		push_error("Failed to open localization directory: %s" % localization_dir)
		return results
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var lang_code = file_name.get_basename()
			
			if lang_code != reference_language:
				var file_path = localization_dir.path_join(file_name)
				var loc_data = parse_file(file_path)
				
				if loc_data:
					results[lang_code] = validate_localization(loc_data, reference_data)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()
	
	return results

func print_validation_results(results: Dictionary):
	print("\n=== Localization Validation Results ===\n")
	
	for language in results:
		var result = results[language]
		print("Language: %s" % language)
		
		if result["valid"]:
			print("  ✓ Valid")
		else:
			print("  ✗ Invalid")
		
		if not result["errors"].is_empty():
			print("  Errors:")
			for error in result["errors"]:
				print("    - %s" % error)
		
		if not result["warnings"].is_empty():
			print("  Warnings:")
			for warning in result["warnings"]:
				print("    - %s" % warning)
		
		print("")
