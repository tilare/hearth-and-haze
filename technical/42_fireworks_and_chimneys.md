# 42. Fireworks and chimneys

**Fireworks** (`climate/fireworks.gd`, node `Fireworks` in `main.tscn`), by request of the user: on a clear night, after 120 to 420 s of darkness and then every 900 to 1500 s of it, the village celebrates for about 80 s. The host decides; `make_plan(number)` works the whole show out of one number, so only that number is sent (`begin`), and whoever comes late gets number and time.

- A plan: three flowers, four of the five pictures (heart, star, moon, hat, cat) with flowers between them, thirteen at once, a last golden willow. `POOL` fireworks are reused; the test `fireworks` counts that there are always enough.
- `climate/firework.gd` (`Firework`) is one of them: `throws(shape)` says where each spark goes, `NATURE` how long it lives, its tail, its reach and how fast it sinks. A new picture needs lines in `_outline()`, a row in both tables, and its name in `make_plan()`.
- `climate/firework.gdshader` draws every spark as a ribbon along its own past, and the rocket as one more ribbon. Its light on the village rises within 0.2 s and fades slowly: no flashing, as with everything else.
- Sound comes later, by the distance. Job `fireworks` in `dev/audio.js`; bus Outside, so the ward hushes it. State `fireworks`, moment `saw:fireworks`, a sight for the telescope, F1 "Fireworks over the village".
- Pictures: `fire50` in `dev/shot50.gd`.

**Chimney smoke** (`climate/chimney_smoke.gd`, `ChimneySmoke`) rises from the real mouths of the chimney pots, by request of the user; before, it hung near the houses. One MultiMesh for all, made when the game starts, moved by `climate/chimney_smoke.gdshader`: out of the pot, up while warm, then along with the wind.

- `pots` in `room/valley.tscn` (22 in the village, two of them the tavern's, and 6 farms) are written by `bash dev/np.sh props36/pots.py`, which reads the houses in `plan.py`: **run it after moving a house.** The test `chimneys` looks for the rim of a pot around every mouth.
- Every household has its habits: more of them have a fire in the evening and in the cold (`busy`).
- The tower's own chimney is `Far/Smoke` in `room/tower_outside.tscn` and follows `fire_lit`.
- Pictures: `village50 <time> [weather]` in `dev/shot50.gd`.
