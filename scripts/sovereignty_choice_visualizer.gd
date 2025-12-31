extends Control

# Stage 3 Sovereignty vs Dependency Choice Visualization
# Helps players visualize the trade-offs between armed resistance and cultural renaissance paths
# Shows sovereignty preservation vs military dependency risks

signal choice_visualized(path_name: String)
signal comparison_updated
signal recommendation_generated(recommendation: String)

# References to game systems
var stage3_system
var dependency_system
var cultural_renaissance

# UI Components
var comparison_panel: Panel
var armed_path_display: VBoxContainer
var cultural_path_display: VBoxContainer
var sovereignty_comparison_chart: Control
var dependency_risk_meter: ProgressBar
var sovereignty_preservation_meter: ProgressBar
var recommendation_label: Label

# Visual constants
const PATH_COLORS = {
	"armed_resistance": Color(0.9, 0.3, 0.3),      # Red - militaristic
	"cultural_renaissance": Color(0.3, 0.7, 0.9)    # Blue - peaceful
}

const RISK_LEVEL_COLORS = {
	"low": Color(0.3, 0.8, 0.3),
	"moderate": Color(0.9, 0.7, 0.2),
	"high": Color(0.9, 0.5, 0.2),
	"critical": Color(0.9, 0.2, 0.2)
}

func _ready():
	await get_tree().process_frame
	_setup_ui()

func _setup_ui():
	# Main container
	var main_container = VBoxContainer.new()
	main_container.name = "SovereigntyChoiceContainer"
	main_container.anchor_right = 1.0
	main_container.anchor_bottom = 1.0
	add_child(main_container)
	
	# Title
	var title = Label.new()
	title.text = "Liberation Path Analysis: Sovereignty vs Dependency"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	main_container.add_child(title)
	
	# Subtitle
	var subtitle = Label.new()
	subtitle.text = "Choose your path carefully - each has lasting consequences for national sovereignty"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.modulate = Color(0.8, 0.8, 0.8)
	main_container.add_child(subtitle)
	
	# Comparison panel
	comparison_panel = Panel.new()
	comparison_panel.name = "ComparisonPanel"
	comparison_panel.custom_minimum_size = Vector2(800, 400)
	main_container.add_child(comparison_panel)
	
	var comparison_hbox = HBoxContainer.new()
	comparison_hbox.name = "ComparisonHBox"  # Give it a name for testing
	comparison_hbox.anchor_right = 1.0
	comparison_hbox.anchor_bottom = 1.0
	comparison_hbox.offset_left = 10
	comparison_hbox.offset_top = 10
	comparison_hbox.offset_right = -10
	comparison_hbox.offset_bottom = -10
	comparison_panel.add_child(comparison_hbox)
	
	# Armed resistance path display
	armed_path_display = _create_path_display("Armed Resistance", "armed_resistance")
	comparison_hbox.add_child(armed_path_display)
	
	# Separator
	var separator = VSeparator.new()
	separator.custom_minimum_size = Vector2(4, 0)
	comparison_hbox.add_child(separator)
	
	# Cultural renaissance path display
	cultural_path_display = _create_path_display("Cultural Renaissance", "cultural_renaissance")
	comparison_hbox.add_child(cultural_path_display)
	
	# Sovereignty vs Dependency meters
	_create_comparison_meters(main_container)
	
	# Recommendation section
	_create_recommendation_section(main_container)

