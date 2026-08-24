# Interaction

A ray from the camera center finds the nearest interactable.

## States

- **None** — no prompt.
- **Aimed** — looking at an `Interactable` within range. HUD shows that object's prompt.
- **Used** — E or left click this frame. The aimed object handles the action.

## Player-facing rules

- Range is short (about 2.5 m). You must walk up to things.
- One interactable at a time. Closest hit along the ray wins.
- Aimed objects may highlight (emission or outline).
- Prompt text comes from the object (`"Press button"`, `"Pick up lantern"`, `"Needs: red rock, lantern, baseball"`).

## Not yet

Hold-to-interact, context menus, dragging items through the world with the mouse.
