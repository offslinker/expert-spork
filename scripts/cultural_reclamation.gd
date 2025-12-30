extends Node

# Cultural Reclamation Mechanics with Strategic Depth
# Advanced system for reclaiming cultural spaces, practices, and identity from colonial influence

signal reclamation_project_started(project: Dictionary)
signal reclamation_progress_made(project_id: String, progress: float)
signal reclamation_completed(project_id: String, results: Dictionary)
signal strategic_choice_required(options: Array)
signal cultural_space_reclaimed(space: Dictionary)
signal resistance_synergy_activated(synergy: Dictionary)
signal reclamation_setback(project_id: String, cause: String)
signal multi_layered_impact_achieved(impact: Dictionary)

enum ReclamationLayer {
	INDIVIDUAL,      # Personal identity reclamation
	COMMUNITY,       # Local community level
	TERRITORIAL,     # Geographic/spatial reclamation
	INSTITUTIONAL,   # Creating lasting institutions
	SYMBOLIC,        # Symbolic and psychological space
	SYSTEMIC         # Fundamental system change
}

enum ReclamationStrategy {
	SUBTLE_INFILTRATION,    # Gradual, low-risk approach
	BOLD_DECLARATION,       # High-visibility, high-risk
	PARALLEL_CONSTRUCTION,  # Build alternative systems
	DIRECT_CONFRONTATION,   # Challenge colonial dominance head-on
	SYNCRETISM,            # Blend and transform
	PRESERVATION            # Protect what remains
}

class ReclamationProject:
	var project_id: String
	var name: String
	var description: String
	var layer: ReclamationLayer
	var strategy: ReclamationStrategy
	var progress: float = 0.0
	var required_progress: float = 100.0
	var turns_invested: int = 0
	var resources_invested: Dictionary = {}
	var effectiveness_multiplier: float = 1.0
	var risk_level: float = 0.5
	var benefits: Dictionary = {}
	var strategic_advantages: Array = []
	var synergies: Array = []  # Projects that synergize with this one
	var dependencies: Array = []  # Required predecessor projects
	var is_complete: bool = false
	var completion_rewards: Dictionary = {}
	
	func _init(p_id: String, p_name: String, p_layer: ReclamationLayer):
		project_id = p_id
		name = p_name
		layer = p_layer
	
	func advance_progress(amount: float):
		progress = min(required_progress, progress + amount)
		if progress >= required_progress:
			is_complete = true
	
	func get_progress_percentage() -> float:
		return (progress / required_progress) * 100.0
	
	func can_start(completed_projects: Array) -> bool:
		for dep in dependencies:
			if not dep in completed_projects:
				return false
		return true

class CulturalSpace:
	var space_id: String
	var space_type: String  # "physical", "linguistic", "artistic", "educational", etc.
	var indigenous_control: float = 0.0  # 0-100
	var colonial_control: float = 100.0  # 0-100
	var contested_level: float = 0.0     # How actively contested
	var visibility: float = 0.5          # How visible to outside world
	var strategic_value: float = 1.0
	var reclamation_difficulty: float = 1.0
	
	func _init(p_id: String, p_type: String):
		space_id = p_id
		space_type = p_type
	
	func is_reclaimed() -> bool:
		return indigenous_control > 70.0
	
	func is_contested() -> bool:
		return abs(indigenous_control - colonial_control) < 30.0
	
	func reclaim(amount: float):
		indigenous_control = min(100.0, indigenous_control + amount)
		colonial_control = max(0.0, colonial_control - (amount * 0.8))
		contested_level = abs(indigenous_control - colonial_control) / 100.0

var cultural_dominance
var cultural_renaissance
var resource_manager
var suppression_system
var resistance_movement

var active_projects: Dictionary = {}  # project_id -> ReclamationProject
var completed_projects: Array = []
var cultural_spaces: Dictionary = {}  # space_id -> CulturalSpace
var strategic_momentum: float = 0.0
var reclamation_expertise: float = 0.0  # Increases with successful projects

# Available reclamation project templates
var project_templates: Dictionary = {}

func _ready():
	print("Cultural Reclamation system initialized")
	await get_tree().process_frame
	
	cultural_dominance = get_node_or_null("../CulturalDominance")
	cultural_renaissance = get_node_or_null("../CulturalRenaissance")
	resource_manager = get_node_or_null("../ResourceManager")
	suppression_system = get_node_or_null("../SuppressionSystem")
	resistance_movement = get_node_or_null("../ResistanceMovement")
	
	initialize_project_templates()
	initialize_cultural_spaces()

