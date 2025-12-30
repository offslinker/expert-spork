extends Node

# UI/UX Polish System - Ensures consistent, polished user experience

const ANIMATION_DURATION = 0.3
const HOVER_SCALE = 1.05
const PRESS_SCALE = 0.95

signal ui_animation_completed(element_name: String)

var animation_player: AnimationPlayer

func _ready():
	animation_player = AnimationPlayer.new()
	add_child(animation_player)

# Apply consistent hover effects to buttons
func apply_button_hover_effect(button: Button):
	if not button:
		return
	
	button.mouse_entered.connect(func():
		animate_button_hover(button, true)
	)
	
	button.mouse_exited.connect(func():
		animate_button_hover(button, false)
	)
	
	button.button_down.connect(func():
		animate_button_press(button, true)
	)
	
	button.button_up.connect(func():
		animate_button_press(button, false)
	)

func animate_button_hover(button: Button, hover: bool):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	if hover:
		tween.tween_property(button, "scale", Vector2(HOVER_SCALE, HOVER_SCALE), ANIMATION_DURATION)
		# Add subtle glow or color shift
		if button.has_theme_color_override("font_color"):
			var original_color = button.get_theme_color("font_color")
			var hover_color = original_color.lightened(0.2)
			tween.parallel().tween_property(button, "modulate", hover_color, ANIMATION_DURATION)
	else:
		tween.tween_property(button, "scale", Vector2.ONE, ANIMATION_DURATION)
		tween.parallel().tween_property(button, "modulate", Color.WHITE, ANIMATION_DURATION)

func animate_button_press(button: Button, pressed: bool):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	
	if pressed:
		tween.tween_property(button, "scale", Vector2(PRESS_SCALE, PRESS_SCALE), ANIMATION_DURATION * 0.5)
	else:
		tween.tween_property(button, "scale", Vector2.ONE, ANIMATION_DURATION * 0.5)

# Fade in animation for UI elements
func fade_in(control: Control, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	control.modulate.a = 0.0
	control.visible = true
	
	var tween = create_tween()
	tween.tween_property(control, "modulate:a", 1.0, duration)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Fade out animation for UI elements
func fade_out(control: Control, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	var tween = create_tween()
	tween.tween_property(control, "modulate:a", 0.0, duration)
	await tween.finished
	control.visible = false
	ui_animation_completed.emit(control.name)

# Slide in from direction
func slide_in(control: Control, direction: Vector2 = Vector2.LEFT, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	var original_pos = control.position
	var offset = direction * 100.0  # Slide from 100 pixels away
	
	control.position = original_pos + offset
	control.modulate.a = 0.0
	control.visible = true
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(control, "position", original_pos, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(control, "modulate:a", 1.0, duration)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Slide out to direction
func slide_out(control: Control, direction: Vector2 = Vector2.RIGHT, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	var offset = direction * 100.0
	var target_pos = control.position + offset
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(control, "position", target_pos, duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(control, "modulate:a", 0.0, duration)
	await tween.finished
	control.visible = false
	ui_animation_completed.emit(control.name)

# Scale up animation (useful for popups)
func scale_up(control: Control, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	control.scale = Vector2.ZERO
	control.modulate.a = 0.0
	control.visible = true
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(control, "scale", Vector2.ONE, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(control, "modulate:a", 1.0, duration)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Scale down animation
func scale_down(control: Control, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(control, "scale", Vector2.ZERO, duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_property(control, "modulate:a", 0.0, duration)
	await tween.finished
	control.visible = false
	ui_animation_completed.emit(control.name)

# Shake animation for error feedback
func shake(control: Control, intensity: float = 10.0, duration: float = 0.4):
	if not control:
		return
	
	var original_pos = control.position
	var shake_count = 8
	var shake_duration = duration / shake_count
	
	var tween = create_tween()
	for i in range(shake_count):
		var offset = Vector2(randf_range(-intensity, intensity), 0)
		tween.tween_property(control, "position", original_pos + offset, shake_duration)
	
	tween.tween_property(control, "position", original_pos, shake_duration)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Pulse animation for highlighting
func pulse(control: Control, scale_amount: float = 1.1, duration: float = 0.5):
	if not control:
		return
	
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(control, "scale", Vector2(scale_amount, scale_amount), duration * 0.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(control, "scale", Vector2.ONE, duration * 0.5).set_ease(Tween.EASE_IN)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Apply polish to all buttons in a container
func polish_all_buttons(container: Node):
	for child in container.get_children():
		if child is Button:
			apply_button_hover_effect(child)
		if child.get_child_count() > 0:
			polish_all_buttons(child)

# Smooth scroll animation
func smooth_scroll_to(scroll_container: ScrollContainer, target_position: float, duration: float = ANIMATION_DURATION):
	if not scroll_container:
		return
	
	var tween = create_tween()
	tween.tween_property(scroll_container, "scroll_vertical", target_position, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tween.finished

# Typewriter effect for text
func typewriter_effect(label: Label, text: String, char_delay: float = 0.05):
	if not label:
		return
	
	label.text = ""
	label.visible = true
	
	for i in range(text.length()):
		label.text = text.substr(0, i + 1)
		await get_tree().create_timer(char_delay).timeout
	
	ui_animation_completed.emit(label.name)

# Flash effect for notifications
func flash(control: Control, color: Color = Color.WHITE, duration: float = 0.3):
	if not control:
		return
	
	var original_modulate = control.modulate
	
	var tween = create_tween()
	tween.tween_property(control, "modulate", color, duration * 0.5)
	tween.tween_property(control, "modulate", original_modulate, duration * 0.5)
	await tween.finished
	ui_animation_completed.emit(control.name)

# Tooltip system
func show_tooltip(tooltip_label: Label, text: String, position: Vector2):
	if not tooltip_label:
		return
	
	tooltip_label.text = text
	tooltip_label.position = position
	await fade_in(tooltip_label, 0.2)

func hide_tooltip(tooltip_label: Label):
	if not tooltip_label:
		return
	
	await fade_out(tooltip_label, 0.2)

# Loading spinner animation
func animate_loading_spinner(control: Control, active: bool):
	if not control:
		return
	
	if active:
		var tween = create_tween()
		tween.set_loops()
		tween.tween_property(control, "rotation", TAU, 1.0).from(0.0)
	else:
		control.rotation = 0.0

# Progress bar smooth fill
func animate_progress_bar(progress_bar: ProgressBar, target_value: float, duration: float = 0.5):
	if not progress_bar:
		return
	
	var tween = create_tween()
	tween.tween_property(progress_bar, "value", target_value, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await tween.finished

# Color transition for UI elements
func transition_color(control: Control, target_color: Color, duration: float = ANIMATION_DURATION):
	if not control:
		return
	
	var tween = create_tween()
	tween.tween_property(control, "modulate", target_color, duration)
	await tween.finished

# Stagger animation for multiple elements
func stagger_fade_in(controls: Array, delay_between: float = 0.1):
	for i in range(controls.size()):
		var control = controls[i]
		if control is Control:
			fade_in(control)
			if i < controls.size() - 1:
				await get_tree().create_timer(delay_between).timeout

# Create bounce effect
func bounce(control: Control, height: float = 20.0, duration: float = 0.5):
	if not control:
		return
	
	var original_pos = control.position
	var tween = create_tween()
	
	tween.tween_property(control, "position:y", original_pos.y - height, duration * 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(control, "position:y", original_pos.y, duration * 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BOUNCE)
	await tween.finished
	ui_animation_completed.emit(control.name)
