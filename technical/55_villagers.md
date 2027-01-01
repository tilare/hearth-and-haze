# 55. Villagers and animals

By request of the user (last stage of the overhaul of everything outside): 35 ordinary people with chunky storybook proportions, about 15% larger than life, each with a home, a job and a day of their own, who rarely notice the tower; and sheep, cows, hens, ducks, deer and two dogs. All of it is `village/villagers.tscn`, the node `ValleyFolk` in `room/valley.tscn`, heights above the floor of the valley.

**Who, where, when** is one list: `dev/props36/folk.py`. Places (`place()`), homes, everybody's day (`FOLK`: from which time of day on they are where), herds, dogs. It reads `plan.py` and `terrain.py`, so **run it after moving a house, field, road or path:** `bash dev/np.sh props36/folk.py`. It writes `village/plan.tres` (`village/village_plan.gd` with `village/village_place.gd`, `village/villager_data.gd`, `village/herd_data.gd`); never edit that by hand. It needs `dev/props36/out_slim/woods.bin`, which `dev/props36/forest.py` writes, to keep out of trees. It says which places are `HARD TO REACH`; that list has to be empty.

- **Ways:** a net along `VPATHS` and `ROADS` (`ways()`), and from every place one link to it that goes around houses, fences, stalls, trees and gardens (`costs()`, `flood()`, `link()`). Everything must hang together: without a way over the net somebody would walk straight through a hill. `Villagers` finds the way with an `AStar3D`.
- **Over the bridge** the net has points of its own height (`OVER` in `ways()`), since the arch is higher than the ground below. The pilot of the balloon (57) crosses it in the evening.
- **The clock:** .08 morning, .32 noon, .52 sunset, .80 night. Leave enough time between two places: the test counts who has to turn around before arriving.

**`village/villagers.gd`** (`Villagers`) decides twice a second where everybody wants to be (`_wanted()`), only from clock, night, weather, snow and fireworks. So **everybody in company sees the same without a word being sent** (41); only a wave that comes from being looked at is told (`wave`). The hourglass makes them live through what it skips, only faster; `slow_changes_skipped` puts them there at once (`settle()`).

- Rain, storm or a blizzard: home, except the fisherman, who stays in plain rain. Dark: a lantern in hand; only the watchman stays up, with the one real light. Snow: some dig before their doors (`DIGS`), children make a snowman that grows and melts with `Climate.snow_cover`, nobody works in fields. Fireworks: the village meets on the square with lanterns (`CROWD`), farms look up from their doorsteps, and all linger a little. Solar eclipse: whoever is not walking stays, lights the lantern and looks up. Dragon near: some point, children cheer. Every 170 s of their day somebody waves to the tower; one in three of those looked at through the telescope does so too.
- **`village/villager.gd`** (`Villager`) walks one of them and says what the shader shows. `village/villager.gdshader` moves them without bones: a pose says where hands and feet are, elbows and knees follow, the left hand goes to the shaft of a tool. `Pose` stands in three places: there, in the shader, and in `POSE` of `folk.py`.
- **`village/animals.gd`** (`ValleyAnimals`): where each goes next follows from the time. Nights in the shelter, the henhouse or, for ducks, ashore; deer come out of the woods at dawn and dusk only. Dogs follow the baker's girl and the shepherd along their very steps. `village/beast.gdshader`; joints of every kind in `village/beasts/`, written by `make_beasts.py`.
- **`village/folk_shade.gd`** (with `village/folk_shade.gdshader`) lays a soft shadow under everybody, away from sun or moon, since real shadows do not reach that far. It asks `LandShadow` for ground and light. Gone while the land drifts apart.
- `village/folk_ways.gdshaderinc` is what both shaders share: limbs, islands of Star Tincture, breathing. They need no second shader for the trip.

**Models:** `dev/props36/folkkit.py` (body, clothes, tools), `make_villagers.py` (the cast, easel, chopping block, snowman), `make_beasts.py`; group names `villagers` and `beasts` for `made36.sh`. No two people look alike. Tools are thicker than real ones, or they would vanish at 190 m.

**The telescope:** 27 sights `stars/sights/folk_*.tres`; their place moves with whoever does it (`SCENES`), and lies far below the world while nobody does.

**Cost:** too small to measure on High and Max Beauty (`bash dev/run.sh perf115`, 2560x1440).

## Tools

- `bash dev/some.sh test17 folk`: a whole day in a few seconds, then night, rain, snow, fireworks, dragon, wave.
- With `SHOT=shot115`: `life115 <clock> <weather> <views>` the valley at one moment of its day (views in `LIFE`), `folk115 day` everybody in rows, `poses115 day` every pose, `beasts115 day`, `show115` fireworks, `dragon115`.
- One more person: a line in `cast()`, a line in `FOLK`, `bash dev/made36.sh villagers`, then `folk.py`. One more thing to do: a `place()`, and a pose if none fits.