func initialize_project_templates():
	project_templates = {
		"language_nests": {
			"name": "Language Immersion Nests",
			"layer": ReclamationLayer.COMMUNITY,
			"strategy": ReclamationStrategy.SUBTLE_INFILTRATION,
			"description": "Create small, hidden language learning spaces for children",
			"required_progress": 80.0,
			"base_risk": 0.3,
			"costs": {"resources": 30, "education": 20, "morale": 10},
			"benefits": {
				"linguistic_preservation": 25,
				"youth_engagement": 20,
				"generational_continuity": 30
			},
			"strategic_advantages": ["language_foundation", "elder_engagement"],
			"synergies": ["oral_history", "cultural_festivals"],
			"dependencies": []
		},
		"oral_history": {
			"name": "Oral History Documentation",
			"layer": ReclamationLayer.INDIVIDUAL,
			"strategy": ReclamationStrategy.PRESERVATION,
			"description": "Record and preserve stories from elders",
			"required_progress": 60.0,
			"base_risk": 0.15,
			"costs": {"resources": 20, "education": 15},
			"benefits": {
				"cultural_knowledge": 30,
				"elder_wisdom": 25,
				"historical_continuity": 20
			},
			"strategic_advantages": ["counter_narrative", "legitimacy"],
			"synergies": ["language_nests", "cultural_archives"],
			"dependencies": []
		},
		"public_art": {
			"name": "Reclaim Public Spaces Through Art",
			"layer": ReclamationLayer.TERRITORIAL,
			"strategy": ReclamationStrategy.BOLD_DECLARATION,
			"description": "Install indigenous art in public spaces",
			"required_progress": 100.0,
			"base_risk": 0.65,
			"costs": {"resources": 45, "political_capital": 30, "morale": 15},
			"benefits": {
				"territorial_claim": 35,
				"visibility": 40,
				"symbolic_power": 30,
				"morale": 25
			},
			"strategic_advantages": ["public_presence", "territorial_marking"],
			"synergies": ["cultural_festivals", "media_campaigns"],
			"dependencies": []
		},
		"cultural_archives": {
			"name": "Establish Cultural Archives",
			"layer": ReclamationLayer.INSTITUTIONAL,
			"strategy": ReclamationStrategy.PARALLEL_CONSTRUCTION,
			"description": "Build permanent repository of cultural knowledge",
			"required_progress": 150.0,
			"base_risk": 0.4,
			"costs": {"resources": 80, "education": 40, "political_capital": 35},
			"benefits": {
				"institutional_power": 40,
				"knowledge_permanence": 50,
				"legitimacy": 35,
				"international_recognition": 25
			},
			"strategic_advantages": ["institutional_legitimacy", "permanence"],
			"synergies": ["oral_history", "academic_programs"],
			"dependencies": ["oral_history"]
		},
		"traditional_governance": {
			"name": "Revive Traditional Governance",
			"layer": ReclamationLayer.SYSTEMIC,
			"strategy": ReclamationStrategy.PARALLEL_CONSTRUCTION,
			"description": "Reestablish traditional decision-making structures",
			"required_progress": 200.0,
			"base_risk": 0.75,
			"costs": {"resources": 100, "political_capital": 80, "morale": 30},
			"benefits": {
				"sovereignty": 60,
				"systemic_change": 55,
				"legitimacy": 50,
				"self_determination": 70
			},
			"strategic_advantages": ["parallel_authority", "sovereignty_claim"],
			"synergies": ["cultural_archives", "legal_advocacy"],
			"dependencies": ["cultural_archives", "public_art"]
		},
		"academic_programs": {
			"name": "Indigenous Studies Programs",
			"layer": ReclamationLayer.INSTITUTIONAL,
			"strategy": ReclamationStrategy.SYNCRETISM,
			"description": "Establish academic programs within existing universities",
			"required_progress": 120.0,
			"base_risk": 0.35,
			"costs": {"resources": 70, "education": 50, "political_capital": 40},
			"benefits": {
				"intellectual_legitimacy": 45,
				"youth_education": 40,
				"institutional_presence": 35,
				"scholarly_output": 30
			},
			"strategic_advantages": ["academic_credibility", "institutional_access"],
			"synergies": ["cultural_archives", "language_programs"],
			"dependencies": ["oral_history"]
		},
		"cultural_festivals": {
			"name": "Revitalize Traditional Festivals",
			"layer": ReclamationLayer.COMMUNITY,
			"strategy": ReclamationStrategy.BOLD_DECLARATION,
			"description": "Host large-scale cultural celebrations",
			"required_progress": 90.0,
			"base_risk": 0.5,
			"costs": {"resources": 50, "morale": 20, "political_capital": 25},
			"benefits": {
				"community_cohesion": 40,
				"visibility": 45,
				"morale": 35,
				"cultural_vitality": 30
			},
			"strategic_advantages": ["mass_mobilization", "joy_as_resistance"],
			"synergies": ["public_art", "language_nests", "media_campaigns"],
			"dependencies": []
		},
		"media_campaigns": {
			"name": "Indigenous Media Network",
			"layer": ReclamationLayer.TERRITORIAL,
			"strategy": ReclamationStrategy.PARALLEL_CONSTRUCTION,
			"description": "Create independent indigenous media outlets",
			"required_progress": 140.0,
			"base_risk": 0.55,
			"costs": {"resources": 90, "political_capital": 50, "education": 35},
			"benefits": {
				"narrative_control": 50,
				"media_presence": 55,
				"counter_propaganda": 40,
				"international_reach": 35
			},
			"strategic_advantages": ["narrative_power", "information_sovereignty"],
			"synergies": ["cultural_festivals", "legal_advocacy", "academic_programs"],
			"dependencies": ["oral_history"]
		},
		"legal_advocacy": {
			"name": "Indigenous Legal Rights Campaign",
			"layer": ReclamationLayer.INSTITUTIONAL,
			"strategy": ReclamationStrategy.DIRECT_CONFRONTATION,
			"description": "Challenge colonial laws and assert indigenous rights",
			"required_progress": 160.0,
			"base_risk": 0.7,
			"costs": {"resources": 85, "political_capital": 70, "education": 45},
			"benefits": {
				"legal_recognition": 60,
				"rights_advancement": 55,
				"legitimacy": 45,
				"international_support": 40
			},
			"strategic_advantages": ["legal_precedent", "rights_framework"],
			"synergies": ["traditional_governance", "academic_programs"],
			"dependencies": ["cultural_archives"]
		},
		"sacred_site_reclamation": {
			"name": "Reclaim Sacred Sites",
			"layer": ReclamationLayer.SYMBOLIC,
			"strategy": ReclamationStrategy.DIRECT_CONFRONTATION,
			"description": "Assert control over spiritually significant locations",
			"required_progress": 110.0,
			"base_risk": 0.8,
			"costs": {"resources": 60, "morale": 25, "political_capital": 50},
			"benefits": {
				"spiritual_power": 50,
				"symbolic_victory": 55,
				"morale": 40,
				"territorial_claim": 35
			},
			"strategic_advantages": ["spiritual_legitimacy", "symbolic_power"],
			"synergies": ["traditional_governance", "legal_advocacy"],
			"dependencies": []
		},
		"language_programs": {
			"name": "Comprehensive Language Programs",
			"layer": ReclamationLayer.SYSTEMIC,
			"strategy": ReclamationStrategy.PARALLEL_CONSTRUCTION,
			"description": "Full-scale language revitalization initiative",
			"required_progress": 180.0,
			"base_risk": 0.45,
			"costs": {"resources": 95, "education": 70, "political_capital": 40},
			"benefits": {
				"linguistic_sovereignty": 65,
				"cultural_transmission": 60,
				"identity_strength": 55,
				"systemic_change": 45
			},
			"strategic_advantages": ["linguistic_autonomy", "generational_continuity"],
			"synergies": ["language_nests", "academic_programs", "media_campaigns"],
			"dependencies": ["language_nests", "academic_programs"]
		}
	}

