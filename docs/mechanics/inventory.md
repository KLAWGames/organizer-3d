# Inventory

Slot-based carry. Autoload `Inventory`.

## States

- `slot_count` starts at **1**.
- `slots` is an array of `ItemDefinition` or empty. Length always equals `slot_count`.
- Full when every slot is occupied.

## Player-facing rules

- Pickup fails if full. HUD toast: `"Hands full"`.
- Drop (Q) places the first occupied slot's item on the ground in front of the player and clears that slot.
- Deposit at a pillar consumes the matching held item (the first slot that matches).
- HUD is a row of squares. Empty squares are empty. Filled squares show the item icon or name.

## API (keep this)

```
can_pickup() -> bool
add(item: ItemDefinition) -> bool
remove_first(id: StringName) -> ItemDefinition
held_items() -> Array[ItemDefinition]
set_slot_count(n: int)  # unused in v1, required later
```

## Not yet

Multiple slots, backpack UI pages, hotbar swapping. See [backpack.md](backpack.md).