func _create_path_display(path_name: String, path_id: String) -> VBoxContainer:
	var container = VBoxContainer.new()
	container.name = path_id + "_display"
	container.custom_minimum_size = Vector2(380, 0)
	
	# Path title
	var title = Label.new()
	title.text = path_name
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.modulate = PATH_COLORS.get(path_id, Color.WHITE)
	container.add_child(title)
	
	# Description
	var desc = Label.new()
	desc.name = "Description"
	desc.text = "Path description will appear here"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(360, 60)
	desc.add_theme_font_size_override("font_size", 12)
	container.add_child(desc)
	
	# Sovereignty impact
	var sovereignty_section = _create_metric_section("Sovereignty Impact", path_id + "_sovereignty")
	container.add_child(sovereignty_section)
	
	# Dependency risk
	var dependency_section = _create_metric_section("Dependency Risk", path_id + "_dependency")
	container.add_child(dependency_section)
	
	# Time to liberation
	var time_section = _create_metric_section("Time to Liberation", path_id + "_time")
	container.add_child(time_section)
	
	# Long-term consequences
	var consequences_label = Label.new()
	consequences_label.text = "Long-term Consequences:"
	consequences_label.add_theme_font_size_override("font_size", 14)
	container.add_child(consequences_label)
	
	var consequences_list = VBoxContainer.new()
	consequences_list.name = "ConsequencesList"
	container.add_child(consequences_list)
	
	return container

func _create_metric_section(metric_name: String, section_id: String) -> VBoxContainer:
	var section = VBoxContainer.new()
	section.name = section_id + "_section"
	
	var label = Label.new()
	label.text = metric_name + ":"
	label.add_theme_font_size_override("font_size", 12)
	section.add_child(label)
	
	var bar = ProgressBar.new()
	bar.name = section_id + "_bar"
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 50
	bar.show_percentage = true
	bar.custom_minimum_size = Vector2(350, 25)
	section.add_child(bar)
	
	var detail = Label.new()
	detail.name = section_id + "_detail"
	detail.text = "Details will appear here"
	detail.add_theme_font_size_override("font_size", 10)
	detail.modulate = Color(0.8, 0.8, 0.8)
	section.add_child(detail)
	
	return section

func _create_comparison_meters(parent: VBoxContainer):
	var meters_container = HBoxContainer.new()
	meters_container.name = "ComparisonMeters"
	parent.add_child(meters_container)
	
	# Sovereignty preservation comparison
	var sov_container = VBoxContainer.new()
	meters_container.add_child(sov_container)
	
	var sov_label = Label.new()
	sov_label.text = "Sovereignty Preservation"
	sov_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sov_container.add_child(sov_label)
	
	sovereignty_preservation_meter = ProgressBar.new()
	sovereignty_preservation_meter.name = "SovereigntyPreservationMeter"
	sovereignty_preservation_meter.min_value = -100
	sovereignty_preservation_meter.max_value = 100
	sovereignty_preservation_meter.value = 0
	sovereignty_preservation_meter.custom_minimum_size = Vector2(380, 30)
	sov_container.add_child(sovereignty_preservation_meter)
	
	var sov_desc = Label.new()
	sov_desc.name = "SovereigntyDescription"
	sov_desc.text = "Higher = Better sovereignty preservation"
	sov_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sov_desc.add_theme_font_size_override("font_size", 10)
	sov_container.add_child(sov_desc)
	
	# Dependency risk comparison
	var dep_container = VBoxContainer.new()
	meters_container.add_child(dep_container)
	
	var dep_label = Label.new()
	dep_label.text = "Foreign Dependency Risk"
	dep_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dep_container.add_child(dep_label)
	
	dependency_risk_meter = ProgressBar.new()
	dependency_risk_meter.name = "DependencyRiskMeter"
	dependency_risk_meter.min_value = 0
	dependency_risk_meter.max_value = 100
	dependency_risk_meter.value = 0
	dependency_risk_meter.custom_minimum_size = Vector2(380, 30)
	dep_container.add_child(dependency_risk_meter)
	
	var dep_desc = Label.new()
	dep_desc.name = "DependencyDescription"
	dep_desc.text = "Lower = Less risk of long-term dependency"
	dep_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dep_desc.add_theme_font_size_override("font_size", 10)
	dep_container.add_child(dep_desc)

