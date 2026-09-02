# Interaction

A ray from the camera center finds the nearest interactable.

## States

- **None** — no prompt.
- **Aimed** — looking at an `Interactable` within range. HUD shows that object's prompt.
- **Used** — E or left click this frame. The aimed object handles the action.

## Player-facing rules

- Range is about 3.5 m.
- One interactable at a time. Closest hit along the ray wins.
- Aimed objects glow (emission), they do not turn transparent.
- Prompt text comes from the object (`"Pick up red apple"`, `"Place on shelf"`, `"Needs a key"`, `"Press button"`).

## Not yet

Hold-to-interact, context menus, dragging items through the world with the mouse.
