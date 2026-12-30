# 8. Smoke

Draw and release → `player/smoke_tricks.gd` (`Mouth`) → a scene from `smoke/shapes/` driven by `smoke/smoke_shape.gd`, drawn by `smoke/smoke.gdshader`.

**How it is drawn:** the mesh is only a box. For every pixel the shader walks through it (38 steps) and adds up smoke. Puffs and rings are formulas in the shader; ship, jellyfish and dragon are distance fields in `smoke/volumes/`, baked with `node dev/smoke.js` (shapes are described there as curves and sheets of small balls), then `--import`. `form` grows a shape out of a cloud in 1.15 s; `dissolve` frays it. Movement of parts (sails, tentacles, wings) is `settle()` in the shader, which undoes the motion to look up the resting shape. Materials with the tuning values are `smoke/volumes/smoke_*.tres`, written by the step `smoke12` in `dev/build12.gd`: change values there. `bash dev/smoke.sh` photographs every shape.

- `smoke/smoke_library.gd` with `smoke/smoke_library.tres` in `smoke/` lists shapes in wheel order; `smoke/smoke_shape_data.gd` describes one.
- The pipe always blows a plain puff unless a shape was just chosen with the wheel; the choice resets after each shape. Locked shapes are skipped.
- A shape slows down, rides `Wind.at`, swells, dissolves, notices rings it passes through (`Events.smoke_threaded`), and touches the hearth. No soap film lets it through (`_meet_films()`, see 28); under the dome it turns into haze (`_become_haze()`, see 45).
- **Unlocks:** ring from the start · ship: ring blown on the balcony (z < -6) · jellyfish: a full draw's ring in the hammock · leapfrog ring: a ring through a bigger ring · dragon: a ring touching the lit fire.
- Reactions: the skull rates it, the cat hunts it, the codex notes it.
- A new shape needs a baked volume, a material and a scene (add it to `dev/smoke.js` and `smoke12`). If it moves like an old one, no code. A new way to move or unlock needs code in `smoke_shape.gd` or `smoke_tricks.gd`.

## Tools

- `node dev/smoke.js` bakes the smoke volumes, `bash dev/smoke.sh [time]` photographs every shape. `python crop.py out.jpg <columns> <name:x:y:w>` cuts details out of screenshots.
