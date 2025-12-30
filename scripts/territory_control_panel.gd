extends Control

## Territory Control Display Panel
## Shows population loyalty and cultural alignment for territories

@onready var territory_list = $VBoxContainer/ScrollContainer/TerritoryList
@onready var summary_label = $VBoxContainer/SummaryPanel/SummaryLabel
@onready var toggle_button = $VBoxContainer/HeaderPanel/ToggleButton

var territory_control
var is_visible: bool = false
var selected_territory: Vector2i = Vector2i(-1, -1)

func _ready():
	hide()
	
	await get_tree().process_frame
	territory_control = get_node_or_null("../TerritoryControl")
	
	if territory_control:
		territory_control.territory_loyalty_changed.connect(_on_territory_loyalty_changed)
		territory_control.territory_alignment_shifted.connect(_on_territory_alignment_shifted)
		territory_control.territory_lost.connect(_on_territory_lost)
		territory_control.territory_reclaimed.connect(_on_territory_reclaimed)
		territory_control.loyalty_crisis.connect(_on_loyalty_crisis)
	
	if toggle_button:
		toggle_button.pressed.connect(_on_toggle_pressed)
	
	# Update every few seconds
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 2.0
	timer.timeout.connect(_update_display)
	timer.start()

func _on_toggle_pressed():
	is_visible = !is_visible
	if is_visible:
		show()
		_update_display()
	else:
		hide()

func _update_display():
	if not territory_control or not is_visible:
		return
	
	_update_summary()
	_update_territory_list()

func _update_summary():
	if not summary_label or not territory_control:
		return
	
	var summary = territory_control.get_loyalty_summary()
	
	var text = "TERRITORY SUMMARY\n"
	text += "═══════════════════\n"
	text += "Total: %d territories\n" % summary.total_territories
	text += "Population: %d\n\n" % summary.total_population
	text += "Native: %d (%.1f%%)\n" % [
		summary.native_territories,
		(summary.native_territories * 100.0 / max(summary.total_territories, 1))
	]
	text += "Mixed: %d (%.1f%%)\n" % [
		summary.mixed_territories,
		(summary.mixed_territories * 100.0 / max(summary.total_territories, 1))
	]
	text += "Contested: %d (%.1f%%)\n" % [
		summary.contested_territories,
		(summary.contested_territories * 100.0 / max(summary.total_territories, 1))
	]
	text += "Colonial: %d (%.1f%%)" % [
		summary.colonial_territories,
		(summary.colonial_territories * 100.0 / max(summary.total_territories, 1))
	]
	
	summary_label.text = text

func _update_territory_list():
	if not territory_list or not territory_control:
		return
	
	# Clear existing items
	for child in territory_list.get_children():
		child.queue_free()
	
	# Add territory items
	var territories = territory_control.get_all_territories()
	territories.sort_custom(func(a, b): return a.native_loyalty > b.native_loyalty)
	
	for territory in territories:
		var item = _create_territory_item(territory)
		territory_list.add_child(item)

func _create_territory_item(territory) -> PanelContainer:
	var panel = PanelContainer.new()
	var vbox = VBoxContainer.new()
	panel.add_child(vbox)
	
	# Header with position
	var header = Label.new()
	header.text = "Territory [%d, %d]" % [territory.position.x, territory.position.y]
	header.add_theme_font_size_override("font_size", 14)
	vbox.add_child(header)
	
	# Alignment indicator
	var alignment_label = Label.new()
	var alignment_text = _get_alignment_text(territory.cultural_alignment)
	var alignment_color = territory_control.get_territory_color(territory)
	alignment_label.text = "Status: %s" % alignment_text
	alignment_label.add_theme_color_override("font_color", alignment_color)
	vbox.add_child(alignment_label)
	
	# Loyalty bars
	var native_bar = _create_loyalty_bar("Native Loyalty", territory.native_loyalty, Color.GREEN)
	vbox.add_child(native_bar)
	
	var colonial_bar = _create_loyalty_bar("Colonial Loyalty", territory.colonial_loyalty, Color.RED)
	vbox.add_child(colonial_bar)
	
	# Additional info
	var info_label = Label.new()
	info_label.text = "Pop: %d | Happiness: %.0f%% | Resistance: %.0f%%" % [
		territory.population,
		territory.happiness,
		territory.resistance_activity
	]
	info_label.add_theme_font_size_override("font_size", 10)
	vbox.add_child(info_label)
	
	# Separator
	var separator = HSeparator.new()
	vbox.add_child(separator)
	
	return panel

func _create_loyalty_bar(label_text: String, value: float, color: Color) -> HBoxContainer:
	var hbox = HBoxContainer.new()
	
	var label = Label.new()
	label.text = label_text + ":"
	label.custom_minimum_size = Vector2(120, 0)
	hbox.add_child(label)
	
	var progress = ProgressBar.new()
	progress.custom_minimum_size = Vector2(150, 20)
	progress.max_value = 100.0
	progress.value = value
	progress.show_percentage = true
	
	# Color the progress bar
	var style = StyleBoxFlat.new()
	style.bg_color = color
	progress.add_theme_stylebox_override("fill", style)
	
	hbox.add_child(progress)
	
	return hbox

func _get_alignment_text(alignment) -> String:
	match alignment:
		territory_control.CulturalAlignment.NATIVE:
			return "NATIVE"
		territory_control.CulturalAlignment.MIXED:
			return "MIXED"
		territory_control.CulturalAlignment.CONTESTED:
			return "CONTESTED"
		territory_control.CulturalAlignment.COLONIAL:
			return "COLONIAL"
	return "UNKNOWN"

func _on_territory_loyalty_changed(pos: Vector2i, loyalty_data: Dictionary):
	if is_visible:
		_update_display()

func _on_territory_alignment_shifted(pos: Vector2i, alignment: String):
	print("Territory %s shifted to %s alignment" % [pos, alignment])
	if is_visible:
		_update_display()

func _on_territory_lost(pos: Vector2i):
	print("Territory LOST: %s" % pos)
	# Could show a notification popup here

func _on_territory_reclaimed(pos: Vector2i):
	print("Territory RECLAIMED: %s" % pos)
	# Could show a notification popup here

func _on_loyalty_crisis(pos: Vector2i, loyalty: float):
	print("LOYALTY CRISIS at %s: %.1f%% native loyalty" % [pos, loyalty])
	# Could show a warning popup here

func show_territory_details(pos: Vector2i):
	selected_territory = pos
	var territory = territory_control.get_territory(pos)
	
	if not territory:
		return
	
	print("Territory Details for %s:" % pos)
	print("  Native Loyalty: %.1f%%" % territory.native_loyalty)
	print("  Colonial Loyalty: %.1f%%" % territory.colonial_loyalty)
	print("  Alignment: %s" % _get_alignment_text(territory.cultural_alignment))
	print("  Population: %d" % territory.population)
	print("  Happiness: %.1f%%" % territory.happiness)
	print("  Resistance: %.1f%%" % territory.resistance_activity)
	print("  Colonial Presence: %.1f%%" % territory.colonial_presence)