func initialize_cultural_spaces():
	# Define cultural spaces to reclaim
	cultural_spaces = {
		"linguistic_space": create_cultural_space("linguistic_space", "linguistic"),
		"artistic_space": create_cultural_space("artistic_space", "artistic"),
		"educational_space": create_cultural_space("educational_space", "educational"),
		"spiritual_space": create_cultural_space("spiritual_space", "spiritual"),
		"political_space": create_cultural_space("political_space", "political"),
		"media_space": create_cultural_space("media_space", "media"),
		"public_space": create_cultural_space("public_space", "physical")
	}
	
	# Set initial control levels (colonizer starts dominant)
	for space in cultural_spaces.values():
		space.indigenous_control = 20.0 + randf() * 15.0
		space.colonial_control = 100.0 - space.indigenous_control

func create_cultural_space(id: String, type: String) -> CulturalSpace:
	var space = CulturalSpace.new(id, type)
	space.strategic_value = randf_range(0.7, 1.3)
	space.reclamation_difficulty = randf_range(0.8, 1.5)
	return space

func start_reclamation_project(template_key: String) -> Dictionary:
	if not project_templates.has(template_key):
		return {"error": "Unknown project template"}
	
	var template = project_templates[template_key]
	
	# Check if already active
	if active_projects.has(template_key):
		return {"error": "Project already active"}
	
	# Check dependencies
	var project = create_project_from_template(template_key, template)
	if not project.can_start(completed_projects):
		return {"error": "Dependencies not met", "dependencies": project.dependencies}
	
	# Check costs
	if not can_afford_project(template):
		return {"error": "Cannot afford project", "costs": template.costs}
	
	# Pay costs
	pay_project_costs(template.costs)
	
	# Start project
	active_projects[template_key] = project
	
	reclamation_project_started.emit({
		"project_id": template_key,
		"name": project.name,
		"layer": ReclamationLayer.keys()[project.layer],
		"strategy": ReclamationStrategy.keys()[project.strategy]
	})
	
	return {
		"success": true,
		"project": project,
		"strategic_advantages": project.strategic_advantages
	}

