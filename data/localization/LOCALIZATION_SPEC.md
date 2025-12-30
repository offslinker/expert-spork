# Localization File Format Specification

## Version 1.0

## Overview
This specification defines the format for localization files in the Rebel Rebel game. All localization files are stored as JSON files in the `data/localization/` directory.

## File Naming Convention
- **Format**: `{language_code}.json`
- **Examples**: `en.json`, `es.json`, `fr.json`, `ar.json`, `sw.json`
- **Language codes**: ISO 639-1 two-letter codes (lowercase)

## File Structure

### Basic Structure
```json
{
  "key": "value",
  "another_key": "another value"
}
```

### Key Naming Convention
Keys use snake_case and follow a hierarchical structure:
- `{section}_{subsection}_{item}`
- Example: `menu_main_start`, `hud_resource_food`, `event_genesis_drought_title`

### Key Categories

#### 1. UI Elements
- **Menus**: `menu_{menu_name}_{element}`
  - Examples: `menu_main_start`, `menu_pause_resume`
- **HUD**: `hud_{element}`
  - Examples: `hud_turn`, `hud_food`
- **Settings**: `settings_{option}`
  - Examples: `settings_language`, `settings_volume`
- **Buttons**: `button_{action}`
  - Examples: `button_confirm`, `button_cancel`

#### 2. Game Content
- **Stages**: `stage_{stage_name}`
  - Examples: `stage_genesis`, `stage_colonial`, `stage_liberation`
- **Events**: `event_{stage}_{event_id}_{component}`
  - Examples: `event_genesis_drought_title`, `event_genesis_drought_description`
- **Traits**: `trait_{trait_id}_{component}`
  - Examples: `trait_warrior_culture_name`, `trait_warrior_culture_description`
- **Great People**: `great_person_{id}_{component}`
  - Examples: `great_person_poet_name`, `great_person_poet_description`

#### 3. Messages
- **Notifications**: `notification_{type}_{detail}`
  - Examples: `notification_save_success`, `notification_error_invalid_action`
- **Tutorial**: `tutorial_{stage}_{step}_{component}`
  - Examples: `tutorial_genesis_intro_title`, `tutorial_genesis_intro_text`

### Advanced Features

#### 1. Placeholders
Use `{placeholder_name}` for dynamic content:
```json
{
  "message_turn_complete": "Turn {turn_number} complete. Resources gained: {resources}",
  "great_person_emerged": "{name} has emerged as a {type}!"
}
```

#### 2. Pluralization Support
Use special keys for plural forms:
```json
{
  "village_count_one": "{count} village",
  "village_count_other": "{count} villages"
}
```

#### 3. Context Variants
Use suffixes for context-specific variants:
```json
{
  "resistance_strength": "Resistance Strength",
  "resistance_strength_short": "Resistance",
  "resistance_strength_description": "The overall strength of your resistance movement"
}
```

#### 4. Rich Text Support
Supports BBCode-style formatting:
```json
{
  "warning_low_morale": "[color=red][b]Warning:[/b][/color] Morale is critically low!"
}
```

## Required Keys

Every localization file must include these core keys:

### Main Menu
- `menu_main_start`
- `menu_main_load`
- `menu_main_settings`
- `menu_main_quit`

### Pause Menu
- `menu_pause_resume`
- `menu_pause_save`
- `menu_pause_load`
- `menu_pause_settings`
- `menu_pause_main_menu`

### HUD
- `hud_turn`
- `hud_food`
- `hud_morale`
- `hud_education`

### Stages
- `stage_genesis`
- `stage_colonial`
- `stage_liberation`

### Settings
- `settings_title`
- `settings_language`
- `settings_apply`
- `settings_cancel`

## Validation Rules

1. **No Missing Keys**: All keys present in the default language (English) must be present in all translations
2. **Placeholder Consistency**: Placeholders in translations must match the default language
3. **No Empty Values**: All keys must have non-empty string values
4. **Valid JSON**: Files must be valid JSON format
5. **UTF-8 Encoding**: All files must use UTF-8 encoding

## Best Practices

1. **Keep it Concise**: UI text should be brief but clear
2. **Cultural Sensitivity**: Translations should be culturally appropriate
3. **Context Comments**: Maintain a separate comments file for translators explaining context
4. **Test All Languages**: Ensure UI layouts work with all supported languages
5. **Avoid Concatenation**: Use placeholders instead of string concatenation
6. **Gender Neutrality**: Use gender-neutral language where possible
7. **Formal vs Informal**: Choose appropriate formality level for target audience

## Translation Workflow

1. **Update en.json**: Add new keys to the default English file
2. **Run Validator**: Use the localization validator to check for missing keys
3. **Translate**: Update all other language files with translations
4. **Test**: Load each language in-game and verify layouts and text
5. **Review**: Have native speakers review translations

## Language-Specific Considerations

### Right-to-Left Languages (Arabic, Hebrew)
- Set `text_direction` metadata key to `"rtl"`
- UI will automatically flip horizontally

### Character-Based Languages (Chinese, Japanese, Korean)
- May need wider line spacing
- Consider font size adjustments

### Long-Form Languages (German, Finnish)
- Text may be 30-40% longer than English
- Ensure UI elements can accommodate expansion

## Example Complete File

```json
{
  "_metadata": {
    "language_name": "English",
    "language_code": "en",
    "text_direction": "ltr",
    "version": "1.0"
  },
  "menu_main_start": "Start Game",
  "menu_main_load": "Load Game",
  "menu_main_settings": "Settings",
  "menu_main_quit": "Quit",
  "hud_turn": "Turn",
  "hud_food": "Food",
  "hud_morale": "Morale",
  "hud_education": "Education",
  "stage_genesis": "Genesis",
  "stage_colonial": "Colonial Era",
  "stage_liberation": "Liberation",
  "message_welcome": "Welcome to {game_name}!",
  "village_count_one": "{count} village",
  "village_count_other": "{count} villages"
}
```

## Validator Script

A validator script (`validate_localization.gd`) should check:
- All required keys are present
- No duplicate keys
- Placeholder consistency across languages
- Valid JSON format
- UTF-8 encoding
- No empty values

## Extension for Mods

Mods can provide their own localization files in:
`res://mods/{mod_id}/localization/{language_code}.json`

These will be merged with base game translations, with mod translations taking precedence for their own content keys.
