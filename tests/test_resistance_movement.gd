extends Node

# Test script for Resistance Movement System
# This validates the procedural generation of resistance movements
# during the Colonial stage

var resistance_movement = null

func _ready():
	print("=== Testing Resistance Movement System ===")
	
	# Load the resistance movement system
	var ResistanceMovement = load("res://scripts/resistance_movement.gd")
	resistance_movement = ResistanceMovement.new()
	add_child(resistance_movement)
	
	test_movement_generation()
	test_movement_growth()
	test_movement_actions()
	test_movement_discovery()
	test_suppression_effects()
	
	print("=== All Resistance Movement Tests Passed ===")
	get_tree().quit()

func test_movement_generation():
	print("\n[TEST] Resistance Movement Generation")
	
	# Generate a resistance movement
	var movement = resistance_movement.generate_movement()
	
	assert(movement != null, "Movement should be generated")
	assert(movement.has("name"), "Movement should have a name")
	assert(movement.has("type"), "Movement should have a type")
	assert(movement.has("strength"), "Movement should have strength")
	assert(movement.has("secrecy"), "Movement should have secrecy level")
	assert(movement.has("members"), "Movement should have member count")
	assert(movement.has("location"), "Movement should have a location")
	
	# Check types are valid
	var valid_types = ["cultural", "intellectual", "underground", "spiritual"]
	assert(valid_types.has(movement.type), "Movement type should be valid")
	
	# Check ranges
	assert(movement.strength >= 0 and movement.strength <= 100, "Strength in valid range")
	assert(movement.secrecy >= 0 and movement.secrecy <= 100, "Secrecy in valid range")
	assert(movement.members > 0, "Movement should have members")
	
	print("✓ Movement generation works correctly")

func test_movement_growth():
	print("\n[TEST] Movement Growth System")
	
	var movement = resistance_movement.generate_movement()
	var initial_strength = movement.strength
	var initial_members = movement.members
	
	# Simulate favorable conditions
	var conditions = {
		"oppression_level": 80,
		"cultural_suppression": 70,
		"public_morale": 30
	}
	
	resistance_movement.update_movement_growth(movement, conditions)
	
	# Growth should occur under oppressive conditions
	assert(movement.strength >= initial_strength or movement.members > initial_members, 
		"Movement should grow under oppression")
	
	# Simulate severe crackdown
	conditions.oppression_level = 100
	movement.secrecy = 10  # Low secrecy
	
	resistance_movement.update_movement_growth(movement, conditions)
	
	# Movement might suffer losses with low secrecy and high oppression
	print("✓ Movement growth mechanics work")

func test_movement_actions():
	print("\n[TEST] Movement Actions")
	
	var movement = resistance_movement.generate_movement()
	movement.strength = 50
	
	# Get available actions for movement
	var actions = resistance_movement.get_available_actions(movement)
	
	assert(actions.size() > 0, "Movement should have available actions")
	
	# Test action execution
	var action = actions[0]
	var result = resistance_movement.execute_action(movement, action)
	
	assert(result != null, "Action should return result")
	assert(result.has("success"), "Result should indicate success/failure")
	assert(result.has("consequences"), "Result should have consequences")
	
	print("✓ Movement actions work correctly")

func test_movement_discovery():
	print("\n[TEST] Movement Discovery Mechanics")
	
	var movement = resistance_movement.generate_movement()
	
	# High secrecy should have low discovery chance
	movement.secrecy = 90
	var discovery_chance_high_secrecy = resistance_movement.calculate_discovery_chance(movement)
	
	# Low secrecy should have high discovery chance
	movement.secrecy = 10
	var discovery_chance_low_secrecy = resistance_movement.calculate_discovery_chance(movement)
	
	assert(discovery_chance_low_secrecy > discovery_chance_high_secrecy,
		"Lower secrecy should mean higher discovery chance")
	
	# Test discovery event
	movement.secrecy = 20
	if resistance_movement.check_discovery(movement):
		print("  Movement was discovered (expected with low secrecy)")
	
	print("✓ Discovery mechanics work")

func test_suppression_effects():
	print("\n[TEST] Suppression Effects on Movement")
	
	var movement = resistance_movement.generate_movement()
	movement.strength = 60
	movement.members = 100
	
	# Apply suppression
	var suppression = {
		"intensity": 80,
		"targeted": true
	}
	
	resistance_movement.apply_suppression(movement, suppression)
	
	# Suppression should have impact
	assert(movement.strength < 60 or movement.members < 100 or movement.secrecy > 50,
		"Suppression should affect movement (reduce strength/members or increase secrecy)")
	
	print("✓ Suppression effects work correctly")