func create_project_from_template(key: String, template: Dictionary) -> ReclamationProject:
	var project = ReclamationProject.new(key, template.name, template.layer)
	project.description = template.description
	project.strategy = template.strategy
	project.required_progress = template.required_progress
	project.risk_level = template.base_risk
	project.benefits = template.benefits.duplicate()
	project.strategic_advantages = template.strategic_advantages.duplicate()
	project.synergies = template.get("synergies", [])
	project.dependencies = template.get("dependencies", [])
	
	return project

func can_afford_project(template: Dictionary) -> bool:
	if not resource_manager:
		return true
	
	for resource in template.costs:
		var available = resource_manager.get_resource(resource)
		if available < template.costs[resource]:
			return false
	
	return true

func pay_project_costs(costs: Dictionary):
	if not resource_manager:
		return
	
	for resource in costs:
		resource_manager.add_resource(resource, -costs[resource])

func advance_project(project_id: String, investment: Dictionary) -> Dictionary:
	if not active_projects.has(project_id):
		return {"error": "Project not active"}
	
	var project = active_projects[project_id]
	
	# Calculate progress based on investment
	var base_progress = 10.0
	var resource_bonus = 0.0
	var synergy_bonus = 0.0
	
	# Resources invested increase progress
	for resource in investment:
		resource_bonus += investment[resource] * 0.2
	
	# Check for synergies with completed projects
	for synergy_project in project.synergies:
		if synergy_project in completed_projects:
			synergy_bonus += 5.0
	
	# Apply expertise multiplier
	var expertise_multiplier = 1.0 + (reclamation_expertise * 0.01)
	
	# Calculate total progress
	var total_progress = (base_progress + resource_bonus + synergy_bonus) * expertise_multiplier
	total_progress *= project.effectiveness_multiplier
	
	# Random variation
	total_progress *= randf_range(0.8, 1.2)
	
	# Check for setbacks (based on risk and suppression)
	if check_for_setback(project):
		var setback_amount = total_progress * randf_range(0.3, 0.6)
		total_progress -= setback_amount
		reclamation_setback.emit(project_id, "colonial_interference")
	
	project.advance_progress(total_progress)
	project.turns_invested += 1
	
	# Track resources invested
	for resource in investment:
		if not project.resources_invested.has(resource):
			project.resources_invested[resource] = 0
		project.resources_invested[resource] += investment[resource]
	
	reclamation_progress_made.emit(project_id, project.get_progress_percentage())
	
	# Check for completion
	if project.is_complete:
		return complete_project(project_id)
	
	return {
		"success": true,
		"progress": project.get_progress_percentage(),
		"turns_invested": project.turns_invested
	}

func check_for_setback(project: ReclamationProject) -> bool:
	var base_setback_chance = project.risk_level
	
	# Suppression increases setback chance
	if suppression_system:
		var suppression_level = suppression_system.get_suppression_level()
		base_setback_chance += suppression_level * 0.2
	
	# Strategic momentum reduces setback chance
	base_setback_chance -= strategic_momentum * 0.1
	
	return randf() < base_setback_chance

