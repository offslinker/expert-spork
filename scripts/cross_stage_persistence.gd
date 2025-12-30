extends Node

# Cross-Stage Narrative Consequence Persistence
# Ensures narrative consequences persist and trigger correctly across all three game stages
# Handles stage transitions, consequence migration, and long-term narrative tracking

signal stage_transition_processed(from_stage: int, to_stage: int, consequences_migrated: int)
signal cross_stage_consequence_triggered(consequence_id: String, original_stage: int, trigger_stage: int)
signal narrative_continuity_verified(stage: int, integrity_check: Dictionary)

# Reference to narrative consequence system
var narrative_consequence

# Stage-specific consequence queues
var stage_0_legacy: Array[Dictionary] = []  # Genesis legacy consequences
var stage_1_legacy: Array[Dictionary] = []  # Colonial legacy consequences
var stage_2_legacy: Array[Dictionary] = []  # Liberation legacy consequences

# Cross-stage consequence tracking
var cross_stage_consequences: Dictionary = {}  # consequence_id -> detailed tracking

# Stage transition history
var stage_transitions: Array[Dictionary] = []

# Consequence inheritance rules (how choices in one stage affect later stages)
const INHERITANCE_RULES = {
	"genesis_to_colonial": {
		"cultural_foundation": {
			"source_threshold": 60,  # If cultural preservation > 60 in Stage 0
			"effects": {
				"cultural_resistance_bonus": 15,  # Bonus in Stage 1
				"suppression_resistance": 10
			},
			"narrative": "Strong cultural foundation from Genesis era provides resilience against colonial suppression"
		},
		"weak_cultural_foundation": {
			"source_threshold": 30,  # If cultural preservation < 30 in Stage 0
			"is_negative": true,
			"effects": {
				"cultural_vulnerability": -15,
				"assimilation_risk": 20
			},
			"narrative": "Weak cultural foundation from Genesis makes population vulnerable to colonial influence"
		},
		"spiritual_practices": {
			"source_condition": "has_strong_spiritual_practice",
			"effects": {
				"morale_bonus": 10,
				"identity_strength": 15
			},
			"narrative": "Deep spiritual practices provide moral strength during occupation"
		}
	},
	"genesis_to_liberation": {
		"ancestral_wisdom": {
			"source_threshold": 70,
			"effects": {
				"strategic_bonus": 20,
				"unity_bonus": 15
			},
			"narrative": "Ancestral wisdom guides liberation strategy"
		},
		"great_people_legacy": {
			"source_condition": "has_genesis_great_people",
			"effects": {
				"inspiration_bonus": 25,
				"cultural_legitimacy": 20
			},
			"narrative": "Great figures from Genesis era inspire modern liberation movement"
		}
	},
	"colonial_to_liberation": {
		"resistance_experience": {
			"source_threshold": 50,  # If resistance strength > 50 in Stage 1
			"effects": {
				"military_readiness": 20,
				"tactical_knowledge": 15
			},
			"narrative": "Experience from colonial resistance translates to liberation capability"
		},
		"cultural_preservation_success": {
			"source_threshold": 65,
			"effects": {
				"cultural_renaissance_bonus": 20,
				"international_sympathy": 15
			},
			"narrative": "Successful cultural preservation provides foundation for renaissance path"
		},
		"suppression_trauma": {
			"source_condition": "high_suppression_experienced",
			"is_negative": true,
			"effects": {
				"population_trauma": -10,
				"trust_deficit": -15
			},
			"narrative": "Severe suppression during occupation leaves lasting psychological scars"
		},
		"great_people_suppressed": {
			"source_condition": "great_people_lost_to_suppression",
			"is_negative": true,
			"effects": {
				"cultural_deficit": -20,
				"leadership_gap": -15
			},
			"narrative": "Loss of cultural leaders during occupation creates leadership vacuum"
		}
	}
}

# Stage-specific consequence amplifiers
const STAGE_AMPLIFIERS = {
	0: {  # Genesis
		"cultural": 1.0,
		"spiritual": 1.2,
		"community": 1.0
	},
	1: {  # Colonial
		"resistance": 1.1,
		"suppression": 1.0,
		"cultural_loss": 1.3
	},
	2: {  # Liberation
		"military": 1.2,
		"cultural_renaissance": 1.1,
		"international": 1.0
	}
}

