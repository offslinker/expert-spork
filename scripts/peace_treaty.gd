extends Node

## Peace Treaty System
## Manages negotiation and implementation of peace treaties for armed resistance path

signal treaty_proposed(treaty_data: Dictionary)
signal treaty_accepted(treaty_data: Dictionary)
signal treaty_rejected(treaty_data: Dictionary)
signal treaty_terms_violated(term: String)
signal treaty_status_changed(status: String)
signal negotiation_progress_updated(progress: float)

enum TreatyStatus {
	NOT_STARTED,
	NEGOTIATING,
	PENDING_ACCEPTANCE,
	ACTIVE,
	VIOLATED,
	FULFILLED
}

enum TreatyTerm {
	CEASEFIRE,
	TERRITORIAL_AUTONOMY,
	CULTURAL_RIGHTS,
	POLITICAL_REPRESENTATION,
	ECONOMIC_INDEPENDENCE,
	FOREIGN_MILITARY_WITHDRAWAL,
	REPARATIONS,
	PRISONER_RELEASE
}

class Treaty:
	var id: String
	var name: String
	var status: TreatyStatus = TreatyStatus.NOT_STARTED
	var terms: Dictionary = {}  # TreatyTerm -> accepted: bool
	var negotiation_progress: float = 0.0
	var concessions_made: int = 0
	var concessions_gained: int = 0
	var turn_created: int = 0
	var turn_ratified: int = -1
	var violations: Array[String] = []
	var compliance_score: float = 100.0
	
	func _init(treaty_id: String, treaty_name: String):
		id = treaty_id
		name = treaty_name
	
	func add_term(term: TreatyTerm, accepted: bool = false):
		terms[term] = accepted
	
	func accept_term(term: TreatyTerm):
		if terms.has(term):
			terms[term] = true
	
	func get_accepted_terms() -> Array:
		var accepted = []
		for term in terms:
			if terms[term]:
				accepted.append(term)
		return accepted
	
	func get_pending_terms() -> Array:
		var pending = []
		for term in terms:
			if not terms[term]:
				pending.append(term)
		return pending
	
	func is_fully_negotiated() -> bool:
		for term in terms.values():
			if not term:
				return false
		return true

var current_treaty: Treaty = null
var treaty_history: Array[Treaty] = []
var negotiation_leverage: float = 50.0  # 0-100, player's bargaining power
var empire_willingness: float = 30.0   # 0-100, empire's willingness to negotiate

# Prerequisites for peace treaty
var prerequisites = {
	"military_strength_minimum": 40.0,
	"territory_control_minimum": 30.0,
	"international_pressure": 20.0,
	"war_weariness_empire": 50.0
}

var game_manager
var military_resistance
var territory_control
var diplomatic_system
var stage_manager
var resource_manager

func _ready():
	print("Peace Treaty System initialized")
	await get_tree().process_frame
	
	game_manager = get_node_or_null("../GameManager")
	military_resistance = get_node_or_null("../MilitaryResistance")
	territory_control = get_node_or_null("../TerritoryControl")
	diplomatic_system = get_node_or_null("../DiplomaticSystem")
	stage_manager = get_node_or_null("../StageManager")
	resource_manager = get_node_or_null("../ResourceManager")
	
	if game_manager:
		game_manager.turn_ended.connect(_on_turn_ended)

func can_initiate_treaty() -> bool:
	# Check if conditions are met to start peace negotiations
	var military_strength = _calculate_military_strength()
	var territory_control_percent = _calculate_territory_control()
	var international_support = _calculate_international_pressure()
	
	if military_strength < prerequisites.military_strength_minimum:
		return false
	if territory_control_percent < prerequisites.territory_control_minimum:
		return false
	if international_support < prerequisites.international_pressure:
		return false
	
	return true

func initiate_treaty_negotiation() -> Treaty:
	if not can_initiate_treaty():
		push_warning("Cannot initiate treaty - prerequisites not met")
		return null
	
	if current_treaty and current_treaty.status == TreatyStatus.NEGOTIATING:
		push_warning("Treaty negotiation already in progress")
		return current_treaty
	
	var treaty_id = "treaty_%d" % Time.get_ticks_msec()
	current_treaty = Treaty.new(treaty_id, "Peace Treaty of Liberation")
	current_treaty.status = TreatyStatus.NEGOTIATING
	current_treaty.turn_created = game_manager.current_turn if game_manager else 0
	
	# Add available terms based on leverage
	_initialize_treaty_terms(current_treaty)
	
	treaty_proposed.emit(_get_treaty_data(current_treaty))
	print("Peace treaty negotiation initiated")
	
	return current_treaty

