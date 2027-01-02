# 56. The weather outside

By request of the user (2026-12-31): rain, autumn wind and snow should be special, and the rain outside should match the drops on the windows. All suggestions were taken, the sea of fog included. Where time and weather come from is section 10; this is what they look like outdoors.

**One breath for everything:** `Climate.gust` (0 to 1, `gust_at()`) is two slow waves made from `Party.shared_seconds()`, so all wizards here feel the same gust. It swells rain, sound, trembling leaves and window drops, and opens and closes a blizzard.

**Pieces.** `climate/weather_effects.gd` holds what falls around the eyes, `climate/weather_far.gd` (`WeatherFar`) what happens over the valley, `climate/weather_near.gd` (`WeatherNear`) what touches the stone; both are instanced in `climate/weather_effects.tscn`. The light for all of it is `WeatherEffects.light_of_air()`. What the balcony roof keeps dry is `climate/shelter.gdshaderinc`: **change it with the roof.** The wrapping box of air is still `climate/around_eyes.gdshaderinc` (10).

**Rain and storm**
- Streaks: `climate/rain.gdshader`, thin, turned to the eyes, longer in wind. Drips from the roof wear it with `from_roof` on.
- Curtains crossing the valley: `climate/veil.gdshader`, also the white gusts of a blizzard. They fade when looking down on them, or they look like rays of light.
- `climate/splash.gdshader` on 2048 places in `splash_points.res`; puddles in `materials/surface.gdshaderinc` near the tower and `room/ground.gdshaderinc` in the valley; rings there and on the river from `climate/rain_rings.gdshaderinc` (global `rain_now`).
- Window drops (`room/window_drops.gd`): small lenses that grow, join and run. Slant and pace come from the same wind as the rain; each window has its own copy of the material, since each faces the wind differently.
- **The thunderstorm has a life** (`climate/storm.gd`, `Storm`, held by `Climate.storm`), by request of the user (2027-01-01). Everything follows from `age`, seconds since it was called: a cloud with an anvil grows over the mountains while the sun still shines (to 46), a shelf cloud comes over the ridge and hangs over the valley in a hush (`FRONT`), a gust runs ahead (`outflow()`), it breaks with a bolt close by (`BREAKS`), rages (`FULL` to `LEAVES`), lets light in under its edge and passes overhead (`CLEARS`), and ends in a clear sky (`OVER`, a good eight minutes). Its air is blended from `climate/storm/gathering.tres`, `front.tres`, the ordinary `thunderstorm.tres` and `passing.tres`; those three are not in `climate/weathers/`, or the hourglass would offer them. `age` is saved (`storm_age`) and followed by visitors. `slow_changes_skipped` jumps to the middle of it. Another weather asked for meanwhile blends in as ever, and `presence` fades.
  - **Who asks for `weather:thunderstorm` gets it from the first second,** in sunshine; who means rain or lightning reads `Climate.air`. States `storm:coming` and `storm:leaving` for lines and pages.
  - **Its sky** is in `climate/clouds.gdshaderinc`: global `storm_sky` (front, back, height of the cloud, presence), `storm_cover()` in place of `overcast` for each direction, `storm_tower()` and `storm_shelf()`; `climate/sky.gdshader` paints them and the pouches under the departing edge. Front and back are bows that wander from the northern horizon over the zenith. The tower is measured on a flat picture to the north, or its anvil bends. Stars hide behind all of it (`stars/veil.gdshaderinc`). Reflections (`AT_CUBEMAP_PASS`) leave cloud and shelf out.
- **Lightning** (`climate/weather_effects.gd`): `strike()` rolls a bolt to the ground or one that crawls across the clouds, `glow()` lights the clouds from inside without a bolt, `strike_tower()` hits the roof. Distance and direction come from the storm, so it approaches from the cloud and leaves to the sides. `climate/bolt.gd` (`Bolt`) draws it from a seed, sent along so that all see the same one: channels broken again and again, with branches, as one strip each (where pieces overlap, the glow would double), `climate/lightning.gdshader`. It swells, reaches the ground, swells once more and fades: no strobe, and `Settings.flashing` dims all of it. Thunder follows after distance / `SPEED_OF_SOUND`: `thunder_near`, the older `thunder`, or `thunder_far` (job `thunder` in `dev/audio.js`).
- **Saint Elmo's fire** (`climate/elmo.gd`, `climate/elmo.gdshader`): violet flames on the tip of the roof, both railings, the raven's perch, the tub's chimney, the tip of the fishing rod and of any wand outdoors. `climate/storm_near.gd` (`StormNear`) lets the air fill up in `FILLS` seconds; a strike closer than `CLOSE` empties it. Places on the railings are constants there: change them with the railings (11, 38).
- **Calling the lightning:** outdoors, in the middle of a storm, looking up past the roof, `StormNear` offers "Call the lightning" by holding its `Interactable` in front of the eyes. The wand goes up (`Wand.CALL`, 27), and a bolt strikes the roof: `Events.tower_struck` fills the bottled lightning (43) and startles the candles; moment `lightning_called`. Anybody in the tower may, once every `RESTS` seconds for all.
- **Rainbow** (`climate/rainbow.gdshader`): the host rolls `RAINBOW_CHANCE` when real rain ends, for a thunderstorm at `Storm.BOW`; it stands about two minutes, only by day, on the side of the valley that has room. State `rainbow` (characters mention it). It is not the small one in the waterfall (54).

