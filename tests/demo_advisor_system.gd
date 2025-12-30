extends SceneTree

# Demonstration of Historical Figure Advisor System
# Shows how advisors provide contextual guidance based on game state

func _init():
	print("=".repeat(70))
	print("HISTORICAL FIGURE ADVISOR SYSTEM DEMONSTRATION")
	print("=".repeat(70))
	print()
	
	var advisor_system = Node.new()
	advisor_system.set_script(load("res://scripts/advisor_system.gd"))
	advisor_system._ready()
	
	# Show available advisor archetypes
	print("Available Advisor Archetypes:")
	print("-".repeat(70))
	
	var archetypes = ["poet", "philosopher", "revolutionary", "educator", "artist", "diplomat"]
	for archetype in archetypes:
		print("\n%s:" % archetype.capitalize())
		print("  Personality: Varies by individual")
		print("  Example focus areas: cultural, strategic, tactical")
		print("  Provides: Contextual advice based on game state")
	
	print("\n" + "=".repeat(70))
	print("CONTEXTUAL GUIDANCE DEMONSTRATION")
	print("=".repeat(70))
	print()
	
	# Add diverse advisors
	advisor_system.register_advisor("eloquent_poet", {
		"name": "Wise Poet",
		"archetype": "poet"
	})
	advisor_system.register_advisor("strategic_philosopher", {
		"name": "Deep Thinker",
		"archetype": "philosopher"
	})
	advisor_system.register_advisor("bold_revolutionary", {
		"name": "Freedom Fighter",
		"archetype": "revolutionary"
	})
	advisor_system.register_advisor("patient_educator", {
		"name": "Teacher of Nations",
		"archetype": "educator"
	})
	
	print("Active Advisors:")
	for advisor_id in advisor_system.active_advisors:
		var advisor = advisor_system.active_advisors[advisor_id]
		print("  • %s (%s)" % [advisor.name, advisor.archetype.capitalize()])
	print()
	
	# Scenario 1: Genesis Stage - Building Culture
	print("=".repeat(70))
	print("SCENARIO 1: Genesis Stage - Developing Cultural Identity")
	print("=".repeat(70))
	print()
	
	var genesis_context = {
		"stage": 0,  # Genesis
		"cultural_development": 60,
		"spiritual_practices": 70,
		"social_cohesion": 75
	}
	
	var advice1 = advisor_system.request_specific_advice("eloquent_poet", "cultural_development", genesis_context)
	if advice1 and advice1.has("message"):
		print("Wise Poet advises:")
		print("  \"%s\"" % advice1.message)
		print()
	
	var advice2 = advisor_system.request_specific_advice("patient_educator", "education", genesis_context)
	if advice2 and advice2.has("message"):
		print("Teacher of Nations advises:")
		print("  \"%s\"" % advice2.message)
		print()
	
	# Scenario 2: Colonial Stage - Facing Suppression
	print("=".repeat(70))
	print("SCENARIO 2: Colonial Stage - Cultural Suppression Intensifies")
	print("=".repeat(70))
	print()
	
	var colonial_context = {
		"stage": 1,  # Colonial
		"cultural_suppression": 85,
		"morale": 35,
		"resistance_activity": 40
	}
	
	var advice3 = advisor_system.request_specific_advice("eloquent_poet", "suppression", colonial_context)
	if advice3 and advice3.has("message"):
		print("Wise Poet warns:")
		print("  \"%s\"" % advice3.message)
		print()
	
	var advice4 = advisor_system.request_specific_advice("strategic_philosopher", "morale", colonial_context)
	if advice4 and advice4.has("message"):
		print("Deep Thinker analyzes:")
		print("  \"%s\"" % advice4.message)
		print()
	
	# Scenario 3: Liberation Stage - Critical Decision
	print("=".repeat(70))
	print("SCENARIO 3: Liberation Stage - Foreign Aid Offered")
	print("=".repeat(70))
	print()
	
	var liberation_context = {
		"stage": 2,  # Liberation
		"decision": "foreign_military_aid",
		"sovereignty_risk": 70,
		"military_benefit": 85,
		"current_strength": 45
	}
	
	var advice5 = advisor_system.request_specific_advice("bold_revolutionary", "military_action", liberation_context)
	if advice5 and advice5.has("message"):
		print("Freedom Fighter urges:")
		print("  \"%s\"" % advice5.message)
		print()
	
	var advice6 = advisor_system.request_specific_advice("strategic_philosopher", "sovereignty_vs_aid", liberation_context)
	if advice6 and advice6.has("message"):
		print("Deep Thinker warns:")
		print("  \"%s\"" % advice6.message)
		print()
	
	# Show opinion tracking
	print("=".repeat(70))
	print("ADVISOR OPINIONS & RELATIONSHIP TRACKING")
	print("=".repeat(70))
	print()
	
	# Simulate player making decisions that affect opinions
	print("Simulating player decisions affecting advisor opinions...")
	print()
	
	# Decision 1: Preserve traditional practices (Poet approves)
	advisor_system._update_advisor_opinion("eloquent_poet", {"cultural_preservation": 80})
	var poet_opinion = advisor_system.get_advisor_opinion("eloquent_poet")
	print("Decision: Prioritized cultural preservation")
	print("  Wise Poet: %s" % [
		_get_opinion_text(poet_opinion.get("opinion", 50))
	])
	
	# Decision 2: Accept foreign military aid (Philosopher concerned)
	advisor_system._update_advisor_opinion("strategic_philosopher", {"foreign_dependency": 70})
	var phil_opinion = advisor_system.get_advisor_opinion("strategic_philosopher")
	print("\nDecision: Accepted foreign military aid")
	print("  Deep Thinker: %s" % [
		_get_opinion_text(phil_opinion.get("opinion", 50))
	])
	
	# Decision 3: Launch aggressive resistance (Revolutionary supports)
	advisor_system._update_advisor_opinion("bold_revolutionary", {"military_action": 85})
	var rev_opinion = advisor_system.get_advisor_opinion("bold_revolutionary")
	print("\nDecision: Launched active resistance campaign")
	print("  Freedom Fighter: %s" % [
		_get_opinion_text(rev_opinion.get("opinion", 50))
	])
	
	print("\n" + "=".repeat(70))
	print("GUIDANCE SUMMARY")
	print("=".repeat(70))
	print()
	
	var summary = advisor_system.get_contextual_guidance_summary()
	print(summary)
	
	print("=".repeat(70))
	print("CONCLUSION")
	print("=".repeat(70))
	print()
	print("The Advisor System provides:")
	print("1. Contextual guidance based on current game state")
	print("2. Diverse perspectives from different advisor archetypes")
	print("3. Dynamic opinions that evolve with player choices")
	print("4. Narrative depth through historical figure commentary")
	print("5. Strategic hints without breaking immersion")
	print()
	print("Result: Players receive guidance that feels organic to the")
	print("game world while helping them make informed decisions.")
	print()
	print("=".repeat(70))
	
	advisor_system.free()
	quit()

func _get_opinion_text(opinion: float) -> String:
	if opinion >= 80:
		return "Strongly supportive"
	elif opinion >= 60:
		return "Supportive"
	elif opinion >= 40:
		return "Neutral"
	elif opinion >= 20:
		return "Critical"
	else:
		return "Strongly opposed"
