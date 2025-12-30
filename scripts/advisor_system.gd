extends Node

# Historical Figure Advisor System
# Provides narrative-driven advice from Great People based on game context
# Advisors comment on player choices and suggest strategic directions

signal advisor_message_available(figure_id, message)
signal advisor_opinion_changed(figure_id, sentiment)
signal advisor_warning_issued(figure_id, warning)
signal advisor_encouragement_given(figure_id, encouragement)

# Advisor personality types
enum PersonalityType {
	PRAGMATIC,      # Focuses on practical outcomes
	IDEALISTIC,     # Emphasizes principles and values
	CAUTIOUS,       # Warns about risks
	BOLD,           # Encourages decisive action
	BALANCED        # Considers multiple perspectives
}

# Message types
enum MessageType {
	ADVICE,
	WARNING,
	ENCOURAGEMENT,
	OPINION,
	STRATEGIC_INSIGHT,
	HISTORICAL_PARALLEL
}

# Advisor archetypes based on Great People types
const ADVISOR_ARCHETYPES = {
	"poet": {
		"personality": PersonalityType.IDEALISTIC,
		"focus_areas": ["cultural_preservation", "morale", "identity"],
		"advice_style": "poetic_metaphor",
		"typical_concerns": ["cultural_erosion", "loss_of_language", "artistic_suppression"]
	},
	"philosopher": {
		"personality": PersonalityType.BALANCED,
		"focus_areas": ["ethics", "long_term_consequences", "sovereignty"],
		"advice_style": "analytical",
		"typical_concerns": ["moral_compromises", "dependency", "autonomy"]
	},
	"revolutionary": {
		"personality": PersonalityType.BOLD,
		"focus_areas": ["military_resistance", "liberation", "independence"],
		"advice_style": "direct_action",
		"typical_concerns": ["oppression", "colonial_control", "foreign_interference"]
	},
	"educator": {
		"personality": PersonalityType.PRAGMATIC,
		"focus_areas": ["education", "knowledge", "future_generations"],
		"advice_style": "pedagogical",
		"typical_concerns": ["cultural_suppression", "ignorance", "lost_wisdom"]
	},
	"artist": {
		"personality": PersonalityType.IDEALISTIC,
		"focus_areas": ["cultural_expression", "beauty", "heritage"],
		"advice_style": "emotive",
		"typical_concerns": ["cultural_destruction", "aesthetic_loss", "identity_crisis"]
	}
}

# Contextual advice templates
const ADVICE_TEMPLATES = {
	"high_dependency": [
		{
			"archetype": "philosopher",
			"message": "Consider the long shadow of dependency. Today's aid becomes tomorrow's chains. Can we build from within?",
			"sentiment": "concerned"
		},
		{
			"archetype": "revolutionary",
			"message": "Every foreign soldier on our soil is a reminder that true freedom cannot be given—only taken.",
			"sentiment": "critical"
		},
		{
			"archetype": "educator",
			"message": "Dependencies breed generational weakness. What we accept today, our children will inherit.",
			"sentiment": "warning"
		}
	],
	"cultural_flourishing": [
		{
			"archetype": "poet",
			"message": "In our words and art, we plant seeds of immortality. No empire can conquer what lives in hearts.",
			"sentiment": "inspired"
		},
		{
			"archetype": "artist",
			"message": "This cultural renaissance is our truest resistance. Beauty endures when weapons rust.",
			"sentiment": "hopeful"
		},
		{
			"archetype": "philosopher",
			"message": "Cultural vitality is the measure of a people's spirit. Nurture it, and freedom will follow.",
			"sentiment": "encouraging"
		}
	],
	"military_struggle": [
		{
			"archetype": "revolutionary",
			"message": "The path of arms is necessary but perilous. Fight smart, not just hard. Preserve our people.",
			"sentiment": "tactical"
		},
		{
			"archetype": "philosopher",
			"message": "Violence begets violence. Ensure that when victory comes, we have not become what we fought against.",
			"sentiment": "cautionary"
		},
		{
			"archetype": "educator",
			"message": "Wars end, but the lessons remain. Document this struggle so future generations understand the cost.",
			"sentiment": "reflective"
		}
	],
	"negotiation_opportunity": [
		{
			"archetype": "philosopher",
			"message": "Diplomacy is strength, not weakness. But know the difference between compromise and capitulation.",
			"sentiment": "advisory"
		},
		{
			"archetype": "revolutionary",
			"message": "Negotiate from strength, never desperation. What we concede at the table, we may never reclaim.",
			"sentiment": "firm"
		},
		{
			"archetype": "educator",
			"message": "Every treaty is a lesson for future generations. Make sure ours teaches dignity, not submission.",
			"sentiment": "thoughtful"
		}
	],
	"low_morale": [
		{
			"archetype": "poet",
			"message": "Even in darkest night, our stars still shine. Remember who we are, and why we endure.",
			"sentiment": "uplifting"
		},
		{
			"archetype": "revolutionary",
			"message": "Morale is our greatest weapon. Rally our people—remind them what we fight for.",
			"sentiment": "motivating"
		},
		{
			"archetype": "educator",
			"message": "History shows that the darkest hour comes before breakthrough. Teach hope, not despair.",
			"sentiment": "encouraging"
		}
	],
	"sovereignty_loss": [
		{
			"archetype": "philosopher",
			"message": "Sovereignty is not granted—it exists in our collective will. Assert it, or lose it forever.",
			"sentiment": "urgent"
		},
		{
			"archetype": "revolutionary",
			"message": "Every concession of sovereignty is a theft from future generations. Draw the line here.",
			"sentiment": "defiant"
		},
		{
			"archetype": "poet",
			"message": "A nation without sovereignty is a voice without sound. Reclaim what makes us whole.",
			"sentiment": "passionate"
		}
	]
}