func _create_recommendation_section(parent: VBoxContainer):
	var rec_panel = Panel.new()
	rec_panel.name = "RecommendationPanel"
	rec_panel.custom_minimum_size = Vector2(780, 100)
	parent.add_child(rec_panel)
	
	var rec_vbox = VBoxContainer.new()
	rec_vbox.anchor_right = 1.0
	rec_vbox.anchor_bottom = 1.0
	rec_vbox.offset_left = 10
	rec_vbox.offset_top = 10
	rec_vbox.offset_right = -10
	rec_vbox.offset_bottom = -10
	rec_panel.add_child(rec_vbox)
	
	var rec_title = Label.new()
	rec_title.text = "Strategic Assessment"
	rec_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rec_title.add_theme_font_size_override("font_size", 16)
	rec_vbox.add_child(rec_title)
	
	recommendation_label = Label.new()
	recommendation_label.name = "RecommendationText"
	recommendation_label.text = "Analyzing paths..."
	recommendation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recommendation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recommendation_label.add_theme_font_size_override("font_size", 14)
	rec_vbox.add_child(recommendation_label)

func visualize_choice(game_state: Dictionary):
	"""Main function to visualize the sovereignty vs dependency trade-offs"""
	if not stage3_system:
		stage3_system = get_node_or_null("../Stage3System")
	if not dependency_system:
		dependency_system = get_node_or_null("../DependencySystem")
	if not cultural_renaissance:
		cultural_renaissance = get_node_or_null("../CulturalRenaissance")
	
	# Analyze armed resistance path
	var armed_analysis = _analyze_armed_resistance(game_state)
	_update_path_display("armed_resistance", armed_analysis)
	
	# Analyze cultural renaissance path
	var cultural_analysis = _analyze_cultural_renaissance(game_state)
	_update_path_display("cultural_renaissance", cultural_analysis)
	
	# Update comparison meters
	_update_comparison_meters(armed_analysis, cultural_analysis)
	
	# Generate recommendation
	var recommendation = _generate_recommendation(armed_analysis, cultural_analysis, game_state)
	_update_recommendation(recommendation)
	
	emit_signal("comparison_updated")

func _analyze_armed_resistance(game_state: Dictionary) -> Dictionary:
	var analysis = {
		"path_name": "Armed Resistance",
		"description": "Pursue military liberation with external support",
		"sovereignty_impact": -40,  # Negative impact on sovereignty
		"dependency_risk": 75,       # High dependency risk
		"time_to_liberation": 35,    # Faster (35 turns)
		"success_chance": 65,
		"long_term_consequences": [],
		"requirements_met": true
	}
	
	# Calculate based on current state
	var current_military_dep = game_state.get("military_dependency", 0)
	var current_sovereignty = game_state.get("sovereignty", 100)
	
	# Projected dependency increase
	var projected_dependency = min(100, current_military_dep + 45)
	analysis.dependency_risk = projected_dependency
	
	# Projected sovereignty loss
	var projected_sovereignty = max(0, current_sovereignty - 40)
	analysis.sovereignty_impact = projected_sovereignty - current_sovereignty
	
	# Long-term consequences
	analysis.long_term_consequences = [
		"Foreign military bases on sovereign territory",
		"Economic concessions to aid providers",
		"Political interference from supporting powers",
		"Militarized post-independence government",
		"Ongoing debt obligations"
	]
	
	# Check requirements
	if stage3_system:
		var requirements = stage3_system.PATHS.armed_resistance.requirements
		for req in requirements:
			if game_state.get(req, 0) < requirements[req]:
				analysis.requirements_met = false
				break
	
	return analysis

