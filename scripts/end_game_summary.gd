extends Control

# End Game Summary Screen
# Displays comprehensive summary of player's journey, choices, and outcomes

signal restart_requested
signal main_menu_requested
signal summary_closed

var is_displayed: bool = false
var victory_type: String = ""
var final_score: int = 0

# Summary data
var game_data: Dictionary = {}
var choices_timeline: Array = []
var final_stats: Dictionary = {}
var achievements_list: Array = []
var great_people_list: Array = []
var preserved_traits: Array = []
var territory_data: Dictionary = {}
var score_breakdown: Dictionary = {}
var ui_theme_manager

# UI Elements (to be set in scene)
@onready var title_label = $Panel/VBoxContainer/TitleLabel if has_node("Panel/VBoxContainer/TitleLabel") else null
@onready var score_label = $Panel/VBoxContainer/ScoreLabel if has_node("Panel/VBoxContainer/ScoreLabel") else null
@onready var narrative_label = $Panel/VBoxContainer/ScrollContainer/ContentContainer/NarrativeLabel if has_node("Panel/VBoxContainer/ScrollContainer/ContentContainer/NarrativeLabel") else null
@onready var stats_container = $Panel/VBoxContainer/ScrollContainer/ContentContainer/StatsContainer if has_node("Panel/VBoxContainer/ScrollContainer/ContentContainer/StatsContainer") else null
@onready var choices_container = $Panel/VBoxContainer/ScrollContainer/ContentContainer/ChoicesContainer if has_node("Panel/VBoxContainer/ScrollContainer/ContentContainer/ChoicesContainer") else null
@onready var achievements_container = $Panel/VBoxContainer/ScrollContainer/ContentContainer/AchievementsContainer if has_node("Panel/VBoxContainer/ScrollContainer/ContentContainer/AchievementsContainer") else null

func _ready():
	visible = false
	is_displayed = false
	
	# Get theme manager
	ui_theme_manager = get_node_or_null("../UIThemeManager")
	
	# Apply theme to panels and buttons
	if ui_theme_manager:
		_apply_theme()
	
	print("End Game Summary Screen initialized")

func display_summary(data: Dictionary):
	"""Display the end game summary with provided data"""
	game_data = data
	victory_type = data.get("victory_type", "")
	final_score = data.get("final_score", 0)
	
	# Extract and store summary components
	choices_timeline = data.get("key_choices", [])
	final_stats = data.get("final_stats", {})
	achievements_list = data.get("achievements", [])
	great_people_list = data.get("great_people", [])
	preserved_traits = data.get("cultural_traits_preserved", [])
	
	territory_data = {
		"held": data.get("territories_held", 0),
		"total": data.get("total_territories", 0)
	}
	
	# Calculate score breakdown
	_calculate_score_breakdown()
	
	# Update UI
	_update_ui()
	
	# Set process mode to work when paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Pause the game
	get_tree().paused = true
	
	# Show the summary
	visible = true
	is_displayed = true
	
	print("Displaying end game summary - Victory: %s, Score: %d" % [victory_type, final_score])
	print("Game paused, showing end game screen")

func _update_ui():
	"""Update all UI elements with summary data"""
	# Update title based on victory/defeat
	if title_label:
		if victory_type == "defeat":
			title_label.text = "The End of an Era"
		else:
			title_label.text = get_victory_title()
	
	# Update score
	if score_label:
		score_label.text = "Final Score: %d" % final_score
	
	# Update narrative
	if narrative_label:
		narrative_label.text = generate_journey_narrative()
	
	# Update stats display
	_update_stats_display()
	
	# Update choices timeline
	_update_choices_display()
	
	# Update achievements
	_update_achievements_display()

func get_victory_title() -> String:
	"""Get appropriate title for victory type"""
	match victory_type:
		"dignified_survival":
			return "Dignified Survival"
		"cultural_rebirth":
			return "Cultural Rebirth"
		"global_recognition":
			return "Global Recognition"
		_:
			return "Journey's End"

func get_choices_timeline() -> Array:
	"""Get timeline of key player choices"""
	return choices_timeline

func get_final_stats_summary() -> Dictionary:
	"""Get final statistics summary"""
	return final_stats

func get_achievements() -> Array:
	"""Get list of achievements"""
	return achievements_list

func get_great_people_list() -> Array:
	"""Get list of great people"""
	return great_people_list

func get_preserved_traits() -> Array:
	"""Get list of preserved cultural traits"""
	return preserved_traits

func get_territory_percentage() -> float:
	"""Calculate percentage of territories held"""
	if territory_data.total == 0:
		return 0.0
	return (float(territory_data.held) / float(territory_data.total)) * 100.0

func get_score_breakdown() -> Dictionary:
	"""Get breakdown of score components"""
	return score_breakdown

func _calculate_score_breakdown():
	"""Calculate how the final score was composed"""
	score_breakdown = {
		"cultural_preservation_score": int(final_stats.get("cultural_preservation", 0) * 50),
		"survival_score": int(final_stats.get("population_survival", 0) * 30),
		"education_score": int(final_stats.get("education_level", 0) * 20),
		"bonus_score": achievements_list.size() * 500,
		"great_people_bonus": great_people_list.size() * 300,
		"territory_bonus": int(get_territory_percentage() * 10)
	}
	
	# Calculate total
	var calculated_total = 0
	for key in score_breakdown:
		calculated_total += score_breakdown[key]
	
	score_breakdown["total"] = calculated_total

func has_defeat_reason() -> bool:
	"""Check if there's a defeat reason"""
	return game_data.has("defeat_reason")