# State
var active_advisors: Dictionary = {}  # figure_id -> advisor data
var message_history: Array = []
var advisor_opinions: Dictionary = {}  # figure_id -> sentiment score (-100 to 100)
var context_triggers: Dictionary = {}

# System references
var great_people_system
var game_manager

func _ready():
	await get_tree().process_frame
	
	great_people_system = get_node_or_null("../GreatPeopleSystem")
	game_manager = get_node_or_null("../GameManager")

func register_advisor(figure_id: String, figure_data: Dictionary):
	"""Register a Great Person as an advisor"""
	
	var figure_type = figure_data.get("type", "philosopher")
	var archetype = ADVISOR_ARCHETYPES.get(figure_type, ADVISOR_ARCHETYPES["philosopher"])
	
	active_advisors[figure_id] = {
		"id": figure_id,
		"name": figure_data.get("name", "Unknown Advisor"),
		"type": figure_type,
		"archetype": archetype,
		"personality": archetype.personality,
		"focus_areas": archetype.focus_areas,
		"advice_count": 0,
		"last_message_turn": 0,
		"trust_level": 50  # 0-100
	}
	
	advisor_opinions[figure_id] = 0  # Neutral

func unregister_advisor(figure_id: String):
	"""Remove an advisor (e.g., if Great Person dies or leaves)"""
	active_advisors.erase(figure_id)
	advisor_opinions.erase(figure_id)

func analyze_game_state(game_state: Dictionary) -> Dictionary:
	"""Analyze current game state and determine what advisors should comment on"""
	
	var context = {
		"concerns": [],
		"opportunities": [],
		"risks": [],
		"achievements": []
	}
	
	# Analyze dependency
	var total_dependency = game_state.get("total_dependency", 0)
	if total_dependency > 60:
		context.concerns.append("high_dependency")
	
	# Analyze cultural state
	var cultural_output = game_state.get("cultural_output", 0)
	if cultural_output > 70:
		context.achievements.append("cultural_flourishing")
	elif cultural_output < 30:
		context.concerns.append("cultural_decline")
	
	# Analyze military situation
	var in_conflict = game_state.get("in_armed_conflict", false)
	if in_conflict:
		context.concerns.append("military_struggle")
	
	# Analyze morale
	var morale = game_state.get("morale", 50)
	if morale < 30:
		context.concerns.append("low_morale")
	elif morale > 80:
		context.achievements.append("high_morale")
	
	# Analyze sovereignty
	var sovereignty = game_state.get("sovereignty", 100)
	if sovereignty < 40:
		context.concerns.append("sovereignty_loss")
	
	# Check for negotiation opportunities
	var in_negotiation = game_state.get("active_negotiations", 0) > 0
	if in_negotiation:
		context.opportunities.append("negotiation_opportunity")
	
	# Check for diplomatic opportunities
	var int_support = game_state.get("international_support", 0)
	if int_support > 60:
		context.opportunities.append("diplomatic_opportunity")
	
	return context

