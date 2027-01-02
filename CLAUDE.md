# Hearth & Haze

Personal, PC-only, first-person cozy sandbox in ONE detailed wizard's tower room. No health, score, timers, fail states or quests.
**Guiding rule: everything the player does changes the room a little.** Depth and polish beat size.
The original brief was deleted by the user; the decisions below replace it.

## Working agreement
- Build one stage at a time. End each with a test checklist, say what could not be verified, then WAIT for feedback.
- **Two people work on this through a GitHub repository, public since 2026-12-30** (branch `main`; `GETTING_STARTED.md` explains the setup). By request of the user, every finished change is pushed:
  1. Before starting, `git pull --rebase` when nothing is uncommitted, so as to build on the latest version.
  2. When done: `python dev/doc.py`, `bash dev/tests.sh`. Commit only if it ends with `EVERYTHING PASSED` (exit code 0).
  3. Commit, `git pull --rebase`, `git push`. **The commit message is the patch note both of them read in the launcher:** a short title, an empty line, then `- ` lines sorted under `Added:`, `Changed:`, `Fixed:` and `Removed:` (only those needed), saying in plain words what is different in the game, for a player, without file names. Keep it short: one thing per line, at most about 90 characters, by request of the user, who found the notes a wall of text. A purely technical change gets the line `Kind: technical` of its own, which folds it away. If the pull brought anything in, run the tests again before pushing.
  4. Players get it only when it is published: raise `config/version`, write `releases/<version>.md` without secrets, commit, push, `bash dev/publish.sh` (39).
  - Never force-push, never discard anybody's uncommitted work, never commit files the user changed without saying so. On a conflict in a scene or a binary file, ask which version stays; `TECHNICAL_REFERENCE.md` is simply written anew.
  - Big or risky experiments go on a branch.
- Places of programs differ per computer: `dev/where.sh` has the usual ones, `dev/local.sh` (not shared) this computer's. Never write such a path into another script.
- Check the Godot 4.8 docs when unsure of an API; do not guess.
- Windowed runs for screenshots are allowed.
- Consult the user before redesigning how something is operated (as with record picking and the hourglass).
- The user's asset folders on E: are read-only sources; copy from them, never change them.
- Keep the project folder clean, by request of the user: exported games go to `F:/Hearth & Haze Builds/` (set in `export_presets.cfg`), backups only where Git does not do it already, to `F:/Hearth & Haze Archive/dev/backup<n>/`, never into the project. Delete screenshots and test output in `dev/` when done with them.

## Status

The original roadmap of nine stages is complete, and so is everything asked for since: all of it is on `main`. New work is chosen by the user. Every request, decision and reaction is in `technical/history.md`: search it before changing something that was made by request.

**Latest:** the sky, by request, in three stages, all built (plan at the end of `technical/history.md`): 1 a great aurora (10); 2 a thunderstorm that arrives, breaks and leaves (56); 3 weather that lives by itself, the hourglass only starting one that later ends (10), **waiting for feedback**; not published. Before it a middle finger on the wheel of gestures (49), praised, and with it on `main`, praised: new hands everywhere (32), before the eyes, in the mirror and on other wizards, with an arm that never stretches; not yet published to players. Before it a station for the balloon, with pilot and flights (57), waiting for feedback. Before it the last old models made new (stage 5 of five, end of `technical/history.md`): star chart, signs, post, record sleeves with pictures, wardrobe with a painted valley, hourglass, aquarium stand and smaller things (4, 11, 12, 13, 15, 33, 36), waiting for feedback; stages 1 to 4 done. The plant's pot stays without glaze. Before it the warm-up screen (26), which ends the lag spikes found by the performance analysis (18), waiting for feedback, best from the friend with the AMD card; step 2, woods behind the walls left out and a lighter mirror (18, 31), is built too; cheaper daylight and better shadows are proposed, only after pictures. Before it rug and hearth mat as modeled wool (4), planets of Star Tincture as globes, its islands fast again, and calmer trails on Prism Tabs (9), waiting for feedback. Before it the overhaul of everything outside, praised as "amazing work", in five stages (merged into main on 2026-12-31, not yet published to players; plan and decisions at the end of `technical/history.md`): stages 1 to 4 done (54); stage 5, villagers and animals (55), praised; now a second round in three stages (end of `technical/history.md`): mountains and waterfall (54) and moon (10) done, crops (54) done; then the weather outside (56): rain, snow, autumn wind, mist, praised; then sharper rock on the mountains without touching their shape (54). Before it five small wishes (launcher that can be resized, toggle crouch, Outfit, brighter chosen crystal, Discord Rich Presence), waiting for feedback; not yet published to players. Before it Fizzwick, a third mouse at the club's bar, mixes the Bliss Bombs at a soda fountain (51), waiting for feedback, not published either. Before it the public release 1.1 (2026-12-30): this repository is public and 1.1.0 is out, with installer, launcher and DLSS (39); waiting for the first players. Before it Moon Caps became Wisecaps, a whole new trip, waiting for feedback, and the sheet of the magic lantern on ropes and whole plaster on a foot of stone, also waiting. The new armchair, the ink koi and the moonflower were praised. Much older work was never explicitly approved; do not chase it.

