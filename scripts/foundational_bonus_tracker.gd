extends Node

signal foundational_bonus_earned(bonus: Dictionary)
signal stage_multiplier_applied(stage: int, multipliers: Dictionary)

var development_system
var stage_manager
var resource_manager

# Track which bonuses were earned in Stage 1
var stage1_bonuses: Array[Dictionary] = []

# Stage multipliers for each foundational bonus
const STAGE_MULTIPLIERS = {
	"colonial": {  # Stage 2
		"multiplier": 1.5,
		"description": "Colonial resistance benefits from early foundations"
	},
	"liberation": {  # Stage 3
		"multiplier": 2.0,
		"description": "Liberation movements built on strong foundations"
	}
}

# Foundational bonus types and their cross-stage effects
const FOUNDATIONAL_TYPES = {
	"ancestral_wisdom": {
		"name": "Ancestral Wisdom",
		"genesis_effect": {"education": 0.1, "morale": 0.05},
		"colonial_effect": {"resistance": 0.08, "cultural_preservation": 0.1},
		"liberation_effect": {"diplomatic_power": 0.12, "unity": 0.1}
	},
	"artisan_tradition": {
		"name": "Artisan Tradition",
		"genesis_effect": {"morale": 0.1, "food": 0.05},
		"colonial_effect": {"cultural_output": 0.15, "identity_strength": 0.1},
		"liberation_effect": {"economic_independence": 0.12, "soft_power": 0.1}
	},
	"agricultural_mastery": {
		"name": "Agricultural Mastery",
		"genesis_effect": {"food": 0.2, "morale": 0.05},
		"colonial_effect": {"food": 0.15, "population_stability": 0.1},
		"liberation_effect": {"food": 0.12, "self_sufficiency": 0.15}
	},
	"spiritual_depth": {
		"name": "Spiritual Depth",
		"genesis_effect": {"morale": 0.15, "unity": 0.1},
		"colonial_effect": {"resistance": 0.1, "identity_strength": 0.15},
		"liberation_effect": {"morale": 0.1, "unity": 0.2}
	},
	"oral_tradition": {
		"name": "Oral Tradition",
		"genesis_effect": {"education": 0.08, "morale": 0.07},
		"colonial_effect": {"cultural_preservation": 0.15, "resistance": 0.05},
		"liberation_effect": {"cultural_output": 0.12, "identity_strength": 0.1}
	},
	"community_solidarity": {
		"name": "Community Solidarity",
		"genesis_effect": {"morale": 0.1, "unity": 0.1},
		"colonial_effect": {"resistance": 0.12, "population_loyalty": 0.1},
		"liberation_effect": {"unity": 0.15, "resistance": 0.1}
	},
	"healing_knowledge": {
		"name": "Healing Knowledge",
		"genesis_effect": {"morale": 0.08, "education": 0.07},
		"colonial_effect": {"population_stability": 0.1, "morale": 0.08},
		"liberation_effect": {"morale": 0.1, "recovery_rate": 0.15}
	},
	"diplomatic_networks": {
		"name": "Diplomatic Networks",
		"genesis_effect": {"food": 0.05, "morale": 0.05},
		"colonial_effect": {"information_gathering": 0.1, "resistance": 0.05},
		"liberation_effect": {"diplomatic_power": 0.2, "international_support": 0.15}
	}
}

func _ready():
	print("Foundational Bonus Tracker initialized")

func initialize(ds, sm, rm):
	development_system = ds
	stage_manager = sm
	resource_manager = rm
	
	if stage_manager:
		stage_manager.stage_changed.connect(_on_stage_changed)

