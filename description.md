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

The colonizer actively establishes cultural influence centers within player territory, converting portions of the population and attempting to steal great people and cultural assets. Players must actively compete for cultural dominance while maintaining their identity against systematic suppression.


## Stage 3: Postcolonial Liberation

The player chooses between armed resistance or cultural renaissance.

Armed resistance path involves military unit management and potential dependency on foreign military assistance with long-term consequences. The goal is eventually to protect some army and force peace treaties. It is impossible to beat foreign empires militarily through conventional warfare.

Guerrilla tactics and fortifications form the core defensive strategy. Hidden supply line disruption mechanics offer a high-risk, high-reward path to weaken colonial forces, though such attacks may trigger severe civilian reprisals. Foreign military assistance provides temporary advantages but creates lasting dependencies that affect postcolonial sovereignty. Players must carefully balance immediate military needs against long-term political autonomy. 

Cultural renaissance path focuses on cultural output, influence building, and soft power projection. The colonizers will build their own cultural influence centers in the player’s territory, so the player must compete for cultural dominance.
They will convert some population to their culture and steal great people and cultural assets. The player must find ways to reclaim and revitalize their culture through strategic cultural investments and narrative choices.

Resource management becomes critical: balancing food, morale, and education while avoiding collapse. Each resource type has cascading effects on population stability, cultural output, and resistance capabilities.

Victory is not domination, but dignified survival, cultural rebirth, or global recognition. Multiple victory conditions allow for different play styles and narrative outcomes:
* Survival: Maintain national identity and territorial integrity through the occupation period
* Cultural Rebirth: Achieve cultural dominance and reclaim population from colonizer influence
* Global Recognition: Gain international support and legitimacy for independence through soft power
* Diplomatic Autonomy: Successfully navigate postcolonial geopolitics to establish a sovereign nation recognized by former colonial powers
TODO: add more victory conditions.

## Stylization & Realism

The game world is stylized and symbolic, but includes real historical figures as playable or advisory characters.

Events and mechanics are metaphorical, not literal recreations of history.

All pictures start with very simple styles. All description stored in some text files for easy editing. (It might be YAML or JSON format or multiple text files.)


## Core Features

* Turn-based gameplay with limited map visibility (“fog of colonization”) 
* AI units coming from outside the visible map. There is a hidden to player map with empire borders and some hidden empire relations including wars.
* Dynamic cultural traits and suppression mechanics with trait emergence during gameplay
* Event-driven narrative choices with procedural event generation based on game state
* Procedural generation of cultural assets and resistance movements for high replayability
* No traditional “explore, expand, exploit, exterminate”—instead: observe, endure, resist, transform
* There are many options, but each game will have only some small subset of them. So the replayability is high.
* the great people system is there, but the great people are poets, philosophers, revolutionaries, etc. They based on real historical figures, the information about them is stored in some text files for easy editing. The images of the great people start with very simple styles. Initially, the image is just a silhouette with the name of the person. Later, when the player progresses, more details are added to the image.
* Map visualization with cultural influence indicators to show territorial and cultural dynamics
* Comprehensive UI system with resource displays, action menus, and event narrative presentation


## Multi-language support

The game supports multiple languages. All text content is stored in external files for easy localization.
It is possible to add new languages by providing translations in the specified format.
The game supports switching languages in the settings menu.
A localization file format specification and parser ensure consistent translation management across all game content.


## Modding Support

The game is designed to be easily moddable. Players can create and share custom scenarios, cultural traits, and events.
Each skill/ability/great person/event is defined in external files, allowing for easy addition and modification. Each item is specified by a unique ID (UUID) to avoid conflicts.
A mod loader system allows seamless integration of custom content without overwriting core game files.
There is a script that allows generating summary of all available items in the game, including those added by mods. This summary can be exported to a text file or markdown for easy reference.


## UI Design

The UI is clean and minimalistic, focusing on clarity and ease of use.
Requirements:

* Main game screen with resource indicators, action menus, and event notifications
* All actions can be performed using keyboard shortcuts that are displayed near the corresponding buttons.
* If possible the elements are expanded to multiple lines to show more information without cluttering the UI.
* There are no scrolling text areas. All text is fully visible.
* Every button is clickable and has a tooltip explaining its function.
