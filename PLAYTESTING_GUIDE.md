# Playtesting Guide for Rebel Rebel

## Overview
This guide provides structured playtesting procedures for all three game stages to ensure comprehensive quality assurance.

## Playtesting Checklist

### Stage 1: Genesis - Village-Based Development
- [ ] Start new game and verify main menu functionality
- [ ] Confirm resource initialization (food, morale, education)
- [ ] Test cultural trait selection and cultivation
- [ ] Verify spiritual practices system
- [ ] Test minor technology development
- [ ] Confirm foundational bonuses are tracked
- [ ] Test internal development choices
- [ ] Verify "fog of colonization" visibility mechanics
- [ ] Test turn progression and resource changes
- [ ] Verify Great People emergence in Stage 1
- [ ] Test event system triggers and choices
- [ ] Confirm narrative consequence tracking
- [ ] Test save/load during Stage 1
- [ ] Verify language switching works
- [ ] Test accessibility features (colorblind mode, text scaling)

### Stage 2: Colonial - Suppression and Resistance
- [ ] Verify smooth transition from Stage 1
- [ ] Confirm foreign empire AI appears and expands
- [ ] Test cultural suppression mechanics
- [ ] Verify population loyalty system
- [ ] Test colonizer cultural influence centers
- [ ] Confirm Great People protection/theft mechanics
- [ ] Test resistance movement generation
- [ ] Verify hidden map with empire borders
- [ ] Test inter-empire relations and wars
- [ ] Confirm dangerous flourishing mechanics
- [ ] Test extermination risk triggers
- [ ] Verify cultural identity maintenance
- [ ] Test resource scarcity and allocation
- [ ] Confirm morale breakdown cascading effects
- [ ] Test education impact on resistance
- [ ] Verify territory control display
- [ ] Test save/load during Stage 2
- [ ] Confirm Stage 1 bonuses carry over correctly

### Stage 3: Liberation - Resistance or Renaissance
- [ ] Verify smooth transition from Stage 2
- [ ] Confirm binary path choice presentation (armed vs cultural)
- [ ] **Armed Resistance Path:**
  - [ ] Test military unit management
  - [ ] Verify guerrilla tactics mechanics
  - [ ] Test fortification system
  - [ ] Confirm supply line mechanics
  - [ ] Test civilian reprisal consequences
  - [ ] Verify foreign military assistance
  - [ ] Test dependency tracking impacts
  - [ ] Confirm conventional warfare options
  - [ ] Test diplomatic peace treaty mechanics
- [ ] **Cultural Renaissance Path:**
  - [ ] Test soft power projection
  - [ ] Verify cultural output generation
  - [ ] Test population conversion resistance
  - [ ] Confirm global recognition metrics
  - [ ] Test cultural reclamation mechanics
  - [ ] Verify influence projection system
- [ ] Test all victory conditions:
  - [ ] Dignified survival
  - [ ] Cultural rebirth
  - [ ] Global recognition
  - [ ] Diplomatic autonomy
  - [ ] Military liberation
- [ ] Verify ending variations based on choices
- [ ] Test sovereignty vs dependency visualization
- [ ] Confirm consequence tree shows full game arc
- [ ] Test save/load during Stage 3
- [ ] Verify all cross-stage persistence works

### UI/UX Testing
- [ ] Main menu: Start Game, Load Game, Settings, Exit
- [ ] Settings menu: Language, Accessibility, Audio
- [ ] In-game HUD: Turn number, resources, objectives
- [ ] Action menus: Clear options and descriptions
- [ ] Event dialogs: Readable text, clear choices
- [ ] Pause menu: Save, Load, Settings, Resume
- [ ] Territory control panel: Loyalty display
- [ ] Hidden map viewer: Empire borders visible
- [ ] Consequence tree visualizer: Clear progression
- [ ] Great People cards: Proper images/silhouettes
- [ ] Tutorial popups: Helpful and timely
- [ ] End game summary: Complete statistics

### Audio Testing
- [ ] Background music for each stage
- [ ] UI interaction sound effects
- [ ] Event notification sounds
- [ ] Stage transition audio
- [ ] Volume controls work correctly
- [ ] Audio mute functionality

### Replayability Testing
- [ ] Start multiple new games, verify different:
  - [ ] Cultural traits available
  - [ ] Spiritual practices offered
  - [ ] Minor technologies presented
  - [ ] Great People emerging
  - [ ] Events triggered
  - [ ] Foreign empire personalities
  - [ ] Resistance movements generated
- [ ] Confirm subset randomization works
- [ ] Verify procedural generation quality

### Performance Testing
- [ ] Monitor frame rate during normal gameplay
- [ ] Check memory usage over extended play session
- [ ] Test performance with large event history
- [ ] Verify quick save/load times
- [ ] Check for any memory leaks
- [ ] Test performance on different screen sizes

### Bug Documentation
- Document all bugs found in BUG_TRACKER.md with:
  - Steps to reproduce
  - Expected behavior
  - Actual behavior
  - Severity (Critical, High, Medium, Low)
  - Stage/System affected

## Playtesting Sessions

### Session Log Format
```
Date: YYYY-MM-DD
Tester: [Name]
Duration: [Hours]
Focus Area: [Stage/System]

Findings:
- [Issue/Observation 1]
- [Issue/Observation 2]
...

Bugs Filed: [Bug IDs if applicable]
```

## Success Criteria
- All three stages playable from start to finish
- All victory paths achievable
- No critical or high-severity bugs
- Performance stable throughout gameplay
- UI/UX intuitive and clear
- Replayability systems functioning
- Save/load system reliable
- Accessibility features working
