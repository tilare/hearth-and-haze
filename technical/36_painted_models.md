# 36. Painted models

Joint, rolling tray with everything on it (but the buds, which are `Visual/TrayBuds` from `make_brew.py`), ashtray, Moon Caps, hourglass and the shape of the beer: smooth and rounded, at the wish of the user, and made for this project in Blender (`D:\Blender 5.3`).

- `dev/props33/make.py` describes them as curves turned, swept and joined by `dev/props33/kit.py`. Every point has a painted color; its alpha says how much it glows. `bash dev/build33.sh make mats33 beer33 joint33 table33 hourglass33` runs Blender, writes the meshes to `assets/models/wizard_props/` and rebuilds the scenes, which overwrites hand edits in them. `JOBS="tray" bash dev/build33.sh make mats33` changes one shape only. The step `rail33` flattened the clothes on the wardrobe's rail and must not run again.
- Materials `materials/painted_*.tres` (wood, brass, silver, stone, matte, card, glaze, glow, paper) on `materials/smooth.gdshader`; a mesh has a surface per material.
- Colors at the edge of a triangle can be guessed slightly below zero there, and a power of that is no number: it shows as a white glowing dot. Hence the `max()` in every shader that reads `COLOR`. Godot turns normals of back faces by itself when nothing is culled; doing it again makes them black.
- **Tray** (`props/apothecary_table.tscn`): `RollingTray`, `TrayThings`, `Ashtray` and `Ash` are parts of the table's `Visual`. **Moon Caps:** a bowl of moss with the cluster (`MoonCaps`); the one that is eaten and grows back is a mesh of its own (`moon_cap_one.res`).
- Pictures: `things day`, `things night`, `beer`, `pour`, `burn`, `flip` in `dev/shot33.gd`.

## Tools

- `bash dev/build33.sh make <steps>` (mats33 beer33 joint33 table33 hourglass33) makes the painted models with Blender (`D:\Blender 5.3`) from `dev/props33/make.py`, see 36 in `TECHNICAL.md`. `F:/Hearth & Haze Archive/dev/backup33/` holds the files from before. `bash dev/mirshots.sh` photographs only the mirror.
