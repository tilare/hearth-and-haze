# Hearth & Haze

Personal, PC-only, first-person cozy sandbox in ONE detailed wizard's tower room. No health, score, timers, fail states or quests.
**Guiding rule: everything the player does changes the room a little.** Depth and polish beat size.
The original brief was deleted by the user; the decisions below replace it.

## Working agreement
- Build one stage at a time. End each with a test checklist, say what could not be verified, then WAIT for feedback.
- **Two people work on this through a private GitHub repository** (branch `main`; `GETTING_STARTED.md` explains the setup). By request of the user, every finished change is pushed:
  1. Before starting, `git pull --rebase` when nothing is uncommitted, so as to build on the latest version.
  2. When done: `python dev/doc.py`, `bash dev/tests.sh`. Commit only if everything passes.
  3. Commit, `git pull --rebase`, `git push`. **The commit message is the patch note both of them read in the launcher:** a short title, an empty line, then `- ` lines sorted under `Added:`, `Changed:`, `Fixed:` and `Removed:` (only those needed), saying in plain words what is different in the game, for a player, without file names. Keep it short: one thing per line, at most about 90 characters, by request of the user, who found the notes a wall of text. A purely technical change gets the line `Kind: technical` of its own, which folds it away. If the pull brought anything in, run the tests again before pushing.
  - Never force-push, never discard anybody's uncommitted work, never commit files the user changed without saying so. On a conflict in a scene or a binary file, ask which version stays; `TECHNICAL_REFERENCE.md` is simply written anew.
  - Big or risky experiments go on a branch.
- Places of programs differ per computer: `dev/where.sh` has the usual ones, `dev/local.sh` (not shared) this computer's. Never write such a path into another script.
- Check the Godot 4.8 docs when unsure of an API; do not guess.
- Windowed runs for screenshots are allowed.
- Consult the user before redesigning how something is operated (as with record picking and the hourglass).
- The user's asset folders on E: are read-only sources; copy from them, never change them.
- Keep the project folder clean, by request of the user: exported games go to `F:/Hearth & Haze Builds/` (set in `export_presets.cfg`), backups only where Git does not do it already, to `F:/Hearth & Haze Archive/dev/backup<n>/`, never into the project. Delete screenshots and test output in `dev/` when done with them.

