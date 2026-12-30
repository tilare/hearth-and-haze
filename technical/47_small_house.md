# 47. The small house

`props/small_door.gd` in `props/small_door.tscn`, in the skirting board at 277°, behind the station of the train (44). Rebuilt by request of the user: a crooked cottage, a real room behind its door, and a wizard who is the same figure as the large one.

- **Outside and upstairs:** `bash dev/made36.sh house` (`dev/props36/make_house.py`): `house_outside`, `house_panes` (their glow is set by the script), `house_door` (origin at the hinge), `house_upstairs`. `TOL` in `dev/props36/slim.py` is small for them, since one stands before them at a height of 14 cm. The group also writes `hat_and_cloak` anew; take back what was not meant.
- **The ground floor is made in meters of somebody small** and hangs in the house at .09 (`props/small_home.tscn`, node `Inside`), by request of the user, who found the first one a mess and asked for the furniture of the tower: hearth, kitchen, armchair, lantern, stool, boots, clock and more are copies of ours, the rest is `dev/props36/make_home.py` (group `home`: `home_shell`, `home_stairs`, `home_bed`, `home_things`, `home_pane`, `home_tiny`, `home_tiny_door`). `dev/home78.gd` writes the scene, `bash dev/home78.sh [models]` does all of it and may run again; hand edits are lost. **Put new furniture there, at the size of ours, and keep the room calm.**
  - What is scaled below .2 keeps the grain of the full-size thing (`COPY` in `materials/surface.gdshaderinc`), or wood and plaster go flat.
  - *Light:* one lamp with shadows (`HallLight`), which only things on visual layer 13 (`HOUSE_LAYER` in `room/shadow_casters.gd`) throw. Daylight of the tower came through walls this thin, so the shell and four unseen boxes in the masonry (`Dark*`) hold it back.
- **One can walk in** while small. The rooms reach 56 cm into the wall. `HouseCut` and `HouseCut2` in the Shell of `room/tower_room.tscn` make the hole, between the cuts of the train, with the same invisible material. All walls and furniture are bodies written by `dev/club74.py`, which repeat the measures of `make_home.py`, `make_house.py` and `home78.gd`: **change all.**
- **Stairs:** two steps up to a landing in the back left corner, then along the back wall. They are hidden ramps. The hole above them (`HOLE` in `make_house.py`, the ceiling in `make_home.py`, `StoreyLeft` in `club74.py`) begins over the landing; any later, and a head meets the ceiling on the second step. Test: `clubway` walks them both ways.
- **The even smaller door** under the stairs (`props/smaller_door.gd`, `SmallerDoor`, id `smaller_door`): a knock, and a wizard at .19 of the neighbor's size steps out, talks, and goes in again after 9 s without a word. Usable only from inside the house (`SmallDoor.is_mine_inside()`), shared (`call`), moment `smaller_door`.
- **Who lives there** is a `WizardFigure` at .09 with a `WizardMotion`, in the coat, red, with a red beard (`CLOTHES`). They look at whoever is nearest, greet on the doorstep, step aside for whoever comes in (`WAITS`, `GREETS`, `ASIDE`) and complain about the noise when spoken to (id `small_neighbor`).
- Everything behind the door, light included, is hidden and stands still while it is shut, so it costs nothing.
- To whoever is small (the odd cap beside the house, 9) the door opens (moment `small_door`) and stays open while anybody small is about, to everybody else only by a crack. It is shared (41), or visitors would walk through a shut door.
- Upstairs is drawn only while somebody is in there: a landing, the bouncer, and a curtain. What comes behind it: 51.
- Tests: `house` and `smaller` in `dev/test15.gd`. Pictures: `bash dev/sn78.sh [time] [home78 near78 tiny78]` into `dev/a.jpg` (rooms), `dev/b.jpg` (close up) and `dev/c.jpg` (the even smaller door); with `SHOT=shot62` `house62 <time>`.
- Cost inside (`dev/perf78.gd`, 2026-12-28, 2560x1440): at most 14.1 ms a frame on Max Beauty and 9.2 on High, against 13.6 and 9.1 across the room.

## Tools

- `bash dev/made36.sh house` the small house, hat and cloak on the mirror; pictures with `SHOT=shot62`: `house62 <time>`, `hang62 <time>`, `above62 <time>` the aquarium from above, `eyes62 <time>`, `swim62`, `stool62 <time>`, `fish62` every fish alone
- The neighbor's ground floor (47 in `TECHNICAL.md`): `bash dev/home78.sh [models]`, pictures `bash dev/sn78.sh [time]`, cost `bash dev/run.sh perf78`