**After finishing a request:** add it as one line at the end of `technical/history.md`, and here change only "Latest", "Open" or "Declined". Keep this section short.

**Open (offered, undecided; do not build without a word):**
- wand for the hourglass's final turn, the floating candles and the record player's needle · foods for the kitchen cabinet ("forget about foods for now")
- plainer mirror picture, render scale setting, cheaper indirect light
- a gentle buzz from sitting in the full dome · seeing oneself from outside while dancing · a soft stone echo with Godot's own reverb
- the balloon letting its cloth down in storms (57)
- website: a domain, whether the game is free, the least graphics card

**Declined or removed by the user, do not build or bring back:**
- *Sound:* room sounds, replacing weak sounds, more records, records that set the beat of dances
- *Settings:* invert look, crosshair switch, a "calmer picture" switch
- *Launcher:* sharing changes from it, a desktop shortcut
- *Room:* trapdoor, chandelier, signpost, bat, rings of beer on the apothecary table, footprints in the rug, brass moths on the sheet, snow on the balcony floor, plaster opening onto stones, paneling, all stone or dark painted walls, cracks and anything run down, faces on furniture, checkered robes
- *Play:* turning the telescope's face around, chess alone, draws by agreement, faster time while sitting, leaving Toad Venom early, calling lightning with the wand, St. Elmo's fire (violet flames in a storm), clothes that have to be found
- *Club:* photo booth, light desk, guest book, closing time, lost-and-found box, theme nights, the teapot, a perfume atomizer or an old pipe with bellows as fog machine, a second nozzle, signs that forbid; more in 9 for Bliss Bombs
- *Outside:* richer night sky (Milky Way, comet, planets), sounds of the valley, more life on water and roads, the painter painting the tower, kites, fields that change with the harvest
- *Website:* smoke that follows the mouse, a lute, a picture book
- *Addons:* looked into on 2026-12-27, none needed (Debug Draw 3D, Phantom Camera, Terrain3D, Steam Audio, voice chat)

**The club of the mice, the odd cap and the great tree are secrets,** in patch notes, on the website and everywhere players look (only the repository itself may tell); the whale is hinted at most. The user plays on Max Beauty.

## Commands
Engine: `F:\Godot\Godot_v4.8-stable_win64_console.exe`, or whatever `dev/local.sh` says on this computer
- Import (needed after adding a `class_name` or asset): `<engine> --headless --path "f:\Hearth & Haze" --import`
- Smoke test: `<engine> --headless --path "f:\Hearth & Haze" --quit-after 120`
- Play: `<engine> --path "f:\Hearth & Haze"`; `Play.bat` opens the launcher (section 39 in `TECHNICAL.md`), `Play.bat -Simple` updates and starts without it

## Dev tools (`dev/`, ignored by Godot)
**Every test run must be silent**; the user was startled by loud ones. Scripts launch with `--audio-driver Dummy`; only `meter*` and `rip` use the real driver, with a settings file that starts Master at 0. Start new scripts through `run.sh`.
Run from Git Bash. They use a temporary save in `dev/isolated/`, never the real one. Output in `dev/` (`t_*.txt`, `sh*.txt`, `s9_*.png`, `a.jpg` to `c.jpg`, `isolated/`) can be deleted.

