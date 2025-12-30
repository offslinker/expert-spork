# Historical Figure Advisor System

## Overview
The Advisor System provides contextual guidance through Great People who emerged during gameplay. Advisors comment on player decisions, offer strategic suggestions, and provide historical perspective based on their personality and expertise.

## Core Concept

### Advisors as Narrative Guides
Rather than a mechanical tutorial system, advisors provide:
- **Contextual commentary** on game state and player choices
- **Strategic suggestions** based on their expertise areas
- **Moral perspective** on difficult decisions
- **Historical parallels** to enrich the narrative

### Dynamic Opinions
Advisors develop opinions about the player's approach:
- Support choices aligned with their values
- Criticize decisions contrary to their philosophy
- Offer warnings when they see risks
- Provide encouragement during difficult times

## Advisor Archetypes

### Poet
- **Personality**: Idealistic
- **Focus**: Cultural preservation, morale, identity
- **Style**: Poetic metaphors and emotional appeals
- **Concerns**: Cultural erosion, language loss, artistic suppression
- **Typical Advice**: "Culture is the soul's language - without it, we are silenced forever."

### Philosopher
- **Personality**: Balanced
- **Focus**: Ethics, long-term consequences, sovereignty
- **Style**: Analytical and contemplative
- **Concerns**: Moral compromises, dependency, autonomy
- **Typical Advice**: "Consider not just what we gain today, but what we owe tomorrow."

### Revolutionary
- **Personality**: Bold
- **Focus**: Military resistance, liberation, independence
- **Style**: Direct action and decisive language
- **Concerns**: Oppression, colonial control, foreign interference
- **Typical Advice**: "The time for words has passed. Only action brings freedom."

### Educator
- **Personality**: Pragmatic
- **Focus**: Education, knowledge, future generations
- **Style**: Pedagogical and instructive
- **Concerns**: Cultural suppression, ignorance, lost wisdom
- **Typical Advice**: "Teach the children well, for they are tomorrow's hope."

### Artist
- **Personality**: Idealistic
- **Focus**: Cultural expression, beauty, heritage
- **Style**: Emotive and aesthetic
- **Concerns**: Loss of cultural beauty, suppression of expression
- **Typical Advice**: "Art is resistance made beautiful."

### Diplomat
- **Personality**: Cautious
- **Focus**: International relations, negotiation, peace
- **Style**: Measured and strategic
- **Concerns**: Isolation, unnecessary conflict, diplomatic failures
- **Typical Advice**: "Words can achieve what weapons cannot."

## Message Types

### Advice
Strategic suggestions for current situation
- Triggered by: Player actions, game state changes
- Tone: Helpful, constructive
- Example: "Strengthen education now to prepare for future challenges."

### Warning
Alerts about potential dangers or negative consequences
- Triggered by: Risky decisions, dangerous game states
- Tone: Concerned, urgent
- Example: "This path leads to dependency that will haunt future generations."

### Encouragement
Positive reinforcement and morale support
- Triggered by: Difficult times, player achievements
- Tone: Supportive, inspiring
- Example: "Your resilience in these dark times lights the way forward."

### Opinion
Commentary on specific player choices
- Triggered by: Major decisions, policy changes
- Tone: Evaluative, reflective
- Example: "A difficult choice, but one that preserves our core values."

### Strategic Insight
Deeper analysis of game situation
- Triggered by: Complex situations, stage transitions
- Tone: Analytical, informative
- Example: "The colonial power's internal conflicts create opportunity for us."

### Historical Parallel
Connecting current events to historical examples
- Triggered by: Similar situations to past events
- Tone: Educational, perspective-giving
- Example: "As our ancestors endured the great drought, so must we endure this trial."

## Contextual Guidance System

### Game State Analysis
Advisors evaluate multiple factors:
- Current game stage (Genesis/Colonial/Liberation)
- Resource levels (food, morale, education)
- Cultural suppression intensity
- Military situation
- Foreign relationships
- Recent player decisions

### Personalized Responses
Based on their archetype and personality:
- **Pragmatic** advisors focus on practical outcomes
- **Idealistic** advisors emphasize principles and values
- **Cautious** advisors highlight risks
- **Bold** advisors push for decisive action
- **Balanced** advisors consider multiple perspectives

