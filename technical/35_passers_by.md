# 35. Passers-by

`climate/passers_by.gd` in `climate/passers_by.tscn` (node `PassersBy` in `main.tscn`): now and then somebody crosses the valley, a dragon by day, a witch with lantern and cat by night.

- The first after 80 to 200 s, later ones every 200 to 480 s (`GAP`). `_willing()` decides who would fly: nobody in thick fog, the dragon not in storm, snow or lightning, the witch in anything else.
- A crossing is a curve from one side to the other through a point near the tower: the dragon at 150 to 190 m, the witch at 28 to 40 m, because by request of the user she is of normal size (`SIZE`; her model is three times life size) and could not be seen from further away. `SIDE`, `FAR`, `NEAR`, `HEIGHT` and `BOB` differ for each. When the moon stands right, the witch passes in front of it. They grow out of the haze at the ends.
- **Models:** `dev/props36/make_flyers.py` (`bash dev/made36.sh flyers`), sculpted and painted; all their color is in the paint, and the six materials in `climate/flyers/` differ only in how they move, glow (`own_light`) and let light through (`see_through`). `passers31` built the faceted ones before and must not run again. Pictures: `passers50 day dragon`, `passers50 night witch` in `dev/shot50.gd`.
- `climate/flyer.gdshader` moves them without bones: whatever reaches out along X flaps, whatever trails along +Z swings or flutters. They fly along -Z. It is not `materials/tinted.gdshader`, which would cover them with snow in winter.
- `Events.passer_near(kind)` at the closest point, with the call or the laugh (bus Outside). The moments `saw:dragon` and `saw:witch` need the player to have them in plain view for 0.8 s; window glass does not count as an obstacle. States `passer:dragon`, `passer:witch` while they are out there, used by their sights for the telescope.
- F1 has "Send the dragon" and "Send the witch".
- A new passer needs a flyer in the scene, an entry in each dictionary at the top of the script, a sight, and a rule in `_willing()`.
- Pictures: `jar`, `egg`, `eggnear` and `passer <dragon|witch> <how far 0-1> <time> <field of view>` in `dev/shot31.gd`.