Tools for one topic stand at the end of its file in `technical/`, the rest in `technical/53_dev_tools.md`. The basics:
- `bash dev/tests.sh` the whole suite; `bash dev/some.sh test8 cat raven` only the named groups of one script. Always start a group with an empty save folder; leftovers cause false failures.
- `printf '<function> <arguments>\n' | SHOT=shot<n> SIZE=1920x1080 bash dev/snap.sh` pictures that stay out of the user's way; `bash dev/shots.sh` the older ones. `python sheet.py out.jpg <columns> <names>` from `dev/` makes one sheet.
- `bash dev/run.sh <script>` any windowed dev script, silently, on a temporary save. Frame times drift: only runs made in turn can be compared.
- `bash dev/made36.sh <group>` builds models, `python dev/bumps.py` writes the bumps, `node dev/audio.js <job> assets/audio` makes sounds (never the job `effects`).
- **Old build steps (`build*.sh`) overwrite later work:** read 53 before running any.
- `python dev/doc.py` rewrites `TECHNICAL_REFERENCE.md` and checks the documents, `--check` only checks, `--for <files>` names the sections to read.
- "ObjectDB instances leaked" and "resources still in use at exit" (about 12 and 6) are known and harmless.
- Long shell commands are rejected on Windows: write big files with the Write tool.
- Close 3D sounds are capped by `max_db` (default +3), so lower that, not only `volume_db`.

## How it all works
@TECHNICAL.md

The overview above is loaded every time; the topic files in `technical/` are not. **Read those of every topic a task touches before changing anything** (the map in `TECHNICAL.md`, or `python dev/doc.py --for <files>`).

`TECHNICAL_REFERENCE.md` (generated, long) has every signal, save key, id, placement, script and data file: search it instead of reading it whole.

**Every change to the game includes updating the topic files in `technical/` where they are affected and running `python dev/doc.py`, in the same turn.** The user asked for this documentation to stay complete.

