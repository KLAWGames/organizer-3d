# Backpack (stub)

Do not implement extra slots until this doc is promoted out of stub.

## Intent

The first loop is one item at a time on purpose. When that gets stale, the player earns more hands — the Librarian carry-capacity idea: 1, then 2, then 3, then many.

## Planned rules

- `Inventory.set_slot_count(n)` already exists for this.
- First upgrade is a world reward after a later pillar, not a shop.
- HUD grows a new empty square when `slot_count` increases.
- Pickup fills the first empty slot. Drop / deposit still uses a matching slot.

## Not yet

The upgrade pickup, a backpack mesh on the player, a full inventory screen.
