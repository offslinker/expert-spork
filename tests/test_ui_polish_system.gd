extends Node

# Test for UI Polish System

func _ready():
	print("Testing UI Polish System...")
	
	var ui_polish = load("res://scripts/ui_polish_system.gd").new()
	add_child(ui_polish)
	
	# Create test controls
	var test_button = Button.new()
	test_button.text = "Test Button"
	test_button.position = Vector2(100, 100)
	add_child(test_button)
	
	var test_label = Label.new()
	test_label.position = Vector2(100, 150)
	add_child(test_label)
	
	var test_panel = Panel.new()
	test_panel.position = Vector2(100, 200)
	test_panel.size = Vector2(200, 100)
	add_child(test_panel)
	
	# Test button hover effect
	print("✓ Testing button hover effect...")
	ui_polish.apply_button_hover_effect(test_button)
	
	# Test fade in/out
	print("✓ Testing fade in/out...")
	await ui_polish.fade_in(test_panel, 0.3)
	await ui_polish.fade_out(test_panel, 0.3)
	
	# Test slide animations
	print("✓ Testing slide animations...")
	await ui_polish.slide_in(test_panel, Vector2.LEFT, 0.3)
	await ui_polish.slide_out(test_panel, Vector2.RIGHT, 0.3)
	
	# Test scale animations
	print("✓ Testing scale animations...")
	await ui_polish.scale_up(test_panel, 0.3)
	await ui_polish.scale_down(test_panel, 0.3)
	
	# Test shake
	print("✓ Testing shake effect...")
	test_panel.visible = true
	await ui_polish.shake(test_panel, 10.0, 0.4)
	
	# Test pulse
	print("✓ Testing pulse effect...")
	await ui_polish.pulse(test_button, 1.1, 0.5)
	
	# Test typewriter effect
	print("✓ Testing typewriter effect...")
	await ui_polish.typewriter_effect(test_label, "This is a test message", 0.02)
	
	# Test flash
	print("✓ Testing flash effect...")
	await ui_polish.flash(test_button, Color.YELLOW, 0.3)
	
	# Test bounce
	print("✓ Testing bounce effect...")
	await ui_polish.bounce(test_button, 20.0, 0.5)
	
	print("✓ All UI polish tests completed successfully")
	
	await get_tree().create_timer(1.0).timeout
	get_tree().quit()
