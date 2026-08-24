# Pillars

A pillar is a stone column with a button and a status light. Data: `PillarDefinition` in `data/pillars/`.

## Resource fields

- `id: StringName`
- `required_item_ids: Array[StringName]`
- `unlocks_building_id: StringName`

## States

`waiting_items` → `ready` → `used`

- Starts in `waiting_items` if it still needs items, otherwise `ready`.
- Light is **red** in `waiting_items`, **green** in `ready`, **dim / off** in `used`.
- Press is only legal in `ready`. Press moves to `used` and asks `GameState` to rise `unlocks_building_id`.

## Player-facing rules

- Interact while `waiting_items` and holding a required item: deposit that one item, consume it from inventory, toast `"Deposited <name>"`.
- Interact while `waiting_items` and holding a non-required item: reject, toast `"It doesn't want that"`. Item stays in inventory.
- Interact while `waiting_items` and empty-handed: show remaining needs in the prompt. No state change.
- Interact while `ready`: press the button.
- Interact while `used`: prompt `"Already used"`.

## V1 pillars

- **Pillar 1** — no requirements, starts `ready`, unlocks `house_01`.
- **Pillar 2** — requires `red_rock`, `lantern`, `baseball` (any order, no duplicates needed), unlocks `house_02`.

## Not yet

Multi-count recipes (`3x cloth`), depositing several items in one interact, pillar reset.