## Conventions
System rules are in `TECHNICAL.md`; these apply everywhere.
- Godot 4.8, Forward+, GDScript with explicit static types everywhere (`untyped_declaration` warns).
- **Before making or changing any model, read `technical/37_art_style.md`.** No bare boxes or cylinders, no facets, no stock models.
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
| Movement | Slow weighty stroll; Shift hurry, Space jump, hold Ctrl crouch (or toggle, a setting); low furniture climbable, invisible limit at the balcony edge |
| Time | First launch is a clear sunset; a day lasts ~50 min, never faster by itself (sitting used to speed it up; removed by request); hourglass jumps directly |
| Weather | Lives by itself: each stays for minutes and moves on; the hourglass only starts one; rare sights in the sky get a clear one (10) |
| Items | Right mouse floats the held item back to its home spot |
| Smoke | Real volumes drawn by a shader (since stage 9 part 2) plus particle wisps; a plain puff by default, ring first, other shapes discovered through play and chosen each time with the wheel |
| Trips | ~5 min (Toad Venom under 4, a DMT-like breakthrough that leaves the room), strong but comfortable, no harsh flashing; a second item is refused with a joke |
| Sober up | Ring the brass bell (no pause menu button); ~2 s collapse, no afterglow, clears beer and joint buzz too. Toad Venom cannot be left early: it is short enough to wait out |
| Bliss Bombs | Only in the club; tablets of six shapes that fizz in a glass, the shape changes nothing; cozy with strong waves, no patterns, no flashing; another one from the comedown on; hugs only between two friends who both took one, never with characters |
| Toad Venom | The furniture breathes and hums, without faces; only wizards get the toad face |
| Buzz | Beer and joints stack gently to a soft cap |
| Saved | Grimoire, plant, trinkets, time, weather, fire, traces of use, venom unlock, settings. NOT character memory |
| Characters | Floating text plus mumbles; occasional unprompted remarks; dry deadpan mixed with stoner comedy |
| Cat | Fat orange tabby |
| Toad | Past never confirmed. Gives the venom vial once; it then stays on the apothecary table |
| Grimoire | Physical 3D book in hand, close, with a quill as mouse pointer; a picture book of chapters with tabs, plain silhouettes with a riddle for what is not found, few words; only pictures are announced; finishing a chapter changes nothing; calls the player "The Wizard" |
| Self-turning book | A vain novelist: writes about what The Wizard did and does, and rustles just before something happens; ink drawings; crosses words out, covers its page |
| Lute | Keys 1-8, pentatonic |
| Kitchen | Southwest wall; tea with four leaves, each its own mood; cabinet empty until foods are decided |
| Ward | Soap film over the arch, cast and popped with E at a rune stone left of it, inside only; the opening never shows a prompt; people pass, smoke does not |
| Lantern | On the balcony table; lit and put out only by the player, with the wand |
| Orrery | Under the roof in place of the chandelier; follows the clock, lit and put out with the wand |
| Star Tincture | The same sky everywhere; tower and balcony roof dissolve, valley in islands at the peak, a whale once per trip; only for whoever took it |
| YouTube | Magic lantern projecting onto a sheet between hearth and hammock, both hung on ropes from twin beams, watched from the armchair; ordinary videos only, no livestreams |
| Fishing | The cast opens a portal to a world of water off the balcony, where everything is pulled out. Rod in hand or left in its holder; nothing escapes; rarely fish. Fish go to the aquarium, seven keepsakes stay in the room, the rest goes back |
| Hot tub | On an open round terrace west of the balcony, wood-fired, warm from the start; one walks around in it and sits only in marked places; no feet shown; stove by wand; pipe, beer and rod work in it |
| Aquarium | Glass globe on a brass stand where the trapdoor was; fish pretty and natural with a hint of personality, never funny characters with expressive faces |
| Club | A secret of the mice, reached only while small; the bouncer refuses nobody; beer, joints and pipe at its bar; no strobe |
| Mirror | Standing by the orb with hat and cloak; always as large as the player, also when small; E gives a line, no menus; dry insults, one line in four |
| Wizard's body | Slim, long face, huge amber eyes, full white beard, thin limbs; four robes (never checkered); smooth, not faceted; touches whatever he sits on |
| Mirror's cost | Only subtle losses; nothing drawn while it cannot be seen |
| Newer models | Smooth and rounded, painted; hourglass in celestial brass with sun and moon |
| Wardrobe | Between toad and orb, cat on top; lean in, a row for each piece, try on as much as one likes, one click wears all; everything is there from the start |
| Bathing suit | At the stool by the hot tub, on and off; striped, bare feet, the hat stays on; one gets back into exactly what was worn before |
| Jar | On the shelf with the curiosities; wheel goes galaxy, sun, small world; a tap makes a star for good |
| Egg | On the hearthstone; answers knocks, never hatches, never explained |
| Curiosities | Two shelves above the apothecary table; five things to lean into, each with a life of its own |
| Villagers | Ordinary people, 15% larger than life, a home, a job and a day for each; rarely notice the tower; home at night and in the rain; animals beside them |
| Train | On the high shelf and the mantel, through a book and real holes in the wall, station at the small house; small wizards ride it, large ones only give the signal |
| Dome | Soap film over the tub; keeps all smoke as glowing haze in its colors; popped, it rolls into the valley |
| High shelf | A town of mice along the railway, funny book titles |
| Wisecaps | This game's psilocybin, at normal size: surfaces live, the room goes back to forest and answers; no giggles, no big thoughts, no faces; small only by the odd cap beside the neighbor's house, a secret like the great tree |
| Passers-by | Dragon by day, far away; witch by night, of normal size and closer; every 3 to 8 minutes |
| Skull voice | `hollow` |
| Chessboard | Played only in company, by two on the cushions; getting up interrupts it; gone when the host is alone; hold the click on the king to give up; no clock, score or offered draws |
| Telescope | Connect stars freely; matching a hidden pattern unlocks it |
| Settings | Five tabs: Display, Graphics, Sound, Controls, Comfort (40 in `TECHNICAL.md`); upscaling off until chosen; NVIDIA's files only through the button, after everybody's own consent |
| Choosing in close-ups | W/S the row, A/D or wheel what is in it, click does it; the same wherever there is more than one list |
| Discord | Place in the room, hour, weather, how many; never the code, beer, smoke or trips; can be switched off |
| Performance | "High" preset at 120+ fps on an RTX 4080 Super at 1440p; optional "Max Beauty" |
| Company | Steam, code of four characters, no lists, no talking in the game; room is the host's, Grimoire, tricks and clothes are one's own; own pipe, tankard, joint, tea and doses for everybody, one lute, rod and can; trips together only by pressing a key oneself |
| Gestures, dances | Wheel on Q, gestures left, dances right; one's own wizard small in the corner while it lasts |
| Launcher | A picture of the valley by time of day; friendly notes, technical ones folded; Update replaces Play, with a small "Play without updating"; button for the Godot editor |
| Assets | Free for personal use, CC0 first; licenses recorded in `ASSETS.md` |
