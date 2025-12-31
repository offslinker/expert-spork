extends GutTest

## Tests for Conventional Warfare Impossibility System

var warfare_system

func before_each():
	warfare_system = load("res://scripts/conventional_warfare.gd").new()
	add_child_autofree(warfare_system)

func test_conventional_battle_always_fails():
	var location = Vector2i(5, 5)
	var player_forces = 100
	
	var result = warfare_system.attempt_conventional_battle(location, player_forces)
	
	# Should always result in defeat or heavy losses
	assert_true(
		result.outcome in [
			warfare_system.BattleOutcome.PLAYER_ANNIHILATION,
			warfare_system.BattleOutcome.EMPIRE_MAJOR_VICTORY,
			warfare_system.BattleOutcome.EMPIRE_MINOR_VICTORY
		],
		"Conventional battle should result in defeat"
	)
	
	# Casualties should be very high
	assert_true(result.casualties_percent >= 30.0, "Should have high casualties")
	
	# Strength ratio should be very unfavorable
	assert_true(result.strength_ratio < 0.2, "Player should be vastly outnumbered")

func test_empire_overwhelming_superiority():
	var superiority = warfare_system.get_empire_military_superiority_ratio()
	
	# Empire should be at least 10x stronger
	assert_true(superiority >= 10.0, "Empire should have overwhelming superiority")

func test_conventional_warfare_not_viable():
	var is_viable = warfare_system.is_conventional_warfare_viable()
	
	assert_false(is_viable, "Conventional warfare should never be viable")

func test_guerrilla_warfare_viable():
	var viability = warfare_system.get_guerrilla_viability()
	
	assert_true(viability > 50.0, "Guerrilla warfare should be viable")
	assert_true(viability <= 100.0, "Viability should be capped at 100")

func test_guerrilla_engagement_better_odds():
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	# Test multiple guerrilla engagements
	var success_count = 0
	var total_tests = 50  # Increased for better statistical reliability
	
	for i in range(total_tests):
		var result = warfare_system.attempt_guerrilla_engagement(location, player_forces, "ambush")
		
		# Guerrilla should have better outcomes than conventional
		if result.outcome in [warfare_system.BattleOutcome.PLAYER_VICTORY, warfare_system.BattleOutcome.STALEMATE]:
			success_count += 1
		
		# Casualties should be lower than conventional
		assert_true(result.casualties_percent < 70.0, "Guerrilla should have lower casualties")
	
	# Should have some successes with guerrilla tactics (at least 1 in 50 attempts)
	assert_true(success_count > 0, "Guerrilla tactics should achieve some successes")

func test_guerrilla_tactics_bonuses():
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	# Different tactics should affect outcome
	var ambush_result = warfare_system.attempt_guerrilla_engagement(location, player_forces, "ambush")
	var night_raid_result = warfare_system.attempt_guerrilla_engagement(location, player_forces, "night_raid")
	
	# Both should be better than conventional
	assert_true(ambush_result.casualties_percent < 80.0, "Ambush should have moderate casualties")
	assert_true(night_raid_result.casualties_percent < 80.0, "Night raid should have moderate casualties")

func test_warning_system():
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	var warning = warfare_system.should_warn_about_conventional_battle(player_forces, location)
	
	assert_true(warning.should_warn, "Should warn about conventional battle")
	assert_eq(warning.warning_level, "CRITICAL", "Warning level should be critical")
	assert_true(warning.strength_ratio < 1.0, "Should show unfavorable ratio")
	assert_true(warning.estimated_casualties_percent > 50.0, "Should estimate high casualties")

func test_tactical_recommendations():
	var recommendations = warfare_system.get_tactical_recommendations(Vector2i(0, 0))
	
	assert_true(recommendations.size() > 0, "Should provide tactical recommendations")
	
	# Check for specific advice
	var has_guerrilla_advice = false
	for rec in recommendations:
		if "guerrilla" in rec.to_lower() or "ambush" in rec.to_lower() or "hit-and-run" in rec.to_lower():
			has_guerrilla_advice = true
			break
	
	assert_true(has_guerrilla_advice, "Should recommend guerrilla tactics")

func test_empire_strength_calculation():
	var empire_forces = 100
	var empire_strength = warfare_system._calculate_empire_conventional_strength(empire_forces)
	
	# Empire should have massive multiplier
	assert_true(empire_strength > empire_forces * 10.0, "Empire should have significant strength multiplier")

