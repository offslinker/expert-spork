extends Node

signal periodic_event_triggered(event_data: Dictionary)

# Periodic events that pop up every N turns
# Initially these have no gameplay effects, just narrative flavor

const EVENT_INTERVAL = 3  # Events trigger every 3 turns

var last_event_turn: int = 0
var event_pool: Array = []
var triggered_event_ids: Array = []

func _ready():
	print("Periodic Event System initialized")
	_initialize_event_pool()

func _initialize_event_pool():
	# Stage 0 (Genesis) - Cultural development and tradition
	event_pool.append({
		"id": "elders_gathering",
		"stage": 0,
		"title": "Council of Elders",
		"description": "The village elders gather under the ancient tree to share wisdom and stories of old. Young ones listen with rapt attention, absorbing the knowledge of generations.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "harvest_celebration",
		"stage": 0,
		"title": "Harvest Festival",
		"description": "The community comes together to celebrate a bountiful harvest. Songs echo through the valleys as people dance and give thanks for nature's gifts.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "spiritual_ceremony",
		"stage": 0,
		"title": "Sacred Ritual",
		"description": "The spiritual leader conducts ancient rites, connecting your people to the land and ancestors. Incense smoke rises to the heavens as prayers are offered.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "artisan_showcase",
		"stage": 0,
		"title": "Artisan's Pride",
		"description": "Master craftspeople display their finest work - intricate weavings, pottery, and carvings that represent centuries of cultural refinement.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "youth_initiation",
		"stage": 0,
		"title": "Coming of Age",
		"description": "Young members of the community undergo traditional initiation ceremonies, learning the responsibilities and privileges of adulthood in your culture.",
		"flavor": true
	})
	
	# Stage 1 (Colonial) - Resistance and preservation
	event_pool.append({
		"id": "hidden_school",
		"stage": 1,
		"title": "Secret Lessons",
		"description": "In the dead of night, children gather in hidden places to learn the forbidden language and history. The flame of knowledge refuses to be extinguished.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "colonial_parade",
		"stage": 1,
		"title": "Display of Power",
		"description": "Colonial forces march through the territory in a show of strength. Your people watch in silence, faces carefully neutral, hiding their true feelings.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "underground_meeting",
		"stage": 1,
		"title": "Whispered Resistance",
		"description": "Trusted allies meet in secret, sharing information and coordinating subtle acts of defiance. The network grows stronger, thread by thread.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "forbidden_song",
		"stage": 1,
		"title": "Song of Memory",
		"description": "An old woman hums a traditional melody while working. Others nearby quietly join in, preserving what the colonizers would have them forget.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "inspection_visit",
		"stage": 1,
		"title": "Colonial Inspection",
		"description": "Officials arrive to assess compliance with imperial edicts. Your people perform the expected courtesies while hiding what must be protected.",
		"flavor": true
	})
	
	# Stage 2 (Liberation) - The struggle for freedom
	event_pool.append({
		"id": "liberation_rally",
		"stage": 2,
		"title": "Call to Action",
		"description": "Voices rise in public squares, no longer whispering but proclaiming the dream of freedom. The movement gains momentum with each passing day.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "victory_news",
		"stage": 2,
		"title": "Small Victory",
		"description": "Word spreads of a successful action against colonial forces. Morale rises as people realize change is possible.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "international_visit",
		"stage": 2,
		"title": "Foreign Observers",
		"description": "Representatives from other nations arrive to witness your struggle. The world is watching, and your story is being told.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "cultural_exhibition",
		"stage": 2,
		"title": "Renaissance Display",
		"description": "Your culture is showcased openly once more. Art, music, and traditional practices are celebrated without fear or shame.",
		"flavor": true
	})
	
	event_pool.append({
		"id": "strategic_meeting",
		"stage": 2,
		"title": "Path Forward",
		"description": "Leaders debate the best strategy for liberation. Each path has its merits and costs, but the goal is clear: freedom.",
		"flavor": true
	})

func process_turn(current_turn: int, current_stage: int):
	# Check if it's time for a periodic event
	if current_turn > 0 and (current_turn - last_event_turn) >= EVENT_INTERVAL:
		var event = _select_event_for_stage(current_stage)
		if event:
			_trigger_event(event)
			last_event_turn = current_turn

func _select_event_for_stage(stage: int) -> Dictionary:
	# Get all events for current stage that haven't been triggered yet
	var available = []
	for event in event_pool:
		if event.stage == stage and not event.id in triggered_event_ids:
			available.append(event)
	
	# If all events for this stage have been shown, allow repeats
	if available.is_empty():
		for event in event_pool:
			if event.stage == stage:
				available.append(event)
	
	# Select random event
	if not available.is_empty():
		return available[randi() % available.size()]
	
	return {}

func _trigger_event(event: Dictionary):
	if not event.is_empty():
		triggered_event_ids.append(event.id)
		periodic_event_triggered.emit(event)
		print("Periodic event triggered: %s" % event.title)

func reset():
	last_event_turn = 0
	triggered_event_ids.clear()

# Save/Load support
func save_state() -> Dictionary:
	return {
		"last_event_turn": last_event_turn,
		"triggered_event_ids": triggered_event_ids
	}

func load_state(state: Dictionary):
	last_event_turn = state.get("last_event_turn", 0)
	triggered_event_ids = state.get("triggered_event_ids", [])
