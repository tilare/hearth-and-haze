# 46. The high shelf

By request of the user, who rode past it and found it bland: a small town of mice along the railway. `room/high_shelf.tscn`, an instance in `room/furnishings.tscn`; six pieces of 1.40 m in frames of their own (top of the board 0, +X along the wall, +Z into the room).

- **Building:** `bash dev/made36.sh shelf` makes the models (`dev/props36/make_shelf.py`), then `python dev/shelf53.py` writes the scene and the titles of the books on the mantel. Both may run again; hand edits in the scene are lost. Then compute the mushrooms again (9).
- **Room:** nothing comes further out than z .16, for the rails begin at .20, nor higher than .44 (test `shelf`).
- **Books** (`book()`): boards, rounded spine, raised bands, gilding, pages, ribbon; `lying()` on their side, `leans()` says where one has to stand to lean against its neighbor without cutting into it, `fill()` a whole row, `house()` one somebody moved into. Titles are `Label3D`s, 95 and five on the mantel, that disappear beyond 2.2 m; `fill()` gets them as a list, so a new joke needs only a word there.
- **Windows and lamps** are the meshes `shelf_lights_*` with `room/shelf_window.tres`.
- **Residents** (`room/shelf_folk.gd`, node `Folk`): eight mice, among them one in a teacup, one asleep in a drawer called Naps, a cook, a reader, a sailor. `folk(mesh, place, yaw, size, mood)` in `make_shelf.py` puts one there; `mood` says how it moves. They look at the train and at whoever comes close, and hop when it passes. Their body is `mouse()` from `make_train.py`. For the eyes only: no interactables, nothing sent.
- `dev/round36.sh room__furnishings` would dump a scene without the old segments; its list still names them, which it reports as missing.
- Pictures with `SHOT=shot53`: `shelf53 <time>`, `rider53 <time>` from the train, `folk53 <time>`, `train53 <time>`, `mantel53 <time>`.
- Cost, against no shelf at all: nothing that can be told apart from noise across the room, 0.2 ms from the ladder.

## Tools

- `bash dev/made36.sh shelf`, then `python dev/shelf53.py`: the high shelf and its titles; pictures with `SHOT=shot53`, `bash dev/run.sh perf53` the cost of shelf and dome (45 and 46 in `TECHNICAL.md`). `dev/words53.py` ran once
