extends Node

# Content Summary Generator
# Generates comprehensive summaries of all game content including mods

var modding_system
var data_loader

func setup(mod_sys, data_load):
	modding_system = mod_sys
	data_loader = data_load

func generate_full_summary() -> Dictionary:
	var summary = {
		"timestamp": Time.get_datetime_string_from_system(),
		"core_content": {},
		"mod_content": {},
		"total_counts": {},
		"content_by_type": {}
	}
	
	# Get modding system stats
	if modding_system:
		var stats = modding_system.get_registry_stats()
		summary.total_counts = stats
		
		# Breakdown by type
		for content_type in modding_system.ContentType.keys():
			var type_id = modding_system.ContentType[content_type]
			var items = modding_system.get_all_content_of_type(type_id)
			
			summary.content_by_type[content_type] = {
				"count": items.size(),
				"items": []
			}
			
			for item in items:
				var item_summary = _summarize_content_item(item, content_type)
				summary.content_by_type[content_type].items.append(item_summary)
				
				# Categorize as core or mod
				if item.has("mod_source"):
					if not summary.mod_content.has(item.mod_source):
						summary.mod_content[item.mod_source] = []
					summary.mod_content[item.mod_source].append(item_summary)
				else:
					if not summary.core_content.has(content_type):
						summary.core_content[content_type] = []
					summary.core_content[content_type].append(item_summary)
	
	# Add core data from DataLoader
	if data_loader:
		summary.data_loader_stats = {
			"cultural_traits": data_loader.get_cultural_traits().size(),
			"spiritual_practices": data_loader.get_spiritual_practices().size(),
			"technologies": data_loader.get_technologies().size(),
			"events": data_loader.get_events().size(),
			"great_people": data_loader.get_great_people().size()
		}
	
	return summary

func _summarize_content_item(item: Dictionary, content_type: String) -> Dictionary:
	var summary = {
		"id": item.get("id", "unknown"),
		"name": item.get("name", item.get("title", "unknown")),
		"type": content_type
	}
	
	if item.has("uuid"):
		summary.uuid = item.uuid
	
	if item.has("mod_source"):
		summary.mod_source = item.mod_source
	
	match content_type:
		"TRAIT":
			summary.bonus_type = item.get("bonus_type", "")
			summary.bonus_value = item.get("bonus_value", 0)
		"SPIRITUAL_PRACTICE":
			summary.effects = item.get("effects", {})
		"TECHNOLOGY":
			summary.cost = item.get("cost", 0)
		"EVENT":
			summary.stage = item.get("stage", 0)
			summary.choices_count = item.get("choices", []).size()
		"GREAT_PERSON":
			summary.category = item.get("category", "")
			summary.impact = item.get("impact", {})
	
	return summary

func generate_text_summary() -> String:
	var summary = generate_full_summary()
	var text = ""
	
	var separator = "============================================================"
	var subseparator = "------------------------------------------------------------"
	
	text += separator + "\n"
	text += "REBEL REBEL - CONTENT SUMMARY\n"
	text += separator + "\n"
	text += "Generated: %s\n" % summary.timestamp
	text += "\n"
	
	# Overall stats
	text += "OVERALL STATISTICS\n"
	text += subseparator + "\n"
	if summary.has("total_counts"):
		text += "Total Content Items: %d\n" % summary.total_counts.get("total_content", 0)
		text += "Loaded Mods: %d\n" % summary.total_counts.get("loaded_mods", 0)
		text += "\n"
		
		if summary.total_counts.has("by_type"):
			text += "Content by Type:\n"
			for type_name in summary.total_counts.by_type.keys():
				text += "  - %s: %d\n" % [type_name, summary.total_counts.by_type[type_name]]
	
	text += "\n"
	
	# DataLoader stats
	if summary.has("data_loader_stats"):
		text += "DATA LOADER STATISTICS\n"
		text += subseparator + "\n"
		for key in summary.data_loader_stats.keys():
			text += "  %s: %d\n" % [key.capitalize().replace("_", " "), summary.data_loader_stats[key]]
		text += "\n"
	
	# Core content
	text += "CORE CONTENT\n"
	text += subseparator + "\n"
	for content_type in summary.core_content.keys():
		text += "\n%s (%d items):\n" % [content_type, summary.core_content[content_type].size()]
		for item in summary.core_content[content_type]:
			text += "  - %s (%s)\n" % [item.name, item.id]
	
	text += "\n"
	
	# Mod content
	if not summary.mod_content.is_empty():
		text += "MOD CONTENT\n"
		text += subseparator + "\n"
		for mod_id in summary.mod_content.keys():
			text += "\nMod: %s (%d items)\n" % [mod_id, summary.mod_content[mod_id].size()]
			for item in summary.mod_content[mod_id]:
				text += "  - [%s] %s (%s)\n" % [item.type, item.name, item.id]
	else:
		text += "MOD CONTENT\n"
		text += subseparator + "\n"
		text += "No mods loaded\n"
	
	text += "\n"
	text += separator + "\n"
	
	return text