func _analyze_cultural_renaissance(game_state: Dictionary) -> Dictionary:
	var analysis = {
		"path_name": "Cultural Renaissance",
		"description": "Achieve liberation through cultural revival and international pressure",
		"sovereignty_impact": 15,    # Positive sovereignty preservation
		"dependency_risk": 20,        # Low dependency risk
		"time_to_liberation": 55,     # Slower (55 turns)
		"success_chance": 55,
		"long_term_consequences": [],
		"requirements_met": true
	}
	
	# Calculate based on current state
	var cultural_strength = game_state.get("cultural_preservation", 0)
	var education = game_state.get("education_level", 0)
	
	# Better outcomes with higher cultural/education stats
	if cultural_strength > 70:
		analysis.sovereignty_impact = 25
		analysis.success_chance = 65
	
	if education > 60:
		analysis.time_to_liberation -= 5
	
	# Long-term consequences
	analysis.long_term_consequences = [
		"Strong cultural identity maintained",
		"Educated population prepared for self-governance",
		"Positive international reputation",
		"Genuine independence without strings attached",
		"Gradual but stable transition"
	]
	
	# Check requirements
	if stage3_system:
		var requirements = stage3_system.PATHS.cultural_renaissance.requirements
		for req in requirements:
			if game_state.get(req, 0) < requirements[req]:
				analysis.requirements_met = false
				break
	
	return analysis

func _update_path_display(path_id: String, analysis: Dictionary):
	var display = get_node_or_null("SovereigntyChoiceContainer/ComparisonPanel/" + path_id + "_display")
	if not display:
		return
	
	# Update description
	var desc = display.get_node_or_null("Description")
	if desc:
		desc.text = analysis.description
	
	# Update sovereignty impact
	var sov_bar = display.get_node_or_null(path_id + "_sovereignty_section/" + path_id + "_sovereignty_bar")
	if sov_bar:
		var sov_value = 50 + analysis.sovereignty_impact  # Center at 50
		sov_bar.value = clamp(sov_value, 0, 100)
		sov_bar.modulate = _get_sovereignty_impact_color(analysis.sovereignty_impact)
	
	var sov_detail = display.get_node_or_null(path_id + "_sovereignty_section/" + path_id + "_sovereignty_detail")
	if sov_detail:
		sov_detail.text = "%+d sovereignty" % analysis.sovereignty_impact
	
	# Update dependency risk
	var dep_bar = display.get_node_or_null(path_id + "_dependency_section/" + path_id + "_dependency_bar")
	if dep_bar:
		dep_bar.value = analysis.dependency_risk
		dep_bar.modulate = _get_dependency_risk_color(analysis.dependency_risk)
	
	var dep_detail = display.get_node_or_null(path_id + "_dependency_section/" + path_id + "_dependency_detail")
	if dep_detail:
		dep_detail.text = "%d%% dependency risk" % analysis.dependency_risk
	
	# Update time to liberation
	var time_bar = display.get_node_or_null(path_id + "_time_section/" + path_id + "_time_bar")
	if time_bar:
		# Invert so lower time shows as "better" (higher bar)
		var time_value = 100 - analysis.time_to_liberation
		time_bar.value = clamp(time_value, 0, 100)
	
	var time_detail = display.get_node_or_null(path_id + "_time_section/" + path_id + "_time_detail")
	if time_detail:
		time_detail.text = "~%d turns to liberation" % analysis.time_to_liberation
	
	# Update consequences list
	var consequences_list = display.get_node_or_null("ConsequencesList")
	if consequences_list:
		# Clear existing
		for child in consequences_list.get_children():
			child.queue_free()
		
		# Add consequences
		for consequence in analysis.long_term_consequences:
			var cons_label = Label.new()
			cons_label.text = "• " + consequence
			cons_label.add_theme_font_size_override("font_size", 10)
			cons_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			consequences_list.add_child(cons_label)

func _update_comparison_meters(armed_analysis: Dictionary, cultural_analysis: Dictionary):
	# Sovereignty preservation comparison (cultural - armed)
	var sovereignty_diff = cultural_analysis.sovereignty_impact - armed_analysis.sovereignty_impact
	if sovereignty_preservation_meter:
		sovereignty_preservation_meter.value = sovereignty_diff
		
		# Color based on which is better
		if sovereignty_diff > 20:
			sovereignty_preservation_meter.modulate = Color(0.3, 0.8, 0.9)  # Blue (cultural better)
		elif sovereignty_diff < -20:
			sovereignty_preservation_meter.modulate = Color(0.9, 0.3, 0.3)  # Red (armed better for speed)
		else:
			sovereignty_preservation_meter.modulate = Color(0.8, 0.8, 0.8)  # Gray (similar)
	
	# Dependency risk comparison (show armed resistance risk primarily)
	if dependency_risk_meter:
		dependency_risk_meter.value = armed_analysis.dependency_risk
		dependency_risk_meter.modulate = _get_dependency_risk_color(armed_analysis.dependency_risk)