### Opinion Evolution
Advisor opinions change over time:
- **Starting Opinion**: 50/100 (neutral)
- **Increases**: Actions aligned with their values
- **Decreases**: Actions contrary to their philosophy
- **Range**: 0-100
  - 80+: Strongly supportive
  - 60-79: Supportive
  - 40-59: Neutral
  - 20-39: Critical
  - 0-19: Strongly opposed

## Integration Points

### Stage Transitions
Advisors comment on major stage changes:
```gdscript
# When entering Colonial stage
advisor_system.on_stage_transition(StageManager.Stage.COLONIAL)
# Poet might say: "Our song grows quiet under foreign rule"
# Revolutionary might say: "The time to resist begins now"
```

### Major Decisions
Advisors weigh in on critical choices:
```gdscript
# When considering foreign aid
var advice = advisor_system.get_contextual_advice(advisor_id, {
    "decision": "accept_foreign_aid",
    "sovereignty_risk": 70,
    "military_benefit": 80
})
# Philosopher warns about dependency
# Revolutionary might support if it aids liberation
```

### Resource Crises
Advisors provide perspective during hardship:
```gdscript
# When morale is low
if morale < 30:
    advisor_system.trigger_encouragement(game_state)
    # Educator: "This darkness will pass. Keep hope alive."
```

### Victory/Defeat
Advisors provide final commentary:
```gdscript
# At game end
var final_thoughts = advisor_system.get_endgame_reflections(victory_type)
# Each advisor reflects on the journey and outcome
```

## Player Benefits

### Strategic Value
- Hints about optimal strategies without hand-holding
- Warnings about potential pitfalls
- Suggestions for alternative approaches

### Narrative Depth
- Personalized storytelling through multiple perspectives
- Emotional investment in advisor relationships
- Richer understanding of game themes

### Replayability
- Different advisors in each playthrough (via replayability system)
- New perspectives on familiar situations
- Varied strategic guidance

## Implementation Details

### Advisor Activation
```gdscript
# Advisor emerges as Great Person
great_people_system.person_emerged.connect(_on_person_emerged)

func _on_person_emerged(person_data):
    if person_data.has_advisor_role:
        advisor_system.add_advisor(person_data.id, person_data.type, person_data.name)
```

### Triggering Advice
```gdscript
# Manual trigger for specific context
var advice = advisor_system.get_contextual_advice(advisor_id, {
    "stage": current_stage,
    "morale": current_morale,
    "recent_decision": "accept_treaty"
})

# Automatic trigger on game events
advisor_system.on_event_occurred("cultural_suppression", {
    "severity": 80,
    "affected_population": 70
})
```

### Displaying Messages
```gdscript
# Connect to signal
advisor_system.advisor_message_available.connect(_on_advisor_message)

func _on_advisor_message(figure_id, message):
    # Show in UI
    show_advisor_popup(figure_id, message)
```

## Testing Checklist

- [x] Advisors can be added and removed
- [x] Contextual advice generated appropriately
- [x] Opinions evolve based on player choices
- [x] Different archetypes provide varied perspectives
- [x] Messages are triggered by game events
- [x] Save/load preserves advisor state
- [ ] UI displays advisor messages clearly
- [ ] Player can review advisor message history
- [ ] Advisors provide endgame reflections

## Future Enhancements

### Planned Features
1. **Advisor Conflicts**: Advisors disagree with each other
2. **Advisor Retirement**: Advisors can leave if too opposed to player
3. **Special Events**: Advisor-specific narrative events
4. **Player Response**: Allow player to acknowledge or dismiss advice
5. **Influence Tracking**: Show how following advice affects outcomes

### Narrative Improvements
1. **Deeper Personalities**: More nuanced advisor characterization
2. **Relationship Dynamics**: Advisors interact with each other
3. **Personal Stories**: Background narratives for each advisor
4. **Dynamic Dialogue**: More varied response templates
5. **Cultural Specificity**: Localized advisor archetypes

---

**Status**: Core system implemented and functional
**Integration**: Connected to Great People and game state
**Testing**: Unit tests passing, needs UI integration testing
**Next Steps**: UI polish and player feedback integration
