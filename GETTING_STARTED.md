# Working on Hearth & Haze together

## The short way
Download the zip from the latest release, unpack it and double-click `Play.bat`. Godot and Git are inside, and the launcher keeps everything up to date. That is enough for playing.

It is a full copy of the project, so one can work in it too. For that, install Git as in step 2 below and do step 4; everything else is there.

## Once, on a new computer (Windows), without the release
1. Accept the invitation to the repository on GitHub.
2. Install [Git for Windows](https://git-scm.com/download/win) with its default options. It includes Git LFS, which fetches models and sounds.
3. Download [Godot 4.8](https://godotengine.org/download/archive/4.8-stable/) (Windows x86_64, the standard version, not .NET) and unpack both files somewhere permanent.
4. Tell Git who you are. GitHub shows a private `noreply` address under Settings > Emails; use that one, because the address appears in every commit.
   ```
   git config --global user.name "Your name"
   git config --global user.email "your noreply address"
   ```
5. Copy the project (about 650 MB). A browser window asks you to sign in to GitHub.
   ```
   git lfs install
   git clone https://github.com/tilare/hearth-and-haze.git "Hearth & Haze"
   ```
6. Double-click `Play.bat`. The first time it asks where Godot is; choose the file ending in `_console.exe`. Then the launcher opens. The first Play prepares the files, which takes a few minutes.

## Every day
- **`Play.bat`** opens the launcher. It says whether you have the newest version, shows what is new, and has one button: Update or Play. It never overwrites your work: if it cannot update, it says why, and you can play what you have.
- "Open in Godot" in the launcher opens the project in the editor.
- If the launcher itself is ever broken: `Play.bat -Simple` updates and starts the game without it.
- Your save, settings and Grimoire are yours alone. They are not in the project.

- **DLSS** (NVIDIA RTX cards only): in the game, Esc, Settings, Graphics, "Install DLSS". It shows NVIDIA's license, downloads about 280 MB once you accept it, and works from the next start on. Without it, FSR 2 does nearly the same on every card.

## Sharing a change
```
git pull --rebase
git add -A
git commit
git push
```
What you write there is the patch note the other one reads in the launcher: a title, an empty line, then what is different in the game, one short line each, sorted under `Added:`, `Changed:`, `Fixed:` and `Removed:` (only those you need).
```
A softer cat

Added:
- The cat can be scratched behind the ears.

Changed:
- It purrs for longer.
```
If nothing changed in the game itself, add the line `Kind: technical`; the launcher folds it away.
Run the tests before that, from Git Bash: `bash dev/tests.sh` (needs Python; about a minute and a half, silent). Every line should end in `FAILS 0`.

Claude Code does all of this by itself after each finished change; the rules are in `CLAUDE.md`.

## Not getting in each other's way
Git cannot merge models and sounds, and Godot scenes only badly.
- Say what you are working on, above all before touching `room/tower_room.tscn` or `main.tscn`.
- Share small changes often, straight to `main`.
- Put a big experiment on a branch: `git switch -c my-idea`.
- If `TECHNICAL_REFERENCE.md` conflicts, do not merge it by hand: run `python dev/doc.py`, which writes it anew.

## Only for building models
[Blender 5.3](https://www.blender.org/download/), which builds all models, the wizard included. Put its place into `dev/local.sh`, which is not shared; `dev/where.sh` shows how.