func _initialize_treaty_terms(treaty: Treaty):
	# Core terms always available
	treaty.add_term(TreatyTerm.CEASEFIRE, false)
	treaty.add_term(TreatyTerm.PRISONER_RELEASE, false)
	
	# Additional terms based on leverage
	if negotiation_leverage >= 40.0:
		treaty.add_term(TreatyTerm.CULTURAL_RIGHTS, false)
	
	if negotiation_leverage >= 50.0:
		treaty.add_term(TreatyTerm.TERRITORIAL_AUTONOMY, false)
	
	if negotiation_leverage >= 60.0:
		treaty.add_term(TreatyTerm.POLITICAL_REPRESENTATION, false)
	
	if negotiation_leverage >= 70.0:
		treaty.add_term(TreatyTerm.ECONOMIC_INDEPENDENCE, false)
	
	if negotiation_leverage >= 80.0:
		treaty.add_term(TreatyTerm.FOREIGN_MILITARY_WITHDRAWAL, false)
	
	if negotiation_leverage >= 90.0:
		treaty.add_term(TreatyTerm.REPARATIONS, false)

func negotiate_term(term: TreatyTerm, offer_concession: bool = false) -> bool:
	if not current_treaty or current_treaty.status != TreatyStatus.NEGOTIATING:
		return false
	
	if not current_treaty.terms.has(term):
		return false
	
	# Calculate success chance
	var base_chance = negotiation_leverage
	var term_difficulty = _get_term_difficulty(term)
	
	if offer_concession:
		base_chance += 20.0
		current_treaty.concessions_made += 1
	
	var success_chance = base_chance - term_difficulty
	var roll = randf() * 100.0
	
	if roll < success_chance:
		current_treaty.accept_term(term)
		current_treaty.concessions_gained += 1
		current_treaty.negotiation_progress = _calculate_negotiation_progress()
		
		negotiation_progress_updated.emit(current_treaty.negotiation_progress)
		print("Treaty term accepted: %s" % _term_to_string(term))
		return true
	else:
		# Failed negotiation reduces leverage slightly
		negotiation_leverage = max(0.0, negotiation_leverage - 5.0)
		print("Treaty term rejected: %s" % _term_to_string(term))
		return false

func _get_term_difficulty(term: TreatyTerm) -> float:
	# Returns 0-100 difficulty for each term
	match term:
		TreatyTerm.CEASEFIRE:
			return 20.0
		TreatyTerm.PRISONER_RELEASE:
			return 30.0
		TreatyTerm.CULTURAL_RIGHTS:
			return 40.0
		TreatyTerm.TERRITORIAL_AUTONOMY:
			return 60.0
		TreatyTerm.POLITICAL_REPRESENTATION:
			return 70.0
		TreatyTerm.ECONOMIC_INDEPENDENCE:
			return 75.0
		TreatyTerm.FOREIGN_MILITARY_WITHDRAWAL:
			return 85.0
		TreatyTerm.REPARATIONS:
			return 90.0
	return 50.0

func _calculate_negotiation_progress() -> float:
	if not current_treaty:
		return 0.0
	
	var total_terms = current_treaty.terms.size()
	if total_terms == 0:
		return 0.0
	
	var accepted_terms = current_treaty.get_accepted_terms().size()
	return (accepted_terms * 100.0) / total_terms

func finalize_treaty() -> bool:
	if not current_treaty:
		return false
	
	if not current_treaty.is_fully_negotiated():
		push_warning("Cannot finalize treaty - not all terms negotiated")
		return false
	
	current_treaty.status = TreatyStatus.PENDING_ACCEPTANCE
	
	# Empire decides whether to accept based on terms
	var empire_satisfaction = _calculate_empire_satisfaction()
	
	if empire_satisfaction >= 50.0 or empire_willingness >= 70.0:
		accept_treaty()
		return true
	else:
		reject_treaty()
		return false

func accept_treaty():
	if not current_treaty:
		return
	
	current_treaty.status = TreatyStatus.ACTIVE
	current_treaty.turn_ratified = game_manager.current_turn if game_manager else 0
	
	treaty_accepted.emit(_get_treaty_data(current_treaty))
	treaty_history.append(current_treaty)
	
	# Apply treaty effects
	_apply_treaty_effects(current_treaty)
	
	print("Peace treaty accepted and ratified")

func reject_treaty():
	if not current_treaty:
		return
	
	treaty_rejected.emit(_get_treaty_data(current_treaty))
	
	# Rejection consequences
	negotiation_leverage = max(0.0, negotiation_leverage - 15.0)
	
	print("Peace treaty rejected by empire")
	current_treaty = null

func _apply_treaty_effects(treaty: Treaty):
	# Apply effects based on accepted terms
	for term in treaty.get_accepted_terms():
		match term:
			TreatyTerm.CEASEFIRE:
				_apply_ceasefire()
			TreatyTerm.CULTURAL_RIGHTS:
				_apply_cultural_rights()
			TreatyTerm.TERRITORIAL_AUTONOMY:
				_apply_territorial_autonomy()
			TreatyTerm.POLITICAL_REPRESENTATION:
				_apply_political_representation()
			TreatyTerm.ECONOMIC_INDEPENDENCE:
				_apply_economic_independence()
			TreatyTerm.FOREIGN_MILITARY_WITHDRAWAL:
				_apply_military_withdrawal()
			TreatyTerm.REPARATIONS:
				_apply_reparations()
			TreatyTerm.PRISONER_RELEASE:
				_apply_prisoner_release()

func _apply_ceasefire():
	print("Ceasefire in effect")
	# Stop active military engagements

