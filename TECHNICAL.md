# Hearth & Haze: how it all works

For Claude, in every future session. This file explains structure, connections and reasons. Exact lists (who emits which signal, save keys, ids, placements, every script's exports and methods, every data file) are in `TECHNICAL_REFERENCE.md`, which is generated: search it, do not read it whole.

**Keep it true.** Any change to the game includes, in the same turn: update the sections here that it touches, then run `python dev/doc.py`. The check (`python dev/doc.py --check`, last step of `dev/tests.sh`) fails when the reference is stale, or when this file does not mention a script, shader or data folder, or names a path that is gone. It cannot tell whether an explanation is still right; that is up to you.

Contents: 1 The idea · 2 Big picture · 3 Autoloads · 4 Scenes and geometry · 5 Interaction · 6 Player · 7 Held items · 8 Smoke · 9 Buzz and trips · 10 Time, weather, light · 11 Balcony · 12 Characters · 13 Music, lute, sound · 14 Stars and telescope · 15 Orb · 16 Grimoire and codex · 17 Menus and saving · 18 Look and performance · 19 What causes what · 20 Recipes · 21 Traps · 22 Kitchen and tea · 23 Bumps · 24 Magic lantern · 25 Chessboard · 26 Opening · 27 Wand · 28 Ward · 29 Fishing · 30 Aquarium · 31 Mirror · 32 The wizard's body · 33 Wardrobe · 34 Jar and egg · 35 Passers-by · 36 Painted models · **37 Art style (read before making any model)** · 38 Hot tub and terrace · 39 Launcher · 40 Settings, keys, DLSS · 41 Company (several players) · 42 Fireworks and chimneys · 43 Curiosities · 44 The train · 45 The dome over the tub · 46 The high shelf · 47 The small house

## 1. The idea

One round tower room, first person, no goals or failure. Everything the player does should change the room a little, and much of it is remembered. Things react to each other rather than to a script: weather moves smoke, a snuffed fire frosts the windows, a melody puts the fire to sleep.

## 2. Big picture

Godot 4.8, Forward+, GDScript with static types. Four ideas carry the project:

1. **An event bus.** Props never reach into each other. They emit on `Events`; whoever cares listens.
2. **Blended globals.** Time, weather and trips are single sources (`Climate.look`, `Climate.air`, `Trips.amount(effect)`) that everything reads every frame. Nobody asks *which* weather or trip is active, only *how much* of a quality there is, so blending is free.
3. **Components.** An `Interactable`, `Seat`, `LeanIn`, `ItemHome`, `Waterable`, `Dose`, `CatSpot`, `Bump` or `Talker` node gives a prop an ability. The prop's own script only does what is unique to it.
4. **Data files.** Trips, weathers, times, records, codex entries, letters, trinkets, catches, melodies, constellations, sights, visions, smoke shapes and pipeweeds are `Resource` files found by listing their folder.

The path of nearly everything: player input → `Interactor` finds an `Interactable` → its prop acts → `Events` → `Codex`, characters, room and HUD react → `Progress` remembers.

Folders: `autoload/` shared services · `interaction/` components · `player/` body, hands, eyes · `items/` things held · `props/` one scene per interactable · `room/` shell, decoration, light, valley · `climate/` time and weather · `smoke/`, `trips/`, `stars/`, `lute/`, `records/`, `visions/`, `codex/`, `grimoire/`, `characters/`, `letters/`, `trinkets/`, `pipeweed/`, `tea/`, `fishing/` systems with their data · `ui/` · `net/` several players (41) · `launcher/` a project of its own (39) · `debug/` · `materials/` · `assets/` · `addons/godot_cef/` the browser behind the magic lantern, `addons/latency_upscaling/` DLSS, `addons/godotsteam/` Steam (all third party, do not edit) · `dev/` tools and tests (Godot ignores it).

**Shared through GitHub:** `Play.bat` opens the launcher (39), which only ever moves forward to the latest `main`, imports when the version changed (`.godot/imported_version`) and starts the game. Models, sounds, pictures and the browser of the magic lantern are in Git LFS (`.gitattributes`); caches, output of the dev tools and `dev/local.sh` stay out (`.gitignore`). `dev/props36/in/` is shared because its originals no longer exist.

Outside the project: exported games in `F:/Hearth & Haze Builds/`, backups in `F:/Hearth & Haze Archive/`. An export into the project folder would put about 650 MB of loose files beside the sources.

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

A later autoload may use an earlier one in `_ready`, not the other way round.

## 4. Scenes and geometry

`main.tscn` holds: RoomEnvironment (`room/environment.tscn`), ValleyLife (`room/valley.tscn`, 70 m down), WeatherEffects, TowerRoom (`room/tower_room.tscn`), TripRoom, Player, Watcher, StarDome, PassersBy, Fireworks, Nap, Hud, Opening, PauseMenu, DebugMenu.

`room/tower_room.tscn` holds: Shell, Roof and Floor (CSG with collision), Structure (beams), `Window` and `Window2`, WallStones1 and 2 (one mesh each), Decor, Props (all interactables), FloatingCandles, CatSpots, Keepsakes (`fishing/keepsakes.tscn`), Furnishings (`room/furnishings.tscn`) and Balcony (`room/balcony.tscn`).

**Directions:** north is -Z (arch and balcony), east is +X (hearth). Compass degrees run clockwise from north: a place at angle a and radius r is (sin a · r, y, -cos a · r).

**Measures, in meters:**
- Wall: 24 sides, inner radius 5.5 (5.45 at the middle of a side), outer 6.1, from y -0.5 to 4.2. Flat things hang at a radius of about 5.37; any further out and wall stones poke through. Tower roof: cone from radius 6.7 at y 4.1.
- Arch: 2.4 wide, round top, 3.4 high at the middle, at 0°.
- Windows: 1.5 × 1.7, center y 1.95, at 315° (`Window`, a niche to sit in, see 5) and 45° (`Window2`, behind the hammock), mirrored across the arch; `Window` stands 0.38 m further out, at the outer face of the wall, and `NicheCut` goes down to the seat. Each is a cut in Shell (`WindowCut`, `WindowCut2`) plus a node with glass, frame, sill, body, Frost and Drops.
- Balcony: see 11. Terrace with the hot tub: see 38.

**Around the wall, clockwise:** arch 0° (boots on its west side) · lute 17° · bell 22° · universe in a jar 28° · window and hammock 45-50°, with the magic lantern's sheet hanging above the hammock · sky tapestry 67° · hearth and portrait 90° (the egg on the right end of its stone) · pipe stand and ring poster 113° · apothecary table 127-142°, above it the two shelves with the curiosities (43) · clock and house rules 157° · toad 160° · wardrobe 170° · orb 187° · mirror with hat and cloak 205° · self-turning book and star chart 210-217° · record player and moon phases 233° · stove 247° · kitchen counter and cabinet 262° · trinket shelf 277° with the small house and its station below it (44) · ladder 288° · plant 296° · window seat 315° · hourglass 337°. The high shelf (`room/high_shelf.tscn`, 46) with ladder runs from 205° to 304°, with the train's rails along its front (44). Exact transforms are in the reference.

**On the floor:** the aquarium at (-3.1, 0, 0.65), where a trapdoor used to be. Keep the way around it free.

**Wall stones** skip the openings. Their places are in `dev/props36/in_walls.json` (12 numbers per stone); a new opening means removing its stones there and running `bash dev/made36.sh room`. `dev/props36/wallstones.py` checks every stone: flat on its side of the wall (the 24 sides look along 7.5° + 15° · n, **not** along multiples of 15°, which once left 72 stones floating), reaching into the plaster, touching neither another stone nor anything in the room. It cuts back or leaves out what fails and fills gaps. After hanging or moving something on the wall: `bash dev/build39.sh dump39`, then from `dev/` `bash np.sh props36/wallstones.py --write`, then `bash dev/made36.sh room`. Test: `tower`. The floor you see is `floor_boards` on the node `Seam`; the CSG `Boards` under it is invisible (`layers = 0`) and only there to be walked on.

**Furnishings** (`room/furnishings.tscn`) is decoration without interactables: each piece is one mesh with a surface per material, made by `dev/kit9.gd`. `room/sway.gd` swings what hangs (origin at the nail; follows `Wind`, takes `nudge(velocity)`; gives way to the player's head and swings after a heavy landing). `room/slow_turn.gd` turns the planets. `room/floating_candle.gd` bobs the nine candles, lets melodies move them, and steps out of the way of heads.

**The tower from outside** (`room/tower_outside.tscn`, `room/tower_outside.gd`, node `Outside` in the tower room): masonry over the plain Shell, stones around arch and windows, shutters, flower boxes, ivy, eaves, shingle roof with dormers and chimney; the tower below the balcony is `Landscape/TowerBase` in `room/environment.tscn`, the balcony's supports `BalconyUnder` in `room/balcony.tscn`. All from `dev/props36/make_tower.py`. It throws no shadows and has no collision. Everything under its node `Far` is hidden while the camera is indoors, so the room pays nothing for it. **So nothing in `Far` may reach into the room:** the roof once had a disc at its foot (`lathe()` closes what it turns, `shell()` does not), and rafters and ceiling vanished behind it as soon as one stepped out (test `ceiling`); frames of arch and windows stay, since they show through the openings. Seeing it from the terrace costs about 1 ms on Max Beauty.

**Land behind the tower:** the nodes `South*` in `room/valley.tscn` (meadow, hills, farms, village edge, mountains, pines), put there by `python dev/props36/put_south.py`, because the balcony lets one look back past the tower on both sides. The valley must go all the way around; buildings, fields, balloon and birds are in `dev/props36/make_valley.py`. Birds are lit meshes that flap in `climate/bird.gdshader`; their wings are closed sheets with a hem cut into feathers, since single quills were thinned out until the wings had holes.

**Valley** (`room/valley.tscn`, `room/valley.gd`): village, river (`room/water.gdshader`), fields, mill, ruin, lake, morning mist (`room/valley_mist.gdshader`), balloon (up by day only). No interactables. Chimney smoke: 42. Village, land, mountains and forests are cut into eight slices like a cake (children `Sector1` to `Sector7`), so only those in view are drawn. `python dev/props36/sectors.py put` does it, called by `made36.sh`; do not edit the slices.

## 5. Interaction

- `interaction/interactable.gd`: the only way to be usable. An `Area3D` on layer 2 with `id`, `prompt`, `enabled` and `reach` (0 is an arm's length, 2.2 m; the lantern's cord and sheet reach further, so they work from the armchair). `leeway` (an angle) lets it be found without exact aim when nothing else is looked at; the cat on the lap uses it, being almost straight below the eyes. Its shape must slightly exceed the prop's solid shapes, because world geometry blocks the ray. `held_prompt` is a second use for holding the key down (signal `held`); `Events.hold_changed` tells how far, and a white ring closes clockwise around that key (`KeyText.ring`), by request of the user. Only a tap (`Interactor.TAP_SECONDS`, .22 s) does the ordinary thing; the ring appears after it, and whoever lets go before it is closed gets neither. Ids are unique; `Events.interacted(id)` becomes the codex moment `used:<id>`.
- `player/interactor.gd`: the ray. Ignores everything while leaning, reading, or when `Events.view_covered_changed` says a held item fills the view. A tiny player reaches through world geometry. Prompts may change while looked at.
- `interaction/seat.gd`: sit or lie. Emits `Events.seat_requested`; the player moves to `eye` (which may move), looks around within `yaw_limit`, and Space ends at `exit`. `lying` tells the reflection to lie down. `Events.seated_changed` makes time pass 4× faster, reveals the cat's lap and sets the codex states `seated` and `seated:<prop name in snake_case>`.
- `interaction/lean_in.gd`: a close-up. The eyes go to the node; wheel, A/D, click, mouse motion (`looked`) and Space (`cleared`) reach the prop as signals. Has its own `fov`. With `from_seat` it also works while seated and returns to the chair. Used by hourglass, crate, orb, telescope, magic lantern and others.
- `interaction/item_home.gd`: where a held item rests; `request()` asks the hands to take it.
- `interaction/waterable.gd`: what the watering can looks for; place it where the water lands.

**Seats:** `props/armchair.gd` (a buttoned wingback; `%Cushion` keeps a dent), `props/hammock.gd` (a pendulum: `%Sling`, everything that hangs, turns about the line between the hooks at y 1.35; the bent stand stays). Both are built by `dev/build26.gd` out of soft closed shapes (`solid26`, `soft`); `chair26` also copies the chair into the vision `just_a_chair`. The trip face floats just in front of the chair's buttoned back, so keep that at z -0.27 or further back. `props/hot_tub.gd`: see 38. `props/rocking_chair.gd` (rolls on runners cut from a circle of 1.15 m; W and S rock it; a strong wind rocks it empty). A `CatLap` anywhere below the prop offers a lap, and the cat follows it as it moves. A seat that drives (the train, 44) sets `turns_along`, so the view turns with it, and `for_the_tiny`; `stay` may return why one cannot get up right now.

- **Plain seats** (`props/plain_seat.gd`: what it says, a cushion that gives way, a cat that will not move): `props/stool.tscn` before the apothecary table (at the cat's old spot; it refuses while the cat lies there), two `props/hearth_cushion.tscn` before the fire, `props/garden_chair.tscn` beside the lantern on the balcony, `props/window_seat.tscn` in the niche of `Window`. By request of the user, so that four find a place. Models: group `seats` (`dev/props36/make_seats.py`); `dev/seats48.py` placed them and must not run again.
- `cross_legged` on a `Seat` makes others and the mirror sit with folded legs (`WizardMotion.Posture.CROSSED`). `legs_up` is for a bench one sits along, as in the window: back against the pillow, legs stretched out (`Posture.ALONG`), by request of the user; `view_turn` then lets the player look out of the window although the body points along it (`resting_yaw()`). `refusal` may return why nobody can sit there now. A `CatSpot` with a `seat` stays free while somebody sits on it.

**Physics layers:** 1 world, 2 interactable, 3 player, 4 player_limit (stops the player, not smoke).

**Visual layers:** 1 everything · 3 balcony roof, fishing rod, its line and the portal (hidden from the telescope) · 5 smoke, for the magic lantern's spot light · 6 the reflection, seen only by the mirror's camera (wizards of other players are on 1) · 7 first-person hands, sleeves, floating words and whatever is held at the moment, seen only by the player. **A new camera must leave out layer 6, and one that shows the room to somebody else also layer 7.** `WizardOwnArm` puts itself on layer 7. Layers 11 and 12 are only for lamps, see `room/shadow_casters.gd` in 18.

## 6. Player

`player/player.tscn`: Player → Head → Camera → Interactor, Mouth, Hands, Grimoire; also Buzz, StepSound, TripLens.

- `player/player.gd`: states WALKING, SITTING_DOWN, SEATED, GETTING_UP, LEANING_IN, LEANING, LEANING_OUT. Mouse look lives on `Head`, which has physics interpolation off (as the Godot docs advise). TowerRoom has it off too, because its props animate in `_process`. `respawn()` returns to the start.
- Walking into something at over 1 m/s sends `Events.bumped`, coming down from a jump sends `Events.landed` (see 23). `haste` and `spring` are factors on speed and jump, set by tea.
- Camera bob uses a squared sine, so steps have no corners; a landing dips the view (`dip()`). Both obey `Settings.head_bob`.
- **Tiny (Moon Caps):** `TINY_SIZE` .09, by request of the user as small as whoever lives behind the small door (eyes at .144 m). Eye height, speed, body and jump change (a jump still reaches 1.2 m, so furniture stays within reach). `_update_size()` shrinks by the same share per second at any size, and .75 of the caps is enough for all of it, so the waves of the trip change nothing. The size stays while seated.
  - A camera cannot be scaled: `_shrink_eyes()` scales what hangs before it (hands, wand, book, mouth) and its near plane; `view()` is the eyes in those measures. Smoke is as small as the lungs it comes from.
  - Growing waits until `_has_room()`, and pushes aside (`_is_shoved_aside()`). A body this slim fits through gaps nobody thought of: the test `slip` walks in all directions from seven places. Run it after changing walls, railings or furniture.
- **Stairs and pools:** bodies in the group `steps` are walked up without a jump (`_finds_step`, up to 0.34 m), and going down them is no landing. Whatever holds water sets `water_level` while the feet are in it; then `is_wading()`: slow walking, slow sinking, no footsteps and bumps, and whoever is tiny floats. Edges in the group `way_out` are climbed from the water by walking on for a moment, all others in `steps` by a jump. So far only the hot tub uses this.
- Controls (all but Esc, F1, wheel and 1-8 can be changed, see 40): WASD, Shift hurry, Space jump or get up, Ctrl crouch, E interact, left mouse use, right mouse put away, wheel choose shape, G Grimoire, F and X answer an offer (41), Esc pause, F1 debug, 1-8 lute strings.

## 7. Held items

`player/hands.gd` holds one item: EMPTY → TAKING → HOLDING → RETURNING, with one request waiting while another item floats home. The item trails behind turns, leans into them, and swings with `Player.stride()` and `dip()`; less so at the mouth. Driven by `Events.item_requested` and `Events.put_away_requested`.

`items/held_item.gd` is the base: `use`, `stop_using`, `scroll`, `handle_key`, and poses tuned in the inspector of the item's own scene. Subclasses:
- `items/smokable.gd`: hold to draw, release to exhale; the length of the draw is the charge. `items/long_pipe.gd` blows shapes in the color of its pipeweed (`pipeweed/pipeweed_data.gd`, files in `pipeweed/`); blowing gives the same buzz as a joint (`BUZZ_PER_DRAW`), since pipeweed is weed. While drawing the pipe is held low (`mouth_position`), so the eyes look down into the glowing bowl; turning it does not help, only lowering it does. `items/joint.gd` burns down and gives buzz. Its paper keeps its size: `items/joint_paper.gdshader` takes away whatever lies beyond `front` and browns the edge, and `items/joint_ember.gdshader` (ash with fire in it) sits there. `_radius_at()` repeats the cone of `joint_radius()` in `dev/props33/make.py`. It is lit once it is in the hand.
- `items/tankard.gd`: a few gulps of beer; refilled at the keg by `props/beer_tap.gd` (stream drawn by `props/beer_stream.gdshader`).
  - The surface (`items/beer.gdshader`) stays level with the world however the mug is held, because `items/beer_level.gdshaderinc` works out its height from the model matrix; so the twin in the mirror does the same by itself. `items/slosh.gd` (`Slosh`, shared with the teacup) adds the swinging (`lean`, a spring pushed by the vessel's own movement) and small waves (`stir`).
  - `foam` rises with the pouring and settles within about two minutes to `FOAM_LEFT`. It leaves lace on the wood up to the highest mark (`items/beer_lace.gdshader`), which dries in 4 minutes. Neither is saved.
  - `EMPTY_Y`, `FULL_Y` and `LIP` belong to the shape of the mug.
- `items/letter.gd`: any letter received; raised, it covers the view.
- `items/teacup.gd`: see 22.
- `items/watering_can.gd`: pours onto `Waterable` nodes, never empty.
- `items/lute.gd`: see 13.
- `items/fishing_rod.gd`: see 29. The only item that carries on while it rests.

Homes: `props/pipe_stand.gd` (pipe and four jars), `props/apothecary_table.gd` (keg, tankard, joints, and the trip doses), the plant's can, the letter rack, the lute stand. The arms one sees are the nodes `Own` (`player/wizard/wizard_own_arm.gd`), see 32; their grips are computed by `dev/fits.sh` and written by `python dev/arms59.py`. Poses and hints belong in `items/`, never as overrides in a prop scene.

## 8. Smoke

Draw and release → `player/smoke_tricks.gd` (`Mouth`) → a scene from `smoke/shapes/` driven by `smoke/smoke_shape.gd`, drawn by `smoke/smoke.gdshader`.

**How it is drawn:** the mesh is only a box. For every pixel the shader walks through it (38 steps) and adds up smoke. Puffs and rings are formulas in the shader; ship, jellyfish and dragon are distance fields in `smoke/volumes/`, baked with `node dev/smoke.js` (shapes are described there as curves and sheets of small balls), then `--import`. `form` grows a shape out of a cloud in 1.15 s; `dissolve` frays it. Movement of parts (sails, tentacles, wings) is `settle()` in the shader, which undoes the motion to look up the resting shape. Materials with the tuning values are `smoke/volumes/smoke_*.tres`, written by the step `smoke12` in `dev/build12.gd`: change values there. `bash dev/smoke.sh` photographs every shape. `smoke/meshes/` holds two old meshes that only visions use.

- `smoke/smoke_library.gd` with `smoke/smoke_library.tres` in `smoke/` lists shapes in wheel order; `smoke/smoke_shape_data.gd` describes one.
- The pipe always blows a plain puff unless a shape was just chosen with the wheel; the choice resets after each shape. Locked shapes are skipped.
- A shape slows down, rides `Wind.at`, swells, dissolves, notices rings it passes through (`Events.smoke_threaded`), and touches the hearth. No soap film lets it through (`_meet_films()`, see 28); under the dome it turns into haze (`_become_haze()`, see 45).
- **Unlocks:** ring from the start · ship: ring blown on the balcony (z < -6) · jellyfish: a full draw's ring in the hammock · leapfrog ring: a ring through a bigger ring · dragon: a ring touching the lit fire.
- Reactions: the skull rates it, the cat hunts it, the codex notes it.
- A new shape needs a baked volume, a material and a scene (add it to `dev/smoke.js` and `smoke12`). If it moves like an old one, no code. A new way to move or unlock needs code in `smoke_shape.gd` or `smoke_tricks.gd`.

## 9. Buzz and trips

**Buzz** (`player/buzz.gd`, `player/buzz.gdshader`): beer and joints emit `Events.buzz_added`; each kind approaches a soft cap, is gone 420 s after the last sip or hit however strong it was (`_peaks`),  warms the light, softens focus and sways the head (`Settings.head_sway`). States `buzz:beer`, `buzz:joint`. `Events.sober_requested` clears it.

**Trips** (`trips/trips.gd`): one at a time. NONE → BUILD → PEAK → AFTERGLOW → NONE, or SOBERING from anywhere (2 s, no afterglow). `trips/trip_data.gd` with files in `trips/data/` mixes effects by name: shrink, fungi, cosmos, stardust, breathing, faces, geometry, trails, flow, ripples, color_shift, warp, softness, sway, echo, warble, breakthrough.

- Read `Trips.amount(&"effect")` every frame; it already includes `Settings.trip_intensity`. Never check which trip is running. Everything returns to normal at 0.
- Shaders read the globals `trip_cosmos`, `trip_breathing`, `trip_geometry`, `trip_flow`, `trip_ripples` and `trip_ripple`, through `trips/reality.gdshaderinc`.
- `trips/dose.gd`: put on whatever is swallowed. A second dose is refused with a joke (moment `trip_refused`). How the morsel is come by is `_fetch()`, and `_take_back()` undoes it if it was not wanted after all:
  - `trips/tab_dose.gd` (`TabDose`): the last of 18 tabs in the tin wiggles loose and leaves an empty place. `left` is saved as `prism_tabs`. After the last one the tin is full again when that trip ends, with a remark, so it can never run out.
  - `trips/venom_dose.gd` (`VenomDose`): the flask floats to the player, the brass toad on it opens its eyes, climbs out with the dipper, draws a thread that snaps, holds out the drop, and all returns to its exact place. About 3.4 s until the trip begins. Sounds: job `doses` in `dev/audio.js`.
- **Mushrooms of Moon Caps** (`%Fungi` in `trips/trip_room.tscn`, 93 of them) touch nothing and stand in nobody's way, by request of the user. Their places are computed: `bash dev/build39.sh dump39` writes every surface of the room (also what is not found yet), `bash dev/np.sh fungi39.py` looks for places where a whole mushroom fits, `bash dev/build39.sh fungi39` puts them there. `allowed()` keeps them away from the small door and the view out of it, mirror, kitchen, hammock, wardrobe, close-ups, seats, cat spots, the arch and the rails of the train. **Run the three again after moving or adding anything in the room.** The models `fungus_*` are in `dev/props36/make_terrace.py`; their materials pulse with the trip. Test: `fungi`.
- `trips/trip_room.gd`: fungi, stardust, and the breathing of every prop's `Visual`. **No other code may animate the scale of a `Visual`.**
- **The open roof of Star Tincture:** solid things show the night above an edge that comes down from the tip of the roof (`trip_cosmos_light()` in `materials/surface.gdshaderinc`). What hangs in front of the ceiling stayed visible as a ghost all the same, because less haze lies before it, and the user wanted it gone. So `trips/open_sky.gd` (`OpenSky`) gives everything in the group `overhead` (beams, chandelier, herbs, planets, cobwebs, floating candles, magic lantern while it is off) a copy of its materials with `materials/overhead_tinted.gdshader` or `materials/overhead_smooth.gdshader`, which cut it away, for as long as the trip lasts. Glass, flames and words cannot be cut and are hidden as a whole, at the wall too (group `night_wall` and every `Label3D`). **Anything new that hangs from the roof belongs in the group `overhead`.** Test: `sky`; pictures `stars54 <time>`, `build54 <time>` in `dev/shot54.gd`.
- `trips/trip_face.gd`: faces under `Visual`. `trips/trip_lens.gd` with `trips/trip_lens.gdshader`: color, softness, warp. `trips/trip_trails.gd` with the compute shader `trips/trip_trails.glsl`: light trails. `trips/trip_sound.gd`: hum, echo, warble. `trips/ripples.gd`: a ring of light around every footstep and lute note (global `trip_ripple`; also felt by rug and mirror). `trips/music_notes.gd` (`MusicNotes`): colored notes float out of the horn of the record player (`horn_mouth`), a few on every beat of the Music bus and single ones in between, up to 72, at the strength of `ripples`. They replaced rings from the music, by request of the user. Drawn by `trips/music_note.gdshader`; models `note_*` from `dev/props36/make_small.py`. Test: `notes`. `trips/rug.gdshader`: the rug flows.
- The four: Moon Caps (tiny), Star Tincture (cosmos; `props/star_tincture.tscn`, whose stars inside the glass are drawn by `materials/star_tincture.gdshader`), Prism Tabs (geometry, light trails, visible music), Toad Venom (breathing furniture and faces, then the breakthrough; only after the toad gives it).
- **The breakthrough** (Toad Venom, a DMT-like trip of 30 s onset, 135 s away, 60 s afterglow; its places and words are described below). During the build-up `trips/trip_lens.gdshader` folds the room like a kaleidoscope (`fold`) while the trip's `onset` sound rises; then the room tears open. `trips/breakthrough.gd` (`%Breakthrough` in `player/player.tscn`) covers the view with `trips/breakthrough.gdshader`, which draws five places one after another by `Trips.peak_progress()` (changing over at `TURNS`): always the flower first and the warm light last, with three of six between them: jeweled passage, the court of the great Toad, the net (jewels that reflect each other), the deep (a whale wearing the stars; `stay` moves it), the procession (toads carrying towers) and the garden (mushrooms with eyes). While it covers everything the camera's `cull_mask` is 0, so the room costs nothing. The function that draws the light is called `warmth`, because `light` is reserved in shaders.
  - **Variety:** `make_plan()` draws the three from a saved bag, `follow_plan()` travels by it (`venom_waiting`), so nothing returns before all six were seen; `palette` and `petals` differ each time. `set_route()` sets them by hand, for tests and pictures.
  - **Words:** each place is a `trips/trip_place.gd` file in `trips/places/`: `revelations`, of which one is written per stop (8 s after arriving, for 10 s; the flower has none), so four per trip about 30 s apart, as large letters (size 48; 56 was slightly too large for the user) in `%Thought` that gather and dissolve with `ui/opening.gdshader`, on a view dimmed and calmed by `quiet`). The user found two per place plus arrival lines far too much text: never show two texts at once. While adrift `ui/hud.gd` drops remarks and hints and keeps the Grimoire's note for the return; `came_back` follows the keepsake after 8 s, so nobody talks over it. None returns before all of its place were had (`venom_thoughts`). `keepsakes` in the trip's data are what is left of it on coming back. Edit the words in `dev/places25.py` and run it; it rewrites the files.
  - A new place needs a function and a slot in the shader, `SLOTS` in the script if there are more than eight, and a file. Hard edges between cells show at once: anything that differs per cell must fade to nothing before its border.
  - Meanwhile the wizard is *adrift* (`Events.adrift_changed`, `Player.set_adrift()`): sitting on the floor (or staying in the seat), hands empty, no walking, jumping or reading; WASD leans and travels, the mouse looks around. Characters keep quiet.
  - There is no way to leave early, by request of the user: `outlasts_bell` in the trip's data makes `Trips` ignore the bell from the first second to the last (it still clears beer, joint and tea, and says a line of its own). Only F1 skips ahead. Crosshair and prompts are hidden while adrift.
  - Coming back sends the moment `came_back`, about which toad and skull have lines.
  - A lower `Settings.trip_intensity` weakens it like every effect.
- Saves from when it was called Toad Nectar are translated in `autoload/progress.gd`.
- Moon Caps also open the small door, see 47.

**Sober up:** the bell (`props/brass_bell.gd`) emits `Events.sober_requested`; buzz, trip and codex states all clear. Toad Venom alone ignores it.

## 10. Time, weather, light

`climate/climate.gd` keeps `clock` (0 to 1, a day lasts 3000 s, ×4 while seated). `Climate.look` is a `climate/time_phase.gd` blended between neighbors from `climate/times/` (morning .08, day .32, sunset .52, night .80). `Climate.air` is a `climate/weather_data.gd` blended from `climate/weathers/` (clear, rain, thunderstorm, snowfall, blizzard, mist, autumn_wind, aurora, meteor_shower; the last two at night only). Every float and color export blends by itself. It also keeps slow leftovers: `snow_cover`, `wetness`, `leaf_litter` and `indoor_litter` (the leaves inside, which stop coming while the ward stands). `Climate.days(seconds)` turns real time into days for slow growth.

- Set by `props/hourglass.gd` (lean in, dial, turn) or F1; time sweeps in 5 s, weather in 6 s. A sun stands on one end of the glass and a moon on the other, so after a flip it really stays turned, while `%Sand` turns back unseen and top and bottom trade places. The star ring around the waist follows the clock. `materials/hourglass_sand.gdshader` shapes the sand along the curve of the glass (`level`, `peak`, `kind` per instance), `materials/blown_glass.gdshader` draws the glass; both lengths and curve come from `dev/props33/make.py`.
- **Meteor shower:** `meteors` in the weather draws many short streaks in `climate/sky.gdshader`. Now and then `send_meteor()` in `climate/weather_effects.gd` sends a large one with a trail and light over the valley; it emits `Events.meteor_passed(head, tail, strength)` every frame, ending with strength 0.
- `room/room_environment.gd`: sky (`climate/sky.gdshader`), sun, moon, fog, room haze, quality preset.
- `climate/weather_effects.gd`: rain, drips from the balcony roof, snow, leaves, fireflies, birds (`climate/bird.gdshader`), lightning, sounds. Rain and snow are drawn by `climate/precipitation.gdshader`, which discards every point under the balcony roof or inside the tower (its constants repeat the roof's measures), leaves and fireflies by `climate/drifting.gdshader`. **They fall on every side of the tower:** `climate/around_eyes.gdshaderinc` wraps every particle into a box of air around whichever camera looks (`around` in the material) and fades it at the faces of that box. None falls inside the ball `tub_dome` (a shader global, see 45). The emission box in the scene must have the same size, or the density becomes uneven; there `amount` divided by the volume is the density. The user saw the old boxes end beside the hot tub. Cost: none measurable. No snow lies on the balcony floor or in the arch: the user had it removed.
- `materials/surface.gdshaderinc`, which all solid things share, whitens or darkens everything beyond radius 5.75 through the globals `snow_cover` and `wetness`, except under the balcony roof (constants `BALCONY`, `SHELTER`, `SHELTER_HEIGHT` in the shader: change them with the roof).
- `room/window_frost.gd` (`materials/frost.gdshader`) and `room/window_drops.gd` (`room/window_drops.gdshader`): once per window. Both windows share the save key `frost`, because they always freeze alike.
- `room/daylight.gd`: area lights in the arch and both windows (`windows` is an array; one more entry per window).
- `room/flicker_light.gd`: every flame light. `intensity` 0 switches it off; `follows_time` makes candles hold back by day. The fire and the lantern do not follow time.
- `props/fireplace.gd`: light or snuff, with the wand (see 27); the watering can puts it out without it. `Events.fire_changed`, state `fire_lit`. Out for a while, it frosts the windows. Candles have small flames of their own, `materials/candle_flame.gdshader` on the mesh `candle_flame`, put everywhere by `dev/flames37.gd` and `dev/flames37.py`; a new candle uses the same two. Flames of the hearth: `materials/flame.gdshader`, one box walked through per pixel like the smoke (30 steps, the smoke's noise): a single body of fire whose top is torn into tongues by climbing noise. The user found the wobbling cones before it "a bit like tentacles". `intensity` sets its size, `gust` lays it flat; tune shape and colors in the uniforms.
- **Slow changes must jump to their end on `Events.slow_changes_skipped`** (F1), or they cannot be tested.
- Room haze is a `FogVolume`; keep global volumetric fog near zero or the valley washes out. Outdoor fog is depth fog from 13 m (`fog_depth_begin`), so the room stays clear. How thick the room haze is comes from the files in `climate/times/`; the user found .012 by day too thick, it is now .007 to .012. The floating dust is `DustMotes` in `room/environment.tscn`: 80 motes; the user found 260 and then 150 too many.

## 11. Balcony

`room/balcony.tscn`, built by the step `balcony10` in `dev/build10.gd`. Everything is measured from (0, -5.9).

- Floor radius 3.3; railing at 3.1 (y 1.0) from -57.8° to 101°, and a stump at the wall; between them, on the west side, the way to the terrace (38); `BalconyLimit` on layer 4 above the railing, so nobody falls.
- `Cover`: a half cone from (0, 4.0, -5.75) inside the wall down to radius 3.45 at y 2.75, on posts at ±58° and at the wall. It must stay inside the wall's thickness, or it shows in the room. Wind chime and ferns hang from it with `Sway`.
- **The whole Cover is on visual layer 3 only.** `props/telescope.gd` hides that layer while the iris is shut, so the roof never blocks the stars. Anything added to the roof belongs on that layer.
- Rocking chair at (1.2, -6.89) and a garden chair at (2.47, -6.84) side by side, facing the valley, with the lantern's table (1.95, -6.43) between and a little behind them, and the way in front of them free: once the user could not get out of the second chair. There is just room for this: the places come from `dev/seats51.py` (after `dev/seats51.gd`), which measures the real shapes, the rocking chair in every tilt. The test `seats` finds whatever touches, the test `ways` walks from every seat to the middle of the room; `props/table_lantern.gd` on its table within reach of the seat, lit and put out only by hand (saved as `lantern_lit`); telescope at (0.45, -8.0); fishing rod at 36°, its holder hooked over the railing and held off its inner face so that nothing passes through the stone, weathervane (once caught) at 73°; raven perch at (-1.45, -8.0); washing line and lemon tree east.
- The raven flies through the open north side: keep posts and hanging things out of its paths (`PATH_IN`, `PATH_OUT` in `characters/raven.gd`).
- If the size changes, also change: the shader constants (10), the constants in `climate/precipitation.gdshader`, `EAVE` in `dev/build10.gd` (then rerun `balcony10`), the balcony limits in `dev/test.gd` and `dev/test7.gd`, and `stars/sights/raven.tres` if the perch moves.

## 12. Characters

**Speech:** `characters/talker.gd` in `characters/talker.tscn` floats text and mumbles, using a `characters/character_data.gd` from `characters/data/` (skull, toad, raven, reflection) made of `characters/spoken_line.gd`. A line has a topic (`chat`, `idle`, or any codex moment) and optional `needs` (codex states). Only one character speaks at a time; reactions wait for 5 s of quiet, idle remarks for 25 s; the player must be within 8.5 m, and not reading or leaning in. `characters/gaze.gd` turns heads and eyes with a spring that never overshoots.

- `props/skull.gd`: scores every smoke shape it sees, keeps the best on its slate, comments on moments.
- The reflection in the mirror is the fourth speaker, see 31.
- `props/toad.gd`: chats, dances to its waltz. At the end of the third visit it emits `Events.venom_given`; the vial then stays on the apothecary table. Its past is never confirmed.
- `props/raven_perch.gd` (state machine: crumbs → arrives → gift on the tray → leaves), `characters/raven.gd` (the bird and its flight), `characters/raven_post.gd` (order: letters and trinkets take turns, then buttons). Letters: `letters/letter_data.gd`, files in `letters/data/`. Trinkets: `trinkets/trinket_data.gd`, files in `trinkets/data/`, scenes in `trinkets/`. The first visit comes after 140 s, later ones after 7 to 11 minutes, 2.5× sooner when crumbs lie ready. `order` sets delivery order. `props/trinket_shelf.gd` shows them: 8 slots and 8 envelopes; more need scene work.
- `props/cat.gd`: moves between `characters/cat_spot.gd` markers **only while unseen**, except for a hop onto or off a lap. A spot's `charm`, `likes` and `hates` (codex states) decide. It purrs when stroked, hunts smoke, and is an orange tabby. Its eyelids are one shell around each ball (`Lid`, `materials/eyelid.gdshader`), with an almond-shaped opening cut into it; `open` slides the upper edge down. There is no other lid: the user saw two at once before. Eyeball, lid and the flesh around them share their place in `dev/props36/make_alive.py` (`EYE_C`) and `props/cat.tscn`.
  - **Stroking:** reach (0.5 s), every third time a scratch between the ears, then a glide from forehead to tail; holding the button goes on. `_fur_height()` describes the top of the cat as a few domes, so **change it with the cat's shape**. The cat answers (`_feel()`): head pushes up, ears fold, eyes close, hips and tail rise.
  - `props/petting_hand.gd` (`props/petting_hand.tscn`) is the left hand; its `WizardOwnArm` always reaches back to a shoulder beside the camera, stretched if need be, so the open end never shows.
  - On a lap the head lies to the player's right (`CatLap`) and the close-up looks from the cat's right side: the left arm then never crosses its face. The close-up is as near as the eyes are to a cat on the lap (about 0.7 m); from further away the arm looks far too long. `python dev/leancat.py` places it. A new cat spot needs free space there too.
- `props/moody_plant.gd`: water, growth and fondness over days; blooms when treated well. Leaves are bent by `materials/wilting.gdshader` (`wilt`, `tilt`, `reach`, `over` per leaf): first out over the rim, then down, so they never go through the pot. `hanging()` in `materials/surface.gdshaderinc` belongs to the size of the pot. `props/self_turning_book.gd`: turns its own pages and reads riddles for undiscovered things.
- `stars/watcher.gd`: somebody in the village with a telescope, a wizard on a watchtower, who waves when looked at (`sight:watcher`). Tower, wizard, arm and telescope are models from `dev/props36/make_tower.py`; the arm turns about the shoulder.
- `props/placeholder_prop.gd` is a stand-in that wobbles and makes a remark.

## 13. Music, lute, sound

- **Records:** `records/record_library.gd` finds `records/record_data.gd` files in `records/` and any loose audio file in `assets/audio/music/` (style "Unsorted"; a `RecordData` adds title, style, credit, color and remark). `props/record_crate.gd` flips through `props/record_sleeve.gd` sleeves; `props/record_player.gd` plays. State `music`.
- **Lute** (`items/lute.gd`): keys 1-8, pentatonic. Every string sends `Events.note_played` and a light (`lute/note_motes.gd`, `lute/note_mote.gdshader`). A phrase ends after 0.8 s of silence and is compared with `lute/melody_data.gd` files in `lute/melodies/` (symbols are explained in the script). A match sends `Events.melody_played`; what happens is code in the listeners:
  - lullaby: the fire dozes 100 s, candles grow drowsy, the cat falls asleep content
  - raven's complaint: calls the raven in fair weather, or makes it answer
  - toad's waltz: toad and candles dance, timed by `lute/waltz.gd` (24 s)
  - unfinished nap: `ui/nap.gd` (`ui/nap.gdshader`) closes the eyes and moves the day on by 0.06
  - all four in one sitting: the moment `recital`; the candles bow
  - Anything a melody moves returns to its exact place.
- **Made sounds:** almost every sound is synthesized by `dev/audio.js`. The draw on pipe and joint (`smoke_draw.wav`, job `inhale`) is air sucked past lips and tongue (narrow resonances, almost nothing below 350 Hz, which is where wind lives) with a crackling ember; it starts softly and loops from 2.8 s, using the WAV's loop points, for as long as the button is held. The skull's six syllables come from the job `skull` with a voice name (`hollow`, `whisper`, `clack`, or `old`, the first one); `skull_try <folder>` writes a sample sentence in each. In use: `hollow`, low and round, as from inside a jar, with a knock of the jaw.
- **The purr** (`cat_purr.wav`, job `purr`) is not synthesized: two CC0 recordings in `dev/purr_src/`, a lively one and a sleepy one, joined into a 13.5 s loop, with the middle range lifted because they were nearly all bass.
- **Buses:** Master, Music, Ambience, Effects, Voices, plus Outside and Thunder, which feed Ambience, carry a low-pass filter as their first effect and have no slider. Everything `climate/weather_effects.gd` plays goes through these two, so the ward can hush it; a new outdoor sound belongs on Outside. Adding an effect to a bus rebuilds every effect instance on it, so fetch analyzer instances on each use and never keep them. `playing` proves nothing about audibility: meter the bus peak. A WAV loop needs `loop_end` past `loop_begin`. Close 3D sounds are capped by `max_db` (default +3), so lower that too.

## 14. Stars and telescope

- `stars/star_dome.gd` (`stars/star.gdshader`, `stars/star_line.gdshader`) holds the joinable stars and turns with `Climate.clock`; the painted sky follows through `star_frame`. Its radius must stay below the camera's far plane (1500 m), or whatever is straight ahead is cut away.
- `stars/star_chart.gd` knows the stars, the player's lines and the figures. A `stars/constellation_data.gd` in `stars/constellations/` is found when exactly its stars are joined, in any order. Places are in degrees around the pole; loose stars keep clear of figures by themselves.
- `props/telescope.gd` (`stars/eyepiece.gdshader`): `LeanIn` with an iris. Its eye starts 1.35 m ahead of the mount, past the railing. Things worth a remark are `stars/sight_data.gd` files in `stars/sights/`; they send `sight:<id>`, and smaller sights win. The places of `dragon` and `witch` are set every frame by whoever flies (35).

## 15. Orb

`props/orb_alcove.gd` (`visions/orb.gdshader`): lean in and it shows a `visions/vision_data.gd` from `visions/data/`, picking new conditional ones first, then any new one, then any possible one. `needs` and `any_of` use codex states. Its little world is a `visions/vision_scene.gd` scene, which moves parts in simple ways without code of its own.

## 16. Codex and Grimoire

`codex/codex.gd` is the memory of the game. **Moments** happen once (`used:<id>`, `melody:<id>`, `sight:<id>`, `constellation:<id>`, or anything sent through `Events.happened`); **states** last (`fire_lit`, `music`, `time:<id>`, `weather:<id>`, `seated:<prop>`, `tripping`, `raven_here`, ...). Systems report lasting states with `Codex.set_state()`, ask with `Codex.holds()`, and react to moments through `Codex.moment_passed`. The file's header lists them all.

A `codex/codex_entry.gd` in `codex/entries/` (92 in 6 sections) has a trigger moment and optional needed states. Characters, cat spots and visions use the same vocabulary, so one new state is available to all of them.

`grimoire/grimoire.gd` is the book in hand (G). `grimoire/grimoire_page.gd` orders all pages; `grimoire/page_view.gd` draws them in SubViewports onto `grimoire/page.gdshader` and writes new entries by quill; `grimoire/section_emblem.gd` draws the emblems. It calls the player "The Wizard" and uses no pronoun except "they".

## 17. Menus and saving

- `ui/hud.gd`: crosshair, prompt, hints, remarks (`Events.remarked`); prompt and crosshair fade in 0.12 s. `ui/text_backing.gd` puts a dark plate behind its texts if wanted. How to get up from a seat has a line of its own (`SeatHint`), lower than the prompt, for 5 s after sitting down. `ui/pause_menu.gd`: Esc, runs while paused (in company nothing pauses, see 41), four pages (first page, company (41), settings (40), controls) over the blurred room (`ui/pause_blur.gdshader`); Esc goes back one page. `ui/controls_page.gd` lists every key, named from the input map: **a new control needs a row in its `SECTIONS`.** Leaving fades out after saving. `debug/debug_menu.gd`: F1, jump to any time, weather or shape, skip slow changes; its sections go into as many columns as fit (`_arrange()`, on opening and on resizing), and the rest scrolls, so a new button needs no layout work. All use `ui/theme.tres`. Lists that run left to right: scrolling down moves right.
- **Saving:** `Progress.recall(key, fallback)` in `_ready`, and `Progress.remember(key, value)` when `Progress.saving` is emitted (every 20 s, on pause, on quit). A value of another type counts as missing. Files: `user://progress.cfg`, written through a `.tmp`; the copy made at each launch (`.bak`) is used if the file is damaged. `discover(id)` is for one-time finds, `add_to_count` for counters.
- `user://` is `%APPDATA%/Godot/app_userdata/Hearth & Haze`: Godot names it after `config/name`, so renaming the game means moving that folder too, or everything starts from zero. The dev scripts write to the same path inside `dev/isolated/`; they find the project from where they lie, so the project folder may have any name.
- Character memory is deliberately not saved.

## 18. Look and performance

- **How things have to look is section 37.** All surfaces use shared `.tres` files in `materials/` on `materials/tinted.gdshader`: one color per material, which the painted points of the mesh make lighter or darker, plus a grain that fits what it is made of (`stuff`). Recolor there, never per mesh. The models of section 36 carry all their colors themselves and use `materials/smooth.gdshader`. Both only include `materials/surface.gdshaderinc`, where color, snow, rain and trips are: change it there, for both.
- Light: SDFGI, AgX, volumetric room haze, warm inside against cool outside.
- **Shadows** are the most expensive thing in the room. `room/shadow_casters.gd` (`ShadowCasters` in `main.tscn`) decides at the start who throws them: nothing under 20 cm, no thin sheets such as rugs and pictures; sun, moon and lightning ask only for things from 55 cm (layer 11), lamps that never move only for large things that do not move either (layer 12). A new prop needs nothing. Things made while the game runs are not sorted and throw shadows as usual. The sun's shadow reaches 26 m in one piece, and the village throws none.
- **The user plays on Max Beauty.** What the presets consist of is in `autoload/graphics.gd`, see 40. High and Max Beauty must keep their values; they use shadow maps of 4096 and Max Beauty the filter HIGH; larger ones looked the same.
- **Presets and upscalers, measured on 2026-12-23** with `dev/perf43.gd` (2560x1440, across the room, ms per frame): Low 5.6, High 8.0, Max Beauty 12.8; Max Beauty with FSR 2 Quality 8.1, DLSS Quality 8.2, Balanced 7.6, Performance 7.0, Native 11.9.
- **Measured on 2026-12-23** with `dev/perf38.gd`, 2560x1440, three runs each in turn with the state before, whole frames in ms on Max Beauty: hearth 17.0 → 12.7, table 14.5 → 11.0, across the room 17.8 → 13.4, from the arch 18.6 → 13.8, kitchen 17.9 → 13.1, before the mirror 16.6 → 12.2, balcony 6.4 → 5.8. High (one run each): 8.9 → 7.8, 8.1 → 6.7, 9.2 → 8.2, 10.6 → 8.8, 10.1 → 8.3, 9.6 → 7.9, 3.7 → 3.5. So High misses its 120 fps slightly in the worst places. Frame times drift by up to a third with other programs on the card: compare only runs made in turn.
- **What is left costs** (Max Beauty): SDFGI 1.3 to 2.4 ms, shadows of fire, sun and arch 1 to 2 each, MSAA 4x instead of 2x 1, volumetric haze 0.8 to 0.9, area lights of the windows 0.45 each, SSIL 0.35 to 0.55. The painted grain costs nothing. Occlusion culling by the tower wall was tried: no gain on the card, 0.2 to 0.3 ms more on the processor, so it was taken out.
- Older measurements: with `dev/perf9.gd` long before with `dev/perf9.gd` after the covered balcony: worst frame time 5.9 ms on High, 12.0 ms on Max Beauty. `dev/perf18.gd` measures the flames: 0.2 ms from the armchair and 0.4 to 0.5 ms with the face in the hearth. `dev/perf12.gd` measures smoke pinned to the player's face, the worst case: three overlapping puffs cost 2.7 ms on High (8.7 ms in total) and 3 ms on Max Beauty. `dev/perf14.gd` measures the magic lantern with a film playing: 5.9 → 7.0 ms on High, about 12.2 ms with and without on Max Beauty. `dev/perf16.gd` measures the breakthrough: 6.6 ms on High and 12.9 ms on Max Beauty while the room is still there, at most 4.5 and 6.3 ms inside (six places since: at most 5.3 and 7.1 ms, while two overlap). `dev/perf27.gd` measures mirror and aquarium, last with the new wizard: but for the mirror `dev/perf33.gd` holds the present numbers (2026-12-22): across the room it adds 0.6 ms on both presets (before: 2.3 on High and 4.6 on Max Beauty), nothing when hidden or behind one's back, and close up its picture costs 2.3 and 2.7 ms, in frames of 5.8 and 9.3 ms, which is less than the view across the room; the full aquarium up close costs 0.8 and 1.7 ms. The arch's area light shadow costs about 0.8 and 2.7 ms.

## 19. What causes what

| Cause | Effects |
|---|---|
| Fire snuffed | Both windows frost, the cat loses its favorite spot, no dragon unlock, characters remark |
| Sitting down | Time ×4, the cat may take the lap, prop reacts, codex state |
| Weather | Sky, wind (smoke, hanging things, rocking chair), frost, drops, snow and wet outside, leaves, wildlife, candles brighten under clouds, cat's choices, character lines |
| Time | Sky, sun, moon, stars, daylight in the room, candles, mist, balloon, village lights, fireflies |
| Smoke ring | Unlocks by place and target, skull's score, the cat's hunt, codex |
| Music | Colored notes out of the horn during a trip, a cat spot, codex |
| Melody | Fire, candles, raven, toad, cat or time, see 13 |
| Moon Caps | Player tiny, small door opens, reach through edges, seats on the train, see 44 |
| The signal at the small house | The train leaves, or hurries home, see 44 |
| Bell | Buzz, trip and their states end in 2 s, except Toad Venom, which must be waited out |
| Crumbs | Raven → letter or trinket → rack or shelf |
| Three toad visits | Venom on the table → fourth trip |
| Tea finished or sipped | Its mood: candles and cat, frost, lights, or quick feet, see 22 |
| Walking into things, landing | Rocking, rattling, noise, prop reactions, lines, see 23 |
| Lighting or snuffing the fire, a lantern or the stove | The wand comes out, a held item dips out of view, a spark or a gust flies to it |
| Ward raised | Outdoors hushed, draft and leaves stay out, smoke spreads on it, runes glow, characters remark, see 28 |
| Lantern | Light on the balcony until put out, remembered |
| Video on the magic lantern | The record stops, candles dim, room and smoke take its color, the cat may come to the rug, characters remark |
| Casting the rod | A portal of water opens off the balcony and stays while the line is in it, characters remark, see 29 |
| Dome over the tub | Keeps rain, wind, noise and smoke apart; every breath in it becomes haze; popped, the haze rolls into the valley, see 45 |
| Train passing on the high shelf | Its residents turn to it and hop, see 46 |
| Hot tub | Steam (more in the cold), chimney smoke, time ×4 while sitting, a stove to light and put out, a duck, characters remark, see 38 |
| Something caught | A fish moves into the aquarium, a keepsake to its place, the rest goes back; remarks, characters, codex, see 29 |
| Fish in the aquarium | The cat likes to sit before it, the lute gathers them, a tap or a bump scatters them |
| Trip or buzz at the mirror | The reflection changes in its own way, see 31 |
| Clothes worn from the wardrobe | Reflection and own sleeves change together, characters remark, see 33 |
| A tap on the jar | A new star in it, for good; on its smallest world somebody taps back, see 34 |
| Fire lit | Smoke out of the tower's own chimney, seen from outside, see 42 |
| Clear night | Sooner or later fireworks over the village, characters remark, see 42 |
| Lightning outside | The flask on the shelf fills up, see 43 |
| Lute | Crystals of the same tones ring along, see 43 |
| A touch on a crystal | Counts as a note: candles, jar, egg and fish answer |
| Wind and rain outside | Waves and rain in the bottle with the ship |
| Dragon crossing the valley | The egg wiggles and glows, characters remark, see 35 |
| Fire out for long | The egg cools, stirs less and does not answer |
| Meteor shower | Streaks, now and then a large one that lights the valley, character lines, codex |

## 20. Recipes

- **New model of any kind:** section 37.
- **New usable prop:** decide first what others see of it (41, personal, shared or one of each). Scene in `props/`: root `Node3D` with script, `Visual`, `Body`, `Interactable`; origin on the floor or resting surface, front faces +Z. Instance it under `Props` without overriding `script`. Raise the count of interactables in `dev/test.gd`. Check its place in 4. If it is solid, give it a `Bump` through `dev/bumps.py`.
- **Seat:** add a `Seat` with eye, exit and interactable; a `CatLap` if a cat fits.
- **Held item:** extend `HeldItem`, rest the scene in an `ItemHome`, tune poses in the item's scene.
- **Remembered value:** see 17; if it belongs to the wizard and not to the room, name it in `Progress.OWN_KEYS` (41). **Slow change:** also listen to `slow_changes_skipped`.
- **Only a file, no code:** trip mixing old effects (plus a `Dose`), weather, time, record, codex entry, spoken line, letter, trinket (within 8), vision, constellation (plus its codex entry), sight, catch that goes back or a fish (plus its model), color of clothes (see 33), tea leaf that mixes old effects (plus a tin, see 22).
- **Anything new or moved in the room:** compute the places of the mushrooms again (9).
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

## 22. Kitchen and tea

`props/kitchen.gd` in `props/kitchen.tscn`, on the southwest wall, built by the step `kitchen11` in `dev/build11.gd`. The cabinet opens and is empty: foods are undecided, by request of the user.

- The stove: `_fire` follows the kettle (full while it heats and sings, low while the tea is hot, then embers) and drives the light and the glowing bars, whose material is found by name (`ember`) and copied at the start. Only a cold kettle needs the wand; the water heats once both leaf and spark have arrived (`_stove_caught`).
- Kettle: COLD → HEATING (16 s) → SINGING (28 s) → HOT (240 s) → COLD. A leaf from one of four tins starts it. The tin leaves its cap hanging in the air, floats over (`_float_tin`), tips (`_tip_tin`) and shakes leaf (`%LeafFall`) into the kettle, whose lid opens and closes by itself (`_lid_open`, combined with the rattle in `_place_lid()`); then everything returns to its exact place. The kettle starts at about 2.4 s, the kitchen is busy for 3.8 s. The wand casts while the leaf falls. Each tin is a node at its foot with a child `Cap`, built by `tins25` in `dev/build25.gd`; its sounds come from the audio job `leaves`. Another leaf may replace the first at any time without starting over. Pouring fills the cup and puts it in the hand. State `kettle_on`, moment `kettle_sang`.
- `items/teacup.gd`: five sips. Each sends `Events.tea_sipped(tea, share)`; the last also sends the moment `tea:<leaf>`. Saved: `teacup_fill`, `teacup_leaf`, `cabinet_open`.
- The tins are glass jars that show their leaf (`dev/props36/make_tea.py`). The tea in the cup is drawn by `items/tea.gdshader`: level with the world and swinging like the beer (`Slosh`, `items/beer_level.gdshaderinc`), clear at the edge, with steam from `materials/steam.gdshader`. What is poured uses `props/beer_stream.gdshader`.
- `tea/tea_data.gd`, files in `tea/leaves/`: name, colors, and strengths of the general effects (tint, motes, vigor).
- `player/tea_mood.gd` with `player/tea_mood.gdshader`: one mood at a time, 300 s, ended by the bell. It sets the state `tea:<leaf>`, tints the edges of the view, shows drifting lights and sparks, and sets the player's `haste` and `spring`. The moment `every_leaf` follows when all four were finished.
- The particular effects are in whoever listens for the state: Dusk Chamomile in `room/floating_candle.gd` (dimmer) and `props/cat.gd` (comes to the lap 3× sooner), Hearthroot in `room/window_frost.gd` (melts), Starflower (lights) and Thunderleaf (speed and jump) in the data.
- The Tin nodes match the order of `teas` in the scene.

## 23. Bumps

`interaction/bump.gd`, one node per solid thing (35). When `Events.bumped` names its body, it rocks the `Visual` (rotation only, because trips own the scale) or the meshes under the body, shakes the small things listed in `rattles` or `rattling_groups`, plays a sound and emits `bumped`. After `Events.landed` nearby it only rattles. Everything returns to its exact place.

- The nodes and their settings are written by `python dev/bumps.py` as text, which is safe for scenes with a `MultiMesh`. Change values there and run it again; run it also after rebuilding `props/kitchen.tscn` or `room/balcony.tscn`.
- Extra reactions live in the props: hammock and rocking chair swing, the record skips a groove, the book turns a page, the lantern gutters, the plant shivers, the fire throws sparks, the raven ruffles, the cat stares, the water in the aquarium sloshes.
- Moments `bumped:toad`, `bumped:hearth` (the skull answers), `bumped:perch`, `bumped:small_door`, `bumped:mirror`.

## 24. Magic lantern

`props/magic_lantern.gd` in `props/magic_lantern.tscn`: YouTube on a bedsheet. Built by the step `lantern14` in `dev/build14.gd`.

- **Places:** projector hung from TieBeam2 at (1.0, 0, 1.70), lens at y 2.05, so nothing stands on the floor; roller at (3.395, 3.10, -2.083) above the hammock. Its ropes go straight up to Rafter2 (left) and the TieBeam (right); check with a ray upward before moving it. The cloth is 2.66 × 1.53 m, the picture 2.56 × 1.44 m (16:9, nearly edge to edge), about 3.6 m from the armchair and 40° left of where it faces. Further right, the chimney hides its edge. Keep floating candles out of the way between chair and sheet. Constants are at the top of `dev/build14.gd`; after changing them run the steps `lantern14 move15`, then `python dev/bumps.py`. Rolled up when off.
- **Use:** cord or projector switches it (ids `sheet_cord`, `magic_lantern`); the sheet (`lantern_sheet`) leans in, also from the armchair. Then mouse and keys go to the page; Alt+Left or the thumb button goes back; right mouse or Esc leaves. Not saved: it always starts rolled up.
- **Starting it:** the wand's spark goes to whatever was used. At the lens it waits there; from the cord a light (`Leap`) runs over the armchair into the lens while the sheet falls. The lamp comes on once the sheet hangs still. A flick puts it out.
- `props/lantern_picture.gd` owns the browser: the add-on's `CefTexture` in a SubViewport that is never drawn, whose texture goes to the sheet. A script put into the page (`SPY`) reports five times a second whether a video plays and its average color. When nobody leans in, the class `wizfilm` hides everything but the video. YouTube may change its page; if the film stops filling the sheet, the selectors there (`#movie_player`) are the first suspect.
- **Sound does not pass through Godot.** The add-on's audio capture follows the sound card's rate; at the user's 192 kHz the browser cannot keep up and it crackles, whatever is buffered here, so `audio/enable_audio_capture` stays off. The page plays through its own Web Audio chain at 48 kHz, and `_update_sound()` in the lantern tells it loudness (Master × Music × distance), side, and muffling on the balcony (`wizHear`). Consequences: no trip echo and no floating notes from videos. With the Dummy driver the browser is muted, so tests stay silent. `printf 'sound\n' | bash dev/shots.sh` prints the page's own count of dropouts (a few in the first second are normal).
- `props/lantern_sheet.gdshader`: cloth, picture, pointer, and the shadow of a hat for whoever stands in the beam. `props/lantern_beam.gdshader`: the visible beam. An area light throws the picture's color into the room; a spot light on render layer 5 reaches only smoke (`smoke/smoke_shape.gd` is on that layer).
- States `lantern`, `picture`; moment `picture`; signal `Events.picture_started`. A record and a video stop each other.
- The page's data, logins included, is kept in `user://cef-data`. Only ordinary videos play, no livestreams (the browser lacks H.264 and AAC).
- Headless, or without the add-on, the lantern works but shows blank light and says so; tests rely on it. `printf 'show\n' | bash dev/shots.sh` tests it with a real film and needs the internet.
- Settings for the add-on are under `[godot_cef]` in `project.godot`. Run from the engine (not exported), it opens a debugging port on this computer only (9229).
- Shaders that include `trips/reality.gdshaderinc` must not name a uniform `size` or `shown`.

## 25. Chessboard

`props/chessboard.gd` in `props/chessboard.tscn` at (-2.33, 0, -2.33), by the window seat, with a cushion on either side to sit on (seats `chess_white` and `chess_black`; the cushion gives way, and only one side can be taken at a time). The board itself is decoration with a remark: the last position of the Immortal Game (Anderssen against Kieseritzky, 1851). Every piece is a node of its own with the meta `square` ("" when taken), ready for a playable version, which is undecided.

## 26. Opening

`ui/opening.gd` in `ui/opening.tscn`: the valley and the title, then any key glides the camera backwards through the arch into the wizard's eyes (6 s; a second key skips it). It has its own camera and disables the `Player` node meanwhile; the room carries on.

- It plays only when `main.tscn` is the running scene. Scripts that add the scene themselves (all tests and shots) never see it, unless they call `begin()`.
- The path (`PATH`) passes between raven perch and telescope; keep it free. The last point is wherever the player starts.
- The title gathers from and dissolves into smoke with `ui/opening.gdshader`. The notes are the first four of the Song of the Unfinished Nap: a hint.
- First launch (`Progress` key `opening`): its own line, and the basic keys as a hint afterwards.

## 27. Wand

`player/wand.gd` in `player/wand.tscn` (instanced beside the hands under the camera), built by the step `wand18` in `dev/build18.gd`; `fire18` there builds the flames.

- A prop asks with `Events.spell_requested(spell, target, landed)`; the wand comes out, casts, and calls `landed` when the spell reaches `target`. Only then does the prop change. `Events.casting_changed` makes `player/hands.gd` lower what it holds. The fireplace, the ward, the dome over the tub (`Wand.POKE`), both stoves and both lanterns cast. The bell, plant, pipe, beer, cat, orb and telescope stay by hand, as agreed with the user.
- Six spells: `Wand.EMBER` (a tap in the air; a small dim spark drifts over and settles) and `Wand.PINCH` (a short stroke; a wisp of air) for the stove, the hot tub's stove, the balcony lantern and the magic lantern, `Wand.WARD` (draws the arch from `TRACE_FROM` to `TRACE_TO`, then a push; the seam of light on the stone uses the same times), `Wand.POKE` (one poke), `Wand.SPARK` (back, flick, a small flame flies in an arc) and `Wand.GUST` (two and a half quickening rounds that leave a ribbon of air, a push, streaks of wind). The movements are lists of seconds, position and degrees at the top of the script.
- **Sounds follow those times:** `wand_spark` and `wand_gust` run along with the movement, `fire_ignite`, `fire_snuff` and `fire_douse` start when something reaches the fire. The fire's come from the job `wand` in `dev/audio.js`, the small spells' (`wand_ember`, `wand_pinch`, `wick_light`, `wick_out`, `stove_light`, `light_leap`) from the job `embers`, from air, sparks and pieces of the recorded hearth; no bells, by request of the user. Change the job along with the poses.
- A spell cut short by another still lands at once, because its prop waits for `landed`.
- A new spell needs poses, a flight and a sound in the wand, and a prop that asks for it.

## 28. Ward

`props/arch_ward.gd` in `props/arch_ward.tscn`, at (0, 0, -5.75) in the thickness of the wall: a film like a soap bubble across the arch. Raised and popped with E at a touchstone: the fourth stone of the left jamb (id `arch_ward`). There is none on the balcony, by request of the user, since people pass the ward anyway. The opening itself is not usable, by request of the user, whose way out was full of prompts. The stone always glows faintly and brightens when looked at. Saved as `ward`; state `ward`; moments `ward_raised`, `ward_popped`, `ward_crossed`, `ward_smoke`. Built by `bash dev/build21.sh <steps>` (ward21 spell21 words21 room21); `spell21` must run again after `wand18`.

- `props/arch_ward.gdshader` draws all of it on one quad, cut to the shape of the arch: rainbow seen from the side (`glancing`), up to 12 ripples (`touches`: place, age, strength), the seam on the stone (`traced`, `rim`), growing (`spread`) and popping (`burst`) from the middle, running drops in the rain, a shimmer around whoever stands close (`visitor`). `props/ward_rune.gdshader` draws a sign on most arch stones; they light up in the order the wand passes them.
- **What every soap film has** is in `props/soap_film.gd` (`SoapFilm`, group `soap_film`), which ward and dome extend: rings where something touches it, whether it `holds_back()` smoke on its way, `take_in()` for smoke that dissolves behind it, and the hushing of the outdoors (`_hear()`; the strongest of all films counts, and only one of them sets the buses).
- **What it keeps out:** `Wind.sealed` stops the draft (smoke, hanging things, note lights) and the leaves; the buses Outside and Thunder are turned down and filtered while the *camera* is on the room's side, changing over within 0.35 m. About a quarter of the loudness stays; thunder keeps its low end. Everything is undone in `_exit_tree`, because buses outlive the scene.
- **People pass**, there is no collision: a crossing camera sets off ripples and a low hum. It ignores jumps of over 1 m (respawn).
- **Smoke does not:** `smoke/smoke_shape.gd` asks `holds_back()` each frame, from both sides, then spreads flat and fades in about a second. A ring leaves a ripple of its own size. The ship is still found by blowing a ring on the balcony.
- Rain, snow and leaves touch it at random; four leaves of its own fly in and slide down.
- Runes and film are not under a `Visual`, so trips do not scale them off the stones; both shaders follow the breathing of the wall instead.
- `bash dev/pics21.sh [steps]` photographs it (`a.jpg` casting, `b.jpg` looks, `c.jpg` smoke, `d.jpg` popping), `dev/meter21.gd` measures how much it hushes, `dev/perf21.gd` what it costs (0.1 ms across the room, at most 0.5 ms filling the view).

## 29. Fishing

A rod on the balcony railing. A cast tears open a portal in the air, to a world that is all water, and everything is pulled out of there, by request of the user (before, the line hung down into the valley). It is rarely fish, and nothing ever escapes. Built by `bash dev/build27.sh <steps>` (mats27 catches27 rod27 spot27 keep27); after `spot27` run `bash dev/build39.sh portal39`.

- **The portal:** `fishing/portal.gd` (`%Portal` in `props/fishing_spot.tscn`, given to the rod by the holder) with `fishing/portal.gdshader`, which draws a deep view into water on one quad: light from above, fish passing, weed, rings where something touches it (`touches`), a foaming edge that eats its way open (`open`), boiling when something bites (`bite`). It opens 4.4 m ahead of the caster, or further out until it is clear of both railings and the tower (`IN_THE_WAY`: change it with the balcony), and `has_room()` refuses casts at the tower. It stays while the line is in, and closes when the line is empty, or the catch is thrown back or kept. Moment `portal_opened`. Sounds: job `portal`.
- **The line:** `SURFACES_AT` is the share of it between rod and portal; the rest is behind the water. The catch comes out at the portal, and what is not wanted flies back in.

- `items/fishing_rod.gd` (`items/fishing_rod.tscn`), stages IDLE → SWINGING (hold) → CASTING (release) → WAITING → BITE → REELING (hold; letting go pauses) → SHOWING → click. It keeps running while the rod rests, so the line stays out when it is put away, when another item is taken or when the wizard goes indoors. Casting works only outward from balcony and terrace, also from the rocking chair and the hot tub. A bite takes 25 to 80 s (`BITE_GAP`), 1.6x sooner while seated.
- `props/fishing_spot.gd`: the holder (id `fishing_rod`); its prompt tells what the line is doing.
- **Drawing:** `fishing/rod.gdshader` bends the rod by a spring in the script, `fishing/line.gdshader` is a ribbon that sags and drifts with the wind. A small amber light marks the end. All of it is on visual layer 3 (see 5).
- `fishing/catch_data.gd`, files in `fishing/catches/` (38), models in `fishing/models/`, hanging from their origin. Kinds: ODD (20, thrown back), KEEPSAKE (8, once each), FISH (10; `most` of a kind fit the aquarium). `needs`, `any_of` (codex states) and `effect` (a trip) decide when it may bite.
- `fishing/catch_library.gd` decides: the first catch ever is the left boot; a fish with a share of 0.17, at the latest after 8 others (`PATIENCE`, saved as `fishless`); a keepsake 0.22; odd things do not return before 9 others. Fish that need this very moment come first. Once there is no room left, fish are let go with a remark.
- `Events.catch_landed(data, from)` sends it off. A `fishing/keepsake.gd` node (all in `fishing/keepsakes.tscn`) hides its child until it was caught, then lets it float in through the arch. `fishing/small_cloud.gd` rains into the aquarium, `fishing/weathervane.gd` follows `Wind`.
- States `line_out`, `bite`; moments `caught:<id>`, `caught_odd`, `caught_fish`, `keepsake`, `keepsakes_all`. Saved: discoveries `catch/<id>`, counts `fish/<id>`. A line that is out is not saved. F1 has "Something bites" and "Next catch is a fish".
- Sounds: jobs `fishing` and `globe` in `dev/audio.js`.

## 30. Aquarium

`props/aquarium.gd` in `props/aquarium.tscn` (step `globe27`, then `python dev/bumps.py`): a globe on a brass stand, empty from the start.

- `props/aquarium_glass.gdshader` draws glass and waterline, `fishing/weed.gdshader` the plants. The surface of the water is drawn twice over, because one may look down on it through the glass or through the open neck: by the glass itself, and on the disc `%Top` by `props/aquarium_surface.gdshader`. Both take it from `props/aquarium_water.gdshaderinc` (ripples, sky, murk below by the depth of what is seen; from underneath it is a mirror), so change it there. Test: `house`; pictures `above62 <time>` in `dev/shot62.gd`. Its uniform is called `globe_radius`, because `radius` clashes with `trips/reality.gdshaderinc`.
- **Sand, pebbles, shells and the sunken tower** are one mesh, `aquarium_bed` (`dev/props36/make_aquarium.py`, `bash dev/made36.sh aquarium`). `height()` there is the sand; it must stay below `FLOOR` in `fishing/fish.gd`, and the tower where `TOWER` says. The water plants are still the converted old ones.
- `fishing/fish.gd` with `fishing/fish.gdshader`: a fish swims from one idea to the next, in the coordinates of the water, inside `ROOM`, `FLOOR` and `CEILING` and around the sunken tower (`TOWER`): **change these with the globe.** The shader waves the tail (`beat` per instance).
- Leaning in (id `aquarium`): the wheel goes from fish to fish, the chosen one comes to the glass and shows its side; a click taps the glass and they scatter (`glass_tapped`).
- State `fish` draws the cat to its spot before the globe (the eighth). Moments `fish_kept`, `globe_full`.

## 31. Mirror

`props/mirror.gd` in `props/mirror.tscn` (steps `mirror27 person27 words27`; then `python dev/bumps.py`), a standing mirror with the hat and cloak on the corner of its frame away from the orb, where they clear the orb's doorway (`hat_and_cloak` from `dev/props36/make_house.py`, in the style of the hat the wizard wears; pictures `hang62 <time>`).

- **Picture:** a SubViewport in the same world. Its camera stands where the player's eyes would be behind the glass, with the glass as the near plane (`set_frustum`), so nothing behind the mirror is in the way. It has a copy of the room's Environment without tone mapping, since the view it ends up in adds that; `COPIED` lists what follows look and weather. `props/mirror.gdshader` flips it and adds dust, ripples and the facets of `geometry`.
- **It draws only when watched** (`watched`): in view, from the front, within 10 m, not while the breakthrough covers everything, and not while something solid hides all of it. For that, rays go from the eyes to 15 places on the glass, beginning with the one that was free last time. Only what is named in `SOLID` hides it; whatever can be looked through or past does not. A new large piece of furniture may be added there.
- **The picture is as large as the glass appears**, in six steps (`SIZES`); it gets smaller only with room to spare (`SLACK`), since every change makes new textures. All are multiples of 40 by 87, the proportions of the glass. On Max Beauty the largest is drawn at 0.7 of that. Lamps cast finer shadows from `SHADOWS_FROM` on.
- **Its air is plainer** (`_copy_air()`): no screen reflections, no indirect light in screen space, no volumetric haze, and one wide cascade of SDFGI instead of four. With `BOUNCE_CELL` .2 the light looks the same; with .1 the room turned blue by day.
- `player/reflection.gd` (in `player/player.tscn`) is the wizard as others see them, on visual layer 6 with a light of its own. It decides *what* the body does: walk (by the player's speed, backwards and sideways too), crouch, sit, lie, jump, hold, cast, read; sober almost at once, slower and swaying with beer and joint. `Buzz.redness()` makes the eyes pink after one hit and bloodshot after three, for minutes; hardly any white shows around the iris, so `player/wizard/wizard_eye.gdshader` has to redden it right up to the rim. Now and then it glances aside. It works only while `watched`, which the mirror sets every frame. How the body moves is described in 32.
- **Trips**, by amount as always: `shrink` it is exactly as small as the player, by request of the user (before, it stayed large and looked down at them); its steps quicken with short legs, and on a large chair it sits cross-legged on the cushion (`LOST_IN_SEAT`) · `cosmos` robe and beard are a night sky (stars by direction of sight, or cloth would stretch them) · `geometry` facets · `faces` toad skin and pupils, a grin, a third eye on the hat band; the breakthrough hides every mirror, so this is only seen while Toad Venom comes on and wears off, at about half strength · `ripples` rings over the glass.
- **Talking** (id `mirror`): the Talker uses `characters/data/reflection.tres`. A quarter of its answers come from the topic `insult`, never two in a row (moment `mirror_insult`). The prompt disappears after 2.5 s, because it would cover the face. Words: `dev/build27_words.gd`. Voice: job `reflection` in `dev/audio.js`.

## 32. The wizard's body

Slim, with a long face, huge eyes, full beard and loose robe; an own design. Everything is in `player/wizard/`. The mirror, other players and the wardrobe all show this one figure, and the hands before the player's eyes come from the same shapes. Approved by the user on 2026-12-25 in place of a wider one, who filled every chair; that one, his clips and his tools are only in the history of Git (before stage 5).

- **Who drives him:** `player/reflection.gd` (31) for the mirror and, as `net/guest.gd`, for visitors (41). It works out seat, look, mood and what is held from a `WizardState` and hands that to `WizardMotion`.
- `player/wizard/held_twin.gd` (`HeldTwin`): what the player holds floats at the height of the camera. So the real thing goes to layer 7 while it is held, and a twin with the same meshes and materials goes into his hands in the mirror. The pipe's stem is shorter there (`WizardHeld.PIPE_LENGTH`). For visitors there is no twin, their copy of the thing itself is moved.
- `player/wizard/wizard_eye.gdshader` draws iris, pupil, veins and reflections from the angle stored in the UV. By request of the user, whoever takes Star Tincture gets a night full of stars in the eyes that opens out of the pupil, and **others see it although they took nothing** (`stars` in `WizardState`, `show_state()`). Test: `looks` in `dev/pair.sh`; pictures `eyes62 <time>`. `Buzz.redness()` has to redden it right up to the rim, since hardly any white shows.
- **Trips:** `WizardFigure.show_state(faces, cosmos, redness)` turns him to toad and night, the player's own arms with him; `SHARES` says how much of each color takes part. The toad is all there at an amount of .6, because the mirror never shows more than about half before the breakthrough. `open_third_eye()` opens one on the hat (bone `hat_eye`). `arrive()` see 41.
- **No arm is longer than an arm.** What floats to the hand may still be across the room, so both stop short of it, with open fingers: `WizardOwnArm` stretches by at most `MOST_STRETCH` and leaves the hand behind (`_apart`), and `WizardHeld` lets go of what is `OUT_OF_REACH`. Test: `reach`.
- `player/wizard/wizard_figure.tscn` (`player/wizard/wizard_figure.gd`, `WizardFigure`) shows `player/wizard/figure.glb`: one skeleton of 132 bones, with a mesh for each choice: `Body` (head, mouth, hat, hands), `Robe_*` (Panel, the default, Coat, Walk, Night, and the bathing suit Swim; each with its sleeves, beard and hair), `Legs_*`, `Boots_*`, `Trinket_*` (Moon, the default, Star, Bell, Crystal, Mushroom), `Eyes`. `robe`, `trinket` and `boots` choose, `wear()` puts on one of each slot (33). Up to 110,000 triangles in 6 meshes with one surface each.
- `player/wizard/wizard_figure.gdshader` draws all but the eyes with one material: `COLOR.a` is the number of a color in `DYES`, whose order repeats `IDS` in `dev/wizard56/make.py` (and their number `COLORS` in the shader), so **change all of them.** `COLOR.rgb` is painted light and shade, `UV` and `UV2.x` the place at rest. **Order:** the engine turns the places around, so `own_place` is left, ahead plus 1, height. `UV2.y` says how far a point belongs to the skirt.
- **Building:** `bash dev/wizard56/go.sh`, about a minute. `kit.py`, `wiz.py`, `small.py` and `robes.py` there are the shapes, `more.py` belts, buckles, satchel, flasks, mouth and the inside of the hat; `panel.py`, `coat.py`, `walk.py` and `night.py` the robes, `swim.py` the bathing suit with bare arms, legs and feet (`suit_w` and `bareleg_w` in `make.py` tie them to the bones, which have to be the same at the hems; `bare()` leaves out all skin that is covered, or it shows through when seen from the side, which the user saw; pictures `legs62` in `dev/shot62.gd`; `BAREFOOT` in the figure leaves the boots out). `make.py` paints creases and shade, gives every point its bones (`WAYS`) and calls `lighter.py` with the normal Python, which takes out triangles (`TOL`). It also gets the skirt as it looks when lifted (`bent()`), or folds that are flat at rest tear in a seat.
- **Belts and what hangs on them** follow the cloth they lie on: `girdle()` is the outline of the robe at that height, `buckle()` sits on it. All parts of a flask share one place and move as one (`hung`).
- **The mouth** is part of the body: lips, a hollow, teeth and a tongue, with the beard parted around it (`parted()`). It is modeled open and shut by bones (`lip_up`, `lip_low`, `corner`, `jaw`), so at rest it stands open.
- **Bones:** three joints in every finger, `lid_up` and `lid_low` turn about the middle of the eye and take the skin along, `brow` and `brow_out`, `stache`, `ear`. For cloth and hair: `skirt_0_0` to `skirt_11_2`, `cape_0_0` to `cape_4_2`, `beard_*`, `hat`, `hat_1` to `hat_4`, `trinket`, `hair_*`, `side`. At rest the arms hang.
- **There are no clips.** `player/wizard/wizard_motion.gd` (`WizardMotion`, a node with its `figure`) works out every pose from what he does: `velocity`, `on_floor`, `crouch`, `look`, `posture` with `seat_height`, moods (`tired`, `cheer`, `anger`, `surprise`, `tipsy`), `talk`, `dance` and `beat`; `act()` begins a gesture out of `GESTURES`, and left alone he finds some himself (`restless`). `fresh` starts over without swinging along.
  - **Feet stand still in the world** until it is their turn to step; legs and arms follow by `_two_bones()`. Only a foot that stands may count as left behind: when one in the air did too, he began every step anew. Test: `motion`.
  - `player/wizard/wizard_bones.gd` (`WizardBones`) keeps all turns as differences from rest, in the space of the skeleton: +X his left, +Y up, +Z ahead.
  - `player/wizard/wizard_drape.gd` (`WizardDrape`) moves skirt, mantle, beard, hat, trinket and hair. A strip of the skirt opens as far as the legs behind it need (`_opening()`), and the mantle lies over the robe. `thick` is for trousers.
  - Cost: 0.34 ms a frame for one wizard on the processor (`bash dev/run.sh legs57 legs57`, which also measures whether legs show through the robe and feet slide).
- **Seats:** `player/wizard/wizard_seats.gd` (`WizardSeats`) knows the outline of every seat from the side: heights compared to the eyes every few centimeters (`OUTLINES`). `place()` puts him there; thighs, shins and heels then rest on the real thing, and feet that find no floor dangle. **After changing the shape or `eye` of a seat, or adding one, measure again:** `RUN_TIMEOUT=200 bash dev/run.sh seats58 seats58`, which writes the table. `bash dev/run.sh gap58 gap58 <robe> <seats>` says how far he is above each seat.
  - **Nobody floats above a seat,** which the user saw twice. Three things together: outlines are measured with the cushion pressed in, as with somebody on it; the hips sink to `HIPS_ABOVE` (.06) over the seat; and cloth is pressed flat on it by the shader (`rests`, set by `_rest_cloth()`), also downward, for the back of the skirt would hang straight from hip to knee and leave a wedge of air (`SETTLES`). Look at it from the side: `sit61 <robe> <seats>`, `lap61 <robe>` with folded legs, in `dev/shot61.gd`.
  - Cross-legged, the knees open the skirt (`lap` in `WizardDrape`, `LAP_ROOM`), the hands lie on the knees, and the mantle trails behind on the floor.
  - **Robe over folded or stretched legs:** twelve strips of bones are too coarse for that, and boots showed through, which the user saw. So the shader lifts the cloth: `folded_legs()` in `WizardDrape` gives six places per leg with their thickness, `legs_below()` works out how high the legs are at any place, and no cloth stays below that (`lap`). Linings go less high than the robe, borders and stars higher, or they show through each other. It is a height seen from above, so it cannot cover a steep shin: a knee drawn up in the window crumpled the robe, hence both legs lie. Folded feet lie on their outer side at a right angle to the shin; rolled the other way or pointing along it the boot stretched at the ankle. After changing boots or legs, look at `FOLDED` and `BOOT`. Pictures: `bash dev/cr.sh [seat]` and `bash dev/wi.sh` (all four robes, `dev/a.jpg`).
- **What must not float** (the user saw brows, moustache and buckle do so): `lies_on` in `dev/wizard56/more.py` lays a thing onto the skin. `bash dev/go58.sh` photographs the faults of the second round (`dev/shot58.gd`).
- **His own hands before the player's eyes:** `player/wizard/wizard_own_arm.gd` (`WizardOwnArm`), a node `Own` in everything held, in wand, Grimoire and petting hand. The models `own_l.glb` and `own_r.glb` in `player/wizard/` come from the same shapes (`bash dev/wizard56/arms.sh`), with a sleeve for each robe; `WizardFigure.worn` says which is shown. Drawn at `size` .78. Wrist, reaching and swivel work as in the old arm.
  - **The hand** has to be sturdy and its fingers close together: thin, spread fingers were what the user called odd. Shape in `hand()` of `dev/wizard56/kit.py`, length `LONG_`; after a change run `go.sh` and `arms.sh`, then fit again. `close` in every grip draws index and ring finger to the middle one.
  - **Grips are fitted, not guessed:** `bash dev/fits.sh [names]` measures the real things (`dev/dump59.gd`) and lets `dev/fit59.py` look for the grip in which the pads touch, nothing sinks in more than about 2 mm, and the wrist stays straight at rest and in use. It starts from a natural pose for each thing and is pulled toward it; **a grip that touches but looks odd needs a better starting pose**, not a stronger rule. Paper is held by its side (`clamp`). `bash dev/looks.sh [names]` draws the results without the game (`dev/look59.py`, `dev/e.jpg`; `ALL=1` every try). `python dev/arms59.py [names]` takes the best into `dev/grips59.json` and writes the nodes. Do not edit them in the scenes. Always for a right hand; a left one is its mirror image. **Fit again after changing the shape or pose of something held.**
- **The forearm goes around the beard** (`BEARD_ROOM` in `WizardMotion`): when a joint was at the lips it used to go through it.
- **The whole wizard holding things:** `player/wizard/wizard_held.gd` (`WizardHeld`, `held` in `WizardMotion`). `take(thing)`, `lift` from the chest to the lips, `left` in the cup, `wand` while it casts; whatever is in the hand floats aside meanwhile. Tables: `AT` before the chest, `USED`, `SIPPED` (which place of it touches the lips), `ON_LAP` more room in a seat. The hands take the very grips of the nodes `Own`; `_grasp()` in `WizardMotion` picks turn and elbow with the straightest wrist, and `strain` and `short` say how well it went.
  - The lute is the exception: his left hand comes from below the neck, so it has a grip of its own, the hidden node `Below`, fitted for the pose in `AT` (`LUTE` in `dev/fit59.py`: **change both**).
  - Test: `grasp`. Pictures with `SHOT=shot59`: `own59 <class|wand|book> [robe]`, `held59 <robe> <things>`, `sits59 <robe> <seat> <things>`; whole sheets with `bash dev/own59.sh [names]` and `bash dev/held59.sh <robe> [names]`. `tune59 <thing> <0|1>` looks for a pose with straighter wrists.
- **A constant dictionary typed with `PackedStringArray` values crashes the engine** when it is read; use `Array`.
- **Cost** (2026-12-26, 2560x1440, Max Beauty and High): three visitors in view 0.6 and 0.4 ms, nothing behind one's back (`dev/perf47.gd`); the mirror costs what it did before (31).
- Pictures in the game with `SHOT=shot61`: `mirr61 <time> <things>` before the mirror at rest and in use, `trip61 <trip> <stage>`, `red61`, `toad61`, `arrive61`, `mouth61`.
- `dev/wizard.bat` opens a viewer in which one walks him around; `bash dev/vw.sh` runs it by itself. In it N goes through the things he holds, U uses them, Q casts. R puts on other clothes. Tests: `figure`, `motion`, `grasp`, `wardrobe`. Pictures with `SHOT=shot56`: `stand56 <time>`, `robes56 <time>`, `faces56 <time>`, `poses56 <time> [robe]`, `hands56 <time>`, with `SHOT=shot57`: `near57 <time>` belt, collar and hat from close up, `mouth57 <time>`, `peak57 <robe>` gestures and seats, `back57 <robe>` legs and hem. `bash dev/mv.sh <robe> <walk run side back sneak jump CHAIR CROSSED LYING dance talk tipsy or gestures>` makes strips of a movement in `a.jpg`; `dev/sq.py` a sheet of square pictures.

## 33. Wardrobe

`props/wardrobe.gd` in `props/wardrobe.tscn`, between toad and orb, where the old crate was (0.74 wide; the toad moved 25 cm for it). The cat likes to lie on top. It holds the clothes of the wizard (32); everything is there from the start, by request of the user, so nothing has to be found.

- Case, doors and carving come from `dev/props36/make_wardrobe.py`. The doors open before the clothes step out (`STEPS_OUT`), and their thickness never shares a plane with the case: that was the flicker the user saw.
- **Use** (id `wardrobe`): lean in; A/D goes through seven pieces (Robe, Color, Trim, Hat, Trinket, Pants, Boots), the wheel through what there is, a click wears it, the mouse turns it around. The close-up moves to the chosen piece (`VIEWS`). At Pants the robe steps aside, since most robes would hide them.
- **Nobody:** inside stands a `WizardFigure` with `is_empty`: colors in `FLESH` and `BEARD` get a light below 0, for which the shader puts their points into one place, and the lining of the hat is tucked up. It does not move by itself. It waits small behind the doors (`WAITING_SCALE`), then steps out to `SHOWN_AT` and grows to `SHOWN_SCALE`, as high as the case allows. A full turn has to clear the open doors at 0.337 m; the test `wardrobe` measures all four robes.
- **What there is:** `player/wizard/wizard_clothing.gd` (`WizardClothing`), 50 files in `player/wizard/clothes/`, written by `python dev/clothes60.py`: change them there. One has a `part` (a mesh of the figure) or `dyes` (colors by their names in `WizardFigure.DYES`). The first of each slot is what the wizard starts with, and together they must equal `DYES` (tested). A new color needs no code; a new robe, trinket or boot needs its mesh in `dev/wizard56/`.
  - The robe decides whether stockings or trousers are worn (`LEGS`), and Pants colors both. Trim also colors all metal: cords, buckles, stars, trinket.
- **Wearing:** `WizardFigure.wear()` dresses one figure, `WizardFigure.wear_own()` the player's own arms (group `own_arms`: sleeve and colors). Visitors send the ids of theirs (`WizardClothing.worn_from()`).
- **The bathing suit** (`player/wizard/swimwear.tres`, outside the folder, so it does not hang here) takes the place of the robe while `swims`, saved as `swimwear`, which belongs to the wizard. The stool by the tub (38) asks with `Events.swimwear_asked`; `worn` and the key `clothes` stay as they are, so one always gets back into the same things. `kept_now()` is what others are told. Its stripes are the colors of Pants. Putting on anything here ends it. State `swimwear`, moments `swimwear_on`, `swimwear_off`. Test: `swim`; pictures `swim62`, `stool62 <time>`.
- Saved as `clothes` (slot to id), which belongs to the wizard (41). The old key `wearing`, from the wizard before, is not read any more. Moments `dressed`, and `every_robe` once all four were worn (`garment/<id>`).
- The four catches and the parcels of the raven that once brought clothes: the catches are odd things now and go back, the parcels are gone.
- Pictures with `SHOT=shot60`: `pieces60 <time>` with the text, `all60 <slot>`, `robes60` from all sides, `trousers60`, `far60 <time>`, `mixed60 <time>` eight whole wizards, `own60 <time>` the own sleeve.

## 34. Jar and egg

Built by `bash dev/build31.sh <steps>` (sights31 jar31 egg31 passers31 words31); run `python dev/bumps.py` after `jar31` or `egg31`. Sounds: job `curios` in `dev/audio.js`.

**A universe in a jar:** `props/jar_universe.gd` in `props/jar_universe.tscn`, on a stand between bell and hammock.

- `props/jar_universe.gdshader` draws everything on the surface of the glass, which is opaque: each pixel looks through it. Three levels, `depth` 0 to 2: a galaxy (walked through in 22 steps), one of its suns with six planets, a small world with a tower. They grow and fade into each other (`zoom`, `share`). `middle` and `reach` belong to the shape of the jar.
- Leaning in (id `jar_universe`): the wheel goes through the levels, the mouse turns it, a click taps the glass. On the galaxy that makes a star (24 at most, saved as `jar_stars`, moment `star_made`); on the sun the planets wobble; on the world its window goes dark, and 2.4 s later something very large taps on the player's own sky (`sky_tapped`).
- `dev/perf31.gd` measures jar and dragon, `dev/meter31.gd` the loudness of all this. Not measured properly yet: on 2026-12-22 the screen ran at 1024×768 and frames were capped near 40 ms.
- A bump stirs it, notes of the lute and Star Tincture brighten it.

**The egg:** `props/mysterious_egg.gd` in `props/mysterious_egg.tscn`, in a nest on the hearthstone. What is in it is never said, and it does not hatch.

- Every 45 to 130 s it wiggles or glows by itself, up to 2.5 times as rarely when cold. `warmth` (saved as `egg_warmth`) rises in 4 minutes by the fire and falls in 10 without.
- Knocking (id `mysterious_egg`): one to three knocks, and it answers with as many, one more, a glow or a wiggle; a cold one does not. It also glows for the lute and is excited by the dragon.
- `props/egg.gdshader`: scales in rows, and with `glow` a light behind them with something curled up in it, drawn facing the camera. The light sits inside the shell, so it lights nest and hearth but not the scales.
- Moments `egg_wiggled`, `egg_glowed`, `egg_answered`, `egg_excited`. F1 has "Stir the egg".

## 35. Passers-by

`climate/passers_by.gd` in `climate/passers_by.tscn` (node `PassersBy` in `main.tscn`): now and then somebody crosses the valley, a dragon by day, a witch with lantern and cat by night.

- The first after 80 to 200 s, later ones every 200 to 480 s (`GAP`). `_willing()` decides who would fly: nobody in thick fog, the dragon not in storm, snow or lightning, the witch in anything else.
- A crossing is a curve from one side to the other through a point near the tower: the dragon at 150 to 190 m, the witch at 28 to 40 m, because by request of the user she is of normal size (`SIZE`; her model is three times life size) and could not be seen from further away. `SIDE`, `FAR`, `NEAR`, `HEIGHT` and `BOB` differ for each. When the moon stands right, the witch passes in front of it. They grow out of the haze at the ends.
- **Models:** `dev/props36/make_flyers.py` (`bash dev/made36.sh flyers`), sculpted and painted; all their color is in the paint, and the six materials in `climate/flyers/` differ only in how they move, glow (`own_light`) and let light through (`see_through`). `passers31` built the faceted ones before and must not run again. Pictures: `passers50 day dragon`, `passers50 night witch` in `dev/shot50.gd`.
- `climate/flyer.gdshader` moves them without bones: whatever reaches out along X flaps, whatever trails along +Z swings or flutters. They fly along -Z. It is not `materials/tinted.gdshader`, which would cover them with snow in winter.
- `Events.passer_near(kind)` at the closest point, with the call or the laugh (bus Outside). The moments `saw:dragon` and `saw:witch` need the player to have them in plain view for 0.8 s; window glass does not count as an obstacle. States `passer:dragon`, `passer:witch` while they are out there, used by their sights for the telescope.
- F1 has "Send the dragon" and "Send the witch".
- A new passer needs a flyer in the scene, an entry in each dictionary at the top of the script, a sight, and a rule in `_willing()`.
- Pictures: `jar`, `egg`, `eggnear` and `passer <dragon|witch> <how far 0-1> <time> <field of view>` in `dev/shot31.gd`.

## 36. Painted models

Joint, rolling tray with everything on it (but the buds, which are `Visual/TrayBuds` from `make_brew.py`), ashtray, Moon Caps, hourglass and the shape of the beer: smooth and rounded, at the wish of the user, and made for this project in Blender (`D:\Blender 5.3`).

- `dev/props33/make.py` describes them as curves turned, swept and joined by `dev/props33/kit.py`. Every point has a painted color; its alpha says how much it glows. `bash dev/build33.sh make mats33 beer33 joint33 table33 hourglass33` runs Blender, writes the meshes to `assets/models/wizard_props/` and rebuilds the scenes, which overwrites hand edits in them. `JOBS="tray" bash dev/build33.sh make mats33` changes one shape only. The step `rail33` flattened the clothes on the wardrobe's rail and must not run again.
- Materials `materials/painted_*.tres` (wood, brass, silver, stone, matte, card, glaze, glow, paper) on `materials/smooth.gdshader`; a mesh has a surface per material.
- Colors at the edge of a triangle can be guessed slightly below zero there, and a power of that is no number: it shows as a white glowing dot. Hence the `max()` in every shader that reads `COLOR`. Godot turns normals of back faces by itself when nothing is culled; doing it again makes them black.
- **Tray** (`props/apothecary_table.tscn`): `RollingTray`, `TrayThings`, `Ashtray` and `Ash` are parts of the table's `Visual`. **Moon Caps:** a bowl of moss with the cluster (`MoonCaps`); the one that is eaten and grows back is a mesh of its own (`moon_cap_one.res`).
- Pictures: `things day`, `things night`, `beer`, `pour`, `burn`, `flip` in `dev/shot33.gd`.

## 37. Art style

One look for everything, asked for by the user: **smooth, rounded, chunky, painted, a little uneven, as if made by hand.** The wizard in the mirror, the keg, the hearth, the pipe and the toad on the venom flask are the examples to compare with. Before adding or changing any model, read this section.

**Rules**
1. Smooth normals. No facets, and no outline with visible corners at the distance it is seen from (about 40 sides for a hand-sized round thing, 10 to 16 for a rod).
2. No sharp edge: every one is visibly rounded and slightly worn, thus lighter.
3. Never a bare box, cylinder or ball. A box becomes boards, stones or a frame with a panel; a stick tapers, bulges or bends; cloth has folds; a pile is uneven.
4. Chunky, friendly proportions. Thick rims, fat feet, big knobs.
5. Painted color in the points of the mesh: variation, grain, dark creases, lighter edges. No image textures, no photographs.
6. Colors only from the materials in `materials/` (table "Palette" in `TECHNICAL_REFERENCE.md`): amber and plum, warm wood and brass inside, cool stone and blue outside. A new color needs a new `.tres` there, muted like the others.
7. Teal and amber glow only for magic and fire.
8. Detail where one leans in or holds something (moons, stars, vines, rivets), calm surfaces elsewhere. Ornaments are moons, stars, waves and leaves.
9. No stock models. They look like somebody else's game.
10. Exceptions are few and meant: the prism beside the Prism Tabs (`materials/prism_glass.gdshader`), the small crystals in the geode, the eight tuned crystals (whose edges are still rounded), the `geometry` trip effect, flat paper and signs, what the shaders draw.

**It is checked.** The test `style` in `dev/test12.gd` fails when a model has no paint (which is what a bare box is) or comes from a stock pack, and `dev/doc.py --check` fails when a shader draws facets. Neither can tell whether something is pretty: photograph it.

**Materials.** `materials/tinted.gdshader` for nearly everything: `albedo`, `roughness`, `metallic`, `stuff` (0 plain, 1 wood, 2 stone, 3 metal, 4 cloth, 5 leaf and wax, 6 rock and land, 7 fur, 8 feathers, 9 damp hide; the last three draw fine strokes along the tangent, which catch the light) and `marks` (how strongly the grain shows). Scripts may set `albedo` and `emission_energy` as ever. In the mesh, color .5 leaves the material as it is, alpha .5 says "painted", and the tangent is the direction of the grain. Glass is `materials/bottle_glass.tres`. Fish, water plants, rod and flyers have shaders of their own that use the same paint.

**Making a new model**
1. Write a function in a `dev/props36/make_<group>.py` (see `make_four.py`, `make_stock.py`, `make_room.py`). `Hero('name')` starts a mesh, `T.put('wood', shape, position, degrees, tint=...)` adds a shape in a material. Meters, Y up, in the space of the node it goes to.
2. Shapes, in `dev/props36/hero.py`: `lathe` (turned), `shell` (turned and hollow; `inward=True` for an inside), `rope` (along a curve, any thickness), `block` (rounded box), `stone`, `ball`, `hoop`, `sheet` (cloth, paper), `plate` with `star`, `crescent` or `disc`. `warp` bends a turned shape: staves, folds, drips. Shadows in corners and worn edges are painted by themselves (`paint()` in `dev/props36/round.py`).
3. `place('props/thing', 'Visual/Node', 'name', [nodes it replaces])` puts it on a node and removes others. `stay=True` keeps the transform of the node, `keep=True` its material (for colors set by scripts).
4. `finish('group')`, then `bash dev/made36.sh <group>`. It runs Blender, saves `assets/models/wizard_props/<name>.res` with simpler versions for far away, and changes the scene as text, which is safe for scenes with a `MultiMesh`.
5. Photograph it near and far, by day and at night: `dev/snap.sh` with the functions in `dev/shot36.gd`. Then `bash dev/tests.sh`.

A model with parts that move or change color needs a mesh per part, on the node the script knows. The pipe has its stem and its bowl apart because the mirror shortens the stem. Things that are held have grips fitted to their measures: keep radius and place at the fingers (32), and the inside of the tankard, which the beer relies on.

**Living things** (cat, toad, skull, raven) are sculpted in `dev/props36/make_alive.py` with `dev/props36/sdf.py`: soft bodies joined into each other (`ell`, `cap`, `chain`, `join`, `cut`, `mirror`), turned into a mesh by `skin`, with fur, hide or single feathers on top. The user found plain rounded balls "made out of Play-Doh": a body needs bones, creases and a surface.

**Other groups:** `make_wardrobe.py`, `make_valley.py`, `make_tea.py` (jars, tea), `make_brew.py` (keg and the buds on the tray), `make_plant.py` (its leaf), `make_terrace.py` (railings, terrace, hot tub, duck, mushrooms), `make_small.py` (boots, socks, floor cushions, music notes), `make_tower.py` (tower outside, watchtower), `make_curios.py` (43), `make_train.py` (44), `make_shelf.py` (46), `make_house.py` (the small house, 47, and hat and cloak on the mirror), `make_aquarium.py` (the bed of the aquarium, 30). **Building a group again changes files that did not need it:** look at `git status` and take back what was not meant. If one group fails, those after it are built from old data: look at `git status` afterwards. `shell()` guesses which side is out; if a thin one looks like glass, give it `inward=True`. `WHO=a,b` makes only some functions of a group, but then `out/place_<group>.json` holds only those: run the whole group once at the end. `dye.py` turns a material into any muted color by tint.

**The converter,** for shapes that are fine but hard: `dev/dump36.gd` writes the meshes of a scene to `dev/props36/in/`, `dev/props36/round.py` recognizes boxes, rods, turned shapes and rings, rounds and paints them, `dev/build36.gd` saves them in `assets/models/rounded/`, and `dev/props36/patch.py` puts them in. `bash dev/round36.sh props__cat` runs it for one scene, without a name for all (about a minute); afterwards it puts the hand-made models and the candle flames back on top. `bash dev/moving36.sh` does the same for fish, water plants, rod, dragon and witch. A scene built anew by an old build script comes out faceted: dump it again (`dump36.gd -- props/thing.tscn`) and convert it.

**Land:** mountains, hills, pines and trees are in `make_room.py`. Pines and trees stand by the thousand, so they have few points; `dev/props36/multi.py` gives them to the `MultiMesh`es without touching the places.

**Triangles nobody sees are taken out** between Blender and Godot by `dev/props36/slim.py`, which `made36.sh`, `round36.sh`, `moving36.sh` and `build33.sh` call: it reads `out/`, writes `out_slim/`, and keeps outlines, painted colors and creases. 8.5 million became 4. How far a surface may move is in `TOL`, by name; finer things such as the hairs on the buds need a smaller one. Its library is in `dev/props36/lib/` (the command to install it is in the file). `dev/perf38b.gd` measures single things on and off in turn, `dev/cast38.gd` lists what throws shadows.

`F:/Hearth & Haze Archive/dev/backup36/` holds everything from before, including the stock models that were replaced.

## 38. Hot tub and terrace

By request of the user, who wanted to sit in a hot tub on a cold night. A round terrace west of the balcony, open to the sky, so snow and rain fall on it.

- **Terrace,** part of `room/balcony.tscn`: middle (-4.73, 0, -7.123), railing at radius 2.15 and 0.8 high, so that one sees over it from the water. Nodes `TerraceRailing`, `TerraceFloor`, `TerraceUnder` (models from `dev/props36/make_terrace.py`), `BalconyFloor/TerraceSlab` to walk on, and the shapes `Terrace*` in `BalconyLimit` and `RailBody`. `python dev/terrace39.py` opened the railing, added all this and moved the washing line and the signpost; it does nothing if the terrace is there. The old step `balcony10` would take it away again.
- **Tub:** `props/hot_tub.gd` in `props/hot_tub.tscn` (step `tub39` in `dev/build39.gd`, then `bash dev/made36.sh terrace`, then `python dev/bumps.py`). Not a seat: by request of the user one walks up the steps, over the edge and around in the water, and no feet are shown. Outside radius 1.25, inside 1.12, floor at 0.18, water at 0.80, rim at 0.95. Bodies: `Rim` and `Steps` (group `steps`), `Entry` (the rim above the steps, also `way_out`), `Body`, `BenchBody`; how walking works there is in 6. Coming down fast makes a splash (moment `tub_splash`).
- **Places to sit,** all with a view all around: three in the water, marked by pillows on the rim (ids `tub_seat_1` to `tub_seat_3`), one on the edge, marked by a folded towel (`tub_edge`), and a bench with firewood by the wall (`terrace_bench`). While one is taken the others do not call. Their directions stand in `make_terrace.py` (`PILLOWS`, `EDGE`) and in `build39.gd`. Things in hand stay there: pipe, beer and the rod work in the water.
- **Stool with towels** (id `tub_towels`), by request of the user: changes into the bathing suit and back (33). Meanwhile robe, belt and boots lie there (`%Clothes`, dyed like the robe). In the water a bathing suit looks different from a robe (`looks` in the water's shader).
- **Stove** (id `tub_stove`): lit and put out with the wand; lit from the start. `heat` rises in about a minute and falls slowly, saved as `tub_lit` and `tub_heat`. It drives steam, bubbles, light in the water and the state `tub_warm`. `tub_soaked` follows after 10 s in warm water, sitting or not.
- `props/tub_water.gdshader`: rings (`rings`), foam, bubbles, rain, a bench along the wall and the floor below, and whoever is in it (`bodies`, `looks`). `props/tub_steam.gdshader`: puffs that fade before they touch water, wood or the eyes. More steam in the cold.
- **Duck** (id `tub_duck`): drifts with bubbles and wind, keeps off body and rim, squeaks.
- Sounds: job `tub` in `dev/audio.js`; loudness `dev/meter39.gd`. Bubbles are on the bus Outside and end after 9 m, so the room does not hear them.
- Cost at 2560x1440 on Max Beauty (`dev/perf39.gd`, 2026-12-23): 5.3 ms a frame in the tub, 5.7 on the terrace, 0.3 ms for the open portal; the room is unchanged.
- Pictures: `tub39 <time> [weather]`, `portal39 <time>`, `fungi39` and `round40 <time> <weather>` (weather in every direction) in `dev/shot36.gd`. Tests: `tub`, `around` (weather), `portal`, `fungi` in `dev/test12.gd`.

- **Dome** over it: see 45. The step `tub39` would drop its node from `props/hot_tub.tscn`.

## 39. Launcher

`launcher/` is a small Godot project of its own, run with the same Godot, by request of the user. The game ignores the folder because it has a `project.godot`. `Play.bat` runs `dev/play.ps1`, which finds Godot (asked once, kept in `dev/local.sh`) and opens it. **Never change `Play.bat`:** Windows reads it while it runs, so an update that replaces it ends in an error message. Everything that may change is in `dev/play.ps1`.

- **Nothing in it may need importing,** or it could not open on a fresh copy: fonts come from `assets/fonts/` and pictures from `launcher/pictures/` by reading the files, there is no `class_name`, and nothing of the game is loaded.
- `launcher/repo.gd`: all Git work, blocking, so only on a thread. `look()` gives one `State`; `update()` fetches, downloads large files (Git LFS), merges with `--ff-only`, and lets Godot import, in this order, so a broken download changes nothing. **No reset, stash or force, ever.** It refuses while the game or editor is open (`is_open()`), and when files edited here would be overwritten (`collisions()`).
- `launcher/notes.gd`: patch notes from `git log`, so the history is the archive. A title, then `- ` lines under `Added:`, `Changed:`, `Fixed:` and `Removed:`, shown as sections in colors of their own; `Kind: technical` folds a change away. `SORTED` sorts the lines of changes from before the headings. What is new lies open, earlier changes show title, date and how much is in them until clicked: the user found the notes a wall of text before. The number of a build is the number of commits.
- `launcher/launcher.gd` in `launcher/launcher.tscn`: the window, built in code; colors as in `ui/theme.tres`. It looks at GitHub on opening, every 5 minutes and on coming back. After an update that changed `launcher/` it starts itself anew. Up to where notes were read is kept in its own `user://launcher.cfg`, not in the save.
- `launcher/backdrop.gdshader` drifts and darkens the picture, `launcher/title.gdshader` is a copy of `ui/opening.gdshader`. The four pictures are the main menu's view: `printf 'menuview41 day\n' | SIZE=1920x1080 bash dev/snap.sh`, take them anew when the valley changes.
- **If a broken launcher was ever shared,** `Play.bat -Simple` updates and starts without it. Keep that working.
- **Releases:** `bash dev/release.sh <version>` packs what is on GitHub into one zip that needs nothing installed: a copy of the repository, imported already, with Godot and Git in `tools/` (ignored by Git and Godot). `dev/play.ps1` and `dev/where.sh` find them there, an installed Git goes first. Git's second copy of the large files is left out; the first `Play.bat` makes it again out of the files themselves (`git status`), so updates stay small. `dev/pack.py` refuses if a file names this computer's user. A release is a way in, not a version: the launcher does the rest, so a new one is needed only when `tools/` changes or the old one has become slow to catch up.
- Tests: `dev/launcher.sh` with `dev/launcher41.gd`, against repositories in `dev/isolated/launcher/`. Pictures: `dev/launchershots.sh`.

## 40. Settings, keys, DLSS

**The list.** `_describe()` in `autoload/settings.gd` names every setting once: key, tab, section in the file, title, first value, explanation, limits or choices (`autoload/setting.gd`). Saving, resetting, checking what a file says, and the page all follow from it. A new setting needs a line there, a property if code reads it, and `_apply()` if something has to happen. Whoever depends on one listens to `Settings.changed(key)`; graphics also send `quality_changed`. Numbers of choices are saved, so new choices get new numbers.

**The page.** `ui/settings_page.gd` in `ui/settings_page.tscn`: five tabs of one size, rows built from the list. `_problem()` says why a setting cannot be changed right now; then it is pale. Q and E change tabs. After a new screen or window mode it asks "Keep this?" for 10 s and otherwise goes back. The longest tab must fit without scrolling (test `page`). Explanations are tooltips, by request of the user: `_point()` finds the row under the pointer and shows its text after `TIP_DELAY`; with the keyboard it appears below the row at once. `_say()` uses the same tooltip for answers such as "Press the new key". `ui/frame_rate.gd` in `ui/frame_rate.tscn` shows frames per second over every menu, so one sees at once what a setting costs.

**Graphics.** `autoload/graphics.gd` (static, no autoload) holds the presets and what each value means to the renderer. Changing a single setting shows Custom, or the preset it happens to equal. `volume_detail`, a shader global, scales the steps of smoke and flames. With an upscaler MSAA is off, since both smooth edges themselves. Neither ever touches the mirror, whose picture changes size. Scripts in `dev/` that extend `SceneTree` must `load()` this file, not name `Graphics`: they compile before the autoloads.

**Keys.** `Settings.bind()` gives an action one key or mouse button by its place on the keyboard; if it was taken, the two swap, so nothing is ever without a key. Only changed ones are saved. **No text names a key:** hints say `"[{interact}]  Pet the cat"`, and `ui/key_names.gd` (`KeyNames.fill`) puts the names in. `ui/hud.gd` does it for all hints. Whatever stands in square brackets is drawn as a key by `ui/key_text.gd` (`KeyText`, a label that draws itself, with the style `KeyLabel` of `ui/theme.tres`), for the prompt and every hint in the HUD, by request of the user; a new line with keys needs only that script on its label. The test `keys` fails for a fixed name. While typing in the magic lantern, only the mouse or Esc leaves it.

**Text size** reaches the hints and remarks of the HUD and what characters say; Grimoire and Toad Venom keep theirs.

**In the background:** a lower frame limit and silence, if wanted. `get_loudness(&"Master")` is 0 then, which also reaches the film. The film always plays on the standard device of Windows.

**DLSS** comes from `addons/latency_upscaling/` ([godot-latency-upscaling](https://github.com/M-Rocchinotti/godot-latency-upscaling) 1.0.0, MIT). Godot itself has only FSR 2.
- It is made for Godot 4.7. `addons/latency_upscaling/godot-4.8.patch` holds the changes for 4.8: two offsets in the engine's memory, the version check, one flag, nothing being loaded with `--headless`, and `player_layer()`, which reads the choice of Frame Generation (below). Once NVIDIA's files are there, a start with a window takes about 3 s longer, even if DLSS is not chosen. **It fits this one version of the engine.** For another Godot version compare the struct again, or take the add-on out (`Graphics` copes with its absence). It is built with `python tools/build.py debug` and `release` in its source.
- NVIDIA's own files are never in the repository. "Install DLSS" opens the add-on's dialog, which shows the license, checks it and downloads into `addons/latency_upscaling/bin/nvidia/` (ignored by Git). Everybody accepts for themselves; never do it for them. It closes when done, and DLSS can be chosen after a restart.
- Without an RTX card or the files, whoever chose DLSS gets FSR 2 (`Graphics.upscaler()`). Exported games have no DLSS.
- The add-on works in the place of FSR 2 in the main viewport and has to be switched off before the viewport is set to something else.
- **DLAA** is DLSS at "Native".
- **Reflex** (Display tab) needs no files of NVIDIA. While it runs, the frame limit has to be its own: `Graphics.apply_pace()` hands it over and leaves `Engine.max_fps` at 0. Nothing else may set `Engine.max_fps`. Measured: from the start of a frame to the finished picture 11.6 → 9.6 ms without a limit, 21.8 → 7.6 with a limit of 60.
- **Frame Generation** needs DLSS, a card of the 40 series or newer, and GPU scheduling switched on in Windows. It has to be prepared before any script runs, so the add-on reads `frame_generation` from `user://settings.cfg` by itself; chosen later, it begins with the next start (`Graphics.frames_wait()`). After that it can be switched at any time. It keeps Reflex on and VSync off (`Settings._apply_vsync()`), and the frame limit counts pictures shown, so 60 means 30 drawn. Always one extra picture per drawn one (`FRAMES`), also on cards that could do more.
  - Measured on 2026-12-23, Max Beauty with DLSS Quality at 2560x1440: 175 pictures without, about 255 with it, 127 of them drawn. So it helps most on a fast screen and costs a quarter of the real ones.
  - The HUD is part of the picture it works on. Generated pictures were looked at one by one during fast turns: text, held things, snow and all four trips are clean, with a faint shimmer around letters at most. So the add-on's hand-over of a separate HUD is not used.
  - `bash dev/fg46.sh 20 start46` starts and quits 20 times with it and a film, `live46` switches everything while one plays, `pace46` prints limits and delays. A screenshot by Godot never contains a generated picture: `gen44` in `dev/shot44.gd` lets `dev/grab46.ps1` take what Windows shows, and `dev/gsort.py` tells the two kinds apart by a square that jumps.
- Tested with both hooks into Vulkan at once, its own and the one of `addons/godot_cef/`: `bash dev/starts44.sh` starts and quits 20 times with a film, `switch44` in `dev/shot44.gd` changes upscaler, preset, size and window mode while one plays.

## 41. Company: several wizards in one tower

By request of the user: up to four, over Steam, with a code of four characters, for friends only. The room is the host's, everybody brings themselves. All six stages are built: finding each other; one room for all; things in hand, smoke, lute, wand and bumps; trips together; animals, speech, fishing, hot tub, magic lantern and what happens in the sky; polish. **Never tried yet:** the real Steam between two accounts.

- **`net/party.gd`** (autoload `Party`, last): stages ALONE → OPENING → HOSTING, or SEARCHING → ENTERING → VISITING, then LEAVING. `members` by number of the computer (the host is 1), `in_company()`, `is_visiting()`, `in_menu`. Uses Godot's own multiplayer (`@rpc`); visitors reach each other through the host.
- **Two roads:** `net/link.gd` (`PartyLink`) is what both do. `net/steam_link.gd` uses the add-on in `addons/godotsteam/` (GodotSteam 4.24, MIT; third party, do not edit) with Valve's app number 480 for tests, so Steam says "Spacewar". Steam starts only on opening or visiting. The host makes an invisible lobby that carries the code; a visitor asks Steam for exactly that code, up to 8 times, and also looks at what friends are in. Nobody joins the lobby, it only tells whom to call. `net/local_link.gd` does the same on one computer, for tests, since a computer has only one Steam account.
- **At the door** (`_knock`): code, version, room for one more. The version is the commit in `.git` and `PROTOCOL`, so everybody has to be on the same patch, which the launcher sees to. Whatever arrives is checked: `_checked()`, `WizardState.accept()`, and only from `members`.
- **A visit is a new scene** (`_change_room()`), in the dark of `net/veil.gd`: save, take the old `main.tscn` away, `Progress.visit(room)`, `start_over()` in `Climate`, `Trips` and `Codex`, build `main.tscn` again. **Keep that order:** no prop may be alive while `Progress` changes sides, or it writes one room into the other's save. All of `Progress` then speaks of the host's room, in memory only; what belongs to the wizard (`OWN_KEYS`, `OWN_IDS`, clothes) still goes to the own file. **A new remembered value belongs to the room unless it is named there.** Going home, or losing the host, is the same way back.
- **Others in the room:** `net/guest.gd` in `net/guest.tscn` is a `Reflection` with `is_guest`, on layer 1, so the mirror shows it too, with clothes of its own. `player/wizard/wizard_state.gd` (`WizardState`) is all one needs to know to draw a wizard: read from the player for the mirror, or sent 20 times a second for others and shown 0.12 s late, between two messages. Name when looked at from nearby, steps to be heard, a soft push instead of a collision (`Party.push_at()`).
- **Arriving,** by request of the user: `net/arrival.gd` (`Arrival`, `net/arrival.tscn`) draws a circle of moons and stars, ribbons of light and sparks (`net/arrival.gdshader`), and the wizard is drawn upward out of them (`WizardFigure.arrive()`, `player/wizard/wizard_arriving.gdshaderinc`, which moves points instead of cutting anything out, so it costs nothing afterwards). It lasts 3.4 s and begins with the first message about where they are, only for whoever has just come (`Guest.arrives`). The visitor sees the ribbons around themselves as the veil opens. Sound: job `arrival`. Test: `arrival`; pictures: `arrive51 <time>` in `dev/shot51.gd`.
- **What others hold and do:** `net/guest_hands.gd` (`GuestHands`) stands at a guest's eyes with a second copy of whatever they hold, their wand and their book. A copy has `is_puppet`: it takes no input, says nothing, counts nothing, and is told by `imitate(amount, variety)` how full it is and what is in it (`amount()` and `variety()` on the sender's side, both in `WizardState`). A new held item needs those three if it changes while it is held. `player/wizard/held_twin.gd` puts it into the hands of the body as in the mirror.
- **Moments:** `net/shown.gd` (`Shown`, always at `Party.shown`) sends what happens once: a breath, a note, a melody, a spell, a stumble, a landing, a joint handed over (E on somebody with free hands; the moment `joint_shared` for both; it flies from hand to hand for all who watch, `GuestHands.expect()` and `give()`, and `Joint.give()` leaves the empty hand out for a moment). What touches the room is sent through `Events` again on the other side with `is_echo` set: furniture reacts, but `Codex` and `ui/hud.gd` ignore it. **A listener that asks the shared room for something has to return if `Party.shown.is_echo`,** or it would happen once per player.
- **Trips together:** `net/trip_circle.gd` (`TripCircle`, always at `Party.circle`). With company every `Dose` has a `held_prompt` on its `Interactable`: a tap takes it alone, holding the key until the ring is closed (`Interactor.HOLD_SECONDS`) offers it to everyone, and letting go halfway does nothing, by request of the user. The others read the offer at the top of the view (`%Offer` in the HUD) and answer with the actions `join_in` (F) or `not_now` (X); 30 s of silence is a no. **Nobody is given anything without pressing the key.** The host counts; with at least two, `Dose.hand_out()` runs on every computer at once, also for the wizards one only watches. Whoever is tripping cannot join. `Trips.begin(trip, plan, together)`: one clock (`_keep_together()` catches up after a hitch), and for Toad Venom one route, palette and flower (`Breakthrough.make_plan()`, sent along with the offer and checked); its words stay one's own. The bell is only for whoever rings it. Trips change others only in one's own eyes, except Toad Venom, whose toad face and third eye everybody sees on whoever took it (`toad` in `WizardState`), and Star Tincture, whose stars everybody sees in their eyes (`stars`), both by request of the user, since that wizard hardly sees them, and Moon Caps shrink one for everybody.
- Smoke is simulated by everybody from the same start; `is_mine` says who learns from it.
- **One room for all:** `net/shared_room.gd` (`SharedRoom`, always at `Party.room`). The host decides, everybody performs. Three kinds of things, and **every prop is one of them:**
  - *Personal:* not sent. `Events` still means "I did this", so remarks, codex and buzz are one's own. Pipe, tankard, joint, tea, doses, wardrobe, orb, letters.
    Whoever sits on something that drives is drawn where it is on this computer (`Guest._ride_along()`), since a message about them is always late.
  - *Shared:* `share(self, {&"set": [TYPE_BOOL]})` in `_ready` names the actions and the types they need; whatever does not fit is thrown away. `ask(self, &"set", [true])` in place of doing it, and the prop does it in `perform(action, args, mine)`. Remarks and `Events.happened` only if `mine`. Alone, `ask()` is a plain call. `tell()` is for what has already happened here (bell, telescope). Say how things should be, not "toggle": two may ask at once, and `perform` must cope with what is already so. Optional: `may()` refuses on the host, `shared_state()` and `take_state()` for late comers (only what is not saved, since the save is sent anyway), `drift()` and `follow()` every 2 s for slow numbers (time, weather, soil, heat).
  - *One of each:* `only_one` on a `LeanIn` or `ItemHome` (hourglass, crate, telescope; lute, rod, can), and every `Seat`. `claim()` asks the host first; for others `Interactable.taken` shows "Somebody is using it" and the stand is empty. A claim ends by itself when `is_used()` says so, or when its holder is gone. Jar and aquarium may be looked at by several.
  - What the wand does is asked for when the spell lands. Fire and record moments for the codex come from the props, not from `Events.fire_changed`.
  - **Never connect a signal to `Party.room.ask.bind(self, ...)`:** the connection would outlive the room. Use a lambda.
  - Time passes by the share of wizards who sit (`Party.seated_share()`); a visitor's `Climate` follows the host's clock, weather and pace.
- **What lives here** is run by the host, who sends decisions, not frames; everybody performs them. Actions that only the host may bring about are named in the third argument of `share()`. A new creature or event of the sky: roll the dice only `if not Party.is_visiting()`.
  - *Eyes:* whatever looks at or avoids people asks `Party.nearest_eyes(place)`, `Party.heads()` or `Party.others_see(place)`; the camera is only for drawing and for what one hears oneself.
  - *Speech:* `Talker.say()` tells the others the very words. Idle remarks, and reactions to what everybody witnesses (`OF_THE_ROOM`), come from the host; to a moment of the Grimoire a character answers on the computer of whoever had it. The mirror `is_private`.
  - *Cat:* moves only while nobody sees it. It takes the lap of anybody (`_lap_of`), and only that one may pet it there. For the others it lies on the robe (`ON_ROBE`), since a sitter sees no body of their own. A stroke by somebody else shows only what it does to the cat, not the hand.
  - *Raven:* states come from the host (`_become`), anybody may feed it and take the parcel. Letters and trinkets go to the shelves of the room, and whoever took a letter reads it first; clothes go to whoever took them. The toad's three visits are the room's.
  - *Sky:* lightning, meteors, dragon and witch are sent with their places.
- **Rod:** whoever holds it runs the line, and while it rests in its holder the host does (`_runs()`). `props/fishing_spot.gd` passes on every change of stage and what becomes of a catch, `fishing/portal.gd` opens and closes for all; the copy in a guest's hands draws line and catch from `amount()` and `variety()`. So one may cast and another reel in, and the line stays if its owner goes home. Fish and keepsakes are the room's, clothes belong to whoever reeled them in (`Events.catch_landed` as an echo).
- **Hot tub:** every wizard in it is a `Bather`, with rings, splash and robe; the duck follows the host's.
- **Magic lantern:** every computer plays the film in its own browser. One lantern leads (`_leads`: whoever lit it or chose last; the host if nothing is heard for 12 s) and tells name, place and playing or paused every 3 s and on every change. The others jump if they are more than 1.5 s off. **Only the name of a video (11 letters) is ever sent and checked by a pattern, never an address,** so nobody can open another page on somebody's computer. Advertisements can put people apart until they end. One at a time may choose.
- **The menu:** page Company, `ui/company_page.gd` in `ui/pause_menu.tscn`. In company Esc does not pause: `Events.menu_opened` and `Party.in_menu` make the wizard stand still instead. **Whoever polls `Input` every frame must ask `Party.in_menu`.** F1 is for the host only.
- After 15 s of silence somebody counts as gone. Bodies out of view do not work (`watched`).
- **Cost:** `bash dev/run.sh perf47` switches three more wizards on and off in turn. Measured once on 2026-12-23, 2560x1440, across the room with all three in view: 0.5 ms on High and on Max Beauty, nothing when they are behind one's back. Later runs were useless: with the screen switched off, Windows slows all drawing down to about 50 ms a frame.
- **Tests:** `bash dev/pair.sh [visit four refused vanish drop nonsense room together trip living crowd]` starts two to five games on this computer (`dev/test14.gd`), part of the suite; `crowd` has three, one coming late while everything is in use and one vanishing with their hands full; the most important one is that the visitor's own room is the same afterwards. `LAG="200 5" bash dev/pair.sh visit` puts 200 ms and 5% loss between them (`dev/slowroad.py`). `bash dev/run.sh steam47` opens a tower through the real Steam. Pictures with `SHOT=shot47 bash dev/snap.sh`: `guests47 <time>`, `poses47 <time>`, `held47 <time>` everything held by a visitor, `company47 <main|alone|busy|host|visit>`; with `SHOT=shot49` what visitors do with what lives here: `rod49 <time>`, `bath49 <time>`, `beam49`, `lap49 <time> <seat>`, and `film49`, which follows a real film and prints how far it is apart (needs the internet). **Alone at one computer:** `dev/two.bat` (`dev/two.ps1`) opens two windows that find each other without Steam (`Party.TRIAL`), with saves of their own in `dev/isolated/`. Steam itself never connects an account to itself. Two real computers can only be tried by the user.

## 42. Fireworks and chimneys

**Fireworks** (`climate/fireworks.gd`, node `Fireworks` in `main.tscn`), by request of the user: on a clear night, after 120 to 420 s of darkness and then every 900 to 1500 s of it, the village celebrates for about 80 s. The host decides; `make_plan(number)` works the whole show out of one number, so only that number is sent (`begin`), and whoever comes late gets number and time.

- A plan: three flowers, four of the five pictures (heart, star, moon, hat, cat) with flowers between them, thirteen at once, a last golden willow. `POOL` fireworks are reused; the test `fireworks` counts that there are always enough.
- `climate/firework.gd` (`Firework`) is one of them: `throws(shape)` says where each spark goes, `NATURE` how long it lives, its tail, its reach and how fast it sinks. A new picture needs lines in `_outline()`, a row in both tables, and its name in `make_plan()`.
- `climate/firework.gdshader` draws every spark as a ribbon along its own past, and the rocket as one more ribbon. Its light on the village rises within 0.2 s and fades slowly: no flashing, as with everything else.
- Sound comes later, by the distance. Job `fireworks` in `dev/audio.js`; bus Outside, so the ward hushes it. State `fireworks`, moment `saw:fireworks`, a sight for the telescope, F1 "Fireworks over the village".
- Pictures: `fire50` in `dev/shot50.gd`.

**Chimney smoke** (`climate/chimney_smoke.gd`, `ChimneySmoke`) rises from the real mouths of the chimney pots, by request of the user; before, it hung near the houses. One MultiMesh for all, made when the game starts, moved by `climate/chimney_smoke.gdshader`: out of the pot, up while warm, then along with the wind.

- `pots` in `room/valley.tscn` (16 houses, 6 farms) are written by `python dev/props36/pots.py`, which reads the numbers of the houses in `make_valley.py`: **run it after moving a house.** The test `chimneys` looks for the rim of a pot around every mouth.
- Every household has its habits: more of them have a fire in the evening and in the cold (`busy`).
- The tower's own chimney is `Far/Smoke` in `room/tower_outside.tscn` and follows `fire_lit`.
- Pictures: `village50 <time> [weather]` in `dev/shot50.gd`.

## 43. Curiosities

By request of the user, in place of two shelves with blank jars and pans: two carved shelves (`Curios1`, `Curios2` in `room/furnishings.tscn`) above the apothecary table, with five things to lean into. All are personal discoveries on top of one shared room: what is done to them everybody sees.

- **Building:** models in `dev/props36/make_curios.py` (`bash dev/made36.sh curios`), scenes written as text by `python dev/shelves50.py`, which also places them in the room. It may run again, but overwrites hand edits in the five scenes. Shaders and materials in `props/curiosities/`: `crystal.gdshader`, `bottle_sea.gdshader`, `eye.gdshader`, `specimen.gdshader` (soft things that sway), `specimen_liquid.gdshader`, `tuesday.gdshader`, `storm.gdshader`, and for the little land `little_land.gdshader`, `little_sky.gdshader`, `little_cloud.gdshader`, `little_pond.gdshader`, `little_window.gdshader`, `little_star.gdshader` (sun and moon) and `little_rain.gdshader` (snow too). Glass is `clear_glass.tres` there. Some shaders repeat measures of the models (`LEVEL` of the sea, `RADIUS` of the eye, the outline of flask and jar).
- **Glass is never thinned out** (`TOL` 0 in `dev/props36/slim.py`): long thin triangles show as streaks in it.
- **Crystals** (`props/crystals.gd`, id `crystals`): eight, tuned like the strings of the lute (`TUNING` belongs to the notes in `dev/audio.js`). Wheel, A/D or mouse choose, a click rings one and sends `Events.note_played`; when the lute plays, they ring along. Every ring lets them grow (`crystals_grown`). One sample, played at eight speeds.
- **Ship in a bottle** (`props/bottle_ship.gd`, id `bottle_ship`): the S.S. Unlikely. `height()` is in the script and in `bottle_sea.gdshader`: **change both.** Waves and speed follow `Climate.air`; a click blows into the sails. `ship_miles` is the log and decides alone when the lighthouse passes. The whale is sent by the host, sooner while somebody watches.
- **Little land** (`props/little_land.gd`, id `little_land`): a day of 240 s, light, clouds, rain and snow of its own (`little_light.gdshaderinc`, shared by all its materials, which the script feeds). The wheel hurries the day, a click changes the weather. `path()`, `ground()`, `BRIDGE` and `HOUSES` repeat `make_curios.py`: **change both.** Seven inhabitants walk, go home at night, wave at whoever looks in, and build a statue in four parts, which grows with visits (`land_visits`, `PARTS_AT`).
- **Specimens** (`props/specimens.gd`, id `specimens`): an eye that looks at whoever is nearest, something from the drain, a mandrake, the teeth of the previous tenant, and last Tuesday. The close-up glides from jar to jar; a tap wakes each in its own way. The teeth chatter now and then by themselves.
- **Bottled lightning** (`props/bottled_storm.gd`, id `bottled_storm`): bolts follow the finger (the mouse). A click lets it go and costs charge, which only lightning outside gives back (`Events.lightning_flashed`; saved as `storm_charge`). The bolts fade into each other instead of flickering, and the flash obeys `Settings.flashing`.
- Moments: see the header of `codex/codex.gd`. Sounds: job `shelves` in `dev/audio.js`; loudness `dev/meter50.gd`.
- Cost (`dev/perf50.gd`, 2026-12-24, 2560x1440): across the room 0.2 ms on Max Beauty, at the table 0.4, leaning into the little land 0.5.
- Test: `curios` in `dev/test15.gd`, and `room` in `dev/test14.gd` for company. Pictures in `dev/shot50.gd`: `row50 <time>`, `curio50 <time> <node> [weather]`, `land50 <time>`, `jars50 <time>`, `sea50 <time> <weather>`.

## 44. The train

By request of the user: a miniature train on the high shelf that one can ride while tiny. `props/railway.gd` in `props/railway.tscn`; its root lies at the middle of the room, and it has no `Visual`, or a trip would make the rails breathe.

- **The way** is computed in `dev/props36/rail.py`, for the models and the scene alike: six stretches of points a centimeter apart. 0 the station before the small house, 2 the high shelf (through a book), 4 the mantel; 1, 3 and 5 lie below the floor (a cellar, a lake with glowing mushrooms, everything ever lost). From one to the next the train jumps, once all of it is inside the wall (`_leaves_at()`, `_enters_at()`): a rider sees only dark there, so nobody notices. A lap takes about a minute and a half, less if it was called and nobody is aboard (`SPEED_HURRY`).
- **Building:** `bash dev/made36.sh train` the models, then `bash dev/np.sh train52.py place` writes the scene and puts it and the holes into the room. That may run again, but overwrites hand edits in `props/railway.tscn`.
- **The holes are real:** `TrainCut1` to `TrainCut6` in the Shell. What is left of their sides is hidden by `props/railway/unseen.gdshader`, because the tunnels (`rail_stubs`) lie there. Bodies in the scene keep people out. `props/railway/tunnel.gdshader` is lit only by lamps, `props/railway/grotto_water.gdshader` draws the lake, `props/railway/lamp_glow.gdshader` the lamps, `props/railway/puff.gdshader` the steam.
- **In the halls** things rest on what is really there: `Sub.wall()` and `Sub.top()` in `make_train.py` say where wall and ceiling are, so what leans, leans, and lamps hang from the roof. The buttons fall one by one onto a map of heights; scattered at made-up heights they floated, which the user saw. Pictures: `lost54` in `dev/shot54.gd`.
- **Cars** (`props/railway/rail_car.gd`, `RailCar`) stand on two axles, so they cut corners, and their wheels turn as far as they went. Six kinds of freight take turns; a load of buttons leaves one at the station, up to 14 (saved as `train_buttons`).
- **When it runs:** it waits 40 to 110 s, up to a minute longer while somebody tiny is near, and leaves 4.5 s after somebody sat down. The signal (id `train`) sends it at once, or calls it back. It whistles and stops for whoever stands on the rails (`_is_blocked()`).
- **Riding:** four seats (`train_seat_1` to `train_seat_4`), offered only to the tiny while it stands. One stays tiny while aboard, even if the caps wear off, and is asked to get off at the station, away from the wall. In the tunnels nobody can get off; from shelf and mantel one floats down. The view follows the rails evened out over `LOOK_SPAN`. Halls and their lamps are only there while the player rides through.
- **Company:** the host decides departures, freight and arrival and passes on place and speed every 2 s (`drift`); everybody drives the train themselves.
- State `train`; moments `train_called`, `train_boarded`, `train_ridden`. F1 "Send the train". Sounds: job `railway` in `dev/audio.js`.
- **What moved for it:** gnome, the long row of books, the ladder (steeper), the tapestry, a cobweb and two trailing vines. Rails, ledges and freight touch nothing in the room: the test `train` checks the way of the cars.
- Tests: `train` and `slip` in `dev/test15.gd`, `train` in `dev/pair.sh`. Pictures with `SHOT=shot52`: `run52 <time>`, `ride52 <time>`, `near52 <time>`, `both52 <time>` with visitors aboard, `tiny52 <time>` the view when tiny, `models52`.

## 45. The dome over the tub

By request of the user: a film of soap over the hot tub that keeps every breath inside, until it is popped and all of it rolls into the valley. `props/tub_dome.gd` in `props/tub_dome.tscn`, the child `Dome` of `props/hot_tub.tscn`; a `SoapFilm` (28).

- **Use** (id `tub_dome`): a brass ring with a film in it stands on the rim (`bubble_ring` in `dev/props36/make_terrace.py`, drawn by `props/bubble_ring.gdshader`). The wand pokes it: raised, or popped. Within reach from the water and from outside.
- **Shape:** a ball around `MIDDLE` with `RADIUS`, cut at the rim. `props/tub_dome.gdshader` draws the film, which grows out of the ring and bursts from there. Wizards pass through it as through the ward.
- **Haze:** every breath dissolves within a second under it and adds to `haze` (0 to 1; about nine full breaths fill it, moment `dome_full`) in its own color; colors mix over some seconds (`_mean_color()`). `props/tub_haze.gdshader` walks through the ball. It stays until the dome is popped, also saved: `tub_dome`, `tub_haze`, `tub_haze_color`. It hides the view on purpose; steam steps back for it.
- **Inside it is quiet and dry:** the outdoors is hushed, no rain or snow falls (global `tub_dome`), no wind blows (`Wind.calm`), rings on the water from rain stop; the bubbles of the tub move from the bus Outside to Effects meanwhile.
- **The cloud** (`props/rolling_cloud.gd`, `props/rolling_cloud.gdshader`): eighteen balls of smoke that sink onto rim and terrace, spill over the railing toward `OUT`, fall and drift away in 44 s. All of their way is computed from the time, so it is the same for everybody. Moment `cloud_released`, only if there was enough haze.
- **Company:** shared, like the ward (`set`); everybody works out the haze from the same smoke, and the host's amount corrects it every 2 s.
- F1 "Fill the dome over the tub". Sounds: job `dome` in `dev/audio.js`. Words: `dev/words53.py` ran once.
- Tests: `dome` in `dev/test15.gd`, `living` in `dev/pair.sh`. Pictures with `SHOT=shot53`: `dome53 <time> [weather] [r,g,b]`, `cloud53 <time>`.
- Cost (`dev/perf53.gd`, 2026-12-25, 2560x1440, on Max Beauty and High): sitting in the full dome 1.3 and 1.7 ms, the cloud around one's eyes 2.8 and 2.0, in frames of at most 7.8 and 5.3 ms.

## 46. The high shelf

By request of the user, who rode past it and found it bland: a small town of mice along the railway. `room/high_shelf.tscn`, an instance in `room/furnishings.tscn`; six pieces of 1.40 m in frames of their own (top of the board 0, +X along the wall, +Z into the room).

- **Building:** `bash dev/made36.sh shelf` makes the models (`dev/props36/make_shelf.py`), then `python dev/shelf53.py` writes the scene and the titles of the books on the mantel. Both may run again; hand edits in the scene are lost. Then compute the mushrooms again (9).
- **Room:** nothing comes further out than z .16, for the rails begin at .20, nor higher than .44 (test `shelf`).
- **Books** (`book()`): boards, rounded spine, raised bands, gilding, pages, ribbon; `lying()` on their side, `leans()` says where one has to stand to lean against its neighbor without cutting into it, `fill()` a whole row, `house()` one somebody moved into. Titles are `Label3D`s, 95 and five on the mantel, that disappear beyond 2.2 m; `fill()` gets them as a list, so a new joke needs only a word there.
- **Windows and lamps** are the meshes `shelf_lights_*` with `room/shelf_window.tres`.
- **Residents** (`room/shelf_folk.gd`, node `Folk`): eight mice, among them one in a teacup, one asleep in a drawer called Naps, a cook, a reader, a sailor. `folk(mesh, place, yaw, size, mood)` in `make_shelf.py` puts one there; `mood` says how it moves. They look at the train and at whoever comes close, and hop when it passes. Their body is `mouse()` from `make_train.py`. For the eyes only: no interactables, nothing sent.
- `dev/round36.sh room__furnishings` would dump a scene without the old segments; its list still names them, which it reports as missing.
- Pictures with `SHOT=shot53`: `shelf53 <time>`, `rider53 <time>` from the train, `folk53 <time>`, `train53 <time>`, `mantel53 <time>`.
- Cost, against no shelf at all: nothing that can be told apart from noise across the room, 0.2 ms from the ladder.

## 47. The small house

`props/small_door.gd` in `props/small_door.tscn`, in the skirting board at 277°, behind the station of the train (44). Rebuilt by request of the user: a crooked cottage, a real room behind its door, and a wizard who is the same figure as the large one.

- **Building:** `bash dev/made36.sh house` (`dev/props36/make_house.py`): `house_outside`, `house_panes` (their glow is set by the script), `house_door` (origin at the hinge), `house_inside`. `TOL` in `dev/props36/slim.py` is small for them, since one stands before them at a height of 14 cm.
- **The room** reaches 30 cm into the wall. `HouseCut` in the Shell of `room/tower_room.tscn` makes the hole, between the cuts of the train, with the same invisible material. Nobody can walk in; `Body` closes the doorway.
- **Who lives there** is a `WizardFigure` at .09 with a `WizardMotion`, in the coat, red, with a red beard (`CLOTHES`). They look at whoever is nearest, step forward, talk and gesture while the text is there.
- Everything behind the door, light included, is hidden and stands still while it is shut, so it costs nothing.
- With enough Moon Caps the door opens (moment `small_door`), to everybody else only by a crack. It is personal: others do not see it open (41).
- Test: `house` in `dev/test15.gd`. Pictures with `SHOT=shot62`: `house62 <time>`.