func earn_foundational_bonus(bonus_type: String) -> bool:
	if not FOUNDATIONAL_TYPES.has(bonus_type):
		push_error("Unknown foundational bonus type: " + bonus_type)
		return false
	
	# Check if already earned
	for bonus in stage1_bonuses:
		if bonus.type == bonus_type:
			print("Foundational bonus already earned: " + bonus_type)
			return false
	
	var bonus_def = FOUNDATIONAL_TYPES[bonus_type]
	
	var bonus = {
		"type": bonus_type,
		"name": bonus_def.name,
		"earned_turn": get_current_turn(),
		"genesis_effect": bonus_def.genesis_effect.duplicate(),
		"colonial_effect": bonus_def.colonial_effect.duplicate(),
		"liberation_effect": bonus_def.liberation_effect.duplicate()
	}
	
	stage1_bonuses.append(bonus)
	
	# Apply genesis effect immediately
	_apply_bonus_effects(bonus.genesis_effect)
	
	foundational_bonus_earned.emit(bonus)
	print("Earned foundational bonus: " + bonus.name)
	
	return true

func get_current_turn() -> int:
	var game_manager = get_node_or_null("/root/Main/GameManager")
	if game_manager:
		return game_manager.current_turn
	return 0

func _apply_bonus_effects(effects: Dictionary):
	if not resource_manager:
		return
	
	# Effects are applied as percentage modifiers
	# They need to be tracked and applied each turn
	# For now, just print them
	for effect_type in effects:
		var value = effects[effect_type]
		print("  Effect: %s +%.1f%%" % [effect_type, value * 100.0])

func _on_stage_changed(new_stage: int):
	print("Stage changed to: %d - Applying foundational bonuses" % new_stage)
	
	if new_stage == 1:  # Colonial stage
		_apply_colonial_bonuses()
	elif new_stage == 2:  # Liberation stage
		_apply_liberation_bonuses()

func _apply_colonial_bonuses():
	var multipliers = {}
	
	for bonus in stage1_bonuses:
		print("Applying colonial effect for: " + bonus.name)
		var effects = bonus.colonial_effect.duplicate()
		
		# Apply stage multiplier
		for effect_type in effects:
			effects[effect_type] *= STAGE_MULTIPLIERS.colonial.multiplier
			
			if not multipliers.has(effect_type):
				multipliers[effect_type] = 0.0
			multipliers[effect_type] += effects[effect_type]
		
		_apply_bonus_effects(effects)
	
	stage_multiplier_applied.emit(1, multipliers)

func _apply_liberation_bonuses():
	var multipliers = {}
	
	for bonus in stage1_bonuses:
		print("Applying liberation effect for: " + bonus.name)
		var effects = bonus.liberation_effect.duplicate()
		
		# Apply stage multiplier
		for effect_type in effects:
			effects[effect_type] *= STAGE_MULTIPLIERS.liberation.multiplier
			
			if not multipliers.has(effect_type):
				multipliers[effect_type] = 0.0
			multipliers[effect_type] += effects[effect_type]
		
		_apply_bonus_effects(effects)
	
	stage_multiplier_applied.emit(2, multipliers)

func get_active_multipliers(stage: int) -> Dictionary:
	var multipliers = {}
	
	if stage == 0:  # Genesis
		for bonus in stage1_bonuses:
			for effect_type in bonus.genesis_effect:
				if not multipliers.has(effect_type):
					multipliers[effect_type] = 0.0
				multipliers[effect_type] += bonus.genesis_effect[effect_type]
	
	elif stage == 1:  # Colonial
		for bonus in stage1_bonuses:
			for effect_type in bonus.colonial_effect:
				if not multipliers.has(effect_type):
					multipliers[effect_type] = 0.0
				var value = bonus.colonial_effect[effect_type] * STAGE_MULTIPLIERS.colonial.multiplier
				multipliers[effect_type] += value
	
	elif stage == 2:  # Liberation
		for bonus in stage1_bonuses:
			for effect_type in bonus.liberation_effect:
				if not multipliers.has(effect_type):
					multipliers[effect_type] = 0.0
				var value = bonus.liberation_effect[effect_type] * STAGE_MULTIPLIERS.liberation.multiplier
				multipliers[effect_type] += value
	
	return multipliers

