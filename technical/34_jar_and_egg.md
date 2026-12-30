# 34. Jar and egg

Built by `bash dev/build31.sh <steps>` (sights31 jar31 egg31 passers31 words31); run `python dev/bumps.py` after `egg31`. Sounds: job `curios` in `dev/audio.js`.

**A universe in a jar:** `props/jar_universe.gd` in `props/jar_universe.tscn`, by request of the user on the shelf with the other curiosities, beside the ship (43). It once stood on a stand of its own between bell and hammock and was a quarter larger; `Visual/Jar` is scaled for that, so shader and shape stay as they are. Foot, cork and label: `jar()` in `dev/props36/make_instruments.py`; what is inside: `dev/props36/make_jar.py` (group `jar`). **The step `jar31` would bring the old one back.**

- Three levels, `depth` 0 to 2: a galaxy, one of its suns with six planets, a small world with a tower. They grow and fade into each other (`share`; `zoom` in the shader and `GROWS` in the script are the same). It is drawn in three layers:
  - `props/jar_universe.gdshader` on the *far* side of the glass: night, galaxy (32 steps), the glow of the sun, the air of the world. `middle` and `reach` belong to the shape of the jar.
  - `Things`, models since the user found what the shader drew there outdated: `System` (sun, `Planet1` to `Planet6`, orbits) and `World` (globe with sea, village and our tower, its lit windows, clouds, moon), moved by `_move_things()`, hidden and free of cost while not looked at. They are drawn by `props/curiosities/jar_things.gdshader`, which has a lamp of its own (`lamp`), fades by leaving out points and cuts off whatever would reach through the glass. `ORBITS` is in the script and in `make_jar.py`: **change both.**
  - `Shine`: edge and reflection on the near side, `props/curiosities/jar_glass.gdshader`.
  - Pictures: `jar95 <time>` with `SHOT=shot95`.
- Leaning in (id `jar_universe`): the wheel goes through the levels, the mouse turns it, a click taps the glass. On the galaxy that makes a star (24 at most, saved as `jar_stars`, moment `star_made`); on the sun the planets wobble; on the world its window goes dark, and 2.4 s later something very large taps on the player's own sky (`sky_tapped`).
- `dev/perf31.gd` measures jar and dragon, `dev/meter31.gd` the loudness of all this. Not measured properly yet: on 2026-12-22 the screen ran at 1024×768 and frames were capped near 40 ms.
- Whoever walks into the table below it stirs it, notes of the lute and Star Tincture brighten it.

**The egg:** `props/mysterious_egg.gd` in `props/mysterious_egg.tscn`, in a nest on the hearthstone. What is in it is never said, and it does not hatch.

- Every 45 to 130 s it wiggles or glows by itself, up to 2.5 times as rarely when cold. `warmth` (saved as `egg_warmth`) rises in 4 minutes by the fire and falls in 10 without.
- Knocking (id `mysterious_egg`): one to three knocks, and it answers with as many, one more, a glow or a wiggle; a cold one does not. It also glows for the lute and is excited by the dragon.
- `props/egg.gdshader`: scales in rows, and with `glow` a light behind them with something curled up in it, drawn facing the camera. The light sits inside the shell, so it lights nest and hearth but not the scales.
- Moments `egg_wiggled`, `egg_glowed`, `egg_answered`, `egg_excited`. F1 has "Stir the egg".

## Tools

- `bash dev/build31.sh <steps>` (sights31 jar31 egg31 passers31 words31) builds jar, egg and passers-by; run `python dev/bumps.py` after the first two.