func _ready():
	print("Cross-Stage Narrative Persistence System initialized")
	await get_tree().process_frame
	
	narrative_consequence = get_node_or_null("../NarrativeConsequence")
	
	if not narrative_consequence:
		push_warning("NarrativeConsequence system not found - cross-stage tracking may not work")

func process_stage_transition(from_stage: int, to_stage: int, game_state: Dictionary):
	"""Process narrative consequences during stage transition"""
	print("Processing stage transition: Stage %d -> Stage %d" % [from_stage, to_stage])
	
	var transition_data = {
		"from_stage": from_stage,
		"to_stage": to_stage,
		"turn": game_state.get("current_turn", 0),
		"consequences_migrated": 0,
		"inheritance_applied": [],
		"timestamp": Time.get_ticks_msec()
	}
	
	# Migrate pending consequences to new stage
	var migrated = _migrate_consequences(from_stage, to_stage, game_state)
	transition_data.consequences_migrated = migrated
	
	# Apply inheritance rules
	var inheritance = _apply_inheritance_rules(from_stage, to_stage, game_state)
	transition_data.inheritance_applied = inheritance
	
	# Archive legacy from previous stage
	_archive_stage_legacy(from_stage, game_state)
	
	# Verify narrative continuity
	var integrity = _verify_narrative_continuity(to_stage)
	transition_data.integrity_check = integrity
	
	stage_transitions.append(transition_data)
	
	stage_transition_processed.emit(from_stage, to_stage, migrated)
	narrative_continuity_verified.emit(to_stage, integrity)
	
	return transition_data

func _migrate_consequences(from_stage: int, to_stage: int, game_state: Dictionary) -> int:
	"""Migrate pending consequences to new stage context"""
	if not narrative_consequence:
		return 0
	
	var migrated_count = 0
	var pending = narrative_consequence.pending_consequences
	
	for consequence_id in pending.keys():
		var consequence = pending[consequence_id]
		
		# Check if this consequence should persist to next stage
		if consequence.get("registered_stage", -1) == from_stage:
			# Adjust trigger stage if needed
			if consequence.get("trigger_stage", -1) == -1:
				# Stage-agnostic - can trigger in any stage
				migrated_count += 1
			elif consequence.get("trigger_stage") == to_stage:
				# Specifically targets new stage
				migrated_count += 1
				
				# Track as cross-stage
				cross_stage_consequences[consequence_id] = {
					"origin_stage": from_stage,
					"target_stage": to_stage,
					"migrated_at_turn": game_state.get("current_turn", 0)
				}
	
	return migrated_count

func _apply_inheritance_rules(from_stage: int, to_stage: int, game_state: Dictionary) -> Array[Dictionary]:
	"""Apply inheritance rules from one stage to another"""
	var applied_rules: Array[Dictionary] = []
	
	var transition_key = "genesis_to_colonial"
	if from_stage == 0 and to_stage == 1:
		transition_key = "genesis_to_colonial"
	elif from_stage == 0 and to_stage == 2:
		transition_key = "genesis_to_liberation"
	elif from_stage == 1 and to_stage == 2:
		transition_key = "colonial_to_liberation"
	else:
		return applied_rules
	
	if not INHERITANCE_RULES.has(transition_key):
		return applied_rules
	
	var rules = INHERITANCE_RULES[transition_key]
	
	for rule_name in rules.keys():
		var rule = rules[rule_name]
		var should_apply = false
		
		# Check threshold conditions
		if rule.has("source_threshold"):
			var source_metric = _get_relevant_metric(rule_name, game_state)
			if rule.get("is_negative", false):
				should_apply = source_metric < rule.source_threshold
			else:
				should_apply = source_metric >= rule.source_threshold
		
		# Check boolean conditions
		if rule.has("source_condition"):
			should_apply = _check_source_condition(rule.source_condition, game_state)
		
		if should_apply:
			var applied_rule = {
				"rule_name": rule_name,
				"effects": rule.effects.duplicate(),
				"narrative": rule.narrative,
				"is_negative": rule.get("is_negative", false)
			}
			applied_rules.append(applied_rule)
			
			print("  Applied inheritance rule: %s" % rule_name)
	
	return applied_rules

