# Hearth & Haze: how it all works

For Claude, in every future session. This is the overview, loaded every time. Each topic has a file of its own in `technical/`, **not** loaded by itself.

**Before changing anything, read the files of every topic it touches.** They hold reasons, traps, measures that exist in two places, and wishes of the user that the code does not show. `python dev/doc.py --for <files>` names the sections that mention a file (without files: whatever is changed but not committed). When in doubt, read one more.

**Numbers:** "see 28", or "28 in `TECHNICAL.md`" in a comment, means section 28: the file `technical/28_*.md`, or below for 1, 2, 3, 20 and 21.

**Exact lists** (who emits which signal, save keys, ids, placements, every script's exports and methods, every data file) are in `TECHNICAL_REFERENCE.md`, which is generated: search it, do not read it whole. Earlier requests and what the user said to them: search `technical/history.md`.

**Keep it true.** Any change to the game includes, in the same turn: update the topic files it touches, then run `python dev/doc.py`. The check (`python dev/doc.py --check`, last step of `dev/tests.sh`) fails when the reference is stale, when no topic file mentions a script, shader or data folder, when a path is gone, when a topic file is missing from the map, or when this file and `CLAUDE.md` together grow too large. It cannot tell whether an explanation is still right; that is up to you.

## Map: what to read for what

| Section | Read it for |
|---|---|
| `technical/04_room_and_tower.md` | Measures, compass and what stands where; walls, plaster, floor, ceiling, dormers, orrery, tower outside, valley. **Anything placed, moved or cut in the room** |
| `technical/05_interaction_and_seats.md` | `Interactable`, `LeanIn`, `Seat`, prompts, held keys, rows; physics and visual layers. **Anything one can use or sit on, any new camera** |
| `technical/06_player.md` | Walking, being tiny, stairs, wading, keys |
| `technical/07_held_items.md` | Pipe, joint, tankard, beer, letters, can; anything held |
| `technical/08_smoke.md` | Smoke shapes, how they are drawn and unlocked |
| `technical/09_buzz_and_trips.md` | Buzz, all five trips, Wisecaps with forest, odd cap and great tree, islands, whale, Toad Venom, Bliss Bombs, the bell |
| `technical/10_time_weather_light.md` | Clock, weather, hourglass, sky, rain and snow, candles, fire, frost, haze |
| `technical/11_balcony.md` | Balcony, its roof, stone and furniture |
| `technical/12_characters.md` | Speech, skull, toad, raven and its post, cat and petting, plant, watcher |
| `technical/13_music_lute_sound.md` | Records, lute, melodies, buses. **Any new sound** |
| `technical/14_stars_and_telescope.md` | Stars, constellations, sights |
| `technical/15_orb.md` | Orb, its visions and niche |
| `technical/16_codex_and_grimoire.md` | Moments and states, entries, the picture book and its pictures |
| `technical/17_menus_and_saving.md` | HUD, menus, F1, saving, resetting |
| `technical/18_performance.md` | Shadows, presets, what costs what, measurements |
| `technical/19_what_causes_what.md` | Table of causes and effects across all systems. **Any change to how something reacts** |
| `technical/22_kitchen_and_tea.md` | Stove, kettle, tins, tea and its moods |
| `technical/23_bumps.md` | Walking into things |
| `technical/24_magic_lantern.md` | YouTube on the sheet, the browser |
| `technical/25_chessboard.md` | Chess |
| `technical/26_opening.md` | Warm-up screen, title and flight into the tower. **Anything with a shader that is made only while the game runs** |
| `technical/27_wand.md` | Spells |
| `technical/28_ward.md` | Ward in the arch, soap films |
| `technical/29_fishing.md` | Rod, portal, catches, keepsakes |
| `technical/30_aquarium.md` | Aquarium, fish, habits, hermit crab |
| `technical/31_mirror.md` | Mirror and reflection |
| `technical/32_wizard_body.md` | The wizard's model, movement, robes, sitting, hands and grips. **Any seat or held thing changed in shape** |
| `technical/33_wardrobe.md` | Clothes, bathing suit |
| `technical/34_jar_and_egg.md` | Universe in a jar, mysterious egg |
| `technical/35_passers_by.md` | Dragon and witch |
| `technical/36_painted_models.md` | Joint, tray, hourglass |
| `technical/37_art_style.md` | **Before making or changing any model, always:** rules of the look, materials, how models are built |
| `technical/38_hot_tub_and_terrace.md` | Hot tub, terrace, duck |
| `technical/39_launcher_and_releases.md` | Launcher, public launcher, patch notes, releases, exports, pictures and rules of `README.md` |
| `technical/40_settings_keys_dlss.md` | Settings, keys and how texts name them, presets, DLSS, Reflex, Frame Generation |
| `technical/41_company.md` | Several players. **Any new prop, creature or event, and whatever others should see** |
| `technical/42_fireworks_and_chimneys.md` | Fireworks, chimney smoke |
| `technical/43_curiosities.md` | Crystals, ship in a bottle, little land, specimens, bottled lightning |
| `technical/44_train.md` | The train, its rails and halls |
| `technical/45_dome.md` | Soap dome over the tub, haze, rolling cloud |
| `technical/46_high_shelf.md` | Town of mice, books |
| `technical/47_small_house.md` | The neighbor's house |
| `technical/48_discord.md` | What Discord shows |
| `technical/49_gestures_and_dances.md` | Wheel on Q, dances, applause |
| `technical/50_self_turning_book.md` | The novelist |
| `technical/51_club.md` | The secret club of the mice |
| `technical/52_website.md` | The website, a public repository of its own |
| `technical/54_valley.md` | Shape, color, shadows and water of the land outside, where roads and farms run. **Anything placed in the valley** |
| `technical/55_villagers.md` | People and animals of the valley, their days and ways. **After moving anything in the village** |
| `technical/56_weather_outside.md` | How rain, snow, autumn wind and mist look; rainbow, icicles, whirl of leaves. **After changing the shape of balcony, terrace or their roof** |
| `technical/57_balloon.md` | The balloon, its station, flights and pilot |
| `technical/53_dev_tools.md` | Dev tools that serve several topics, all old build steps |

## Rules that reach across everything

Easy to break without having read the right file. The number says where the whole story is.

- Only trips may animate the scale of a `Visual` (9). Read `Trips.amount(effect)`, never which trip is running.
- What draws or sounds reads `Climate.seen_look` and `Climate.seen_air`; what decides reads `Climate.look` and `Climate.air` (9).
- Every prop is personal, shared, or one of each (41). Listeners that ask the shared room for something return if `Party.shown.is_echo`. Whoever polls `Input` asks `Party.in_menu`. Dice are rolled by the host only.
- A new camera leaves out visual layer 6, and layer 7 if it shows the room to somebody else (5).
- A new cut in the Shell needs a line in `HOLES` of the plaster (4). What hangs from the roof belongs in the group `overhead` (9).
- Anything new or moved in the room: compute the places of the plants of Wisecaps again (9), test `slip` (6), keep off the rails (44).
- A seat whose shape or `eye` changed is measured again (32); a held thing whose shape or pose changed gets its grip fitted again (32).
- A new remembered value belongs to the room unless named in `Progress.OWN_KEYS` (17, 41). Slow changes jump to their end on `Events.slow_changes_skipped` (10).
- No text names a key (40). A new control needs a row in `ui/controls_page.gd` (17).
- Outdoor sounds go to the bus Outside (13). Nothing sets the bus of a player that is on Elsewhere (51).
- Pulses of light obey `Settings.flashing`, movements of the view `Settings.head_bob` or `Settings.head_sway`.
- Many scenes and texts are written by scripts that overwrite hand edits: look in the topic file for what writes a file before editing it.

## 1. The idea

One round tower room, first person, no goals or failure. Everything the player does should change the room a little, and much of it is remembered. Things react to each other rather than to a script: weather moves smoke, a snuffed fire frosts the windows, a melody puts the fire to sleep.

## 2. Big picture

Godot 4.8, Forward+, GDScript with static types. Four ideas carry the project:

1. **An event bus.** Props never reach into each other. They emit on `Events`; whoever cares listens.
2. **Blended globals.** Time, weather and trips are single sources (`Climate.look`, `Climate.air`, `Trips.amount(effect)`) that everything reads every frame. Nobody asks *which* weather or trip is active, only *how much* of a quality there is, so blending is free.
3. **Components.** An `Interactable`, `Seat`, `LeanIn`, `ItemHome`, `Waterable`, `Dose`, `CatSpot`, `Bump` or `Talker` node gives a prop an ability. The prop's own script only does what is unique to it.
4. **Data files.** Trips, weathers, times, records, codex entries, letters, trinkets, catches, melodies, constellations, sights, visions, smoke shapes and pipeweeds are `Resource` files found by listing their folder.

The path of nearly everything: player input → `Interactor` finds an `Interactable` → its prop acts → `Events` → `Codex`, characters, room and HUD react → `Progress` remembers.

Folders: `autoload/` shared services · `interaction/` components · `player/` body, hands, eyes · `items/` things held · `props/` one scene per interactable · `room/` shell, decoration, light, valley · `climate/` time and weather · `smoke/`, `trips/`, `stars/`, `lute/`, `records/`, `visions/`, `codex/`, `grimoire/`, `chronicle/` (what the self-turning book writes, 50), `characters/`, `letters/`, `trinkets/`, `pipeweed/`, `tea/`, `fishing/`, `village/` systems with their data · `ui/` · `net/` several players (41) · `launcher/` a project of its own (39) · `debug/` · `materials/` · `assets/` · `addons/godot_cef/` the browser behind the magic lantern, `addons/latency_upscaling/` DLSS, `addons/godotsteam/` Steam (all third party, do not edit) · `dev/` tools and tests (Godot ignores it).

**Shared through GitHub:** `Play.bat` opens the launcher (39), which only ever moves forward to the latest `main`, imports when the version changed (`.godot/imported_version`) and starts the game. Models, sounds, pictures and the browser of the magic lantern are in Git LFS (`.gitattributes`); caches, output of the dev tools and `dev/local.sh` stay out (`.gitignore`). `dev/props36/in/` is shared because its originals no longer exist.

Outside the project: exported games in `F:/Hearth & Haze Builds/` (39), backups in `F:/Hearth & Haze Archive/`. An export into the project folder would put about 650 MB of loose files beside the sources.

## 3. Autoloads, in load order

| Name | File | Owns |
|---|---|---|
| `Events` | `autoload/events.gd` | Only signals. Each is documented in the file |
| `Settings` | `autoload/settings.gd` | Preferences and keys in `user://settings.cfg`, see 40. Volumes are squared, so sliders feel even |
| `Wind` | `autoload/wind.gd` | `Wind.at(point)` gives air velocity: steady outside (z < -6), entering by the arch, with a slow swirl inside. Weather sets `strength`, the ward sets `sealed`, the dome over the tub `calm` (a ball without wind) |
| `Progress` | `autoload/progress.gd` | Everything that outlives a session, see 17 |
| `Climate` | `climate/climate.gd` | Time of day and weather, see 10 |
| `Trips` | `trips/trips.gd` | The one running trip, see 9 |
| `Codex` | `codex/codex.gd` | What has happened, what is true now, which Grimoire entries are found, see 16 |
| `Party` | `net/party.gd` | Other players: opening the tower, visiting, who is there, see 41 |
| `Presence` | `net/presence.gd` | What friends see on Discord, see 48 |

A later autoload may use an earlier one in `_ready`, not the other way round.

## 20. Recipes

- **New model of any kind:** section 37.
- **New usable prop:** decide first what others see of it (41, personal, shared or one of each). Scene in `props/`: root `Node3D` with script, `Visual`, `Body`, `Interactable`; origin on the floor or resting surface, front faces +Z. Instance it under `Props` without overriding `script`. Raise the count of interactables in `dev/test.gd`. Check its place in 4. If it is solid, give it a `Bump` through `dev/bumps.py`.
- **Seat:** add a `Seat` with eye, exit and interactable; a `CatLap` if a cat fits.
- **Held item:** extend `HeldItem`, rest the scene in an `ItemHome`, tune poses in the item's scene.
- **Remembered value:** see 17; if it belongs to the wizard and not to the room, name it in `Progress.OWN_KEYS` (41). **Slow change:** also listen to `slow_changes_skipped`.
- **Only a file, no code:** trip mixing old effects (plus a `Dose`), weather, time, record, codex entry, spoken line, letter, trinket (within 8), vision, constellation (plus its codex entry with a picture, 16), sight, catch that goes back or a fish (plus its model), color of clothes (see 33), tea leaf that mixes old effects (plus a tin, see 22).
- **Anything new or moved in the room:** compute the places of the plants of Wisecaps again (9).
- **New page of the Grimoire:** a line in `dev/book69.py`, as a note unless its chapter has fewer than nine pictures; a picture also needs a line in `dev/pics69.gd` (16).
- **New line for the self-turning book:** a row in `dev/chronicle70.py` (50).
- **New fish:** a function in `make_fish.py`, a row in `fish_looks.py` and `fish64.py`, a habit if it has one (30).
- **New keepsake:** a catch of kind KEEPSAKE and a `Keepsake` node at its place in `fishing/keepsakes.tscn`.
- **Needs code too:** new trip effect, new tea effect, new smoke movement or unlock, what a new melody does.
- **Scenes by script:** write a new build script extending the last one, as `dev/build10.gd` does. Old steps overwrite later hand edits. Then add tests to `dev/test10.gd`.

## 21. Traps

- Never generate or save a scene containing a `MultiMesh` (pines, trees) with `--headless`; the instance data is lost.
- An overridden `script` on an instance in `room/tower_room.tscn` or `main.tscn` silently hides changes to the prop's own scene (`dev/strip.py` removes them). The same goes for items inside `props/apothecary_table.tscn` and `props/pipe_stand.tscn`.
- In a `.tscn`, the line `mesh =` has to come before `surface_material_override/...`, or the overrides are lost.
- Triangles have to run clockwise seen from outside; a model that seems to show its back does not (`f[:, ::-1]`).
- Children added to an instanced glTF are not saved; wrap the model in a `Node3D`.
- After setting `Climate.clock`, wait two frames before `slow_changes_skipped`.
- A new `class_name` or asset needs `--import` first.
- Tests must be silent and must never touch the real save (`APPDATA` points to a temporary folder).
- "ObjectDB instances leaked" and "resources still in use" at exit are known and harmless.