func generate_journey_narrative() -> String:
	"""Generate a narrative summary of the player's journey"""
	var narrative = ""
	
	if victory_type == "defeat":
		var reason = game_data.get("defeat_reason", "unknown")
		narrative = _get_defeat_narrative(reason)
	else:
		narrative = _get_victory_narrative()
	
	# Add journey highlights
	narrative += "\n\n" + _generate_journey_highlights()
	
	return narrative

func _get_victory_narrative() -> String:
	"""Get victory-specific narrative"""
	match victory_type:
		"dignified_survival":
			return "Through decades of struggle, your people maintained their identity and dignity. The flame of culture never extinguished, burning quietly but persistently through the darkest times."
		"cultural_rebirth":
			return "From oppression arose a renaissance. Your culture not only survived but flourished into a golden age, inspiring generations to come with renewed vigor and beauty."
		"global_recognition":
			return "Your people achieved what seemed impossible - independence and international respect. The world now recognizes your nation's right to self-determination."
		_:
			return "Your journey has concluded. The story of your people will be remembered."

func _get_defeat_narrative(reason: String) -> String:
	"""Get defeat-specific narrative"""
	match reason:
		"cultural_extinction":
			return "The weight of oppression proved too great. Your culture faded into memory, its traditions lost to time."
		"population_collapse":
			return "The toll of occupation was devastating. Too few remained to carry forward the heritage of your ancestors."
		"total_assimilation":
			return "Your people were absorbed into the colonial culture. The old ways became distant memories, then forgotten entirely."
		"morale_collapse":
			return "Hope abandoned your people. Without the will to continue, even survival became impossible."
		"resource_depletion":
			return "Basic necessities ran out. Starvation and despair brought your society to its knees."
		"territorial_loss":
			return "Every last village fell to colonial control. With no land to call your own, the fight could not continue."
		"failed_resistance":
			return "The resistance crumbled under the empire's might. The dream of liberation died with the last fighters."
		_:
			return "Despite your efforts, the journey has ended in sorrow. Yet the attempt itself remains honorable."

func _generate_journey_highlights() -> String:
	"""Generate highlights from the journey"""
	var highlights = "Your Journey:\n"
	
	# Add key statistics
	highlights += "- Turns Survived: %d\n" % game_data.get("turns_played", 0)
	highlights += "- Territories Held: %d/%d\n" % [territory_data.held, territory_data.total]
	highlights += "- Cultural Preservation: %d%%\n" % final_stats.get("cultural_preservation", 0)
	
	# Add great people if any
	if great_people_list.size() > 0:
		highlights += "\nGreat People:\n"
		for person in great_people_list:
			highlights += "- %s (%s)\n" % [person.get("name", "Unknown"), person.get("type", "unknown")]
	
	# Add preserved traits if any
	if preserved_traits.size() > 0:
		highlights += "\nPreserved Traditions:\n"
		for trait_name in preserved_traits:
			highlights += "- %s\n" % trait_name
	
	return highlights

func _update_stats_display():
	"""Update the statistics display"""
	if not stats_container:
		return
	
	# Clear existing stats
	for child in stats_container.get_children():
		child.queue_free()
	
	# Add stat labels
	for stat_name in final_stats:
		var stat_label = Label.new()
		stat_label.text = "%s: %d%%" % [stat_name.capitalize().replace("_", " "), final_stats[stat_name]]
		stats_container.add_child(stat_label)

func _update_choices_display():
	"""Update the choices timeline display"""
	if not choices_container:
		return
	
	# Clear existing choices
	for child in choices_container.get_children():
		child.queue_free()
	
	# Add choice entries
	for choice in choices_timeline:
		var choice_label = Label.new()
		choice_label.text = "Turn %d - %s: %s" % [choice.get("turn", 0), choice.get("event", ""), choice.get("choice", "")]
		choices_container.add_child(choice_label)

func _update_achievements_display():
	"""Update the achievements display"""
	if not achievements_container:
		return
	
	# Clear existing achievements
	for child in achievements_container.get_children():
		child.queue_free()
	
	# Add achievement labels
	for achievement in achievements_list:
		var achievement_label = Label.new()
		achievement_label.text = "★ %s" % achievement
		achievements_container.add_child(achievement_label)

func request_restart():
	"""Request game restart"""
	print("Restart requested from end game summary")
	# Unpause the game before restarting
	get_tree().paused = false
	restart_requested.emit()

func request_main_menu():
	"""Request return to main menu"""
	print("Main menu requested from end game summary")
	# Unpause the game before going to main menu
	get_tree().paused = false
	main_menu_requested.emit()

func hide_summary():
	"""Hide the summary screen"""
	visible = false
	is_displayed = false
	# Unpause if hiding
	get_tree().paused = false
	summary_closed.emit()

# Button handlers (to be connected in scene)
func _on_restart_button_pressed():
	request_restart()

func _on_main_menu_button_pressed():
	request_main_menu()

func _on_close_button_pressed():
	hide_summary()

func _apply_theme():
	"""Apply theme to end game summary UI"""
	if not ui_theme_manager:
		return
	
	var colors = ui_theme_manager.get_stage_colors(ui_theme_manager.current_stage)
	
	# Apply theme to title
	if title_label:
		ui_theme_manager.apply_label_font_size(title_label, "title")
		title_label.add_theme_color_override("font_color", colors.accent)
	
	# Apply theme to score label
	if score_label:
		ui_theme_manager.apply_label_font_size(score_label, "heading")
		title_label.add_theme_color_override("font_color", colors.text)
	
	# Apply theme to narrative
	if narrative_label:
		narrative_label.add_theme_color_override("font_color", colors.text)
	
	# Apply theme to buttons (will be set when scene loads)
	var panel = get_node_or_null("Panel")
	if panel and ui_theme_manager:
		ui_theme_manager.apply_panel_style(panel, "dialog")
