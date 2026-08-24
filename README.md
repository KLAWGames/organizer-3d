# Organizer 3D

A Godot 4.7 first-person prototype: press a pillar button, watch a house rise, carry one item at a time, and unlock the next building.

## Play the v1 slice

1. Install [Godot 4.7.2](https://godotengine.org/download) (standard, not .NET), or use `tools/godot/Godot_v4.7.2-stable_win64.exe` if it was downloaded with the project.
2. Open this folder as a project.
3. Run `scenes/main.tscn`.

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| E or left click | Interact |
| Q | Drop held item |
| Escape | Free / recapture mouse |

Loop: green pillar → house rises → find the red rock, lantern, and baseball → deposit them at the red pillar → press when it turns green → second house rises.

## Docs

See [docs/README.md](docs/README.md). Mechanic files in `docs/mechanics/` are the source of truth.
