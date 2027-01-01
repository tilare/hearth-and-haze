# 7. Held items

`player/hands.gd` holds one item: EMPTY → TAKING → HOLDING → RETURNING, with one request waiting while another item floats home. If its home is more than 6 m above or below (`ELSEWHERE`), it is there at once. The item trails behind turns, leans into them, and swings with `Player.stride()` and `dip()`; less so at the mouth. Driven by `Events.item_requested` and `Events.put_away_requested`.

`items/held_item.gd` is the base: `use`, `stop_using`, `scroll`, `handle_key`, and poses tuned in the inspector of the item's own scene. Subclasses:
- `items/smokable.gd`: hold to draw, release to exhale; the length of the draw is the charge. `items/long_pipe.gd` blows shapes in the color of its pipeweed (`pipeweed/pipeweed_data.gd`, files in `pipeweed/`); blowing gives the same buzz as a joint (`BUZZ_PER_DRAW`), since pipeweed is weed. While drawing the pipe is held low (`mouth_position`), so the eyes look down into the glowing bowl; turning it does not help, only lowering it does. `items/joint.gd` burns down and gives buzz. Its paper keeps its size: `items/joint_paper.gdshader` takes away whatever lies beyond `front` and browns the edge, and `items/joint_ember.gdshader` (ash with fire in it) sits there. `_radius_at()` repeats the cone of `joint_radius()` in `dev/props33/make.py`. It is lit once it is in the hand.
- `items/tankard.gd`: a few gulps of beer; refilled at the keg by `props/beer_tap.gd` (stream drawn by `props/beer_stream.gdshader`).
  - The surface (`items/beer.gdshader`) stays level with the world however the mug is held, because `items/beer_level.gdshaderinc` works out its height from the model matrix; so the twin in the mirror does the same by itself. `items/slosh.gd` (`Slosh`, shared with the teacup) adds the swinging (`lean`, a spring pushed by the vessel's own movement) and small waves (`stir`).
  - `foam` rises with the pouring and settles within about two minutes to `FOAM_LEFT`. It leaves lace on the wood up to the highest mark (`items/beer_lace.gdshader`: a collar, rings left by the gulps, patches with holes and bubbles, all with real edges), which dries in 4 minutes. Neither is saved.
  - `EMPTY_Y`, `FULL_Y` and `LIP` belong to the shape of the mug. Its handle stands out 33 mm, or no fist could close around it.
- `items/letter.gd`: any letter received; raised, it covers the view.
- `items/teacup.gd`: see 22.
- `items/watering_can.gd`: pours onto `Waterable` nodes, never empty.
- `items/lute.gd`: see 13.
- `items/fishing_rod.gd`: see 29. The only item that carries on while it rests.

**Buds** all come from `dev/props36/budkit.py`: `bud()` the one on the rolling tray, coarser with `fine`, and `jarful()` a jar of them, for the four pipeweeds (in the colors of their smoke, `WEEDS` in `make_four.py`) and for the club. By request of the user, who found those on the tray the best.

Homes: `props/pipe_stand.gd` (pipe and four jars), `props/apothecary_table.gd` (keg, tankard, joints, and the trip doses), the plant's can, the letter rack, the lute stand. The arms one sees are the nodes `Own` (`player/wizard/wizard_own_arm.gd`), see 32; their grips are computed by `dev/fits.sh` and written by `python dev/arms59.py`. Poses and hints belong in `items/`, never as overrides in a prop scene.
