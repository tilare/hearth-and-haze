# Working on Hearth & Haze together

## Once, on a new computer (Windows)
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
6. Double-click `Play.bat`. The first time it asks where Godot is and prepares the files, which takes a few minutes.

## Every day
- **`Play.bat`** gets the latest version and starts the game. It never overwrites your work: if it cannot update, it says why and starts what you have.
- `Play.bat -Editor` does the same and opens the Godot editor.
- Your save, settings and Grimoire are yours alone. They are not in the project.

## Sharing a change
```
git pull --rebase
git add -A
git commit -m "What changed, in one line"
git push
```
Run the tests before that, from Git Bash: `bash dev/tests.sh` (needs Python; about 25 seconds, silent). Every line should end in `FAILS 0`.

Claude Code does all of this by itself after each finished change; the rules are in `CLAUDE.md`.

## Not getting in each other's way
Git cannot merge models and sounds, and Godot scenes only badly.
- Say what you are working on, above all before touching `room/tower_room.tscn` or `main.tscn`.
- Share small changes often, straight to `main`.
- Put a big experiment on a branch: `git switch -c my-idea`.
- If `TECHNICAL_REFERENCE.md` conflicts, do not merge it by hand: run `python dev/doc.py`, which writes it anew.

## Only for building models
[Blender 5.3](https://www.blender.org/download/), which builds all models, the wizard included. Put its place into `dev/local.sh`, which is not shared; `dev/where.sh` shows how.
