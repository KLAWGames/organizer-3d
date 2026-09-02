# Player

First-person `CharacterBody3D`. Camera is a child of the body.

## States

- **Playing** — mouse captured, movement enabled.
- **Inspecting** — holding F with an item in hand. Look and move paused. The item sits a bit in front of the camera at a readable size. Mouse-drag rotates it.
- **Throwing** — holding Q with an item in hand. Look and move stay on. Charge builds while Q is held; release launches along the look direction.
- **Cursor free** — Escape releases the mouse (cancels throw / inspect first). Click recaptures.

## Player-facing rules

- Click the game window once if the cursor is visible.
- HUD widgets use `MOUSE_FILTER_IGNORE`.
- WASD moves relative to look direction on the horizontal plane.
- Mouse looks. Pitch is clamped.
- Hold **Shift** to zoom the view (lower FOV) so pile and shelf items are easier to read.
- Space jumps a short hop.
- Hold **Q** with an item to throw it. Aim with look; hold longer for more distance.
- Walking through the pile knocks nearby items over so they tumble and spread. Standing still does not push the stack. Pile items do not block or launch the player.
- No sprint in v1.

## Not yet

Sprint, crouch, climb, vehicles, third-person camera.
