# makerelease.sh [out folder]: everything of a public release, from a fresh export, into "../Hearth & Haze Builds/releases/<version>/":
#   app/       what players have on their disk in the end: the launcher, game/, update/installed.json
#   upload/    what goes to GitHub: latest.json, manifest.json, blocks.bin, and the installer
# The version is in project.godot, its notes in releases/<version>.md. It builds upon the newest release already in that folder,
# so keep those (their upload/manifest.json at least). Publishes nothing.
cd "$(dirname "$0")" || exit 1; . ./where.sh; W=$(pwd -W); HERE=$(cd .. && pwd)
V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' ../project.godot); ALL="${1:-$HERE/../Hearth & Haze Builds/releases}"; R="$ALL/$V"; mkdir -p "$ALL"
[ -f "../releases/$V.md" ] || { echo "write releases/$V.md first"; exit 1; }
[ -e "$R" ] && { echo "$R is there already"; exit 1; }
before=$(ls "$ALL" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
mkdir -p "$R/app"
bash export.sh "$R/app/game" || exit 1
# The launcher: a copy of launcher/ with the fonts in it, everything kept as the plain files its code reads
L=isolated/launcher_build; rm -rf $L; mkdir -p $L; cp -r ../launcher/. $L/; rm -rf $L/.godot; mkdir $L/fonts; cp ../assets/fonts/im_fell_english/{IMFellEnglish-Regular,IMFellEnglishSC-Regular,IMFellEnglish-Italic}.ttf $L/fonts/
for f in $L/icon.png $L/pictures/*.jpg $L/fonts/*.ttf; do printf '[remap]\n\nimporter="keep"\n' > "$f.import"; done
sed -i "s/^config\/name=.*/&\nconfig\/version=\"$V\"\nconfig\/use_custom_user_dir=true\nconfig\/custom_user_dir_name=\"Hearth \& Haze Launcher\"/" $L/project.godot
N="$(cd "$R/app" && pwd -W)/Hearth & Haze Launcher.exe"
"$G" --headless --audio-driver Dummy --path "$W/$L" --import > launcherexport.txt 2>&1; "$G" --headless --audio-driver Dummy --path "$W/$L" --export-release "Windows Desktop" "$N" >> launcherexport.txt 2>&1
grep -E "SCRIPT ERROR|Parse Error|^ERROR" launcherexport.txt; [ -f "$N" ] || { echo "the launcher was not exported"; exit 1; }
for f in pictures/night.jpg fonts/IMFellEnglish-Italic.ttf icon.png builds.gd; do grep -q "Storing File: res://${f%.gd}" launcherexport.txt || { echo "$f is not in the launcher"; exit 1; }; done
rm -rf $L
python blocks.py "$R/app" ../releases "$V" "$R/upload" ${before:+"$ALL/$before/upload/manifest.json"} || exit 1
bash installer.sh "$R/app" "$V" "$R/upload" || exit 1
mkdir -p "$R/app/update"; cp "$R/upload/manifest.json" "$R/app/update/installed.json"
echo "Built $V${before:+ upon $before} in $R. Nothing was published."