func complete_project(project_id: String) -> Dictionary:
	var project = active_projects[project_id]
	
	# Apply benefits
	apply_project_benefits(project)
	
	# Reclaim relevant cultural space
	reclaim_cultural_space_from_project(project)
	
	# Move to completed
	completed_projects.append(project_id)
	active_projects.erase(project_id)
	
	# Increase expertise
	reclamation_expertise += 5.0
	strategic_momentum += 10.0
	strategic_momentum = min(100.0, strategic_momentum)
	
	# Check for multi-layered impact
	var impact = calculate_multi_layered_impact(project)
	if impact.layers.size() > 1:
		multi_layered_impact_achieved.emit(impact)
	
	# Check for resistance synergies
	check_resistance_synergies(project)
	
	reclamation_completed.emit(project_id, {
		"project": project.name,
		"benefits": project.benefits,
		"impact": impact
	})
	
	return {
		"success": true,
		"project_completed": project.name,
		"multi_layered_impact": impact,
		"strategic_advantages": project.strategic_advantages
	}

func apply_project_benefits(project: ReclamationProject):
	for benefit_type in project.benefits:
		var amount = project.benefits[benefit_type]
		
		# Apply to appropriate systems
		match benefit_type:
			"morale":
				if resource_manager:
					resource_manager.add_resource("morale", amount)
			"linguistic_preservation", "linguistic_sovereignty":
				# Apply to cultural space
				if cultural_spaces.has("linguistic_space"):
					cultural_spaces["linguistic_space"].reclaim(amount)
			"institutional_power", "institutional_legitimacy":
				# Boost overall cultural influence
				if cultural_dominance:
					cultural_dominance.adjust_indigenous_influence(amount)
			"sovereignty", "self_determination":
				# Major strategic victories
				if cultural_renaissance:
					cultural_renaissance.add_soft_power("diplomatic", amount)

func reclaim_cultural_space_from_project(project: ReclamationProject):
	# Map project layers to cultural spaces
	var space_mapping = {
		ReclamationLayer.INDIVIDUAL: ["linguistic_space"],
		ReclamationLayer.COMMUNITY: ["public_space", "spiritual_space"],
		ReclamationLayer.TERRITORIAL: ["public_space", "artistic_space"],
		ReclamationLayer.INSTITUTIONAL: ["educational_space", "political_space"],
		ReclamationLayer.SYMBOLIC: ["spiritual_space", "artistic_space"],
		ReclamationLayer.SYSTEMIC: ["political_space", "media_space", "educational_space"]
	}
	
	if space_mapping.has(project.layer):
		var spaces = space_mapping[project.layer]
		for space_id in spaces:
			if cultural_spaces.has(space_id):
				var reclaim_amount = 15.0 + (reclamation_expertise * 0.5)
				cultural_spaces[space_id].reclaim(reclaim_amount)
				
				if cultural_spaces[space_id].is_reclaimed():
					cultural_space_reclaimed.emit({
						"space": space_id,
						"type": cultural_spaces[space_id].space_type
					})

func calculate_multi_layered_impact(project: ReclamationProject) -> Dictionary:
	var impact = {
		"layers": [],
		"total_impact_score": 0.0,
		"cascading_effects": []
	}
	
	# Check what layers this project affects
	impact.layers.append(ReclamationLayer.keys()[project.layer])
	
	# Check for cascading effects to other layers
	for synergy in project.synergies:
		if synergy in completed_projects:
			var synergy_template = project_templates.get(synergy, {})
			if synergy_template.has("layer"):
				var layer_name = ReclamationLayer.keys()[synergy_template.layer]
				if not layer_name in impact.layers:
					impact.layers.append(layer_name)
					impact.cascading_effects.append("Synergy with " + synergy)
	
	# Calculate total impact score
	impact.total_impact_score = project.benefits.values().reduce(func(acc, val): return acc + val, 0)
	impact.total_impact_score *= (1.0 + (impact.layers.size() * 0.2))
	
	return impact

