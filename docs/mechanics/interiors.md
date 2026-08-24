# Interiors

When the player is inside a risen house, the rest of the world disappears and the house reads as a dollhouse set.

## States

- **Outside** — camera renders the `world` layer and interiors. Walls opaque. Normal environment.
- **Inside** — camera drops the `world` layer. Environment background is black. That house's exterior shell materials fade to about 25% alpha. Furniture and items stay opaque.

## Player-facing rules

- An `InteriorZone` (`Area3D`) covers the room. Enter / exit drives the look.
- Only the current house stays visible. Terrain, other buildings, and pillars vanish (black void).
- Leaving the doorway restores the town.

## Implementation notes

- Render layers: `world` for terrain / other buildings / pillars; house contents and shell on an interior layer.
- Duplicate shell materials per house before fading so one house does not fade another.
- Zone is disabled until the building has risen.

## Not yet

Multi-floor cutaways, windows that show a fake exterior, furniture fading.