func get_multiplier(effect_type: String) -> float:
	if not stage_manager:
		return 0.0
	
	var current_stage = stage_manager.get_current_stage()
	var multipliers = get_active_multipliers(current_stage)
	
	return multipliers.get(effect_type, 0.0)

func get_available_bonuses() -> Array:
	var available = []
	
	for bonus_type in FOUNDATIONAL_TYPES:
		var is_earned = false
		for earned_bonus in stage1_bonuses:
			if earned_bonus.type == bonus_type:
				is_earned = true
				break
		
		if not is_earned:
			available.append(bonus_type)
	
	return available

func get_earned_bonuses() -> Array[Dictionary]:
	return stage1_bonuses.duplicate()

func get_bonus_impact_preview(bonus_type: String) -> Dictionary:
	if not FOUNDATIONAL_TYPES.has(bonus_type):
		return {}
	
	var bonus_def = FOUNDATIONAL_TYPES[bonus_type]
	
	return {
		"name": bonus_def.name,
		"genesis": bonus_def.genesis_effect,
		"colonial": _apply_multiplier_to_effects(bonus_def.colonial_effect, STAGE_MULTIPLIERS.colonial.multiplier),
		"liberation": _apply_multiplier_to_effects(bonus_def.liberation_effect, STAGE_MULTIPLIERS.liberation.multiplier)
	}

func _apply_multiplier_to_effects(effects: Dictionary, multiplier: float) -> Dictionary:
	var result = {}
	for effect_type in effects:
		result[effect_type] = effects[effect_type] * multiplier
	return result

func get_summary() -> String:
	var text = "Foundational Bonuses Earned: %d\n" % stage1_bonuses.size()
	text += "================================\n"
	
	if stage1_bonuses.is_empty():
		text += "No foundational bonuses earned yet.\n"
		return text
	
	for bonus in stage1_bonuses:
		text += "\n%s (Turn %d)\n" % [bonus.name, bonus.earned_turn]
		
		if stage_manager:
			var current_stage = stage_manager.get_current_stage()
			
			if current_stage == 0:
				text += "  Current Effects (Genesis):\n"
				for effect in bonus.genesis_effect:
					text += "    %s: +%.1f%%\n" % [effect, bonus.genesis_effect[effect] * 100.0]
			
			elif current_stage == 1:
				text += "  Current Effects (Colonial):\n"
				for effect in bonus.colonial_effect:
					var value = bonus.colonial_effect[effect] * STAGE_MULTIPLIERS.colonial.multiplier
					text += "    %s: +%.1f%%\n" % [effect, value * 100.0]
			
			elif current_stage == 2:
				text += "  Current Effects (Liberation):\n"
				for effect in bonus.liberation_effect:
					var value = bonus.liberation_effect[effect] * STAGE_MULTIPLIERS.liberation.multiplier
					text += "    %s: +%.1f%%\n" % [effect, value * 100.0]
	
	return text

func get_stage_impact_summary(stage: int) -> Dictionary:
	var multipliers = get_active_multipliers(stage)
	
	return {
		"stage": stage,
		"bonus_count": stage1_bonuses.size(),
		"multipliers": multipliers,
		"total_power": _calculate_total_power(multipliers)
	}

func _calculate_total_power(multipliers: Dictionary) -> float:
	var total = 0.0
	for value in multipliers.values():
		total += value
	return total

func get_save_data() -> Dictionary:
	return {
		"stage1_bonuses": stage1_bonuses
	}

func load_save_data(data: Dictionary):
	if data.has("stage1_bonuses"):
		stage1_bonuses.clear()
		for bonus_data in data.stage1_bonuses:
			stage1_bonuses.append(bonus_data)
		
		print("Loaded %d foundational bonuses" % stage1_bonuses.size())
