# Art Pipeline Documentation

## Overview
Rebel Rebel uses a simple stylized art pipeline based on ColorRect nodes for rapid development and a distinctive minimalist aesthetic.

## Visual Style
- **Minimalist**: Simple geometric shapes and solid colors
- **Cultural**: Earth tones and natural colors reflecting indigenous aesthetics
- **Functional**: Clear visual hierarchy and readable at all zoom levels

## Color Palette

### Terrain Colors
- **Empty/Land**: Beige/sand `#CCBF99` - represents open land
- **Forest**: Dark green `#337F33` - represents wooded areas
- **Mountain**: Gray `#808080` - represents elevated terrain
- **Water**: Blue `#3366B2` - represents rivers and lakes

### Settlement Colors
- **Player Village**: Golden `#CC9933` - represents player-controlled villages
- **Neutral Village**: Gray `#999999` - represents unaligned settlements
- **Enemy Village**: Red `#B23333` - represents colonizer-controlled settlements

### Fog of War
- **Hidden**: Almost black `#191919E6` (90% opacity) - unexplored territory
- **Explored**: Dark gray `#4C4C4C99` (60% opacity) - previously seen areas
- **Visible**: Transparent - currently visible areas

### UI Colors
- **Border**: Dark brown `#4C3319` - tile borders and highlights

## Tile System

### Specifications
- **Tile Size**: 32x32 pixels
- **Tile Spacing**: 2 pixels between tiles
- **Rendering**: ColorRect nodes for each tile component

### Tile Components
Each tile consists of:
1. **Base**: Terrain type (forest, mountain, water, etc.)
2. **Border**: Optional highlight border for selection/interaction
3. **Village Marker**: 60% size marker centered on tile for settlements
4. **Fog Overlay**: Visibility state overlay

## Future Expansion
The art pipeline is designed to be easily expandable:
- Replace ColorRect with sprite-based rendering
- Add texture overlays for more detail
- Implement shader effects for transitions
- Add particle effects for events

## Asset Creation Guidelines
1. **Keep it simple**: Focus on clear, readable visuals
2. **Use the palette**: Stick to defined colors for consistency
3. **Test visibility**: Ensure elements are visible at different zoom levels
4. **Cultural sensitivity**: Avoid stereotypes, use authentic inspiration
5. **Accessibility**: Ensure color-blind friendly palette

## Technical Implementation
- `tile_renderer.gd`: Main rendering system
- `map.gd`: Data model for map state
- Assets stored in: `data/art/tiles/`, `data/art/ui/`, `data/art/units/`

## Performance
- Lightweight ColorRect rendering
- Efficient update system (only modified tiles)
- Signal-based visibility updates
- Suitable for large maps (tested up to 40x30 tiles)
