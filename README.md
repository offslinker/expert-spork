# Rebel Rebel - Anti-4X Postcolonial Strategy Game

A narrative-driven, turn-based strategy game built with Godot 4.5 that subverts traditional 4X mechanics to explore postcolonial themes.

## Game Concept

Instead of "Explore, Expand, Exploit, Exterminate," players experience "Observe, Endure, Resist, Transform" through three distinct stages:

### Stage 1: Cultural Genesis
- Develop a small territory with villages
- Cultivate cultural traits and spiritual practices
- Research minor technologies
- Build foundational bonuses for later stages

### Stage 2: Colonial Occupation
- Face cultural suppression from foreign empires
- Maintain identity through hidden practices
- Great People emerge to inspire resistance
- Balance survival with cultural preservation

### Stage 3: Postcolonial Liberation
- Choose between armed resistance or cultural renaissance
- Manage resources: food, morale, education
- Victory through dignified survival, cultural rebirth, or global recognition

## Project Structure

```
rebelrebel/
├── data/                   # JSON data files for game content
│   ├── culture_data.json
│   ├── events_data.json
│   ├── great_people_data.json
│   └── technology_data.json
├── scenes/
│   └── main.tscn          # Main game scene
├── scripts/               # Core game systems
│   ├── game_manager.gd
│   ├── stage_manager.gd
│   ├── map.gd
│   ├── culture_system.gd
│   ├── development_system.gd
│   ├── great_people_system.gd
│   ├── empire_ai.gd
│   ├── resource_manager.gd
│   ├── event_system.gd
│   ├── suppression_system.gd
│   └── data_loader.gd
└── tests/                 # Unit tests for all systems
    └── test_*.gd
```

## Implemented Systems

### ✅ Core Mechanics
- **Turn-based Framework**: Signal-driven turn management
- **Stage System**: Three-stage progression (Genesis → Colonial → Liberation)
- **Map Generation**: Tile-based map with fog of colonization visibility
- **Resource Management**: Food, morale, education, resistance tracking

### ✅ Cultural Systems
- **Cultural Traits**: Ancestral wisdom, artisan tradition, communal farming
- **Spiritual Practices**: Harvest rituals, elder councils, sacred groves
- **Technology Tree**: Research system with prerequisites and bonuses
- **Great People**: Historical figures with progressive detail levels

### ✅ Colonial Mechanics
- **Cultural Suppression**: Practice banning and trait suppression
- **Empire AI**: Autonomous empires with expansion and diplomacy
- **Hidden Map**: Larger world map with inter-empire relations
- **Resistance**: Threshold-based resistance triggering

### ✅ Narrative Systems
- **Event System**: Choice-based narrative events with consequences
- **Data-Driven Content**: All descriptions stored in editable JSON files

## Key Features

### Data-Driven Design
All game content (cultural traits, technologies, events, great people) is stored in JSON files for easy editing without code changes.

### Historical Authenticity
Features real historical figures like:
- Taras Shevchenko (Poet of Resistance)
- Hryhorii Skovoroda (Wandering Philosopher)
- Lesya Ukrainka (Revolutionary Spirit)
- Ivan Franko (People's Educator)

### Progressive Revelation
Great People images evolve from silhouettes to detailed portraits as players progress, representing growing understanding and connection.

### Anti-4X Philosophy
- No traditional conquest mechanics
- Focus on cultural survival and transformation
- Oppression creates resistance, not submission
- Victory through dignity, not domination

## Technical Implementation

### Architecture
- **Modular Design**: Each system is independent and reusable
- **Signal-Based Communication**: Loose coupling between systems
- **Test Coverage**: Comprehensive unit tests for all mechanics
- **Clean Code**: Well-documented GDScript following best practices

### Systems Integration
All systems communicate through the main scene node hierarchy and signals:
```
Main
├── GameManager (turn control)
├── StageManager (stage transitions)
├── Map (territory and visibility)
├── CultureSystem (traits and practices)
├── DevelopmentSystem (technologies)
├── GreatPeopleSystem (historical figures)
├── EmpireAI (foreign powers)
├── ResourceManager (resources)
├── EventSystem (narrative)
├── SuppressionSystem (colonial oppression)
└── DataLoader (content loading)
```

## Running Tests

Tests are implemented using the GUT (Godot Unit Test) framework. Each system has comprehensive unit tests in the `tests/` directory.

## Development Status

**16 of 24 planned features implemented** (67% complete)

See [PROGRESS.md](PROGRESS.md) for detailed implementation status.

## Future Features

- Resistance movement procedural generation
- Stage 3 choice system (armed resistance vs cultural renaissance)
- Victory condition system
- Procedural cultural asset generation
- Stylized art pipeline
- Full UI implementation

## Design Philosophy

This game challenges the colonial narrative often present in strategy games by:
1. Centering the colonized perspective
2. Making cultural preservation a core mechanic
3. Showing resistance as a natural response to oppression
4. Offering multiple paths to dignified survival
5. Using historical figures as sources of inspiration

## License

[To be determined]

## Credits

Built with Godot Engine 4.5