## Status
1. Room blockout, player, interaction, lighting: **done, approved**
2. Fireplace, armchair, hammock, record player: **done**
3. Pipe, smoke shapes, joint, beer: **done, feedback applied in stage 4**
4. Balcony view, hourglass, time and weather, record crate, debug menu: **done, feedback applied in stage 5**
5. Grimoire and saving: **done, feedback applied in stage 6**
6. Trips and orb visions: **done, approved**
7. Cat, skull, toad, raven, plant: **done, approved**
8. Lute, telescope, secrets: **done, approved**
9. Polish pass, in three parts, each ending with feedback from the user:
   - Part 1, furnishings, lighting, balcony and valley: **built**; then, by request: covered balcony with rocking chair and hand-lit lantern, second window by the hammock, technical document: **built**; then rain kept out of the balcony, snow patch removed, kitchen with tea: **built, waiting for feedback**
   - By request: magic lantern for YouTube, stars in the Star Tincture bottles, meteor shower, decorative chessboard: **done, sound approved**
   - Undecided: whether the chessboard becomes playable. Foods for the kitchen cabinet: later, "forget about foods for now"
   - Part 2, better smoke shapes, small reactions (things respond when bumped), smoother animation: **built, waiting for feedback**
   - Part 3, opening and menus: **built, feedback applied** (Fullscreen setting). The full check was dropped by the user. With this the original roadmap is complete; next come new ideas, chosen by the user
   - By request: thinner room haze, rarer raven, Toad Nectar became Toad Venom with a breakthrough: **built, waiting for feedback**
   - By request: the cat's stroke reworked, easier petting on the lap (approved), less dust, recorded purr (made quieter), closer view when petting while standing: **done, approved**
   - By request: wand for lighting and snuffing the fire, sounds without chimes, volumetric flames: **done, approved**
   - By request: dust down to 80 motes, a ward across the arch (soap film; approved design: walk-through, stops smoke, a quarter of the outdoor sound stays, remembered): **done, approved**; its prompt moved from the opening to a touchstone: **done, approved**
   - By request: the wand also lights the stove, the balcony lantern and the magic lantern: **built, no objections**. Suggested, undecided: the hourglass's final turn, a wave that dims or lights the floating candles, the record player's needle
   - By request: tins float over and pour into the kettle, whose lid opens by itself; Toad Venom with six places in turn and many more revelations: **approved**; then fewer and larger words (one per place, one text at a time), trapdoor removed, new armchair and hammock: **built, waiting for feedback**
   - By request: fishing from the balcony, aquarium, mirror with a reflection that talks: **built**. The user found the first reflection terrible and chose a trial model in the spirit of YAPYAP with a beard; after one round of corrections (beard and thumb clipping, hat, no checkered patterns, ears, pipe smoking, smoother) it is **in the game, waiting for feedback**. Rod and holder, and hat and cloak on the mirror, no longer clip
   - By request: the player's own arms are now those of the wizard in the mirror, for everything held, wand, Grimoire and petting; the teacup is really held and stays at the lips: **built**; then every grip computed instead of guessed (pipe, joint and tea above all), one grip for both views, calmer hat tip: **built, waiting for feedback**
   - By request: a wardrobe in place of the old crate (its place left to Claude), 37 garments, some from fishing, the raven or trips: **built, waiting for feedback**
   - By request: third holding pass (wrists straightened by turning hand and elbow, joint closer to the mouth), a universe in a jar, a mysterious egg, a dragon or a witch crossing the valley: **built, waiting for feedback**
   - By request: tankard, joint and wand held properly in both views, fitted to the real hand mesh; F1 menu fits the screen and scrolls: **built, waiting for feedback**
   - By request: mirror drawn only when it can be seen and only as large as it appears, wardrobe labels (Robe trim, Hat trim) and clothes that clear the case, new beer, joint, rolling tray, Moon Caps and hourglass (smooth, celestial brass, made in Blender): **built, waiting for feedback**
   - By request: one smooth, painted art style for everything (pipe, Prism Tabs, Toad Venom, tea station, orb, hearth, keg, horn, floor, walls, mountains and all other props, room and valley): **built, waiting for feedback**.
   - By request, 14 points: animals sculpted anew, new wardrobe, wall stones apart, valley with new buildings and land behind the tower, tea jars and liquid tea, brass toad on the venom with a new way of taking it, tabs that run out, better buds, new keg, pipeweed gives the joint's buzz, wilting leaves, small candle flames, grip of the watering can, pipe held lower: **built, waiting for feedback**
   - By request: faster (slimmer models, valley in slices, fewer shadows; about a quarter off every frame in the room), one eyelid for the cat, teacup held by its handle, stone behind the star chart, red eyes, buzz of 7 minutes, Pants: **done, approved**. Offered, undecided: plainer mirror picture, render scale setting, cheaper indirect light. The user plays on Max Beauty
   - By request: mushrooms of Moon Caps that clip into nothing and leave the small door free, a terrace with a hot tub beside the balcony, fishing in a portal to a world of water: **"almost perfect"**; then a hot tub to wade around in with places to sit and without feet, and weather on all sides of the tower: **built, waiting for feedback**
   - By request: renamed to Hearth & Haze (everything: project folder, save folder, scripts; the old name is not to appear anywhere), revelations of Toad Venom slightly smaller (56 to 48): **built, waiting for feedback**
   - By request: a launcher (status, Play that becomes Update, patch notes from the history, the main menu's view by time of day): **built, waiting for feedback**. Not wanted: sharing changes from it, a desktop shortcut
   - By request: release 1.0 as a zip that needs nothing installed, and `README.md` with pictures: **done, approved**
   - By request, 9 points: tower outside and watchtower built anew, wall stones all in place, hearth and scroll no longer clip, new boots and socks, seats at the chessboard, colored notes out of the record player's horn in place of rings: **built, waiting for feedback**
   - By request: settings in five tabs with display, graphics, sound, keys and comfort, presets Low to Max Beauty, DLSS and FSR 2, text size; patch notes in the launcher sorted by kind: **built, waiting for feedback**. Not wanted: invert look, crouch toggle, crosshair switch, a "calmer picture" switch
   - By request: DLAA by name, NVIDIA Reflex, Frame Generation: **done, approved**; then keys drawn as keys in prompt and hints, explanations in the settings as tooltips: **built, waiting for feedback**
   - By request: company, up to four players over Steam (41 in `TECHNICAL.md`), in six stages, each waiting for feedback: 1 connecting, 2 the shared room, 3 being together (things in hand, smoke, lute, wand; new seats: stool, two hearth cushions, second balcony chair, alcove in the chest window; passing the joint), 4 trips together, 5 animals, fishing, hot tub, magic lantern, 6 polish. **Stage 1 built, waiting for feedback**
   - Declined by the user, do not build: room sounds, replacing weak sounds, more records, turning the telescope's face around

## Commands
Engine: `F:\Godot\Godot_v4.8-stable_win64_console.exe`, or whatever `dev/local.sh` says on this computer
- Import (needed after adding a `class_name` or asset): `<engine> --headless --path "f:\Hearth & Haze" --import`
- Smoke test: `<engine> --headless --path "f:\Hearth & Haze" --quit-after 120`
- Play: `<engine> --path "f:\Hearth & Haze"`; `Play.bat` opens the launcher (section 39 in `TECHNICAL.md`), `Play.bat -Simple` updates and starts without it

## Dev tools (`dev/`, ignored by Godot)
**Every test run must be silent**; the user was startled by loud ones. Scripts launch with `--audio-driver Dummy`; only `meter*` and `rip` use the real driver, with a settings file that starts Master at 0. Start new scripts through `run.sh`.
Run from Git Bash. They use a temporary save in `dev/isolated/`, never the real one. Output in `dev/` (`t_*.txt`, `sh*.txt`, `s9_*.png`, `a.jpg` to `c.jpg`, `isolated/`) can be deleted.
- `bash dev/tests.sh`: the whole suite, about 25 s, twelve launches at a time. `bash dev/some.sh test8 cat raven` runs only the named groups of one script. Stage 8 is in `test9.gd` (lute phrases stars door skeep), stage 9 in `test10.gd` (hang daylight vale clear porch tea sips bumps brush smoke), later work in `test11.gd` (lantern board meteors opening menu venom places wand ward small) and `test12.gd` (rod catches keepsakes globe mirror reflect arms grips wardrobe jar egg passers mug burn flip style taking weed chess notes tower); add new groups there and to `tests.sh`. After setting `Climate.clock`, wait two frames before `slow_changes_skipped`. Always start a group with an empty save folder; leftovers cause false failures. `shots.sh` and `some.sh` may reuse theirs: delete `dev/isolated/sh*` first when progress matters.
- `printf 'mug\ntrip moon_caps night\norb great_cat\n' | bash dev/shots.sh`: screenshots, one parallel run per line; each line names a function in `shot33.gd` (`things <day|night>` table and hourglass, `beer`, `pour`, `burn`, `flip`, `twin <Tankard|Joint>`), in `mir33.gd` (the mirror's air, sizes and what hides it), in `shot32.gd` (`pairown` and `pairmir <class|wand>`, `turns`, `jointclose 0`, `spells`, `tray`, `menu [height width]` the debug menu), in `shot31.gd` (`view <class|wand|book>` how a thing is held in both views, with the angles of the wrists; `jar`, `egg`, `eggnear`, `passer dragon .4 day 12`), in `shot30.gd` (`robes`, `piece 0` to `piece 5`, `locked`, `topcat`, `dressed <garment ids>` the wardrobe, `swing` how far the hat tip moves), in `shot29.gd` (`pair <class>` and `whole <class>` for how things are held, `hands <class>` the player's own hands at rest and in use, `fp <class>` close-ups, `sipping`, `wiz sip`, `wiz after 20` and `mirafter 22` the afterglow of Toad Venom, `ownarm <trip> <s>`), in `shot28.gd` (the wizard), in `shot27.gd` (`catches 0` to `catches 2`, `fishing`, `keeps`, `globe`, `mirror`, `mirtalk`, `mirtrip star_tincture 80`, `mirbuzz`, `mirwand`, `body`), in `shot26.gd` (`seats` armchair, hammock, kitchen floor, `lapcat` the cat on the chair, `words net garden court 0.0` revelations), in `shot24.gd` (`smallstove smallwick smallleap`, `tea`, `places net deep garden 0.3` for three places of Toad Venom and a palette), in `shot21.gd` (`wardcast wardlook wardsmoke`; for a fixed frame rate use `pics21.sh`), in `shot18.gd` (`stroke`, `lap`, `spots`, `rock` for petting the cat, `room` for the dust), in `shot14.gd` (`venom` the breakthrough, `orbhaze` the haze; `show` and `sound` need the internet) or the scripts it extends (`walls`, `tops`, `light day+rain night+clear`, `valley`, `close`, `far`; weather ids are the file names in `climate/weathers/`). Then `python sheet.py out.jpg <columns> <names>` from `dev/` makes one sheet.
- `bash dev/run.sh <script>` runs any windowed dev script silently on a temporary save: `perf6` to `perf9`, `perf12`, `perf14`, `perf16`, `perf18`, `perf21`, `perf27`, `perf31` and `perf33` (the mirror in every situation; `perf33 parts` switches single effects off) (frame times at 2560x1440; run alone, and compare with `perf9`: other programs on the graphics card inflate everything; `perf14` needs the internet), `meter6` to `meter8`, `meter18`, `meter21`, `meter24`, `meter27` and `meter31` (loudness), `rip` (music beats per record).
- `dev/wizard28/`: the source of the wizard in the mirror. `bash dev/wizard28/go.sh` builds it with `make.py` and imports it into the game in a few seconds (with the same Blender 5.3 as the other models). `bash dev/wizshots.sh [lines]` photographs it in the game (`wiz stand`, `wiz item <class>`, `wiz book`, `wiz wand`, `wiz seat <prop>`, `wiz floor`, `wiz walk`, `wiz trip <id> <s>`, in `shot28.gd`), `cd dev && python wizsheet.py out.jpg <columns> <size> <names>` makes a sheet.
- `python dev/arms29.py` writes the grips of the player's own arms into all scenes that have hands (needed again after any build step that makes a hand: `rod27`, `wand18`, `hand17`); `bash dev/fp.sh [names]` photographs them. It replaces `hands27.py`, which only `characters/talker.tscn` and the old hands needed. `F:/Hearth & Haze Archive/dev/backup29/` and `F:/Hearth & Haze Archive/dev/backup30/` hold the scenes from before. `bash dev/np.sh <script>` runs what needs numpy (`gripmesh.py`, `fungi39.py`) with the Python inside Blender; `dev/gripmesh.py` fits a grip to the real hand mesh (tankard, joint, wand), `dev/gripsolve.py` computes the others; `bash dev/grips.sh` photographs grips in one parallel run; `F:/Hearth & Haze Archive/dev/backup32/` holds the files from before; `bash dev/pairs.sh out.jpg [classes]` shows every item in both views, at rest and in use.
- `bash dev/views.sh out.jpg [names]` and `bash dev/wholes.sh out.jpg [names]`: everything held, before the player's eyes and as the whole wizard. `bash dev/build31.sh <steps>` (sights31 jar31 egg31 passers31 words31) builds jar, egg and passers-by; run `python dev/bumps.py` after the first two. `F:/Hearth & Haze Archive/dev/backup31/` holds the files from before.
- **Models:** `bash dev/made36.sh <four|stock|room>` builds the hand-made ones from `dev/props36/make_*.py` and puts them into the scenes, `bash dev/round36.sh [props__cat]` rounds and paints what still comes from old build steps, `bash dev/moving36.sh` fish, rod, dragon and witch; see 37 in `TECHNICAL.md`. More groups: `alive` (animals), `wardrobe`, `valley` (then `python dev/props36/put_south.py`), `tea`, `brew` (keg, buds), `plant`. `dev/sizes36.gd` lists the measures of a scene. Pictures that stay out of the user's way (off the screen, three at a time): `printf 'near36 day\ncloser day\nportraits day Cat\nfaraway\nwalls day\n' | bash dev/snap.sh` with the functions in `shot36.gd` and all it extends, then `python sheet36.py a.jpg <columns> <width> <names>` from `dev/`. After any old build step that makes a prop, its models are faceted again: convert them. Groups `small` (boots, socks, cushions, notes) and `tower` (outside, watchtower); pictures with `SHOT=shot43 bash dev/snap.sh`: `seen43 <time> <door rec apo fire tower watch boots socks>`, `close43 <time> [weather]`, `notes43`, `sit43`, `boot43`. `F:/Hearth & Haze Archive/dev/backup36/` holds everything from before, `F:/Hearth & Haze Archive/dev/backup37/` from before the 14 points. More in `shot36.gd`: `raven37`, `door37`, `plant37`, `doses37 <venom|tabs>`, `flames37 <time>`; `printf '<scene> <node> <name> <yaws> [pitch] [closeness]\n' | bash dev/st.sh` one scene alone in even light, `python sheets.py out.jpg <columns> <width> <height> <names>` a sheet
- **Speed:** `bash dev/run.sh perf38 1` frame times from eight places (0 for High), `perf38 1 parts <view>` and `perf38b <view> [casters]` what single things cost, `cast38 [none]` who throws shadows; `RUN_TIMEOUT=300` for the long ones. Frame times drift: only runs made in turn can be compared. `F:/Hearth & Haze Archive/dev/backup38/` holds everything from before. More in `shot36.gd`: `lids38`, `red38 [far] <hits>`, `soft38`
- `bash dev/build39.sh <steps>` (tub39 portal39 words39 dump39 fungi39) builds hot tub, portal and the places of the mushrooms (`dump39`, then `bash dev/np.sh fungi39.py`, then `fungi39`; again whenever something in the room moves); `words39` must not run twice. Models: group `terrace` of `made36.sh`. Pictures `tub39 night snowfall x`, `portal39 night`, `fungi39` through `snap.sh`; `perf39`, `meter39`. `dev/portal39.py` and `dev/terrace39.py` ran once. `round40 day rain` shows the weather in every direction, `WX=snowfall bash run.sh perf39 1` its cost. `dev/around40.py` ran once. `F:/Hearth & Haze Archive/dev/backup39/` and `F:/Hearth & Haze Archive/dev/backup40/` hold the files from before
- `bash dev/launcher.sh`: tests of the launcher against small throwaway repositories (part of `tests.sh`; the slowest group, about a minute). `bash dev/launchershots.sh <time> [--all] [folder]` photographs it, in every state with `--all`, into `dev/isolated/launchershots/`; `--update` presses the button for real, so only on a copy
- Settings: tests in `dev/test13.gd` (setup page keys texts). Pictures with `SHOT=shot44 SIZE=1920x1080 bash dev/snap.sh`: `tab44 <tab> [key=value]`, `text44 <time> <weather> [key=value]`, `look44 <quality> <time>`, `tip46 <tab> <setting>`, `caps46 <text size>`, `move44 <upscaler> <snow|smoke|trip id>`, `switch44`. `bash dev/run.sh perf43 2` measures presets and upscalers in turn, `bash dev/starts44.sh` starts and quits 20 times; the same with Frame Generation: `bash dev/fg46.sh 20 start46`, also `1 live46`, `1 pace46` and `1 gen44 text text` (40 in `TECHNICAL.md`)
- `bash dev/release.sh <version>` packs a release (39 in `TECHNICAL.md`); only when the user asks. `printf 'rooms\nbanner42\n' | SHOT=shot42 SIZE=1920x1080 bash dev/snap.sh` takes the pictures of `README.md`, chosen ones go to `docs/`; renew them when what they show changes
- `bash dev/build33.sh make <steps>` (mats33 beer33 joint33 table33 hourglass33) makes the painted models with Blender (`D:\Blender 5.3`) from `dev/props33/make.py`, see 36 in `TECHNICAL.md`. `F:/Hearth & Haze Archive/dev/backup33/` holds the files from before. `printf 'sweep\n' | bash dev/sw.sh` measures how much room the clothes in the wardrobe take (`SWEEP` lines in `dev/sh1.txt`), `bash dev/mirshots.sh` photographs only the mirror.
- `python dev/garments30.py` writes the garments of the wardrobe, `bash dev/build30.sh <steps>` (wardrobe30 clothes30 parcels30 words30) builds it; run `python dev/bumps.py` after `wardrobe30`.
- `bash dev/pair.sh [scenario]`: several games in one tower on this computer (part of `tests.sh`); pictures of visitors with `SHOT=shot47`; `bash dev/run.sh steam47` the real Steam, so only now and then (41 in `TECHNICAL.md`)
- `python dev/doc.py`: rewrites `TECHNICAL_REFERENCE.md` and checks both documents (`--check` only checks; last step of `tests.sh`).
- `node dev/smoke.js` bakes the smoke volumes, `bash dev/smoke.sh [time]` photographs every shape. `python crop.py out.jpg <columns> <name:x:y:w>` cuts details out of screenshots.
- `look.sh` makes the standard sheets: `a.jpg` room, `b.jpg` light, `c.jpg` valley.
- `build.sh <steps>` runs scene builders from `build*.gd`. Old steps overwrite later hand edits in the scenes, so do not rerun them; edit the scenes, or write new steps in a new build script. `bash dev/build9.sh <steps>` (mats9 furnish9 candles9 valley9 pines9) made the stage 9 part 1 scenes, with `kit9.gd` merging shapes into one mesh per material; it may be rerun only while those scenes have no hand edits. `bash dev/build10.sh <steps>` (chair10 lantern10 balcony10 weather10 furnish9) made the covered balcony; run `furnish9` from here, since the balcony left the furnishings. `bash dev/build11.sh <steps>` made the kitchen and tea, `bash dev/build12.sh <steps>` (smoke12 react12) the smoke materials and bump lines; after `kitchen11` or `balcony10` run `python dev/bumps.py`. `bash dev/build14.sh <steps>` (lantern14 stars14 chess14 words14 furnish9 room14 move15) made the magic lantern, bottles and chessboard; run `python dev/bumps.py` after it. `bash dev/build17.sh hand17` made the petting hand; `bash dev/build18.sh <steps>` (wand18 fire18) the wand and the flames, and `bash dev/pics.sh [steps]` builds and photographs them, casting at a fixed frame rate (`a.jpg` fire, `b.jpg` gust, `c.jpg` spark); `bash dev/build21.sh <steps>` (ward21 spell21 words21 room21) the ward, run `spell21` after `wand18`; `bash dev/build24.sh <steps>` (small24 stove24 wick24 leap24) the small spells, run `small24` after `wand18`, `stove24` after `kitchen11`, `leap24` after `lantern14`; `bash dev/build25.sh <steps>` (tins25 thought25) the pouring tins and the revelations, run `tins25` after `kitchen11` or `stove24`; `bash dev/build26.sh <steps>` (chair26 hammock26 thought26) the armchair, hammock and letters, run `thought26` after `thought25`; `bash dev/build27.sh <steps>` (mats27 catches27 rod27 spot27 keep27 globe27 mirror27 person27 words27) fishing, aquarium and mirror, with the catches in `build27_catches.gd` and the words in `build27_words.gd`: run `python dev/hands27.py` after `rod27`, `python dev/bumps.py` after `globe27` or `mirror27`; `dev/room27.py` and `dev/room27_more.py` placed them in the room and must not run again; `python dev/places25.py` writes the words of Toad Venom; the step `cat7` in `build7.gd` would bring back the old cat, so do not run it. `F:/Hearth & Haze Archive/dev/backup7/` to `F:/Hearth & Haze Archive/dev/backup12/` `F:/Hearth & Haze Archive/dev/backup14/` to `F:/Hearth & Haze Archive/dev/backup28/` hold the scenes from before those stages.
- `node dev/audio.js <job> assets/audio` synthesizes sounds. Do not run the job `effects`: it overwrites the edited `fire_loop.wav`. `lantern` makes the sounds of the sheet, projector and meteor; `venom` the sounds of Toad Venom (`stage6` still writes the old nectar ones; delete those after it); `wand` makes the wand and fire sounds (`effects` has the old ones with chimes); `ward` makes the sounds of the ward, `embers` those of the small spells, `fishing`, `globe` and `reflection` those of rod, aquarium and the voice in the mirror, `doses` those of venom and tabs, `curios` those of jar, egg, dragon and witch, `leaves` those of the tins and the kettle's lid; `purr` makes the cat's purr from the recordings in `dev/purr_src/` (`stage7` still writes the old one, so run `purr` after it); `inhale` makes the draw (`stage3` still writes the old one, so run `inhale` after it); `skull assets/audio <voice>` the skull's voice; `node dev/audio.js skull_try dev/voice_try` writes a sample sentence per skull voice to compare. `F:/Hearth & Haze Archive/dev/backup13/audio/` holds the inhale and skull voice from before.
- "ObjectDB instances leaked" and "resources still in use at exit" (about 12 and 6) are known and harmless.
- Long shell commands are rejected on Windows: write big files with the Write tool.
- Close 3D sounds are capped by `max_db` (default +3), so lower that, not only `volume_db`.

## How it all works
@TECHNICAL.md

`TECHNICAL_REFERENCE.md` (generated, long) has every signal, save key, id, placement, script and data file: search it instead of reading it whole.

**Every change to the game includes updating `TECHNICAL.md` where it is affected and running `python dev/doc.py`, in the same turn.** The user asked for this document to stay complete.

## Conventions
System rules are in `TECHNICAL.md`; these apply everywhere.
- Godot 4.8, Forward+, GDScript with explicit static types everywhere (`untyped_declaration` warns).
- **Before making or changing any model, read section 37 (Art style) in `TECHNICAL.md`.** No bare boxes or cylinders, no facets, no stock models.
- One scene per interactable in `props/`, front faces +Z, origin on the floor or resting surface.
- Cross-system communication goes through `Events`. Preferences live in `Settings`.
- Trips must breathe every prop's `Visual`, so nothing else animates its scale.
- Slow changes jump to their end on `Events.slow_changes_skipped`.
- Tests must not touch the real save, and must be silent.
- Never save scenes containing a `MultiMesh` with `--headless`.
- The Grimoire never uses a pronoun for The Wizard except "they".

## Decisions
| Area | Decision |
|---|---|
| Room | Round, ~11 m across, tall cone ceiling with beams, open archway to balcony, separate glass window |
| View | High above a valley: forest and village far below, mountains beyond |
| Art | **Smooth, rounded, chunky, painted, a little uneven; never faceted, never blocky, no stock models (section 37 of `TECHNICAL.md`, asked for by the user as a permanent rule).** Amber and plum, teal magic accents; cool exterior against warm interior |
| Body | Robe sleeves and chunky hands |
| Movement | Slow weighty stroll; Shift hurry, Space jump, hold Ctrl crouch; low furniture climbable, invisible limit at the balcony edge |
| Time | First launch is a clear sunset; a day lasts ~45-60 min, faster while seated; hourglass jumps directly |
| Items | Right mouse floats the held item back to its home spot |
| Smoke | Real volumes drawn by a shader (since stage 9 part 2) plus particle wisps; a plain puff by default, ring first, other shapes discovered through play and chosen each time with the wheel |
| Trips | ~5 min (Toad Venom under 4, a DMT-like breakthrough that leaves the room), strong but comfortable, no harsh flashing; a second item is refused with a joke |
| Sober up | Ring the brass bell (no pause menu button); ~2 s collapse, no afterglow, clears beer and joint buzz too. Toad Venom cannot be left early: it is short enough to wait out |
| Buzz | Beer and joints stack gently to a soft cap |
| Saved | Grimoire, plant, trinkets, time, weather, fire, traces of use, venom unlock, settings. NOT character memory |
| Characters | Floating text plus mumbles; occasional unprompted remarks; dry deadpan mixed with stoner comedy |
| Cat | Fat orange tabby |
| Toad | Past never confirmed. Gives the venom vial once; it then stays on the apothecary table |
| Grimoire | Physical 3D book in hand, ~40 entries, calls the player "The Wizard" |
| Lute | Keys 1-8, pentatonic |
| Kitchen | Southwest wall; tea with four leaves, each its own mood; cabinet empty until foods are decided |
| Ward | Soap film over the arch, cast and popped with E at a rune stone left of it, inside only; the opening never shows a prompt; people pass, smoke does not |
| Lantern | On the balcony table; lit and put out only by the player, with the wand |
| YouTube | Magic lantern projecting onto a sheet above the hammock, watched from the armchair; ordinary videos only, no livestreams; time keeps running fast while seated |
| Fishing | The cast opens a portal to a world of water off the balcony, where everything is pulled out. Rod in hand or left in its holder; nothing escapes; rarely fish. Fish go to the aquarium, eight keepsakes stay in the room, the rest goes back |
| Hot tub | On an open round terrace west of the balcony, wood-fired, warm from the start; one walks around in it and sits only in marked places; no feet shown; stove by wand; pipe, beer and rod work in it |
| Aquarium | Glass globe on a brass stand where the trapdoor was |
| Mirror | Standing by the orb with hat and cloak; E gives a line, no menus; dry insults, one line in four |
| Wizard's body | Short, baggy robe with embroidered vines (never checkered), thin limbs, huge amber eyes, full white beard; smooth, not faceted |
| Mirror's cost | Only subtle losses; nothing drawn while it cannot be seen |
| Newer models | Smooth and rounded, painted; hourglass in celestial brass with sun and moon |
| Wardrobe | Between toad and orb, cat on top; lean in, A/D the piece, wheel the choice, click wears; missing ones are riddles |
| Jar | Between bell and hammock; wheel goes galaxy, sun, small world; a tap makes a star for good |
| Egg | On the hearthstone; answers knocks, never hatches, never explained |
| Passers-by | Dragon by day, witch by night, every 3 to 8 minutes, far away |
| Skull voice | `hollow` |
| Chessboard | Decoration for now, perhaps playable later |
| Telescope | Connect stars freely; matching a hidden pattern unlocks it |
| Settings | Five tabs: Display, Graphics, Sound, Controls, Comfort (40 in `TECHNICAL.md`); upscaling off until chosen; NVIDIA's files only through the button, after everybody's own consent |
| Performance | "High" preset at 120+ fps on an RTX 4080 Super at 1440p; optional "Max Beauty" |
| Company | Steam, code of four characters, no lists, no talking in the game; room is the host's, Grimoire, tricks and clothes are one's own; own pipe, tankard, joint, tea and doses for everybody, one lute, rod and can; trips together only by pressing a key oneself |
| Launcher | A picture of the valley by time of day; friendly notes, technical ones folded; Update replaces Play, with a small "Play without updating"; button for the Godot editor |
| Assets | Free for personal use, CC0 first; licenses recorded in `ASSETS.md` |
