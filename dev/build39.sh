cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; P="${W%/dev}"
export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
if [ "$1" = first ]; then
true
fi
timeout 90 "$G" --headless --path "$P" --import 2>&1 | grep -E "SCRIPT|Parse|rror:" -A2 | grep -v "^--" | sort | uniq | head -30
if [ "$1" = first ]; then shift
timeout 90 "$G" --headless --path "$P" --import >/dev/null 2>&1; fi
timeout 170 "$G" --audio-driver Dummy --path "$P" --windowed --resolution 640x360 -s "$W/build39.gd" -- "$@" 2>&1 | grep -vE "Vulkan|Godot Engine|static string|string_name" | head -30
python strip.py
timeout 30 "$G" --headless --path "$P" --quit-after 120 2>&1 | tail -n +2 | head -30
