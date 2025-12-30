# Replayability System Documentation

## Overview
The Replayability System ensures high replayability by selecting random subsets from large content pools for each playthrough. This prevents players from experiencing all content in a single run, encouraging multiple playthroughs.

## Core Concept: Subset Randomization

### The Problem
If all content is available in every playthrough, the game becomes predictable after one completion.

### The Solution
- Maintain large pools of content (50-100+ items per category)
- Each playthrough randomly selects a subset (20-30% of total pool)
- Different playthroughs have different available content
- Players must replay to experience all content

## Content Pools

### Cultural Traits
- **Total Pool Size**: 40-60 traits
- **Per Playthrough**: 10-15 traits
- **Categories**: Social, Spiritual, Practical, Artistic, Martial
- **Distribution**: Balanced by category percentages

### Events
- **Total Pool Size**: 100-150 events
- **Per Playthrough**: 30-40 events
- **Categories**: Cultural, Political, Economic, Crisis, Opportunity
- **Stage-Specific**: Some events only appear in certain game stages

### Challenges
- **Total Pool Size**: 30-50 challenges
- **Per Playthrough**: 5-10 challenges (difficulty dependent)
- **Categories**: Suppression, Resource Scarcity, Internal Conflict, External Threat

### Great People
- **Total Pool Size**: 40-60 historical figures
- **Per Playthrough**: 8-12 figures
- **Types**: Poets, Philosophers, Revolutionaries, Artists, Diplomats
- **Emergence**: Random based on game state

### Technologies/Developments
- **Total Pool Size**: 30-50 technologies
- **Per Playthrough**: 10-15 technologies
- **Types**: Agricultural, Artisan, Spiritual, Social

## Selection Algorithm

### Balanced Random Selection
1. Categorize all content by type
2. Define target distribution percentages
3. Select items proportionally from each category
4. Ensure minimum variety across categories

### Seed-Based Reproducibility
- Each playthrough has a random seed
- Same seed = same content selection
- Enables sharing of "interesting" seeds
- Useful for challenge runs or competitions

## Difficulty Integration

### Easy Mode
- More resources available
- Fewer challenges
- Lower suppression intensity
- 30% of challenge pool

### Normal Mode
- Balanced resources
- Standard challenges
- Baseline suppression
- 50% of challenge pool

### Hard Mode
- Scarce resources
- More challenges
- Intense suppression
- 70% of challenge pool

## Variety Scoring

The system can calculate how different two playthroughs are:

```
variety_score = (unique_traits + unique_events + unique_challenges) / total_content
```

- Score of 0.0: Identical playthroughs
- Score of 1.0: Completely different playthroughs
- Target: 0.6-0.8 average variety between consecutive plays

## Implementation Benefits

### Player Experience
- Each playthrough feels fresh and unique
- Multiple playthroughs required to see all content
- Encourages experimentation with different strategies
- Natural difficulty progression through randomization

### Content Management
- Easy to add new content to pools
- Automatic balancing through distribution percentages
- No manual curation of playthrough sets needed
- Scales well with content additions

### Replayability Metrics
- Estimated playthroughs to see 80% of content: 4-6 runs
- Estimated playthroughs to see 100% of content: 10-15 runs
- High replay value without artificial gating

## Integration Points

### Game Initialization
```gdscript
var replayability_system = get_node("ReplayabilitySystem")
var playthrough_content = replayability_system.generate_playthrough_content("normal")
```

### Event System
```gdscript
# Events check if they're in the current playthrough pool
if current_playthrough.events.has(event_id):
    trigger_event(event_id)
```

### Great People
```gdscript
# Only selected Great People can emerge
if current_playthrough.great_people.has(person_id):
    allow_emergence(person_id)
```

### Technologies
```gdscript
# Research tree limited to playthrough selection
available_tech = current_playthrough.technologies
```

## Future Enhancements

### Planned Features
1. **Meta-Progression**: Track seen content across saves
2. **Seed Sharing**: Share interesting playthroughs via seed codes
3. **Custom Pools**: Allow players to curate content pools
4. **Achievement Unlocks**: Unlock new pool items through achievements
5. **Narrative Threads**: Ensure coherent story arcs within random selections

### Balance Improvements
1. **Content Tagging**: Better categorization for selection
2. **Dependency Tracking**: Ensure prerequisite content is included
3. **Rarity Tiers**: Some content rarer than others
4. **Player Feedback**: Adjust distributions based on analytics

## Testing Replayability

### Automated Tests
- Verify different seeds produce different content
- Ensure category distributions are respected
- Check no duplicate selections within playthrough
- Validate difficulty modifiers apply correctly

### Manual Verification
- Play 3-5 complete runs
- Document content differences
- Calculate variety scores
- Ensure balanced difficulty across playthroughs

## Metrics to Track

### System Health
- Average variety score between playthroughs
- Distribution of category representation
- Seed uniqueness (no duplicate seed collisions)
- Content utilization (% of pool used across 10 playthroughs)

### Player Engagement
- Average playthroughs per player
- Content discovery rate
- Playthrough completion rate
- Difficulty distribution preference

---

**Status**: System implemented and functional
**Last Updated**: Implementation complete
**Next Review**: Post-launch analytics phase
