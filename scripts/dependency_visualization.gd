extends Control

# Dependency Consequences Visualization System
# Displays visual indicators of military assistance impact
# Shows dependencies, consequences, and sovereignty changes

signal visualization_updated
signal consequence_highlighted(consequence)
signal warning_displayed(warning_type)

@onready var dependency_system = get_node_or_null("../DependencySystem")
@onready var foreign_assistance = get_node_or_null("../ForeignAssistance")

# UI References (will be created programmatically or connected in scene)
var dependency_chart: Control
var consequence_timeline: Control
var sovereignty_meter: ProgressBar
var warning_panel: Panel
var breakdown_container: VBoxContainer

# Visualization settings
const CHART_UPDATE_INTERVAL = 1.0
var chart_timer = 0.0

# Color scheme for different severity levels
const SEVERITY_COLORS = {
	"low": Color(0.3, 0.8, 0.3),      # Green
	"moderate": Color(0.9, 0.7, 0.2), # Yellow
	"major": Color(0.9, 0.5, 0.2),    # Orange
	"severe": Color(0.9, 0.2, 0.2),   # Red
	"critical": Color(0.7, 0.0, 0.0)  # Dark Red
}

# Dependency level colors
const DEPENDENCY_LEVEL_COLORS = {
	"low": Color(0.4, 0.8, 0.4),
	"moderate": Color(0.8, 0.8, 0.3),
	"high": Color(0.9, 0.5, 0.2),
	"critical": Color(0.9, 0.2, 0.2)
}

func _ready():
	_setup_ui()

func _setup_ui():
	# Create main container
	var main_container = VBoxContainer.new()
	main_container.name = "DependencyVisualizationContainer"
	main_container.anchor_right = 1.0
	main_container.anchor_bottom = 1.0
	add_child(main_container)
	
	# Title
	var title = Label.new()
	title.text = "Military Assistance Impact Analysis"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	main_container.add_child(title)
	
	# Sovereignty meter section
	_create_sovereignty_section(main_container)
	
	# Dependency breakdown section
	_create_dependency_breakdown_section(main_container)
	
	# Consequence timeline section
	_create_consequence_timeline_section(main_container)
	
	# Warning panel
	_create_warning_panel(main_container)

func _create_sovereignty_section(parent: VBoxContainer):
	var section = VBoxContainer.new()
	section.name = "SovereigntySection"
	parent.add_child(section)
	
	var label = Label.new()
	label.text = "National Sovereignty"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.add_child(label)
	
	sovereignty_meter = ProgressBar.new()
	sovereignty_meter.name = "SovereigntyMeter"
	sovereignty_meter.min_value = 0
	sovereignty_meter.max_value = 100
	sovereignty_meter.value = 100
	sovereignty_meter.show_percentage = true
	sovereignty_meter.custom_minimum_size = Vector2(400, 30)
	section.add_child(sovereignty_meter)
	
	# Impact breakdown label
	var breakdown_label = Label.new()
	breakdown_label.name = "SovereigntyBreakdownLabel"
	breakdown_label.text = "No sovereignty impacts"
	breakdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	breakdown_label.add_theme_font_size_override("font_size", 12)
	section.add_child(breakdown_label)

func _create_dependency_breakdown_section(parent: VBoxContainer):
	var section = VBoxContainer.new()
	section.name = "DependencyBreakdownSection"
	parent.add_child(section)
	
	var label = Label.new()
	label.text = "Dependency Analysis by Category"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.add_child(label)
	
	breakdown_container = VBoxContainer.new()
	breakdown_container.name = "BreakdownContainer"
	section.add_child(breakdown_container)

func _create_consequence_timeline_section(parent: VBoxContainer):
	var section = VBoxContainer.new()
	section.name = "ConsequenceTimelineSection"
	parent.add_child(section)
	
	var label = Label.new()
	label.text = "Consequence Timeline"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.add_child(label)
	
	consequence_timeline = VBoxContainer.new()
	consequence_timeline.name = "ConsequenceTimeline"
	section.add_child(consequence_timeline)

func _create_warning_panel(parent: VBoxContainer):
	warning_panel = Panel.new()
	warning_panel.name = "WarningPanel"
	warning_panel.custom_minimum_size = Vector2(400, 80)
	warning_panel.visible = false
	parent.add_child(warning_panel)
	
	var warning_label = Label.new()
	warning_label.name = "WarningLabel"
	warning_label.text = "Warning: Approaching critical dependency threshold!"
	warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	warning_label.anchor_right = 1.0
	warning_label.anchor_bottom = 1.0
	warning_panel.add_child(warning_label)