func _apply_cultural_rights():
	print("Cultural rights granted")
	if resource_manager:
		resource_manager.add_education(20)

func _apply_territorial_autonomy():
	print("Territorial autonomy granted")
	if territory_control:
		# Restore some territories
		pass

func _apply_political_representation():
	print("Political representation secured")
	if resource_manager:
		resource_manager.add_morale(15)

func _apply_economic_independence():
	print("Economic independence achieved")
	if resource_manager:
		resource_manager.add_food(30)

func _apply_military_withdrawal():
	print("Foreign military withdrawal initiated")
	# Reduce colonial military presence

func _apply_reparations():
	print("Reparations received")
	if resource_manager:
		resource_manager.add_food(50)
		resource_manager.add_education(30)

func _apply_prisoner_release():
	print("Prisoners released")
	if resource_manager:
		resource_manager.add_morale(10)

func _calculate_empire_satisfaction() -> float:
	if not current_treaty:
		return 0.0
	
	# Empire is less satisfied with more player-favorable terms
	var heavy_terms_count = 0
	
	for term in current_treaty.get_accepted_terms():
		if term in [TreatyTerm.REPARATIONS, TreatyTerm.FOREIGN_MILITARY_WITHDRAWAL, 
					TreatyTerm.ECONOMIC_INDEPENDENCE]:
			heavy_terms_count += 1
	
	var satisfaction = 100.0 - (heavy_terms_count * 20.0)
	satisfaction += current_treaty.concessions_made * 10.0
	
	return clampf(satisfaction, 0.0, 100.0)

func check_treaty_compliance() -> bool:
	if not current_treaty or current_treaty.status != TreatyStatus.ACTIVE:
		return true
	
	# Check if either side has violated terms
	# This is a simplified check
	var violations = _detect_violations()
	
	if not violations.is_empty():
		for violation in violations:
			current_treaty.violations.append(violation)
			treaty_terms_violated.emit(violation)
		
		current_treaty.compliance_score -= violations.size() * 10.0
		
		if current_treaty.compliance_score < 30.0:
			current_treaty.status = TreatyStatus.VIOLATED
			treaty_status_changed.emit("violated")
			return false
	
	return true

func _detect_violations() -> Array[String]:
	var violations: Array[String] = []
	# Implement violation detection logic
	return violations

func _on_turn_ended():
	# Update negotiation leverage and empire willingness
	_update_leverage()
	_update_empire_willingness()
	
	# Check treaty compliance if active
	if current_treaty and current_treaty.status == TreatyStatus.ACTIVE:
		check_treaty_compliance()

func _update_leverage():
	var military_strength = _calculate_military_strength()
	var territory_percent = _calculate_territory_control()
	var international = _calculate_international_pressure()
	
	var new_leverage = (military_strength + territory_percent + international) / 3.0
	negotiation_leverage = lerpf(negotiation_leverage, new_leverage, 0.3)

func _update_empire_willingness():
	# Empire becomes more willing to negotiate as war drags on
	if stage_manager and stage_manager.get_current_stage() >= 2:
		empire_willingness = min(100.0, empire_willingness + 0.5)

func _calculate_military_strength() -> float:
	if not military_resistance:
		return 0.0
	# Calculate based on military units, victories, etc.
	return 50.0  # Placeholder

func _calculate_territory_control() -> float:
	if not territory_control:
		return 0.0
	
	var summary = territory_control.get_loyalty_summary()
	if summary.total_territories == 0:
		return 0.0
	
	return (summary.native_territories * 100.0) / summary.total_territories

func _calculate_international_pressure() -> float:
	if not diplomatic_system:
		return 20.0
	# Get international support level
	return 30.0  # Placeholder

func _get_treaty_data(treaty: Treaty) -> Dictionary:
	return {
		"id": treaty.id,
		"name": treaty.name,
		"status": treaty.status,
		"negotiation_progress": treaty.negotiation_progress,
		"terms": treaty.terms,
		"concessions_made": treaty.concessions_made,
		"concessions_gained": treaty.concessions_gained,
		"compliance_score": treaty.compliance_score
	}

func _term_to_string(term: TreatyTerm) -> String:
	match term:
		TreatyTerm.CEASEFIRE:
			return "Ceasefire"
		TreatyTerm.TERRITORIAL_AUTONOMY:
			return "Territorial Autonomy"
		TreatyTerm.CULTURAL_RIGHTS:
			return "Cultural Rights"
		TreatyTerm.POLITICAL_REPRESENTATION:
			return "Political Representation"
		TreatyTerm.ECONOMIC_INDEPENDENCE:
			return "Economic Independence"
		TreatyTerm.FOREIGN_MILITARY_WITHDRAWAL:
			return "Foreign Military Withdrawal"
		TreatyTerm.REPARATIONS:
			return "Reparations"
		TreatyTerm.PRISONER_RELEASE:
			return "Prisoner Release"
	return "Unknown"

func get_current_treaty() -> Treaty:
	return current_treaty

func get_negotiation_leverage() -> float:
	return negotiation_leverage

func get_empire_willingness() -> float:
	return empire_willingness
