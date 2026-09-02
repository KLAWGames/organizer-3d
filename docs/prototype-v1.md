# Prototype v1

A single Godot 4.7 first-person level: keys unlock pillars, pillars raise rooms, shelves ask for five (then six) colored kit items hidden in a physics pile.

## Win condition

House 2's 6-slot shelf is filled.

## Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| E or left click | Interact (pickup, place on shelf, use key, press button) |
| Q (hold) | Charge throw along look; longer hold = farther; release to launch |
| F (hold) | Inspect / rotate held item |
| Shift (hold) | Zoom |
| Escape | Cancel throw or inspect; then release mouse |

## Layout

Empty dirt field.

- **Start table** next to Pillar 1 with a gold key (already in the world).
- **Pillar 1** locked until that key is used, then green. Press → House 1 rises.
- **House 1** — Furniture Kit room, 5-slot bookcase shelf with full-color targets, 400 physics items on the floor. Five unique (model, colorway) targets appear once each.
- Filling House 1's shelf grants a key.
- **Pillar 2** locked until that key is used. Press → House 2 rises.
- **House 2** — another shelf room with **6** full-color targets and a new 400-item pile.

## Out of scope

Merge, backpack upgrades, working recipe posters, extra pillars, a full town, third-person, combat.
