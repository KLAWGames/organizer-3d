# Inventory

Slot-based carry. Autoload `Inventory`.

## States

- `slot_count` starts at **1**.
- `slots` length always equals `slot_count`.
- Full when every slot is occupied.

## Player-facing rules

- Pickup fails if full. HUD toast: `"Hands full"`.
- Hold **Q** to throw: look with the mouse to aim, then hold Q. The longer you hold, the farther it goes. Release Q to launch. Esc cancels and keeps the item.
- The held item is visible in-hand (lower right of the view).
- Hold **F** to inspect: movement and look pause, mouse-drag rotates the item, release F or Esc returns it to the hand.
- Using a key or placing on a shelf consumes the matching held item.

## API (keep this)

```
can_pickup() -> bool
add(item: ItemDefinition) -> bool
remove_first(id: StringName) -> ItemDefinition
take_first_held() -> ItemDefinition
first_held() -> ItemDefinition
held_items() -> Array[ItemDefinition]
set_slot_count(n: int)
```

## Not yet

Multiple slots, backpack UI pages, hotbar swapping. See [backpack.md](backpack.md).
