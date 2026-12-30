# publish.sh [--dry]: gives players what was pushed. Builds the version in project.godot and puts it on GitHub as a release of this
# repository, where every public launcher finds it a moment later. Run it after the push. --dry stops before anything goes online.
# Asks for: everything committed and pushed, a version that is not out yet, and its notes in releases/<version>.md.
cd "$(dirname "$0")" || exit 1; DRY=; [ "$1" = --dry ] && DRY=1; HERE=$(cd .. && pwd); ALL="$HERE/../Hearth & Haze Builds/releases"; REPO=tilare/hearth-and-haze
stop(){ echo "Not published: $1"; exit 1; }
V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' ../project.godot); N="../releases/$V.md"; [ -f "$N" ] || stop "write releases/$V.md first"
git fetch -q --tags origin main || stop "GitHub cannot be reached"
[ -z "$(git status --porcelain)" ] || stop "there are changes that are not committed"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || stop "this is not what is on GitHub: pull and push first"
git rev-parse -q --verify "refs/tags/v$V" >/dev/null && stop "$V is out already: raise config/version in project.godot"
[ -n "$DRY" ] || [ "$(gh repo view $REPO --json visibility --jq .visibility)" = PUBLIC ] || stop "the repository is private, so no player could fetch it"
# The release before, in case it was built on another computer
B=$(gh release view -R $REPO --json tagName,assets --jq 'select(any(.assets[]; .name=="manifest.json")) | .tagName' 2>/dev/null)
if [ -n "$B" ]; then O="$ALL/${B#v}/upload"; mkdir -p "$O"; gh release download "$B" -R $REPO -p manifest.json -D "$O" --clobber || stop "the list of $B could not be fetched"; fi
R="$ALL/$V"; [ -f "$R/built_from" ] && [ "$(cat "$R/built_from")" = "$(git rev-parse HEAD)" ] || { rm -rf "$R"; bash makerelease.sh || stop "the build failed"; git rev-parse HEAD > "$R/built_from"; }
[ -n "$DRY" ] && { echo "Ready: $V${B:+ upon $B}. Nothing went online."; exit 0; }
sed 1,3d "$N" | sed 's/^\(Added\|Changed\|Fixed\|Removed\):$/### \1/' > "$R/notes.md"
# As a draft first: nobody sees it before every file is there.
gh release create "v$V" -R $REPO --draft --target "$(git rev-parse HEAD)" --title "Hearth & Haze $V: $(head -1 "$N")" --notes-file "$R/notes.md" "$R/upload/blocks.bin" "$R/upload/manifest.json" "$R/upload/latest.json" "$R/upload/Hearth-and-Haze-Setup.exe" || stop "the upload failed; a draft may be left on GitHub"
gh release edit "v$V" -R $REPO --draft=false --latest || stop "it is uploaded, but still a draft"
git fetch -q --tags origin; sleep 3
curl -sL "https://github.com/$REPO/releases/latest/download/latest.json" | grep -q "\"$V\"" && echo "Published $V. Launchers offer it from now on." || echo "Published $V, but GitHub does not show it as the newest yet. Look again in a minute."
