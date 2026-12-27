<p align="center">
  <img src="docs/banner.jpg" alt="Hearth & Haze: a tower, a pipe, and no particular plans" width="100%">
</p>

<p align="center">
  <b>A cozy first-person sandbox in one very detailed wizard's tower room.</b><br>
  No health. No score. No timers. No quests. The cat has been in charge, and it went fine.
</p>

<p align="center">
  <a href="../../releases/latest"><b>Download</b></a> &nbsp;·&nbsp;
  <a href="#getting-in">Getting in</a> &nbsp;·&nbsp;
  <a href="#things-to-do-when-nothing-is-due">Things to do</a> &nbsp;·&nbsp;
  <a href="#working-on-it">Working on it</a>
</p>

<br>

![The room at sunset](docs/room.jpg)

You are The Wizard. You live high above a valley, in a round room with a fire, a hammock, a kettle and far too many bottles. There is nothing you have to do.

**Everything you do changes the room a little,** and much of it is remembered. Put out the fire, and frost creeps over the windows. Blow a smoke ring, and a skull gives it marks. Leave crumbs, and a raven brings the post.

<table>
  <tr>
    <td width="50%"><img src="docs/hearth.jpg" alt="The hearth at night"></td>
    <td width="50%"><img src="docs/balcony.jpg" alt="The balcony at sunset"></td>
  </tr>
  <tr>
    <td align="center"><sub>Night, a fire, and a chair that has kept your shape</sub></td>
    <td align="center"><sub>There is weather, and you are above most of it</sub></td>
  </tr>
</table>

## Things to do when nothing is due

<table>
  <tr>
    <td width="50%"><img src="docs/smoke.jpg" alt="A sailing ship made of smoke"></td>
    <td width="50%">
      <h3>Blow a ship</h3>
      The pipe blows real, drifting volumes of smoke. It starts with rings. Ships, jellyfish and dragons are found by trying things in the right place.
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Lose the roof</h3>
      Four remedies on the apothecary table, four very different evenings. Shrink until the footstool is a landmark, or watch the ceiling resign and leave a good view behind.
    </td>
    <td width="50%"><img src="docs/trip_stars.jpg" alt="The roof has dissolved into a night sky"></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/hot_tub.jpg" alt="The hot tub under northern lights"></td>
    <td width="50%">
      <h3>Get in the hot tub</h3>
      Wood-fired, on a terrace open to the sky. Best in snow, or under northern lights. There is a duck.
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Fish in the wrong place</h3>
      Cast from the balcony, and a portal to a world of water opens. It is rarely fish. The first thing is always a left boot.
    </td>
    <td width="50%"><img src="docs/portal.jpg" alt="Casting a line into a portal of water"></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/mirror.jpg" alt="The wizard in the mirror"></td>
    <td width="50%">
      <h3>Be insulted by a mirror</h3>
      Your reflection has opinions. Dress for it from a wardrobe with four robes and all their colors.
    </td>
  </tr>
  <tr>
    <td width="50%">
      <h3>Pet the cat</h3>
      Large, orange, and only ever moves while you are not looking. Prefers warm places and people who sit down.
    </td>
    <td width="50%"><img src="docs/cat.jpg" alt="The cat asleep on the wardrobe, beside a sign: please do not lick the toad"></td>
  </tr>
</table>

**And also:** a lute whose melodies do things · a telescope for joining stars into figures · a Grimoire that draws what you find, 58 pictures with remarks · a kitchen with four teas and four moods · a universe in a jar · an egg nobody will explain · an aquarium for the few real fish · records for the gramophone · a magic lantern that plays YouTube on a bedsheet · nine kinds of weather, through mornings, days, sunsets and nights.

<table>
  <tr>
    <td width="33%"><img src="docs/toad.jpg" alt="The toad on its hat, watched by the skull"></td>
    <td width="33%"><img src="docs/jar.jpg" alt="A small world with a tower, inside a jar"></td>
    <td width="33%"><img src="docs/trip_mushrooms.jpg" alt="The room seen by somebody very small, among glowing mushrooms"></td>
  </tr>
  <tr>
    <td align="center"><sub>The toad. Do not ask about its past</sub></td>
    <td align="center"><sub>Somebody in there taps back</sub></td>
    <td align="center"><sub>A small matter of mushrooms</sub></td>
  </tr>
</table>

## Getting in

You need **64-bit Windows 10 or 11** and a graphics card with Vulkan. Nothing has to be installed.

1. Download the zip from the [latest release](../../releases/latest).
2. Before unpacking, right-click it, choose **Properties**, tick **Unblock** if it is there, and press OK. Otherwise Windows asks about every program inside.
3. Unpack it somewhere permanent with a short path, such as `C:\Games`.
4. Double-click **`Play.bat`**.

The first time, GitHub asks you to sign in, because the project is private. From then on the launcher keeps the game up to date, so you never need to download it again.

![The launcher](docs/launcher.jpg)
<p align="center"><sub>The launcher, with notes made up for the picture</sub></p>

### Keys

| | |
|---|---|
| `W` `A` `S` `D` | Wander. `Shift` hurries, `Space` jumps, `Ctrl` crouches |
| `E` | Use what you look at |
| Left mouse | Use what you hold: hold to draw, let go to exhale |
| Right mouse | Put it back |
| Mouse wheel | Choose a smoke shape |
| `1` to `8` | Strings of the lute |
| `G` | The Grimoire |
| `Q` | Gestures and dances: hold, move the mouse, let go |
| `Esc` | Settings and all controls |

The settings can soften trips, flashing and swaying, or turn them off. If the game runs slowly, choose a lower preset there, or switch on upscaling: FSR 2 works on every card, DLSS on NVIDIA RTX cards.

Friends can visit: with Steam running, press Esc, choose Company, open the tower and pass on the four characters. Up to four wizards fit. Everybody needs the same patch, and Steam will say you are playing "Spacewar". Everybody shares one room, and whoever holds the key on a remedy offers it to all, so that everybody can take it at the same moment. You can also fish, bathe and watch films together, and the cat may prefer your friend's lap.

## Working on it

Made with [Godot 4.8](https://godotengine.org) in GDScript, with models built by script in Blender.

| Read | for |
|---|---|
| [`GETTING_STARTED.md`](GETTING_STARTED.md) | Setting up, sharing changes, writing patch notes |
| [`TECHNICAL.md`](TECHNICAL.md) | How it all works, and why |
| [`TECHNICAL_REFERENCE.md`](TECHNICAL_REFERENCE.md) | Every signal, id and file, generated |
| [`CLAUDE.md`](CLAUDE.md) | The rules Claude Code works by here |
| [`ASSETS.md`](ASSETS.md) | Where sounds, fonts and libraries come from, with licenses |

What you write in a commit is the patch note the other one reads in the launcher.

## Thanks

To RandomMind, congusbongus, isaiah658, AntumDeluge, Ylmir, Kerzoven, rubberduck and Kenney for music and sounds, to Kay Lousberg for a skeleton and its walk, to Igino Marini for the IM Fell types, to Delton Ding for Godot CEF, and to everybody behind Godot. Details are in [`ASSETS.md`](ASSETS.md).

<p align="center"><br><i>Nothing is due today.</i></p>
