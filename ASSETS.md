# Assets

Everything included is CC0, under an open font or open source license, or made for this project, so nothing prevents sharing the game.

## Rules
- Free for personal use is acceptable; CC0 is preferred.
- Record every license. Mark anything that would prevent sharing the game with **PERSONAL ONLY**.

## Where files go
| Folder | Contents |
|---|---|
| `assets/models/<pack name>/` | `.glb` or `.gltf` models |
| `assets/audio/music/` | Record player tracks |
| `assets/audio/ambience/` | Loops: fire, wind, rain, birds |
| `assets/audio/effects/` | One-shot sounds |
| `assets/audio/voices/` | Character mumbles |
| `assets/fonts/` | Fonts |

## Included
| Asset | Used for | License | Location |
|---|---|---|---|
| [Fire crackling](https://opengameart.org/content/fire-crackling) (AntumDeluge) | Hearth, edited into a 24 s loop | CC0 | `assets/audio/ambience/fire_loop.wav` |
| [The Old Tower Inn](https://opengameart.org/content/medieval-the-old-tower-inn) (RandomMind) | Record | CC0 | `assets/audio/music/` |
| [King's Feast](https://opengameart.org/content/medieval-kings-feast) (RandomMind) | Record | CC0 | `assets/audio/music/` |
| [Cathedral in the Forest](https://opengameart.org/content/cathedral-in-the-forest-ambient-loop) (congusbongus) | Record | CC0 | `assets/audio/music/` |
| [Ambient Relaxing Loop](https://opengameart.org/content/ambient-relaxing-loop) (isaiah658) | Record | CC0 | `assets/audio/music/` |
| [Rain](https://opengameart.org/content/rain-loopable) (Ylmir) | Rain and storm loops | CC0 | `assets/audio/ambience/rain.ogg`, `rain_heavy.ogg` |
| [Ambient bird sounds](https://opengameart.org/content/ambient-bird-sounds) (isaiah658) | Birdsong | CC0 | `assets/audio/ambience/birds.ogg` |
| [Crickets](https://opengameart.org/content/crickets-ambient-noise-loopable) | Clear nights | CC0 | `assets/audio/ambience/crickets.mp3` |
| [Cat Purr & Meow](https://opengameart.org/content/cat-purr-meow) (Kerzoven), the two purr loops | The cat's purr, joined and equalized by `dev/audio.js purr` | CC0 | `assets/audio/voices/cat_purr.wav` |
| [Hand models of Godot XR Tools](https://github.com/GodotVR/godot-xr-tools) (Miodrag Sejic, DigitalN8m4r3), made with MakeHuman | The hands before the player's eyes, reshaped by `dev/hands/wizhand.py`, the relief of their skin (`dev/hands/skin.py`), and the poses their grips are made of | CC0 | `player/wizard/arm_l.glb`, `arm_r.glb`, `skin.png`, `tint.png`, `player/wizard/grips/`, `dev/hands/artist_hand.npz` |
| [Applause - One person solo](https://freesound.org/people/Vrymaa/sounds/734612/) (Vrymaa) | Eight claps for the wizard's applause, cut by `dev/audio.js emotes` | CC0 | `assets/audio/effects/clap_1.wav` to `clap_8.wav` |
| [100 CC0 SFX #2](https://opengameart.org/content/100-cc0-sfx-2) (rubberduck) | Thunder | CC0 | `assets/audio/effects/thunder.ogg` |
| [Kenney RPG Audio](https://www.kenney.nl/assets/rpg-audio) | Footsteps, book sounds, dial click | CC0 (license file included) | `assets/audio/effects/kenney_rpg_audio/` |
| [IM Fell English](https://fonts.google.com/specimen/IM+Fell+English) (Igino Marini), regular, italic and small caps | Grimoire text | SIL Open Font License (file included); may be shared with the game, not sold alone | `assets/fonts/im_fell_english/` |
| [Godot CEF](https://github.com/dsh0416/godot-cef) 2.2.1 (Delton Ding) | Browser of the magic lantern; contains Chromium | MIT (license file included); Chromium: BSD and other open source licenses | `addons/godot_cef/` |
| [Godot Latency & Upscaling](https://github.com/M-Rocchinotti/godot-latency-upscaling) 1.0.0 (M. Rocchinotti), adapted to Godot 4.8 | DLSS | MIT (license file included). NVIDIA's own files are not part of the project; everybody downloads them in the settings after accepting NVIDIA's license | `addons/latency_upscaling/` |
| [Discord Rich Presence for Godot](https://github.com/SlayHorizon/discord-rich-presence-godot), commit a4c30b4 (SlayHorizon), adapted to Godot 4.8 | What friends see on Discord | MIT (license file included) | `addons/discord_rich_presence/` |
| [GodotSteam GDExtension](https://codeberg.org/godotsteam/godotsteam) 4.24 | Playing with others over Steam | MIT (license file included); `steam_api64.dll` belongs to Valve and may be passed on with a game that uses it | `addons/godotsteam/` |

All models in the game but the hand above are made for this project; the stock models it began with (Quaternius, KayKit) are gone.

Made for this project, no restrictions: the other four records, the wind loop, all other sounds in `assets/audio/effects/`, the trip drones and orb hum in `assets/audio/ambience/`, the voices (skull, toad, raven, and the cat except its purr), the characters, trinkets and plant, the smoke meshes, the painted models in `assets/models/wizard_props/` (source in `dev/props33/` and `dev/props36/`) and all remaining shapes.
