# Buildings

Houses start underground and rise when their pillar is pressed.

## States

- **Buried** — below the field, collision off, interior zone off.
- **Rising** — tweening up for about 2 seconds. Collision still off.
- **Risen** — at rest on the field. Collision on. Interior zone on.

## Player-facing rules

- `RisingBuilding.rise()` is the only way a house appears.
- House 1 is one room with a door opening toward the field, furniture clutter, key items, and decoys.
- House 2 is a smaller teaser: table and a poster mesh that does not craft. No new pillar in v1.
- The player should not be standing in the footprint when a house rises. V1 does not need a shove; keep spawn and pillars clear of the footprints.

## Not yet

Multi-room interiors, locked doors, furniture the player can rearrange, towns with streets.