func _generate_recommendation(armed_analysis: Dictionary, cultural_analysis: Dictionary, game_state: Dictionary) -> String:
	var recommendation = ""
	
	# Check if both paths are available
	if not armed_analysis.requirements_met and not cultural_analysis.requirements_met:
		return "Neither path is currently available. Focus on building resistance strength and cultural preservation."
	
	if not armed_analysis.requirements_met:
		return "Only Cultural Renaissance path is available. Insufficient military support for armed resistance."
	
	if not cultural_analysis.requirements_met:
		return "Only Armed Resistance path is available. Insufficient cultural foundation for peaceful liberation."
	
	# Both available - provide nuanced recommendation
	var current_sovereignty = game_state.get("sovereignty", 100)
	var current_dependency = game_state.get("total_dependency", 0)
	
	if current_dependency > 60:
		recommendation = "⚠️ WARNING: You already have significant foreign dependency (%d%%). Armed resistance will worsen this considerably. Cultural Renaissance strongly recommended to preserve remaining sovereignty." % current_dependency
	elif current_sovereignty < 40:
		recommendation = "Your sovereignty is already compromised. Cultural Renaissance offers the best chance to rebuild genuine independence, though it requires patience."
	elif armed_analysis.time_to_liberation < cultural_analysis.time_to_liberation - 15:
		recommendation = "Armed resistance is significantly faster (%d vs %d turns), but will create lasting dependency. Choose based on whether speed or sovereignty is more important." % [armed_analysis.time_to_liberation, cultural_analysis.time_to_liberation]
	else:
		recommendation = "Both paths are viable. Cultural Renaissance preserves sovereignty (+%d) but takes longer. Armed resistance is faster but creates dependency (%d%% risk). Consider your long-term vision for the nation." % [cultural_analysis.sovereignty_impact, armed_analysis.dependency_risk]
	
	emit_signal("recommendation_generated", recommendation)
	return recommendation

func _update_recommendation(recommendation: String):
	if recommendation_label:
		recommendation_label.text = recommendation
		
		# Color based on content
		if "WARNING" in recommendation:
			recommendation_label.modulate = Color(0.9, 0.3, 0.3)
		elif "strongly recommended" in recommendation:
			recommendation_label.modulate = Color(0.3, 0.8, 0.9)
		else:
			recommendation_label.modulate = Color(0.9, 0.9, 0.9)

func _get_sovereignty_impact_color(impact: int) -> Color:
	if impact > 10:
		return Color(0.3, 0.8, 0.3)  # Green - positive
	elif impact > -10:
		return Color(0.9, 0.7, 0.2)  # Yellow - neutral
	elif impact > -30:
		return Color(0.9, 0.5, 0.2)  # Orange - negative
	else:
		return Color(0.9, 0.2, 0.2)  # Red - very negative

func _get_dependency_risk_color(risk: int) -> Color:
	if risk < 30:
		return RISK_LEVEL_COLORS.low
	elif risk < 50:
		return RISK_LEVEL_COLORS.moderate
	elif risk < 70:
		return RISK_LEVEL_COLORS.high
	else:
		return RISK_LEVEL_COLORS.critical

func get_visualization_state() -> Dictionary:
	return {
		"visible": visible,
		"last_recommendation": recommendation_label.text if recommendation_label else ""
	}

func restore_visualization_state(state: Dictionary):
	if state.has("visible"):
		visible = state.visible
	if state.has("last_recommendation") and recommendation_label:
		recommendation_label.text = state.last_recommendation