func get_advisor_messages(game_state: Dictionary, current_turn: int) -> Array:
	"""Get relevant advisor messages based on current game state"""
	
	var messages = []
	var context = analyze_game_state(game_state)
	
	# Get messages from each active advisor
	for figure_id in active_advisors.keys():
		var advisor = active_advisors[figure_id]
		
		# Don't spam - at least 3 turns between messages from same advisor
		if current_turn - advisor.last_message_turn < 3:
			continue
		
		# Check if this advisor cares about current context
		var relevant_topics = _find_relevant_topics(advisor, context)
		
		if relevant_topics.is_empty():
			continue
		
		# Generate message for most important topic
		var topic = relevant_topics[0]
		var message = _generate_message(advisor, topic, game_state)
		
		if message:
			message.figure_id = figure_id
			message.turn = current_turn
			messages.append(message)
			
			advisor.last_message_turn = current_turn
			advisor.advice_count += 1
			
			message_history.append(message)
			
			emit_signal("advisor_message_available", figure_id, message)
	
	return messages

func _find_relevant_topics(advisor: Dictionary, context: Dictionary) -> Array:
	"""Find topics this advisor would care about"""
	
	var relevant = []
	var focus_areas = advisor.archetype.focus_areas
	
	# Check concerns
	for concern in context.concerns:
		if _topic_matches_focus(concern, focus_areas):
			relevant.append(concern)
	
	# Check opportunities
	for opportunity in context.opportunities:
		if _topic_matches_focus(opportunity, focus_areas):
			relevant.append(opportunity)
	
	# Check achievements
	for achievement in context.achievements:
		if _topic_matches_focus(achievement, focus_areas):
			relevant.append(achievement)
	
	return relevant

func _topic_matches_focus(topic: String, focus_areas: Array) -> bool:
	"""Check if topic relates to advisor's focus areas"""
	
	# Simple keyword matching
	for focus in focus_areas:
		if focus in topic or topic in focus:
			return true
	
	# Topic-specific matching
	if "cultural" in topic and "cultural_preservation" in focus_areas:
		return true
	if "military" in topic and "military_resistance" in focus_areas:
		return true
	if "dependency" in topic and "sovereignty" in focus_areas:
		return true
	if "morale" in topic and "morale" in focus_areas:
		return true
	
	return false

func _generate_message(advisor: Dictionary, topic: String, game_state: Dictionary) -> Dictionary:
	"""Generate an advice message from advisor on topic"""
	
	if not ADVICE_TEMPLATES.has(topic):
		return {}
	
	var templates = ADVICE_TEMPLATES[topic]
	var advisor_type = advisor.type
	
	# Find matching template for this advisor type
	var matching_templates = []
	for template in templates:
		if template.archetype == advisor_type:
			matching_templates.append(template)
	
	# If no exact match, use any template
	if matching_templates.is_empty():
		matching_templates = templates
	
	# Pick one
	var template = matching_templates[randi() % matching_templates.size()]
	
	var message = {
		"advisor_name": advisor.name,
		"advisor_type": advisor_type,
		"topic": topic,
		"text": template.message,
		"sentiment": template.sentiment,
		"message_type": MessageType.ADVICE,
		"personality": advisor.personality
	}
	
	# Update advisor opinion based on game state alignment
	_update_advisor_opinion(advisor.id, game_state)
	
	return message

func _update_advisor_opinion(figure_id: String, game_state: Dictionary):
	"""Update advisor's opinion based on how game is going"""
	
	if not active_advisors.has(figure_id):
		return
	
	var advisor = active_advisors[figure_id]
	var current_opinion = advisor_opinions.get(figure_id, 0)
	
	# Factors that affect opinion
	var opinion_change = 0
	
	# Check alignment with advisor's values
	match advisor.type:
		"poet", "artist":
			# Care about cultural preservation
			var cultural = game_state.get("cultural_output", 50)
			opinion_change += (cultural - 50) * 0.3
		
		"philosopher":
			# Care about sovereignty and ethics
			var sovereignty = game_state.get("sovereignty", 100)
			opinion_change += (sovereignty - 50) * 0.4
		
		"revolutionary":
			# Care about independence and resistance
			var independence_progress = game_state.get("independence_progress", 0)
			opinion_change += independence_progress * 0.5
		
		"educator":
			# Care about education and future
			var education = game_state.get("education", 50)
			opinion_change += (education - 50) * 0.3
	
	# Update opinion
	var new_opinion = clamp(current_opinion + opinion_change, -100, 100)
	advisor_opinions[figure_id] = new_opinion
	
	if abs(opinion_change) > 10:
		emit_signal("advisor_opinion_changed", figure_id, _get_sentiment_label(new_opinion))

func _get_sentiment_label(opinion: float) -> String:
	if opinion > 60:
		return "very_positive"
	elif opinion > 20:
		return "positive"
	elif opinion > -20:
		return "neutral"
	elif opinion > -60:
		return "negative"
	else:
		return "very_negative"

