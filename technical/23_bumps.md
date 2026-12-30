# 23. Bumps

`interaction/bump.gd`, one node per solid thing (34). When `Events.bumped` names its body, it rocks the `Visual` (rotation only, because trips own the scale) or the meshes under the body, shakes the small things listed in `rattles` or `rattling_groups`, plays a sound and emits `bumped`. After `Events.landed` nearby it only rattles. Everything returns to its exact place.

- The nodes and their settings are written by `python dev/bumps.py` as text, which is safe for scenes with a `MultiMesh`. Change values there and run it again; run it also after rebuilding `props/kitchen.tscn` or `room/balcony.tscn`.
- Extra reactions live in the props: hammock and rocking chair swing, the record skips a groove, the book turns a page, the lantern gutters, the plant shivers, the fire throws sparks, the raven ruffles, the cat stares, the water in the aquarium sloshes.
- Moments `bumped:toad`, `bumped:hearth` (the skull answers), `bumped:perch`, `bumped:small_door`, `bumped:mirror`.
