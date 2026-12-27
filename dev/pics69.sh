# The pictures of the Grimoire: pics69.sh [names]. Photographs the things (pics69.gd), then trims and paints (pics69.py) all of them.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; mkdir -p isolated/p69
APPDATA="$W/isolated/p69" timeout 400 "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --resolution 400x300 --position -5000,200 -s "$W/pics69.gd" -- $* > p69.txt 2>&1
grep -E "SCRIPT ERROR|SHADER ERROR|^ERROR" -A3 p69.txt | grep -v "resources still\|resource.cpp" | head -${LINES_MAX:-24}
[ -n "$RAW" ] || python pics69.py
