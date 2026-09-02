# Buildings

Houses start underground and rise when their unlocked pillar is pressed. Rooms are assembled from Kenney Furniture Kit tiles on that kit's 1 m corner-origin grid, scaled so ceilings are about 3 m and a standing player fits through the doorway. Door faces the field. Walls meet at corners (`wall` + `wallCorner`).

## States

- **Buried** — below the field, collision off, interior zone off.
- **Rising** — tweening up for about 2 seconds. Collision still off.
- **Risen** — at rest. Collision on. Interior zone on. Physics pile spawns.

## Player-facing rules

- `RisingBuilding.rise()` is the only way a house appears.
- House 1: 5-slot shelf + 400-item pile.
- House 2: 6-slot shelf + a new 400-item pile.
- Bookcases are scaled to the 0.48 m item cell so targets sit on the shelves.
- Keep spawn and pillars clear of footprints.

## Not yet

Multi-room interiors, locked doors, furniture the player can rearrange, towns with streets.
