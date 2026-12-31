# 54. The land of the valley

Stage 1 of the overhaul of everything outside, by request of the user (2026-12-30), on the branch `outside-overhaul`. Decided with them: late summer with a little gold; village, river and ruin stay where they are, farms, woods and roads may move; the new outside may cost something as long as High stays above 120 fps.

**One height for every place** is `dev/props36/terrain.py` (only numpy): `height(x,z)` in meters above the floor of the valley, which is 70 m below the room, `shore`, `road`, `track`, `flow`. Rolling hills, the mounds of tower, village and ruin, the bed of river and lake, level pads (`PADS`) under farms, mill, stone circle and watchtower, roads (`ROADS`) that cut into slopes instead of following every bump. **Nothing outside may assume level ground any more.**

- **After any change to it, or to `FIELDS`, `SOUTH`, `FARMS`, `HILLS` in `make_valley.py`:** `bash dev/np.sh props36/terrain.py` (says which field touches a road, barn, field, water or steep slope, and how steep the roads are), then `bash dev/land.sh`. With `quick` it leaves out the models. The old farms ran through the village hill and through most barns; the list has to stay empty.
- `land.sh` calls `dev/props36/ground.py` (`shape` ground in eight slices, water, heights for the islands; `trees` sets all pines and trees onto the ground and fells what stands in the way; `mill`; `maps`), `put_south.py`, `made36.sh valley`, `pots.py`, and `dev/land112.gd`, which saves. **Trees that were felled do not come back** where a road is taken away again (those of the south do).
- **Models** in `make_valley.py` are built on level ground at 0; `drape()` lays them onto the land at the end, except bridge and ruin, which have heights of their own. Boulders and reeds: `shoreside()`. Bridge: `bridge()`, three arches, over the narrow place of the river that `shore()` keeps there.

**The ground's color** is painted by `room/ground.gdshaderinc` on `materials/valley_ground.tres` (`materials/ground.gdshader`, on Star Tincture `materials/open_ground.gdshader`): meadows, dry heights, flowers, needles under trees, roads with ruts, beach and mud. It asks the map `assets/land/land_paint.res`: red meters from the edge of a road, green from the water, blue woods, alpha bare earth. Whatever is finer than a pixel fades out, or it would flicker. Snow lies thinner on roads.

**Shadows of the whole valley** (`room/land_shadow.gd`, `LandShadow` in `room/environment.tscn`). Shadow maps of sun and moon end at 26 m. Instead `room/land_shadow.gdshader` works out, for every place, up to which height it lies in shadow, from the tops of ground, trees and houses (`assets/land/land_tops.res`: red tops, green ground) and the tower. It is drawn anew only when the light has turned by `STEP`. `land_light()` in `room/land.gdshaderinc` darkens whatever lies lower; `materials/surface.gdshaderinc` does so for everything whose origin is below -40 m, so new things out there need nothing. `room_environment.gd` says how strong and in what color; a low sun gives softer ones (`LOW_SUN`), and clouds throw shadows too. **What throws them is only what `ground.py maps` knows:** a new model must be named there. `HALF` stands in four places: `ground.py`, `land_shadow.gd`, `land.gdshaderinc`, `valley_mist.gdshader`. `ground_at()` tells scripts the height of the ground.

**Water** (`room/water.gdshader`, `materials/valley_water.tres`): shallow and light at the bank, foam, ripples that run with the stream. Paint of the mesh: red how deep, green how far from the shore, blue and alpha where it runs. The boat goes around the lake (`_sail()` in `room/valley.gd`), slowly at night.

**Air:** in fair weather the outdoor fog begins to count only far away (`CLEAR_FOG`, `THICK_FOG` in `room/room_environment.gd`); the pale veil over everything was the worst thing about the old valley. The morning mist lies in hollows and thins out where hills rise through it. Below the horizon the sky keeps its haze, or a dark band shows between the mountains.

**Cost** (`bash dev/run.sh perf112`, 2560x1440, in turn with the state before): 0.2 to 0.3 ms more outside; balcony 5.5 ms on Max Beauty, 3.6 on High.

**Still to come,** each its own stage: mountains, sky, sun, moon and waterfall; trees and forest; village, farms and the buildings around the tower; villagers and animals.

## Tools

- `bash dev/l112.sh "<times, with +weather>" "<views>" [columns]` the valley on one sheet, `dev/a.jpg`; views are listed in `dev/shot112.gd` (far east west village bridge farms lake farmb south top southeast mill low foot circle watch boat ruin junction)
- Test `land` in `dev/test17.gd`: fields on the slopes, boat on the water, shadows that follow the sun