func test_player_conventional_weakness():
	var player_forces = 100
	var player_strength = warfare_system._calculate_player_conventional_strength(player_forces)
	
	# Player conventional strength should be weak
	assert_true(player_strength < player_forces * 2.0, "Player conventional strength should be limited")

func test_player_guerrilla_strength():
	var player_forces = 50
	var player_strength = warfare_system._calculate_player_guerrilla_strength(player_forces, "ambush")
	
	# Player should be much stronger in guerrilla warfare
	var conventional_strength = warfare_system._calculate_player_conventional_strength(player_forces)
	assert_true(player_strength > conventional_strength, "Guerrilla strength should exceed conventional")

func test_empire_counter_guerrilla_weakness():
	var empire_forces = 100
	var conventional_strength = warfare_system._calculate_empire_conventional_strength(empire_forces)
	var counter_guerrilla_strength = warfare_system._calculate_empire_counter_guerrilla_strength(empire_forces)
	
	# Empire should be weaker at counter-guerrilla
	assert_true(counter_guerrilla_strength < conventional_strength, "Empire should be weaker at counter-guerrilla")

func test_conventional_battle_signals():
	watch_signals(warfare_system)
	
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	warfare_system.attempt_conventional_battle(location, player_forces)
	
	assert_signal_emitted(warfare_system, "conventional_battle_attempted", "Should emit battle attempted signal")
	assert_signal_emitted(warfare_system, "overwhelming_force_encountered", "Should emit overwhelming force signal")
	assert_signal_emitted(warfare_system, "tactical_retreat_required", "Should emit tactical retreat signal")

func test_guerrilla_victory_signal():
	watch_signals(warfare_system)
	
	var location = Vector2i(5, 5)
	var player_forces = 100
	
	# Try multiple times as there's randomness
	for i in range(20):
		warfare_system.attempt_guerrilla_engagement(location, player_forces, "night_raid")
	
	# Should eventually emit advantage signal
	var emit_count = get_signal_emit_count(warfare_system, "guerrilla_advantage_gained")
	assert_gt(emit_count, 0, "Should emit advantage signal on victories")

func test_battle_result_structure():
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	var result = warfare_system.attempt_conventional_battle(location, player_forces)
	
	# Check result has required fields
	assert_has(result, "outcome", "Result should have outcome")
	assert_has(result, "casualties", "Result should have casualties")
	assert_has(result, "description", "Result should have description")
	assert_has(result, "strength_ratio", "Result should have strength ratio")
	assert_has(result, "morale_impact", "Result should have morale impact")

func test_guerrilla_result_structure():
	var location = Vector2i(5, 5)
	var player_forces = 50
	
	var result = warfare_system.attempt_guerrilla_engagement(location, player_forces, "ambush")
	
	# Check result has required fields
	assert_has(result, "outcome", "Result should have outcome")
	assert_has(result, "player_casualties", "Result should have player casualties")
	assert_has(result, "empire_casualties", "Result should have empire casualties")
	assert_has(result, "tactic", "Result should have tactic")
	assert_has(result, "engagement_type", "Result should have engagement type")

func test_multiple_conventional_battles_all_fail():
	var location = Vector2i(5, 5)
	var failures = 0
	
	for i in range(10):
		var result = warfare_system.attempt_conventional_battle(location, 50 + i * 10)
		
		# None should be victories
		if result.outcome != warfare_system.BattleOutcome.PLAYER_VICTORY:
			failures += 1
	
	assert_eq(failures, 10, "All conventional battles should fail")

func test_can_attempt_conventional_battle():
	# Players can technically try, even though it will fail
	assert_true(warfare_system.can_attempt_conventional_battle(), "Should allow attempt (even though futile)")

func test_empire_reinforcement_capacity():
	# Empire should have strong reinforcement capacity
	assert_true(warfare_system.empire_reinforcement_capacity > 0, "Empire should have reinforcement capacity")

func test_strength_multipliers():
	# Test that multipliers are configured correctly
	assert_true(warfare_system.EMPIRE_BASE_STRENGTH_MULTIPLIER >= 5.0, "Empire base multiplier should be significant")
	assert_true(warfare_system.PLAYER_GUERRILLA_BONUS >= 2.0, "Player should have guerrilla bonus")
