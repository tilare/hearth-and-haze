# 26. Opening

`ui/opening.gd` in `ui/opening.tscn`: the valley and the title, then any key glides the camera backwards through the arch into the wizard's eyes (6 s; a second key skips it). It has its own camera and disables the `Player` node meanwhile; the room carries on.

- It plays only when `main.tscn` is the running scene. Scripts that add the scene themselves (all tests and shots) never see it, unless they call `begin()`.
- The path (`PATH`) passes between raven perch and telescope; keep it free. The last point is wherever the player starts.
- The title gathers from and dissolves into smoke with `ui/opening.gdshader`. The notes are the first four of the Song of the Unfinished Nap: a hint.
- First launch (`Progress` key `opening`): its own line, and the basic keys as a hint afterwards.

## Before it: warming up

`ui/warm_up.tscn` (`ui/warm_up.gd`, `WarmUp`) is the scene the game starts with, by request of the user after the analysis of 2026-12-31 (18). It builds every pipeline behind "Warming up the tower" with a bar, adds `main.tscn`, makes it the current scene and lets the opening begin. Until then the room is disabled: no sound, no steps. Scripts that add `main.tscn` themselves never see it.

- **Order:** everything `main.tscn` needs is loaded file by file (loading on a thread took six times as long); a hidden copy of each kind of surface is added, four at a time; the room enters; then a camera looks around from `STANDS` with the copies small before it, since some pipelines are only made by drawing (with an upscaler most of all).
- A *kind* is shader, format of the mesh, shadow, crowd or not. Copies also exist for what `OpenSky` and `LivingRoom` give things to wear, for particles, fog and pictures with a shader of their own, hidden or not. **What is only made while the game runs** has to be named in `LATER` (shapes of smoke are found by themselves), if it brings a shader the room does not have.
- **Why in small portions:** the engine builds on the `WorkerThreadPool` and announces everything at once. Whatever the next picture needs waits behind all of it: 30 s without a picture. `_all_built()` therefore lets an empty task of its own queue up behind each portion. The monitors `PIPELINE_COMPILATIONS_*` count what was asked for, not what is done.
- The engine builds ahead only while a 3D world is drawn, so at first the camera looks at nothing, far away, without any layer. `disable_3d` stops it.
- **`Graphics.apply_upscaler()` has to come before the first 3D camera.** The DLSS add-on starts with that camera and later gives the viewport back as it found it: FSR 2 was off afterwards.
- An invitation followed meanwhile: the room that is there then stays, without the title.
- Measured (Max Beauty, FSR 2, 2560x1440): on a card that knows nothing about 100 to 115 s, every other start 8 s (about 5 before). Afterwards the longest single pictures were 0.10 s at the title (31.6 s before), 0.10 at Star Tincture (6.2), 0.17 at Wisecaps (3.9), 0.15 while turning around. In later sessions Star Tincture takes 0.05 s (0.16). Whoever changes the upscaler or smooth edges while playing still waits once.
- The line below the bar appears after `EXPLAINS_AFTER`, so only on long starts.
- Tests: `warmup` in `dev/test18.gd`. `bash dev/cold121.sh <number> boot,trips,star_tincture` starts on a card that knows nothing, `warm` in place of the number once more with everything kept; add `pictures` for photographs in `dev/isolated/`.
