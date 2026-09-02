# Shelves

Each risen house has a bookcase shelf with full-color target items in the empty slots.

## States (per slot)

- **Empty** — a solid, full-color copy of the required item sits on the shelf (same mesh and colorway, no hologram). Find a matching pile item.
- **Filled** — the matching item has been placed. Interact does nothing useful.

## Player-facing rules

- Look at a slot and press E.
- If the held item matches that slot's `(kenney_pack, kenney_model, variant)`, the item is placed and inventory clears.
- If it does not match: toast `"It doesn't go there"`. Item stays in hand.
- Empty-handed: prompt names the needed item.
- When **every** slot on that shelf is filled, the shelf grants a key (House 1) or completes the slice (House 2).

## V1 shelves

- House 1: **5** unique targets.
- House 2: **6** unique targets, different from House 1's set.

## Not yet

Rearranging placed items, multi-shelf rooms, recipe-shaped slots.
