# Player

First-person `CharacterBody3D`. Camera is a child of the body (or a yaw pivot + pitch camera).

## States

- **Playing** — mouse captured, movement enabled.
- **Cursor free** — Escape releases the mouse. Movement still works; look does not until click or Escape recaptures.

## Player-facing rules

- WASD moves relative to look direction on the horizontal plane.
- Mouse looks. Pitch is clamped so the player cannot flip upside down.
- Space jumps a short hop. Gravity is always on.
- No sprint in v1.
- The player never dies and has no health.

## Not yet

Sprint, crouch, climb, vehicles, third-person camera.
