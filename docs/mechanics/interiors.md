# Interiors

The town stays visible when you walk into a house. Walls stay opaque.

## States

- **Outside** — house may still be underground until its pillar is pressed.
- **Inside** — `InteriorZone` tracks that you are in that house (for item drop layers). Lighting and the town stay as they are.

## Player-facing rules

- Entering a house does not black out the world.
- Walls do not fade, blink, or turn see-through.
- Wall, floor, sofa, and bookcase colliders match the visible meshes so pile items cannot pass through them.

## Implementation notes

- Walls use simple box colliders around the room so items stay inside. Sofa and bookcases use one box each.
- Zone is disabled until the building has risen.

## Not yet

Per-polygon hole cutting, shader-based camera-x-ray, furniture fading, multi-floor cutaways.
