# Pillars

A pillar is a stone column with a button and a status light. Data: `PillarDefinition` in `data/pillars/`.

## Resource fields

- `id: StringName`
- `unlocks_building_id: StringName`
- Pillars do **not** take household items. They take a **key**.

## States

`locked` → `ready` → `used`

- Starts `locked` (red light) unless a designer marks it ready.
- Light is **red** in `locked`, **green** in `ready`, **dim** in `used`.
- Press is only legal in `ready`. Press moves to `used` and asks `GameState` to rise `unlocks_building_id`.

## Player-facing rules

- Interact while `locked` and holding a key: consume the key, go `ready`, toast `"Unlocked"`.
- Interact while `locked` and empty-handed or holding a non-key: prompt `"Needs a key"`.
- Interact while `ready`: press the button.
- Interact while `used`: prompt `"Already used"`.

## V1 pillars

- **Pillar 1** — starts `locked`. Starting key is on the table beside it. Unlocks `house_01`.
- **Pillar 2** — starts `locked`. Key comes from House 1's completed shelf. Unlocks `house_02`.

## Not yet

Multi-key doors, pillar reset, keys that only fit one pillar.