func request_specific_advice(figure_id: String, topic: String, game_state: Dictionary) -> Dictionary:
	"""Player explicitly requests advice from specific advisor on topic"""
	
	if not active_advisors.has(figure_id):
		return {"error": "Advisor not available"}
	
	var advisor = active_advisors[figure_id]
	var message = _generate_message(advisor, topic, game_state)
	
	if message.is_empty():
		return {"error": "No advice available on this topic"}
	
	message.figure_id = figure_id
	message.requested = true
	
	message_history.append(message)
	
	return message

func get_strategic_insights(game_state: Dictionary, stage: int) -> Array:
	"""Get strategic insights from advisors based on current stage"""
	
	var insights = []
	
	for figure_id in active_advisors.keys():
		var advisor = active_advisors[figure_id]
		
		var insight = _generate_strategic_insight(advisor, game_state, stage)
		if not insight.is_empty():
			insight.figure_id = figure_id
			insights.append(insight)
	
	return insights

func _generate_strategic_insight(advisor: Dictionary, game_state: Dictionary, stage: int) -> Dictionary:
	"""Generate stage-specific strategic insight"""
	
	var insights_by_stage = {
		1: {  # Genesis stage
			"poet": "Preserve our stories and songs. They will be our shield when the storm comes.",
			"philosopher": "Build strong foundations now. What we establish in peace must endure through trial.",
			"educator": "Knowledge is power. Ensure our people understand who they are before others tell them.",
			"revolutionary": "Even in peace, prepare. The unprepared village becomes the enslaved village.",
			"artist": "Create beauty that transcends time. Our art must outlive any oppression."
		},
		2: {  # Colonial stage
			"poet": "Under occupation, every poem is an act of resistance. Write, recite, remember.",
			"philosopher": "Resist with mind as well as body. Do not let them redefine our reality.",
			"educator": "Teach in secret if you must, but never stop teaching. Ignorance is their weapon.",
			"revolutionary": "Organize quietly, strike smartly. The oppressor's strength can become their weakness.",
			"artist": "Hidden beauty preserves identity. What they cannot see, they cannot destroy."
		},
		3: {  # Liberation stage
			"poet": "Freedom's fire burns brightest when fed by remembered suffering. Do not forget.",
			"philosopher": "Liberation is just the beginning. True freedom requires wise governance.",
			"educator": "The newly free must learn to govern themselves. Education is still our path.",
			"revolutionary": "Victory in battle is not victory in peace. Choose our next steps carefully.",
			"artist": "Celebrate our culture publicly again, but remember its roots in resilience."
		}
	}
	
	var stage_insights = insights_by_stage.get(stage, {})
	var advisor_type = advisor.type
	
	if stage_insights.has(advisor_type):
		return {
			"advisor_name": advisor.name,
			"advisor_type": advisor_type,
			"text": stage_insights[advisor_type],
			"message_type": MessageType.STRATEGIC_INSIGHT,
			"stage": stage
		}
	
	return {}

func get_historical_parallels(situation: String) -> Array:
	"""Get historical parallels from advisors for current situation"""
	
	var parallels = []
	
	# Historical parallels database
	var historical_context = {
		"foreign_dependency": [
			"Remember nations that borrowed their freedom—they remain in debt to this day.",
			"History teaches that dependent liberation is incomplete liberation."
		],
		"cultural_suppression": [
			"Empires fall, but cultures that remember themselves endure forever.",
			"No occupier has ever successfully erased a people who kept their stories alive."
		],
		"resistance_movement": [
			"The greatest victories began with the smallest acts of defiance.",
			"United people, however few, have toppled empires throughout history."
		]
	}
	
	if historical_context.has(situation):
		var messages = historical_context[situation]
		for msg in messages:
			parallels.append({
				"text": msg,
				"message_type": MessageType.HISTORICAL_PARALLEL,
				"situation": situation
			})
	
	return parallels

func get_advisor_opinion(figure_id: String) -> Dictionary:
	"""Get current opinion/sentiment of specific advisor"""
	
	if not active_advisors.has(figure_id):
		return {}
	
	var opinion_score = advisor_opinions.get(figure_id, 0)
	var sentiment = _get_sentiment_label(opinion_score)
	
	return {
		"figure_id": figure_id,
		"advisor_name": active_advisors[figure_id].name,
		"opinion_score": opinion_score,
		"sentiment": sentiment,
		"trust_level": active_advisors[figure_id].trust_level
	}

