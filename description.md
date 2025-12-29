# Anti-4X Postcolonial Strategy Game
Build a stylized, single-player, turn-based strategy game using the Godot engine. The game is a narrative-driven anti-4X experience inspired by Civilization, but subverts its mechanics to explore postcolonial themes. The player controls a single nation through three distinct stages:

## Stage 1: Cultural Genesis

The player begins with a small territory of villages.

Gameplay focuses on internal development: cultivating minor technologies, spiritual practices, and cultural traits.

Players earn foundational bonuses (e.g., ancestral wisdom, artisan skills) that carry into later stages.

Exploration is limited and symbolic—players are more “discovered” than discoverers.

## Stage 2: Colonial Occupation

A foreign empire expands into the player’s territory.

The player must survive cultural suppression, maintain identity, and foster resistance.

“Great People” emerge—poets, philosophers, revolutionaries—who inspire internal movements.

Cultural flourishing is possible but dangerous: too much progress may trigger extermination efforts by the colonizer.

Military liberation is an option, but comes with dependency on external powers and long-term consequences.


## Stage 3: Postcolonial Liberation
The player chooses between armed resistance or cultural renaissance.

Resource management becomes critical: balancing food, morale, and education while avoiding collapse.

Victory is not domination, but dignified survival, cultural rebirth, or global recognition.

## Stylization & Realism

The game world is stylized and symbolic, but includes real historical figures as playable or advisory characters.

Events and mechanics are metaphorical, not literal recreations of history.

All pictures start with very simple styles. All description stored in some text files for easy editing. (It might be YAML or JSON format or multiple text files.)


## Core Features

* Turn-based gameplay with limited map visibility (“fog of colonization”) 
* AI units coming from outside the visible map. There is a hidden to player map with empire borders and some hidden empire relations including wars.
* Dynamic cultural traits and suppression mechanics
* Event-driven narrative choices
* Procedural generation of cultural assets and resistance movements
* No traditional “explore, expand, exploit, exterminate”—instead: observe, endure, resist, transform
* There are many options, but each game will have only some small subset of them. So the replayability is high.
* the great people system is there, but the great people are poets, philosophers, revolutionaries, etc. They based on real historical figures, the information about them is stored in some text files for easy editing. The images of the great people start with very simple styles. Initially, the image is just a silhouette with the name of the person. Later, when the player progresses, more details are added to the image.


## Multi-language support

The game supports multiple languages. All text content is stored in external files for easy localization.
It is possible to add new languages by providing translations in the specified format.
The game supports switching languages in the settings menu.

## Modding Support

The game is designed to be easily moddable. Players can create and share custom scenarios, cultural traits, and events.
Each skill/ability/great person/event is defined in external files, allowing for easy addition and modification. Each item is specified by a unique ID (UUID) to avoid conflicts.
There is a script that allows generating summary of all available items in the game, including those added by mods. This summary can be exported to a text file or markdown for easy reference.
