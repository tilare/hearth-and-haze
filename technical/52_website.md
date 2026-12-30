# 52. The website

By request of the user: https://tilare.github.io/hearth-and-haze-site/, a day at the tower that passes while one scrolls. It is a repository of its own, `tilare/hearth-and-haze-site`, **public**, on this computer in `F:/Hearth & Haze Site`; whatever is pushed to its `main` is online a minute later. Plain HTML, CSS and JavaScript, nothing from other sites; its `README.md` says how to change it. **Never the club (51), private names or paths there**, and commits only with GitHub's anonymous address.

- Download leads to the newest installer (39) since 2026-12-30: `DOWNLOAD` at the top of its main script; empty, the buttons say "Coming soon". By Zaltware, the name of the user's studio.
- Patch notes: its own script `notes.py` writes them out of the history here. That script is not published, since it lists what is left out: hints at the club go into `SKIP_LINES`, and the result has to be read before pushing.
- **Clips** are filmed in the game: `printf 'fire88\n' | bash dev/web88.sh` writes single pictures into `dev/isolated/web/`, at 30 a second and always 2560x1440, with the functions in `dev/web88.gd` (`flight88`, `smoke88 <shape>`, `fire88`, `train88`, `portal88`, `tub88`, `stars88`, `passer88 <dragon|witch>`, `dance88`, `cat88`, `poses88` the cat alone). ffmpeg makes loops of them; the scripts for that and for testing the page are in `F:/Hearth & Haze Archive/dev/website88/`.

## Tools

- `printf 'fire88\n' | bash dev/web88.sh` films clips for the website (52 in `TECHNICAL.md`)
