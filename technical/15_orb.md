# 15. Orb

`props/orb_alcove.gd` (`visions/orb.gdshader`): lean in and it shows a `visions/vision_data.gd` from `visions/data/`, picking new conditional ones first, then any new one, then any possible one. `needs` and `any_of` use codex states. Its little world is a `visions/vision_scene.gd` scene, which moves parts in simple ways without code of its own (`turning`, `hopping`, `drifting`, `breathing`, `rolling`).

**The niche behind it,** chosen by the user in place of a curtain: a real recess in the wall with a painted night sky, twisted columns, a ledge and candles (`Structure/OrbNiche` at 187.5°, cut `NicheCut2` in the Shell; `dev/props36/make_niche.py`, group `niche`). The sky is never thinned out (`TOL` 0), or its paint smears. `dev/niche95.py` placed it and must not run again. Test: `niche`.

- **Twelve scenes are written by `python dev/visions87.py`** (cameras, lights, what stands where; hand edits are lost), out of the models of the group `visions` (`dev/props36/make_visions.py`; it also writes the mouths of the chimneys to `dev/props36/vision_pots.json`). `idle_king` is stars (`dev/props36/make_king.py`, group `king`: the constellation, and the king himself in dust around it), and `empty_room` shows the real room.
- **What exists in the tower is not built twice:** `visions/vision_copy.gd` (`VisionCopy`) takes the `Visual` out of a prop's own scene, without its scripts, lights and sounds, so cat, toad, raven, chair and lute always look as they do in the room. It can leave pieces out (`without`), turn some (`turned`), and put something on one (`worn`: the raven's spectacles). **Renaming nodes in those props breaks it:** test `orb`.
- `visions/vision_wizard.gd` (`VisionWizard`) is the wizard of section 32 in the player's own clothes, with a few habits.
- Shaders: `visions/jelly.gdshader` (jellyfish), `visions/storm_sea.gdshader` (waves, on which the ship rolls), `visions/smoke_ship.gdshader`.
- The first look at one takes up to about 0.2 s to build, which the clouds in the orb cover.
- Pictures: `bash dev/osee.sh <columns> <width> <all|names>` alone, `inorb87 <time>` with `SHOT=shot88` in the orb itself.