func update_visualization(game_state: Dictionary):
	if not dependency_system:
		dependency_system = get_node_or_null("../DependencySystem")
	
	if not foreign_assistance:
		foreign_assistance = get_node_or_null("../ForeignAssistance")
	
	_update_sovereignty_display(game_state)
	_update_dependency_breakdown(game_state)
	_update_consequence_timeline(game_state)
	_check_warnings(game_state)
	
	emit_signal("visualization_updated")

func _update_sovereignty_display(game_state: Dictionary):
	if not dependency_system or not sovereignty_meter:
		return
	
	var sovereignty = dependency_system.calculate_sovereignty_level(game_state)
	sovereignty_meter.value = sovereignty
	
	# Update color based on level
	var color = _get_sovereignty_color(sovereignty)
	sovereignty_meter.modulate = color
	
	# Update breakdown text
	var breakdown_label = sovereignty_meter.get_parent().get_node_or_null("SovereigntyBreakdownLabel")
	if breakdown_label:
		var breakdown = dependency_system.get_sovereignty_impact_breakdown(game_state)
		var text = "Impacts: "
		
		if breakdown.military_impact > 0:
			text += "Military -%d " % breakdown.military_impact
		if breakdown.economic_impact > 0:
			text += "Economic -%d " % breakdown.economic_impact
		if breakdown.political_impact > 0:
			text += "Political -%d " % breakdown.political_impact
		if breakdown.debt_impact > 0:
			text += "Debt -%d " % breakdown.debt_impact
		if breakdown.bases_impact > 0:
			text += "Bases -%d " % breakdown.bases_impact
		
		if breakdown.total_sovereignty_loss == 0:
			text = "No sovereignty impacts"
		
		breakdown_label.text = text

func _get_sovereignty_color(sovereignty: int) -> Color:
	if sovereignty >= 75:
		return Color(0.3, 0.8, 0.3)  # Green
	elif sovereignty >= 50:
		return Color(0.9, 0.7, 0.2)  # Yellow
	elif sovereignty >= 25:
		return Color(0.9, 0.5, 0.2)  # Orange
	else:
		return Color(0.9, 0.2, 0.2)  # Red

func _update_dependency_breakdown(game_state: Dictionary):
	if not dependency_system or not breakdown_container:
		return
	
	# Clear previous breakdown
	for child in breakdown_container.get_children():
		child.queue_free()
	
	# Get dependency breakdown by provider
	var breakdown = dependency_system.get_dependency_breakdown()
	
	# Overall dependency display
	var total_dep = dependency_system.get_total_dependency()
	var total_label = Label.new()
	total_label.text = "Total Dependency: %d%%" % total_dep
	total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var dep_level = _get_dependency_level_name(total_dep)
	total_label.modulate = DEPENDENCY_LEVEL_COLORS.get(dep_level, Color.WHITE)
	breakdown_container.add_child(total_label)
	
	# Per-provider breakdown
	for provider in breakdown.keys():
		var provider_data = breakdown[provider]
		var total_provider_dep = provider_data.military + provider_data.economic + provider_data.political
		
		if total_provider_dep > 0:
			var provider_container = HBoxContainer.new()
			breakdown_container.add_child(provider_container)
			
			var provider_label = Label.new()
			provider_label.text = "%s:" % provider
			provider_label.custom_minimum_size = Vector2(150, 20)
			provider_container.add_child(provider_label)
			
			# Military
			if provider_data.military > 0:
				var mil_bar = _create_mini_bar("Mil", provider_data.military)
				provider_container.add_child(mil_bar)
			
			# Economic
			if provider_data.economic > 0:
				var eco_bar = _create_mini_bar("Eco", provider_data.economic)
				provider_container.add_child(eco_bar)
			
			# Political
			if provider_data.political > 0:
				var pol_bar = _create_mini_bar("Pol", provider_data.political)
				provider_container.add_child(pol_bar)

func _create_mini_bar(label_text: String, value: int) -> VBoxContainer:
	var container = VBoxContainer.new()
	
	var label = Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", 10)
	container.add_child(label)
	
	var bar = ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = value
	bar.custom_minimum_size = Vector2(60, 15)
	bar.show_percentage = false
	container.add_child(bar)
	
	var value_label = Label.new()
	value_label.text = str(value)
	value_label.add_theme_font_size_override("font_size", 10)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(value_label)
	
	return container