func get_all_advisor_opinions() -> Array:
	"""Get opinions from all active advisors"""
	
	var opinions = []
	for figure_id in active_advisors.keys():
		opinions.append(get_advisor_opinion(figure_id))
	
	return opinions

func get_message_history(limit: int = 10) -> Array:
	"""Get recent advisor messages"""
	
	var history_size = message_history.size()
	var start_index = max(0, history_size - limit)
	
	return message_history.slice(start_index, history_size)

func clear_message_history():
	"""Clear message history (e.g., for new game)"""
	message_history.clear()

func get_advisor_state() -> Dictionary:
	"""Get state for save/load"""
	
	return {
		"active_advisors": active_advisors.duplicate(true),
		"message_history": message_history.duplicate(true),
		"advisor_opinions": advisor_opinions.duplicate()
	}

func restore_advisor_state(state: Dictionary):
	"""Restore state from save"""
	
	if state.has("active_advisors"):
		active_advisors = state.active_advisors
	if state.has("message_history"):
		message_history = state.message_history
	if state.has("advisor_opinions"):
		advisor_opinions = state.advisor_opinions

# Get contextual guidance summary for player
func get_contextual_guidance_summary() -> String:
	"""Generate a summary of current advisor guidance for the player"""
	
	if active_advisors.size() == 0:
		return "No advisors are currently available to provide guidance."
	
	var summary = "=== ADVISOR GUIDANCE ===\n\n"
	
	for advisor_id in active_advisors:
		var advisor = active_advisors[advisor_id]
		var archetype = ADVISOR_ARCHETYPES.get(advisor.archetype, {})
		
		summary += "%s (%s)\n" % [advisor.name, advisor.archetype.capitalize()]
		summary += "  Focus: %s\n" % ", ".join(archetype.get("focus_areas", []))
		
		# Show recent message if available
		if message_history.has(advisor_id) and message_history[advisor_id].size() > 0:
			var recent = message_history[advisor_id][-1]
			summary += "  Latest: \"%s\"\n" % recent.message
		
		# Show opinion if available
		if advisor_opinions.has(advisor_id):
			var opinion = advisor_opinions[advisor_id]
			summary += "  Opinion: %s (%.0f/100)\n" % [
				_get_sentiment_description(opinion),
				opinion
			]
		
		summary += "\n"
	
	return summary

func _get_sentiment_description(opinion: float) -> String:
	"""Convert numeric opinion to descriptive text"""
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

# Demonstrate advisor system capabilities
func demonstrate_advisor_system(game_context: Dictionary):
	"""Show how advisors provide contextual guidance"""
	
	print("\n=== ADVISOR SYSTEM DEMONSTRATION ===\n")
	print("Showing how historical figures provide contextual guidance\n")
	
	# Register sample advisors
	register_advisor("elder_poet", {
		"name": "Eloquent Elder",
		"archetype": "poet",
		"personality": PersonalityType.IDEALISTIC
	})
	register_advisor("wise_philosopher", {
		"name": "Thoughtful Sage",
		"archetype": "philosopher",
		"personality": PersonalityType.BALANCED
	})
	register_advisor("fierce_revolutionary", {
		"name": "Bold Liberator",
		"archetype": "revolutionary",
		"personality": PersonalityType.BOLD
	})
	
	print("Active Advisors:")
	for advisor_id in active_advisors:
		var advisor = active_advisors[advisor_id]
		print("  - %s (%s)" % [advisor.name, advisor.archetype])
	print()
	
	# Simulate different game situations
	print("Situation 1: Cultural suppression is increasing")
	var messages1 = get_advisor_messages({
		"stage": 1,  # Colonial
		"cultural_suppression": 80,
		"morale": 40
	}, 1)
	if messages1.size() > 0:
		print("  %s: '%s'" % [messages1[0].figure_name, messages1[0].message])
	
	print("\nSituation 2: Considering armed resistance")
	var message2 = request_specific_advice("fierce_revolutionary", "military_action", {
		"stage": 2,  # Liberation
		"military_strength": 60,
		"foreign_support": 30
	})
	if message2:
		print("  %s: '%s'" % ["Bold Liberator", message2.message])
	
	print("\nSituation 3: Moral dilemma about foreign aid")
	var message3 = request_specific_advice("wise_philosopher", "sovereignty_vs_aid", {
		"stage": 2,
		"offered_foreign_aid": true,
		"sovereignty_risk": 70
	})
	if message3:
		print("  %s: '%s'" % ["Thoughtful Sage", message3.message])
	
	print("\n=== END DEMONSTRATION ===\n")

