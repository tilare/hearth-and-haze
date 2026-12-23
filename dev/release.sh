# release.sh <version>: packs what is on GitHub into one zip that needs nothing installed: the game, Godot, Git, ready
# to update itself. Into "../Hearth & Haze Builds/". Then, by hand:  gh release create v<version> <zip> --target <full commit id> --title ... --notes-file ...
# Needs parts/godot.zip, parts/git.7z.exe (PortableGit) and Godot's two license files there, from the official releases.
cd "$(dirname "$0")" || exit 1; . ./where.sh; V=${1:?version}; HERE=$(cd .. && pwd); B="$HERE/../Hearth & Haze Builds"; T="$B/package-$V/Hearth & Haze"
[ -e "$B/package-$V" ] && { echo "$B/package-$V is there already"; exit 1; }
[ "$(git rev-parse HEAD)" = "$(git ls-remote origin main | cut -f1)" ] || { echo "push first"; exit 1; }
URL=$(git remote get-url origin); mkdir -p "$B/package-$V"
# from here, not from GitHub: that spares the monthly allowance for large files
git -c core.autocrlf=false clone -q --no-local --no-checkout "$HERE" "$T"; cd "$T" || exit 1
git remote set-url origin "$URL"; git config lfs.storage "$(cygpath -m "$HERE/.git/lfs")"; git lfs install --local >/dev/null; git checkout -q main; git config --unset lfs.storage
git config credential.https://github.com.helper ""; git config --add credential.https://github.com.helper manager; git config http.postBuffer 157286400
rm -rf .git/logs .git/lfs; git fetch -q origin main 2>/dev/null; git branch -q -u origin/main; rm -rf .git/logs .git/FETCH_HEAD
mkdir -p tools/godot tools/git; touch tools/.gdignore
(cd tools/godot && unzip -q "$B/parts/godot.zip" && cp "$B/parts/godot_license.txt" LICENSE.txt && cp "$B/parts/godot_copyright.txt" COPYRIGHT.txt)
"$B/parts/git.7z.exe" -y -o"$(cygpath -w "$T/tools/git")" >/dev/null
"tools/godot/Godot_v4.8-stable_win64_console.exe" --headless --audio-driver Dummy --path "$(pwd -W)" --import >/dev/null 2>&1; git rev-parse HEAD > .godot/imported_version
rm -rf .godot/editor .godot/shader_cache .godot/export_credentials.cfg
cd "$B" && python "$HERE/dev/pack.py" "package-$V" "HearthAndHaze-$V-windows.zip"