func _update_consequence_timeline(game_state: Dictionary):
	if not dependency_system or not consequence_timeline:
		return
	
	# Clear previous timeline
	for child in consequence_timeline.get_children():
		child.queue_free()
	
	var timeline = dependency_system.get_consequence_timeline()
	
	# Show active consequences
	if timeline.active_consequences.size() > 0:
		var active_label = Label.new()
		active_label.text = "Active Consequences:"
		active_label.add_theme_font_size_override("font_size", 14)
		consequence_timeline.add_child(active_label)
		
		for consequence in timeline.active_consequences:
			var cons_item = _create_consequence_item(consequence, true)
			consequence_timeline.add_child(cons_item)
	
	# Show future consequences
	if timeline.future_consequences.size() > 0:
		var future_label = Label.new()
		future_label.text = "Approaching Consequences:"
		future_label.add_theme_font_size_override("font_size", 14)
		consequence_timeline.add_child(future_label)
		
		for consequence in timeline.future_consequences:
			var cons_item = _create_future_consequence_item(consequence)
			consequence_timeline.add_child(cons_item)

func _create_consequence_item(consequence: Dictionary, is_active: bool) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(380, 60)
	
	var severity = consequence.get("severity", "moderate")
	panel.modulate = SEVERITY_COLORS.get(severity, Color.WHITE)
	
	var vbox = VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.offset_left = 5
	vbox.offset_top = 5
	vbox.offset_right = -5
	vbox.offset_bottom = -5
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = consequence.get("type", "Unknown").replace("_", " ").capitalize()
	title.add_theme_font_size_override("font_size", 12)
	vbox.add_child(title)
	
	var desc = Label.new()
	desc.text = consequence.get("description", "")
	desc.add_theme_font_size_override("font_size", 10)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)
	
	return panel

func _create_future_consequence_item(consequence: Dictionary) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(380, 50)
	panel.modulate = Color(0.8, 0.8, 0.5)
	
	var vbox = VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.offset_left = 5
	vbox.offset_top = 5
	vbox.offset_right = -5
	vbox.offset_bottom = -5
	panel.add_child(vbox)
	
	var title = Label.new()
	title.text = consequence.get("type", "Unknown").replace("_", " ").capitalize()
	title.add_theme_font_size_override("font_size", 12)
	vbox.add_child(title)
	
	var eta = Label.new()
	eta.text = "Estimated in ~%d turns" % consequence.get("turns_until", 0)
	eta.add_theme_font_size_override("font_size", 10)
	vbox.add_child(eta)
	
	return panel

func _check_warnings(game_state: Dictionary):
	if not dependency_system or not warning_panel:
		return
	
	var warnings = dependency_system.get_dependency_warnings()
	
	if warnings.approaching_threshold and warnings.distance_to_next < 10:
		_show_warning("Approaching %s dependency threshold! (%d points away)" % 
			[warnings.threshold_name, warnings.distance_to_next])
	elif warnings.risk_level == "critical":
		_show_warning("CRITICAL: Dependency at critical levels! Sovereignty severely compromised.")
	else:
		warning_panel.visible = false

func _show_warning(message: String):
	if not warning_panel:
		return
	
	var warning_label = warning_panel.get_node_or_null("WarningLabel")
	if warning_label:
		warning_label.text = message
	
	warning_panel.visible = true
	warning_panel.modulate = Color(1.0, 0.3, 0.3)
	
	emit_signal("warning_displayed", message)

func _get_dependency_level_name(total_dep: int) -> String:
	if total_dep >= 85:
		return "critical"
	elif total_dep >= 70:
		return "high"
	elif total_dep >= 50:
		return "moderate"
	else:
		return "low"