func generate_markdown_summary() -> String:
	var summary = generate_full_summary()
	var md = ""
	
	md += "# Rebel Rebel - Content Summary\n\n"
	md += "**Generated:** %s\n\n" % summary.timestamp
	md += "---\n\n"
	
	# Overall stats
	md += "## Overall Statistics\n\n"
	if summary.has("total_counts"):
		md += "- **Total Content Items:** %d\n" % summary.total_counts.get("total_content", 0)
		md += "- **Loaded Mods:** %d\n\n" % summary.total_counts.get("loaded_mods", 0)
		
		if summary.total_counts.has("by_type"):
			md += "### Content by Type\n\n"
			md += "| Type | Count |\n"
			md += "|------|-------|\n"
			for type_name in summary.total_counts.by_type.keys():
				md += "| %s | %d |\n" % [type_name, summary.total_counts.by_type[type_name]]
			md += "\n"
	
	# DataLoader stats
	if summary.has("data_loader_stats"):
		md += "## Data Loader Statistics\n\n"
		md += "| Category | Count |\n"
		md += "|----------|-------|\n"
		for key in summary.data_loader_stats.keys():
			md += "| %s | %d |\n" % [key.capitalize().replace("_", " "), summary.data_loader_stats[key]]
		md += "\n"
	
	# Content by type detailed
	md += "## Content Breakdown\n\n"
	for content_type in summary.content_by_type.keys():
		var type_data = summary.content_by_type[content_type]
		md += "### %s (%d items)\n\n" % [content_type, type_data.count]
		
		if type_data.count > 0:
			md += "| ID | Name | Source |\n"
			md += "|----|------|--------|\n"
			for item in type_data.items:
				var source = item.get("mod_source", "Core")
				md += "| %s | %s | %s |\n" % [item.id, item.name, source]
			md += "\n"
	
	# Mod content
	if not summary.mod_content.is_empty():
		md += "## Mod Content\n\n"
		for mod_id in summary.mod_content.keys():
			md += "### %s (%d items)\n\n" % [mod_id, summary.mod_content[mod_id].size()]
			md += "| Type | ID | Name |\n"
			md += "|------|----|----- |\n"
			for item in summary.mod_content[mod_id]:
				md += "| %s | %s | %s |\n" % [item.type, item.id, item.name]
			md += "\n"
	
	return md

func save_summary_to_file(file_path: String, format: String = "text") -> bool:
	var content = ""
	
	match format:
		"text", "txt":
			content = generate_text_summary()
		"markdown", "md":
			content = generate_markdown_summary()
		"json":
			var summary = generate_full_summary()
			content = JSON.stringify(summary, "\t")
		_:
			push_error("Unknown format: " + format)
			return false
	
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open file for writing: " + file_path)
		return false
	
	file.store_string(content)
	file.close()
	
	print("Content summary saved to: ", file_path)
	return true

func generate_mod_summary(mod_id: String) -> Dictionary:
	if not modding_system:
		return {}
	
	var mod_summary = {
		"mod_id": mod_id,
		"content_items": []
	}
	
	# Get all content and filter by mod_source
	for content_type in modding_system.ContentType.values():
		var items = modding_system.get_all_content_of_type(content_type)
		for item in items:
			if item.get("mod_source") == mod_id:
				var type_name = modding_system.ContentType.keys()[content_type]
				mod_summary.content_items.append(_summarize_content_item(item, type_name))
	
	mod_summary.total_items = mod_summary.content_items.size()
	return mod_summary

func print_summary():
	print(generate_text_summary())