func _get_relevant_metric(rule_name: String, game_state: Dictionary) -> float:
	"""Extract relevant metric from game state based on rule name"""
	if "cultural" in rule_name.to_lower():
		return game_state.get("cultural_preservation", 0)
	elif "resistance" in rule_name.to_lower():
		return game_state.get("resistance_strength", 0)
	elif "wisdom" in rule_name.to_lower():
		return game_state.get("cultural_preservation", 0)
	
	return 0.0

func _check_source_condition(condition: String, game_state: Dictionary) -> bool:
	"""Check if a named condition is met"""
	match condition:
		"has_strong_spiritual_practice":
			return game_state.get("spiritual_practice_strength", 0) >= 60
		"has_genesis_great_people":
			return game_state.get("genesis_great_people_count", 0) >= 2
		"high_suppression_experienced":
			return game_state.get("suppression_level", 0) >= 70
		"great_people_lost_to_suppression":
			return game_state.get("great_people_lost", 0) >= 1
	
	return false

func _archive_stage_legacy(stage: int, game_state: Dictionary):
	"""Archive the legacy/consequences of a completed stage"""
	if not narrative_consequence:
		return
	
	var legacy = {
		"stage": stage,
		"archived_at_turn": game_state.get("current_turn", 0),
		"choices_made": narrative_consequence.get_choices_by_stage(stage).size(),
		"resolved_consequences": [],
		"game_state_snapshot": {}
	}
	
	# Archive resolved consequences from this stage
	for consequence in narrative_consequence.resolved_consequences:
		if consequence.get("registered_stage", -1) == stage:
			legacy.resolved_consequences.append(consequence.duplicate())
	
	# Take relevant game state snapshot
	legacy.game_state_snapshot = {
		"cultural_preservation": game_state.get("cultural_preservation", 0),
		"morale": game_state.get("morale", 0),
		"resistance_strength": game_state.get("resistance_strength", 0),
		"education_level": game_state.get("education_level", 0)
	}
	
	# Store in appropriate legacy array
	match stage:
		0:
			stage_0_legacy.append(legacy)
		1:
			stage_1_legacy.append(legacy)
		2:
			stage_2_legacy.append(legacy)
	
	print("Archived legacy for Stage %d: %d choices, %d consequences" % [
		stage, 
		legacy.choices_made,
		legacy.resolved_consequences.size()
	])

func _verify_narrative_continuity(stage: int) -> Dictionary:
	"""Verify narrative continuity for the given stage"""
	var integrity_check = {
		"stage": stage,
		"continuous": true,
		"warnings": [],
		"orphaned_consequences": 0,
		"cross_stage_links": 0
	}
	
	if not narrative_consequence:
		integrity_check.continuous = false
		integrity_check.warnings.append("NarrativeConsequence system not available")
		return integrity_check
	
	# Check for orphaned consequences (consequences with no source event)
	for consequence_id in narrative_consequence.pending_consequences.keys():
		var consequence = narrative_consequence.pending_consequences[consequence_id]
		var source_event = consequence.get("source_event", "")
		
		if not narrative_consequence.has_made_choice(source_event):
			integrity_check.orphaned_consequences += 1
			integrity_check.warnings.append("Orphaned consequence: %s" % consequence_id)
	
	# Check cross-stage links
	integrity_check.cross_stage_links = cross_stage_consequences.size()
	
	if integrity_check.orphaned_consequences > 0:
		integrity_check.continuous = false
	
	return integrity_check

func get_full_narrative_arc() -> Dictionary:
	"""Get the complete narrative arc across all stages"""
	var arc = {
		"stage_0_legacy": stage_0_legacy.duplicate(true),
		"stage_1_legacy": stage_1_legacy.duplicate(true),
		"stage_2_legacy": stage_2_legacy.duplicate(true),
		"cross_stage_consequences": cross_stage_consequences.duplicate(true),
		"stage_transitions": stage_transitions.duplicate(true),
		"total_stages_completed": _count_completed_stages()
	}
	
	if narrative_consequence:
		arc.current_choices = narrative_consequence.choice_history.size()
		arc.current_pending = narrative_consequence.pending_consequences.size()
		arc.current_resolved = narrative_consequence.resolved_consequences.size()
	
	return arc