func visualize_aid_decision(package_id: String, provider_id: String, game_state: Dictionary) -> Dictionary:
	"""Preview what accepting this aid package would do to dependencies"""
	if not dependency_system:
		return {}
	
	# Create a temporary simulation
	var preview = {
		"current_sovereignty": dependency_system.sovereignty_level,
		"projected_sovereignty": 0,
		"current_total_dependency": dependency_system.get_total_dependency(),
		"projected_total_dependency": 0,
		"new_consequences": [],
		"recommendation": ""
	}
	
	# Simulate accepting the aid
	var agreement = dependency_system.create_aid_agreement(provider_id, package_id)
	if agreement.is_empty():
		return preview
	
	# Calculate projected impacts
	var costs = agreement.costs
	var projected_mil_dep = dependency_system.dependency_levels.military + costs.get("military_dependency", 0)
	var projected_eco_dep = dependency_system.dependency_levels.economic + costs.get("economic_dependency", 0)
	var projected_pol_dep = dependency_system.dependency_levels.political + costs.get("political_dependency", 0)
	
	preview.projected_total_dependency = min(100, projected_mil_dep + projected_eco_dep + projected_pol_dep)
	preview.projected_sovereignty = dependency_system.sovereignty_level + costs.get("sovereignty", 0)
	
	# Check for new consequences this would trigger
	var temp_state = game_state.duplicate()
	temp_state.military_dependency = projected_mil_dep
	temp_state.economic_dependency = projected_eco_dep
	temp_state.political_dependency = projected_pol_dep
	
	var consequences = dependency_system.calculate_consequences(temp_state)
	preview.new_consequences = consequences
	
	# Generate recommendation
	if preview.projected_total_dependency >= 85:
		preview.recommendation = "CRITICAL RISK: This will severely compromise sovereignty"
	elif preview.projected_total_dependency >= 70:
		preview.recommendation = "HIGH RISK: Significant long-term dependency likely"
	elif preview.projected_total_dependency >= 50:
		preview.recommendation = "MODERATE RISK: Will increase dependency substantially"
	else:
		preview.recommendation = "LOW RISK: Manageable dependency increase"
	
	return preview

func show_aid_decision_preview(package_id: String, provider_id: String, game_state: Dictionary):
	"""Display a visual preview of aid package impact"""
	var preview = visualize_aid_decision(package_id, provider_id, game_state)
	
	if preview.is_empty():
		return
	
	# Create preview panel
	var preview_panel = Panel.new()
	preview_panel.name = "AidDecisionPreview"
	preview_panel.custom_minimum_size = Vector2(400, 300)
	preview_panel.position = Vector2(100, 100)
	add_child(preview_panel)
	
	var vbox = VBoxContainer.new()
	vbox.anchor_right = 1.0
	vbox.anchor_bottom = 1.0
	vbox.offset_left = 10
	vbox.offset_top = 10
	vbox.offset_right = -10
	vbox.offset_bottom = -10
	preview_panel.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "Aid Package Impact Preview"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	vbox.add_child(title)
	
	# Sovereignty comparison
	var sov_label = Label.new()
	sov_label.text = "Sovereignty: %d → %d" % [preview.current_sovereignty, preview.projected_sovereignty]
	vbox.add_child(sov_label)
	
	# Dependency comparison
	var dep_label = Label.new()
	dep_label.text = "Total Dependency: %d%% → %d%%" % [preview.current_total_dependency, preview.projected_total_dependency]
	vbox.add_child(dep_label)
	
	# New consequences
	if preview.new_consequences.size() > 0:
		var cons_label = Label.new()
		cons_label.text = "New Consequences:"
		vbox.add_child(cons_label)
		
		for consequence in preview.new_consequences:
			var cons_item = Label.new()
			cons_item.text = "• " + consequence.description
			cons_item.add_theme_font_size_override("font_size", 10)
			vbox.add_child(cons_item)
	
	# Recommendation
	var rec_label = Label.new()
	rec_label.text = preview.recommendation
	rec_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rec_label.add_theme_font_size_override("font_size", 12)
	
	# Color based on risk
	if "CRITICAL" in preview.recommendation:
		rec_label.modulate = Color(0.9, 0.2, 0.2)
	elif "HIGH" in preview.recommendation:
		rec_label.modulate = Color(0.9, 0.5, 0.2)
	elif "MODERATE" in preview.recommendation:
		rec_label.modulate = Color(0.9, 0.7, 0.2)
	else:
		rec_label.modulate = Color(0.3, 0.8, 0.3)
	
	vbox.add_child(rec_label)
	
	# Close button
	var close_btn = Button.new()
	close_btn.text = "Close"
	close_btn.pressed.connect(func(): preview_panel.queue_free())
	vbox.add_child(close_btn)

func get_visualization_state() -> Dictionary:
	return {
		"warnings_visible": warning_panel.visible if warning_panel else false
	}

func restore_visualization_state(state: Dictionary):
	if state.has("warnings_visible") and warning_panel:
		warning_panel.visible = state.warnings_visible
