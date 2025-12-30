extends SceneTree

## Localization Validator Script
## Run with: godot --headless --script scripts/validate_localization.gd

func _init():
	var parser = preload("res://scripts/localization_parser.gd").new()
	var localization_dir = "res://data/localization/"
	
	print("\n╔════════════════════════════════════════════════╗")
	print("║   Localization Validation Tool v1.0            ║")
	print("╚════════════════════════════════════════════════╝\n")
	
	print("Validating localization files in: %s\n" % localization_dir)
	
	var results = parser.validate_all_languages(localization_dir, "en")
	
	parser.print_validation_results(results)
	
	# Summary
	var total_languages = results.size()
	var valid_count = 0
	var error_count = 0
	var warning_count = 0
	
	for language in results:
		var result = results[language]
		if result["valid"]:
			valid_count += 1
		error_count += result["errors"].size()
		warning_count += result["warnings"].size()
	
	print("╔════════════════════════════════════════════════╗")
	print("║ Summary                                        ║")
	print("╠════════════════════════════════════════════════╣")
	print("║ Total Languages: %-30d ║" % total_languages)
	print("║ Valid: %-40d ║" % valid_count)
	print("║ Invalid: %-38d ║" % (total_languages - valid_count))
	print("║ Total Errors: %-34d ║" % error_count)
	print("║ Total Warnings: %-32d ║" % warning_count)
	print("╚════════════════════════════════════════════════╝\n")
	
	# Exit with appropriate code
	if valid_count == total_languages and error_count == 0:
		print("✓ All localization files are valid!")
		quit(0)
	else:
		print("✗ Some localization files have issues.")
		quit(1)
