extends GutTest

## Tests for localization parser

var parser

func before_all():
	parser = load("res://scripts/localization_parser.gd").new()

func test_parse_valid_file():
	var loc_data = parser.parse_file("res://data/localization/en.json")
	
	assert_not_null(loc_data, "Should parse valid file")
	assert_eq(loc_data.language_code, "en", "Should extract language code")
	assert_eq(loc_data.language_name, "English", "Should extract language name")
	assert_eq(loc_data.text_direction, "ltr", "Should extract text direction")
	assert_true(loc_data.translations.size() > 0, "Should have translations")

func test_parse_nonexistent_file():
	var loc_data = parser.parse_file("res://data/localization/nonexistent.json")
	
	assert_null(loc_data, "Should return null for nonexistent file")

func test_validate_required_keys():
	var loc_data = parser.parse_file("res://data/localization/en.json")
	var validation = parser.validate_localization(loc_data)
	
	assert_true(validation["valid"], "English file should be valid")
	assert_eq(validation["errors"].size(), 0, "Should have no errors")

func test_extract_placeholders():
	var text = "Welcome {name}, you have {count} messages"
	var placeholders = parser.extract_placeholders(text)
	
	assert_eq(placeholders.size(), 2, "Should extract 2 placeholders")
	assert_true("name" in placeholders, "Should extract 'name' placeholder")
	assert_true("count" in placeholders, "Should extract 'count' placeholder")

func test_format_text():
	var text = "Turn {turn_number} complete. Resources: {resources}"
	var params = {"turn_number": 5, "resources": 100}
	var formatted = parser.format_text(text, params)
	
	assert_eq(formatted, "Turn 5 complete. Resources: 100", "Should format text correctly")

func test_get_plural_form_one():
	var translations = {
		"village_count_one": "{count} village",
		"village_count_other": "{count} villages"
	}
	
	var result = parser.get_plural_form("village_count", 1, translations)
	assert_eq(result, "{count} village", "Should use singular form for count=1")

func test_get_plural_form_other():
	var translations = {
		"village_count_one": "{count} village",
		"village_count_other": "{count} villages"
	}
	
	var result = parser.get_plural_form("village_count", 5, translations)
	assert_eq(result, "{count} villages", "Should use plural form for count>1")

func test_validate_placeholder_consistency():
	var ref_data = parser.LocalizationData.new()
	ref_data.translations = {
		"message": "Hello {name}, you have {count} items"
	}
	
	var loc_data = parser.LocalizationData.new()
	loc_data.translations = {
		"message": "Hola {name}, tienes {count} elementos"
	}
	
	var validation = parser.validate_localization(loc_data, ref_data)
	
	# Should have no placeholder warnings
	var has_placeholder_warning = false
	for warning in validation["warnings"]:
		if "Placeholder mismatch" in warning:
			has_placeholder_warning = true
	
	assert_false(has_placeholder_warning, "Should not warn about matching placeholders")

func test_validate_placeholder_mismatch():
	var ref_data = parser.LocalizationData.new()
	ref_data.translations = {
		"message": "Hello {name}, you have {count} items"
	}
	
	var loc_data = parser.LocalizationData.new()
	loc_data.translations = {
		"message": "Hola {name}, tienes {cantidad} elementos"  # Wrong placeholder
	}
	
	var validation = parser.validate_localization(loc_data, ref_data)
	
	# Should have placeholder warning
	var has_placeholder_warning = false
	for warning in validation["warnings"]:
		if "Placeholder mismatch" in warning:
			has_placeholder_warning = true
	
	assert_true(has_placeholder_warning, "Should warn about mismatched placeholders")

func test_validate_missing_keys():
	var ref_data = parser.LocalizationData.new()
	ref_data.translations = {
		"key1": "Value 1",
		"key2": "Value 2"
	}
	
	var loc_data = parser.LocalizationData.new()
	loc_data.translations = {
		"key1": "Valor 1"
		# key2 is missing
	}
	
	var validation = parser.validate_localization(loc_data, ref_data)
	
	# Should have warning about missing key
	var has_missing_key_warning = false
	for warning in validation["warnings"]:
		if "Missing key" in warning and "key2" in warning:
			has_missing_key_warning = true
	
	assert_true(has_missing_key_warning, "Should warn about missing keys")

func test_validate_empty_values():
	var loc_data = parser.LocalizationData.new()
	loc_data.translations = {
		"key1": "Value 1",
		"key2": ""  # Empty value
	}
	
	var validation = parser.validate_localization(loc_data)
	
	# Should have warning about empty value
	var has_empty_warning = false
	for warning in validation["warnings"]:
		if "Empty value" in warning and "key2" in warning:
			has_empty_warning = true
	
	assert_true(has_empty_warning, "Should warn about empty values")