func _count_completed_stages() -> int:
	var count = 0
	if stage_0_legacy.size() > 0:
		count += 1
	if stage_1_legacy.size() > 0:
		count += 1
	if stage_2_legacy.size() > 0:
		count += 1
	return count

func get_stage_legacy(stage: int) -> Array[Dictionary]:
	"""Get legacy data for a specific stage"""
	match stage:
		0:
			return stage_0_legacy.duplicate(true)
		1:
			return stage_1_legacy.duplicate(true)
		2:
			return stage_2_legacy.duplicate(true)
	return []

func get_inheritance_preview(from_stage: int, to_stage: int, game_state: Dictionary) -> Array[Dictionary]:
	"""Preview what inheritance rules would apply for a transition"""
	return _apply_inheritance_rules(from_stage, to_stage, game_state)

func trigger_cross_stage_consequence(consequence_id: String, current_stage: int, game_state: Dictionary):
	"""Trigger a consequence that originated in a different stage"""
	if not cross_stage_consequences.has(consequence_id):
		return
	
	var tracking = cross_stage_consequences[consequence_id]
	var origin_stage = tracking.origin_stage
	
	print("Triggering cross-stage consequence: %s (Stage %d -> Stage %d)" % [
		consequence_id,
		origin_stage,
		current_stage
	])
	
	cross_stage_consequence_triggered.emit(consequence_id, origin_stage, current_stage)
	
	# Amplify based on stage
	var amplifier = _get_consequence_amplifier(consequence_id, current_stage)
	tracking.amplifier_used = amplifier
	tracking.triggered_at_turn = game_state.get("current_turn", 0)

func _get_consequence_amplifier(consequence_id: String, stage: int) -> float:
	"""Get amplifier value for consequence based on stage and type"""
	if not STAGE_AMPLIFIERS.has(stage):
		return 1.0
	
	var amplifiers = STAGE_AMPLIFIERS[stage]
	
	# Determine type from consequence_id
	if "cultural" in consequence_id.to_lower():
		return amplifiers.get("cultural", 1.0)
	elif "military" in consequence_id.to_lower():
		return amplifiers.get("military", 1.0)
	elif "resistance" in consequence_id.to_lower():
		return amplifiers.get("resistance", 1.0)
	
	return 1.0

func get_save_state() -> Dictionary:
	return {
		"stage_0_legacy": stage_0_legacy.duplicate(true),
		"stage_1_legacy": stage_1_legacy.duplicate(true),
		"stage_2_legacy": stage_2_legacy.duplicate(true),
		"cross_stage_consequences": cross_stage_consequences.duplicate(true),
		"stage_transitions": stage_transitions.duplicate(true)
	}

func load_save_state(state: Dictionary):
	stage_0_legacy = state.get("stage_0_legacy", [])
	stage_1_legacy = state.get("stage_1_legacy", [])
	stage_2_legacy = state.get("stage_2_legacy", [])
	cross_stage_consequences = state.get("cross_stage_consequences", {})
	stage_transitions = state.get("stage_transitions", [])
	
	print("Loaded cross-stage persistence: %d transitions" % stage_transitions.size())

func get_narrative_persistence_report() -> String:
	"""Generate a human-readable report of narrative persistence"""
	var report = "=== Narrative Consequence Persistence Report ===\n\n"
	
	report += "Stage Transitions: %d\n" % stage_transitions.size()
	for transition in stage_transitions:
		report += "  Stage %d -> %d: %d consequences migrated\n" % [
			transition.from_stage,
			transition.to_stage,
			transition.consequences_migrated
		]
	
	report += "\nStage Legacies:\n"
	report += "  Genesis (Stage 0): %d legacy entries\n" % stage_0_legacy.size()
	report += "  Colonial (Stage 1): %d legacy entries\n" % stage_1_legacy.size()
	report += "  Liberation (Stage 2): %d legacy entries\n" % stage_2_legacy.size()
	
	report += "\nCross-Stage Consequences: %d\n" % cross_stage_consequences.size()
	
	if narrative_consequence:
		report += "\nCurrent Narrative State:\n"
		var summary = narrative_consequence.get_narrative_summary()
		report += "  Total Choices: %d\n" % summary.total_choices
		report += "  Pending Consequences: %d\n" % summary.pending_consequences
		report += "  Resolved Consequences: %d\n" % summary.resolved_consequences
	
	return report