func check_resistance_synergies(project: ReclamationProject):
	# Check if reclamation creates synergies with armed resistance
	if not resistance_movement:
		return
	
	var synergy = {
		"project": project.name,
		"type": "",
		"benefit": 0.0
	}
	
	match project.layer:
		ReclamationLayer.INSTITUTIONAL:
			synergy.type = "LEGITIMACY_BOOST"
			synergy.benefit = 15.0
		ReclamationLayer.SYSTEMIC:
			synergy.type = "PARALLEL_AUTHORITY"
			synergy.benefit = 25.0
		ReclamationLayer.TERRITORIAL:
			synergy.type = "SAFE_SPACES"
			synergy.benefit = 12.0
		ReclamationLayer.SYMBOLIC:
			synergy.type = "MORALE_MULTIPLIER"
			synergy.benefit = 10.0
	
	if synergy.benefit > 0:
		resistance_synergy_activated.emit(synergy)

func get_strategic_choices() -> Array:
	var choices = []
	
	# Analyze current situation
	var urgent_spaces = get_most_contested_spaces()
	var available_projects = get_available_project_templates()
	
	# Generate strategic options
	for space in urgent_spaces:
		var relevant_projects = get_projects_for_space(space, available_projects)
		for proj_key in relevant_projects:
			var template = project_templates[proj_key]
			choices.append({
				"project_key": proj_key,
				"name": template.name,
				"space": space.space_id,
				"strategy": ReclamationStrategy.keys()[template.strategy],
				"risk_reward": calculate_risk_reward(template),
				"urgency": space.contested_level
			})
	
	# Sort by strategic value
	choices.sort_custom(func(a, b): return a.risk_reward > b.risk_reward)
	
	strategic_choice_required.emit(choices)
	return choices

func get_most_contested_spaces() -> Array:
	var contested = []
	for space in cultural_spaces.values():
		if space.is_contested():
			contested.append(space)
	
	contested.sort_custom(func(a, b): return a.strategic_value > b.strategic_value)
	return contested.slice(0, min(3, contested.size()))

func get_available_project_templates() -> Array:
	var available = []
	for key in project_templates:
		if not key in active_projects and not key in completed_projects:
			var template = project_templates[key]
			var project = create_project_from_template(key, template)
			if project.can_start(completed_projects):
				available.append(key)
	return available

func get_projects_for_space(space: CulturalSpace, available_projects: Array) -> Array:
	var relevant = []
	
	var space_to_layers = {
		"linguistic": [ReclamationLayer.INDIVIDUAL, ReclamationLayer.SYSTEMIC],
		"artistic": [ReclamationLayer.TERRITORIAL, ReclamationLayer.SYMBOLIC],
		"educational": [ReclamationLayer.INSTITUTIONAL, ReclamationLayer.SYSTEMIC],
		"spiritual": [ReclamationLayer.SYMBOLIC, ReclamationLayer.COMMUNITY],
		"political": [ReclamationLayer.INSTITUTIONAL, ReclamationLayer.SYSTEMIC],
		"media": [ReclamationLayer.TERRITORIAL, ReclamationLayer.INSTITUTIONAL],
		"physical": [ReclamationLayer.TERRITORIAL, ReclamationLayer.COMMUNITY]
	}
	
	var relevant_layers = space_to_layers.get(space.space_type, [])
	
	for proj_key in available_projects:
		var template = project_templates[proj_key]
		if template.layer in relevant_layers:
			relevant.append(proj_key)
	
	return relevant

func calculate_risk_reward(template: Dictionary) -> float:
	var reward_score = 0.0
	for val in template.benefits.values():
		reward_score += val
	
	var risk_penalty = template.base_risk * 50.0
	return reward_score - risk_penalty

func process_turn():
	# Decay strategic momentum
	strategic_momentum *= 0.95
	
	# Check active projects
	for project in active_projects.values():
		# Natural progress for low-risk projects
		if project.risk_level < 0.3:
			project.advance_progress(2.0)

func get_status() -> Dictionary:
	return {
		"active_projects": active_projects.size(),
		"completed_projects": completed_projects.size(),
		"reclamation_expertise": reclamation_expertise,
		"strategic_momentum": strategic_momentum,
		"reclaimed_spaces": get_reclaimed_space_count(),
		"contested_spaces": get_contested_space_count()
	}

func get_reclaimed_space_count() -> int:
	var count = 0
	for space in cultural_spaces.values():
		if space.is_reclaimed():
			count += 1
	return count

func get_contested_space_count() -> int:
	var count = 0
	for space in cultural_spaces.values():
		if space.is_contested():
			count += 1
	return count

func get_cultural_space(space_id: String) -> CulturalSpace:
	return cultural_spaces.get(space_id, null)

func get_active_project(project_id: String) -> ReclamationProject:
	return active_projects.get(project_id, null)
