# build33.sh [make] <steps>: "make" runs Blender first. Steps: rail33 mats33 beer33 joint33 table33 hourglass33
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; P="${W%/dev}"
export APPDATA="$W/isolated/build"; mkdir -p "$APPDATA"
if [ "$1" = make ]; then shift; "$BLENDER" --background --python-exit-code 1 --python props33/make.py -- $JOBS 2>&1 | grep -E "MADE|Error|error|line"; fi
q(){ grep -vE "Vulkan|Godot Engine|godot-rust|static string|string_name|^$|leaked at exit|core/object/object.cpp|resources still in use|core/io/resource.cpp"; }
timeout 90 "$G" --headless --path "$P" --import 2>&1 | grep -E "SCRIPT|Parse|rror:" -A2 | grep -v "^--" | sort | uniq | q | head -30
timeout 80 "$G" --audio-driver Dummy --path "$P" --windowed --resolution 640x360 -s "$W/build33.gd" -- "$@" 2>&1 | q | head -30
case " $* " in *" mats33 "*) python props36/slim.py 33; timeout 60 "$G" --headless --path "$P" -s "$W/build36.gd" -- slim33 moon_caps moon_cap_one tray tray_things ashtray hourglass_cradle hourglass_foot 2>&1 | grep rror;; esac
python strip.py | grep -v " 0$"
timeout 60 "$G" --headless --path "$P" --quit-after 120 2>&1 | q | head -30
