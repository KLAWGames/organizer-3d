# Prototype v1

A single Godot 4.7 first-person level that plays the core loop end to end.

## Win condition

House 2 has risen. The player has deposited a red rock, a lantern, and a baseball at Pillar 2 and pressed its button.

## Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| E or left click | Interact (pickup, deposit, press) |
| Q | Drop held item at feet |
| Escape | Release / recapture mouse |

## Layout

Empty dirt field.

- **Pillar 1** near the spawn. Green light. No item requirements.
- **House 1** starts buried. Rises when Pillar 1 is pressed. One room, door on the field side, clutter, three key items, 8–12 decoys.
- **Pillar 2** a short walk from House 1. Red until the three key items are deposited, then green.
- **House 2** starts buried near Pillar 2. Smaller teaser shell with a table and a non-functional poster. Rises when Pillar 2 is pressed.

## Content list

Key items (must be depositable at Pillar 2): `red_rock`, `lantern`, `baseball`.

Decoys (pickable, occupy the slot, rejected at Pillar 2): household clutter from the Furniture Kit.

## Out of scope

Merge, backpack upgrades, working recipe posters, extra pillars, a full town, third-person, combat.
