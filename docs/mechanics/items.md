# Items

World pickups backed by `ItemDefinition` resources in `data/items/`.

## Resource fields

- `id: StringName`
- `display_name: String`
- `mesh: Mesh` (optional; world item can also instance a packed scene)
- `scene: PackedScene` (optional visual)
- `icon: Texture2D` (optional)
- `tint: Color` (optional albedo multiply)
- `is_key: bool` — cosmetic only; deposit rules live on the pillar

## V1 key items

| id | display name | visual |
|---|---|---|
| `red_rock` | Red rock | Nature Kit rock, red tint |
| `lantern` | Lantern | Furniture Kit lamp |
| `baseball` | Baseball | SphereMesh, white with red seams, or closest Kenney ball |

## V1 decoys

8–12 Furniture Kit household objects (mug, book, box, plant, etc.). Each has its own `ItemDefinition`. They occupy the inventory slot. Pillar 2 rejects them.

## Player-facing rules

- Looking at a world item prompts `"Pick up <name>"`.
- After pickup the world instance is removed.
- Drop spawns a new world item of the same definition at the player's feet.

## Not yet

Stacks, durability, quest flags on items, merge outputs. See [recipes.md](recipes.md) and [merge.md](merge.md).
