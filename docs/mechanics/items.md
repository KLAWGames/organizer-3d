# Items

Collectibles are a Kenney kit mesh with its original painted pattern. Identity is `(kenney_pack, kenney_model, variant)`, not a unique rock/lantern/baseball and not a solid color swap.

## Resource fields

- `id: StringName` — stable string, e.g. `food/apple#blue`
- `display_name: String`
- `kenney_pack` / `kenney_model`
- `variant` / `hue_shift` — rotates the Kenney colormap hue so details stay, the colorway changes
- `is_key: bool`
- Visuals are instanced at runtime and scaled so `max(AABB) == 0.48` m (shelf cell). In-hand and inspect views use a smaller display size so the mesh does not fill the camera.

`ItemCatalog` builds definitions. Do not author one `.tres` per pile item.

## Colorways

Classic (original atlas), warm, golden, green, teal, blue, purple, pink. Each keeps the model's stripes, faces, and labels; only the atlas hues move.

## Piles

- House 1: **400** rigid bodies. Five target combos appear **once**. The rest are random non-targets from Cube Pets, Car Kit, Mini Characters, and Food Kit.
- House 2: a new 400-item pile with six different targets.

## Physics

Ground items are opaque `RigidBody3D`s on their own physics layer. Each uses one box sized to its visual bounds. They collide with the floor, walls, furniture, and each other. They do **not** collide with the player capsule, so you can walk up to the pile. Walking through knocks nearby items over and spreads them; they settle instead of flying across the room. Pickup freezes and removes the body. Hold Q to charge a throw along look; release to spawn a new rigid body. The pile is a low spread across the floor, kept clear of the shelves.

## Player-facing rules

- Looking at a pile item: `"Pick up <name>"`.
- Held item is shown in the camera hand. Hold **F** to inspect and mouse-drag to rotate.
- HUD prompts and the held-item name sit on dark panels with outlined text so they stay readable on the pile.

## Not yet

Stacks, durability, merge outputs.