**Snow**
- Flakes: `climate/snow.gdshader`, tumbling, six-armed only close to the eyes; in a blizzard they become streaks.
- Blizzard: `whiteout` in the weather; `LULL` and `WHITEOUT` in `room/room_environment.gd` are how far one sees between and in the gusts. The balcony always stays visible.
- **Cushions** on railings, sills and the balcony roof (`climate/snow_cushion.gdshader`, grown by `snow_cover`) and **icicles** (`climate/icicle.gdshader`). `Climate.ice` comes after the snow and outlasts it; while it melts the roof drips. **None lies on the balcony floor: the user had it removed.** Roof snow and icicles are on visual layer 3 like the roof (11) and vanish with it on Star Tincture.
- Frost on the windows grows in ferns (`frost_ferns.res`, parameter `ferns`).
- **Diamond dust** (`climate/glitter.gdshader`): on calm clear mornings with snow lying, ice that only shows when it catches the light.

**Autumn wind**
- Leaves are real little models, four kinds, in `climate/leaf.gdshader`; the colors stand in the shader. Trees of the valley lose some too (`climate/valley_leaves.gdshader`, starting in the crowns of real leafy trees from `forest.res`).
- The woods turn gold and red during it (`Climate.autumn`, global `autumn`, `turns` and `autumn_one/two` in the materials of `room/foliage.gdshaderinc`) and grow slowly green again. Fields do not change. Otherwise gold stays sparing (54).
- `room/window_leaves.gd`: a leaf sticks to the glass for a while. `props/tub_leaves.gd`: up to seven float on the hot tub and make way for bathers. Every 35 to 95 s a **whirl** dances along the terrace (`send_whirl()`, rolled by the host; not under the dome or in rain). All three wear `climate/still_leaf.gdshader`; the whirl is made in code, so no scene holds a `MultiMesh`.

**Mist** is a sea of fog (`climate/fog_sea.gdshader`, `fog_sea` in the weather) at `SEA_LEVEL` that slowly breathes; mill, church and hills stand out of it. The sky above is clear, so the dragon flies and the telescope sees stars.

**Speeds** are constants in `climate/climate.gd`: snow melts in 100 s, ice in 150, woods turn in 40 and grow green in 90.

**Saved and shared:** `ice` and `autumn` are saved with the room; with the rest of the rainbow they are part of what visitors follow (`drift()`).

## Tools
- `bash dev/tops.sh` (`dev/tops118.gd`, `dev/props36/tops.py`) measures balcony, terrace, windows and roof and writes `assets/weather/`: cushions, icicles, splash places, frost, leaves. **Run it again after any of those changed shape.** Cushions are sweeps along the rails; on a grid their edges looked like saw teeth.
- `bash dev/w118.sh <columns> "<time or clock> <weather> <views> [long | gust 0 to 1 | snowy | flash]" ...` puts the weather on one sheet, `dev/a.jpg`; views stand in `dev/shot118.gd`.
- `RUN_TIMEOUT=420 bash dev/run.sh perf118` every weather in turn from the balcony: 5.5 to 6.1 ms on High at 2560x1440, at most .5 more than a clear day (2026-12-31).
- `bash dev/storm133.sh <columns> <width>` (`dev/shot133.gd`), lines `<clock> <seconds into it> <views> [bolt|crawl|tower]` on stdin: a thunderstorm at any moment; `call133 <clock>` there is the wand calling. `bash dev/run.sh perf133` what its sky costs. Lines of characters: `dev/words133.py`.
- Tests: `storm` in `dev/test17.gd`, `rainbow`, `ice`, `autumn` in `dev/test19.gd`, `around` and `weathers`.
